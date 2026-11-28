#requires -Version 5.1
param([switch]$SkipTests)
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Assert-Project
  $editor = Ensure-Editor
  if (-not $SkipTests) {
    & (Join-Path $script:Root 'test.ps1') -Mode all
    if ($LASTEXITCODE -ne 0) { Fail 'Tests failed' 'Inspect AutomationLogs before building' }
  }
  $apk = Join-Path $script:Root 'Builds\Android\MagicLibrary.apk'
  if (Test-Path $apk) { Remove-Item $apk -Force }
  Invoke-Editor $editor @('-batchmode','-nographics','-quit','-projectPath',$script:Root,'-buildTarget','Android','-executeMethod','MagicLibrary.EditorTools.AndroidBuild.Build') 'android-build.log'
  if (-not (Test-Path $apk)) { Fail 'No APK after build' 'Inspect android-build.log and Android build report' }
  Step "APK ready: $apk"
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
