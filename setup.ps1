#requires -Version 5.1
param([switch]$SkipEditorInstall,[switch]$SkipInitialize)
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Ensure-Logs
  Install-Tool 'git' 'Git.Git'
  Ensure-Hub
  Install-Tool 'unity' 'Unity.CLI'
  if (-not (Test-Path (Join-Path $script:Root '.git'))) {
    Fail 'setup.ps1 must run from a cloned repository' 'Clone https://github.com/GOren98/MagicLibrary.git then execute setup.ps1 in that directory'
  }
  Assert-Project
  if ($SkipEditorInstall) { $editor = Get-Editor }
  else { $editor = Ensure-Editor }
  if (-not $editor) { Fail 'Unity Editor is missing' 'Run setup.ps1 without -SkipEditorInstall' }
  if (-not $SkipInitialize) {
    Invoke-Editor $editor @('-batchmode','-nographics','-quit','-projectPath',$script:Root,'-accept-apiupdate','-executeMethod','MagicLibrary.EditorTools.ProjectBootstrap.EnsureProject') 'bootstrap.log'
  }
  Step 'Setup finished. Sign-in and license activation may require interactive approval.'
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
