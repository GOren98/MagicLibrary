Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$script:Version = '6000.3.20f1'
$script:Repo = 'https://github.com/GOren98/MagicLibrary.git'
$script:Logs = Join-Path $script:Root 'AutomationLogs'
function Step([string]$m) { Write-Host "[MagicLibrary] $m" -ForegroundColor Cyan }
function Fail([string]$m,[string]$fix) { throw ("{0}. Resolution: {1}" -f $m,$fix) }
function Check-Windows {
  if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { Fail 'Windows is required' 'Run on 64-bit Windows 10/11' }
}
function Ensure-Logs { New-Item -ItemType Directory -Force -Path $script:Logs | Out-Null }
function Install-Tool([string]$command,[string]$id) {
  if (Get-Command $command -ErrorAction SilentlyContinue) { return }
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Fail "$command is missing; winget unavailable" 'Install Windows App Installer and reopen terminal' }
  & winget install --id $id --exact --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) { Fail "Unable to install $id" 'Check network/winget permissions and retry' }
  $env:PATH = [Environment]::GetEnvironmentVariable('PATH','Machine') + ';' + [Environment]::GetEnvironmentVariable('PATH','User')
  if (-not (Get-Command $command -ErrorAction SilentlyContinue)) { Fail "$command missing after installation" 'Restart PowerShell and retry' }
}
function Get-Hub {
  foreach ($p in @((Join-Path $env:ProgramFiles 'Unity Hub\Unity Hub.exe'),(Join-Path $env:LOCALAPPDATA 'Programs\Unity Hub\Unity Hub.exe'))) {
    if (Test-Path $p) { return $p }
  }
  return $null
}
function Ensure-Hub {
  if (Get-Hub) { return }
  if (Get-AppxPackage -Name '*UnityHub*' -ErrorAction SilentlyContinue) { return }
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Fail 'winget unavailable' 'Install Windows App Installer' }
  & winget install --id Unity.UnityHub --exact --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) { Fail 'Unity Hub installation failed' 'Install Hub from official Unity site and retry' }
  if (-not (Get-Hub) -and -not (Get-AppxPackage -Name '*UnityHub*' -ErrorAction SilentlyContinue)) {
    Fail 'Unity Hub not detected after installation' 'Restart terminal or install Unity Hub manually'
  }
}
function Assert-Project {
  $file = Join-Path $script:Root 'ProjectSettings\ProjectVersion.txt'
  if (-not (Test-Path $file)) { Fail 'Missing project version file' 'Clone complete repository' }
  if (-not ((Get-Content $file -Raw) -match [regex]::Escape("m_EditorVersion: $script:Version"))) {
    Fail 'Version pin mismatch' 'Update project version and common.ps1 together'
  }
  if (-not (Test-Path (Join-Path $script:Root 'Packages\manifest.json'))) { Fail 'Missing package manifest' 'Restore manifest from Git' }
}
function Get-Editor {
  if ($env:UNITY_EDITOR_PATH) {
    if ((Test-Path $env:UNITY_EDITOR_PATH) -and ((Split-Path $env:UNITY_EDITOR_PATH -Leaf) -ieq 'Unity.exe')) { return (Resolve-Path $env:UNITY_EDITOR_PATH).Path }
    Fail 'UNITY_EDITOR_PATH invalid' 'Set full path to Unity.exe'
  }
  $bases = @($env:ProgramFiles,[Environment]::GetFolderPath('ProgramFilesX86'),$env:LOCALAPPDATA)
  foreach ($base in $bases) {
    if (-not $base) { continue }
    foreach ($rel in @("Unity\Hub\Editor\$script:Version\Editor\Unity.exe","Programs\Unity\Hub\Editor\$script:Version\Editor\Unity.exe")) {
      $p = Join-Path $base $rel
      if (Test-Path $p) { return $p }
    }
  }
  return $null
}
function Ensure-Editor([switch]$AcceptEula) {
  Assert-Project
  if (-not $AcceptEula -and -not (Get-Editor)) {
    Fail 'Android module license acceptance is required' 'Review module licenses, then rerun setup.ps1 -AcceptEula if you agree'
  }
  $editor = Get-Editor
  $cli = Get-Command unity -ErrorAction SilentlyContinue
  $hub = Get-Hub
  if (-not $editor) {
    Step "Installing Unity $script:Version and Android modules"
    if ($cli) { & unity install $script:Version --module android --child-modules --accept-eula }
    elseif ($hub) { & $hub -- --headless install --version $script:Version --module android --childModules }
    else { Fail 'No installer CLI' 'Run setup.ps1 to install Unity CLI / Hub' }
    if ($LASTEXITCODE -ne 0) { Fail 'Unity Editor installation failed' 'Check Unity login, license, disk space and installer logs' }
    $editor = Get-Editor
    if (-not $editor) { Fail 'Unity Editor path not found' 'Set UNITY_EDITOR_PATH to full Unity.exe path and retry' }
  }
  $android = Join-Path (Split-Path $editor -Parent) 'Data\PlaybackEngines\AndroidPlayer'
  $missing = @(@('SDK','NDK','OpenJDK') | Where-Object { -not (Test-Path (Join-Path $android $_)) })
  if ($missing.Count -gt 0) {
    Step 'Installing missing Android child modules'
    if (-not $AcceptEula) { Fail 'Android module license acceptance is required' 'Review module licenses, then rerun setup.ps1 -AcceptEula if you agree' }
    if ($cli) { & unity install-modules --editor-version $script:Version --module android --child-modules --accept-eula }
    elseif ($hub) { & $hub -- --headless install-modules --version $script:Version --module android --childModules }
    else { Fail 'Module installer missing' 'Install Unity CLI with winget' }
    if ($LASTEXITCODE -ne 0) { Fail 'Android module installation failed' 'Check Hub authentication, network and logs' }
  }
  foreach ($part in @('SDK','NDK','OpenJDK')) {
    if (-not (Test-Path (Join-Path $android $part))) { Fail "$part directory missing" 'Use Hub Add Modules: Android Build Support, SDK NDK Tools, OpenJDK' }
  }
  return $editor
}
function Invoke-Editor([string]$editor,[string[]]$commandArgs,[string]$logName) {
  Ensure-Logs
  $log = Join-Path $script:Logs $logName
  Step "Executing Unity batch operation: $logName"
  & $editor @commandArgs -logFile $log
  if ($LASTEXITCODE -ne 0) { Fail "Unity returned code $LASTEXITCODE" "Inspect $log; close open Editor, check license and C# errors" }
  if (-not (Test-Path $log)) { Fail 'Unity log was not written' 'Check Unity startup and filesystem access' }
}
function Assert-Clean([string]$where) {
  $changes = @(& git -C $where status --porcelain)
  if ($LASTEXITCODE -ne 0) { Fail 'git status failed' 'Check repository and Git installation' }
  if ($changes.Count -gt 0) { Fail 'Uncommitted changes detected' 'Commit or stash local changes; no force reset will run' }
}

function Collect-Diagnostics {
  try {
    Ensure-Logs
    $hubLogs = Join-Path $env:APPDATA 'UnityHub\logs'
    $editorLog = Join-Path $env:LOCALAPPDATA 'Unity\Editor\Editor.log'
    if (Test-Path $editorLog) { Copy-Item $editorLog (Join-Path $script:Logs 'Editor.latest.log') -Force -ErrorAction SilentlyContinue }
    if (Test-Path $hubLogs) {
      $dest = Join-Path $script:Logs 'UnityHub'
      New-Item -ItemType Directory -Path $dest -Force | Out-Null
      Get-ChildItem $hubLogs -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
        Select-Object -First 5 | ForEach-Object {
          Copy-Item $_.FullName (Join-Path $dest $_.Name) -Force -ErrorAction SilentlyContinue
        }
    }
  } catch { Write-Warning "Unable to collect additional logs: $_" }
}
