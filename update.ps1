#requires -Version 5.1
param([string]$Branch = 'main',[string]$CloneDirectory = '',[switch]$SkipInitialize)
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Install-Tool 'git' 'Git.Git'
  $where = $script:Root
  if ($CloneDirectory) { $where = [IO.Path]::GetFullPath($CloneDirectory) }
  if (-not (Test-Path (Join-Path $where '.git'))) {
    if (Test-Path $where) {
      if (@(Get-ChildItem -Force $where).Count -gt 0) { Fail "Clone target $where is not empty" 'Choose a fresh directory' }
    }
    & git clone --branch $Branch --single-branch $script:Repo $where
    if ($LASTEXITCODE -ne 0) { Fail 'Clone failed' 'Check network and branch existence' }
  } else {
    $remote = (& git -C $where remote get-url origin).Trim()
    if ($LASTEXITCODE -ne 0 -or $remote -notmatch 'GOren98/MagicLibrary(\.git)?$') {
      Fail 'Git origin does not match project repository' 'Use the correct clone'
    }
    Assert-Clean $where
    $current = (& git -C $where branch --show-current).Trim()
    if ($current -ne $Branch) { Fail "Checked out branch $current differs from requested $Branch" 'Switch branches yourself first' }
    & git -C $where fetch origin $Branch
    if ($LASTEXITCODE -ne 0) { Fail 'Git fetch failed' 'Check network/credentials' }
    & git -C $where pull --ff-only origin $Branch
    if ($LASTEXITCODE -ne 0) { Fail 'Fast-forward pull failed' 'Resolve divergent commits without a force reset' }
  }
  Step "Code synchronized in $where"
  if (-not $SkipInitialize) {
    & (Join-Path $where 'setup.ps1')
    if ($LASTEXITCODE -ne 0) { Fail 'Project initialization failed' 'See setup output and AutomationLogs' }
  }
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
