#requires -Version 5.1
param([switch]$SkipEditorInstall,[switch]$SkipInitialize,[string]$CloneDirectory = '',[string]$Branch = 'main',[switch]$AcceptEula)
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Ensure-Logs
  Install-Tool 'git' 'Git.Git'
  Ensure-Hub
  Install-Tool 'unity' 'Unity.CLI'
  if (-not (Test-Path (Join-Path $script:Root '.git'))) {
    $target = Join-Path $HOME 'MagicLibrary'
    if ($CloneDirectory) { $target = [IO.Path]::GetFullPath($CloneDirectory) }
    if (Test-Path $target) {
      if (@(Get-ChildItem -Force $target).Count -gt 0) {
        Fail "Clone destination $target is not empty" 'Choose an empty -CloneDirectory or launch setup.ps1 from existing Git clone'
      }
    }
    Step "Cloning $Branch into $target"
    & git clone --branch $Branch --single-branch $script:Repo $target
    if ($LASTEXITCODE -ne 0) { Fail 'Git clone failed' 'Check network and branch; rerun setup.ps1' }
    & (Join-Path $target 'setup.ps1') -SkipEditorInstall:$SkipEditorInstall -SkipInitialize:$SkipInitialize -AcceptEula:$AcceptEula
    if ($LASTEXITCODE -ne 0) { Fail 'Cloned project setup failed' 'Inspect target AutomationLogs and setup output' }
    exit 0
  }
  Assert-Project
  if ($SkipEditorInstall) { $editor = Get-Editor }
  else { $editor = Ensure-Editor -AcceptEula:$AcceptEula }
  if (-not $editor) { Fail 'Unity Editor is missing' 'Run setup.ps1 without -SkipEditorInstall' }
  if (-not $SkipInitialize) {
    Invoke-Editor $editor @('-batchmode','-nographics','-quit','-projectPath',$script:Root,'-accept-apiupdate','-executeMethod','MagicLibrary.EditorTools.ProjectBootstrap.EnsureProject') 'bootstrap.log'
  }
  Step 'Setup finished. Sign-in and license activation may require interactive approval.'
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
