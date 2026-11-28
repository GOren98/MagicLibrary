#requires -Version 5.1
param([ValidateSet('editmode','playmode','all')][string]$Mode = 'all')
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Assert-Project
  $editor = Get-Editor
  if (-not $editor) { Fail 'Unity Editor unavailable' 'Run setup.ps1' }
  Ensure-Logs
  $modes = @($Mode)
  if ($Mode -eq 'all') { $modes = @('editmode','playmode') }
  foreach ($m in $modes) {
    $result = Join-Path $script:Logs "$m-results.xml"
    if (Test-Path $result) { Remove-Item $result -Force }
    Invoke-Editor $editor @('-batchmode','-nographics','-quit','-projectPath',$script:Root,'-runTests','-testPlatform',$m,'-testResults',$result) "$m-test.log"
    if (-not (Test-Path $result)) { Fail "Missing $m test results" "Check AutomationLogs/$m-test.log" }
    [xml]$xml = Get-Content $result -Raw
    if (-not $xml.'test-run') { Fail "Invalid $m results" 'Inspect XML and Unity log for test runner errors' }
    $count = [int]$xml.'test-run'.total
    $fail = [int]$xml.'test-run'.failed
    Step "$m total=$count failed=$fail"
    if ($count -le 0) { Fail "No $m tests discovered" 'Verify PlayMode/EditMode assemblies and Unity Test Framework' }
    if ($fail -gt 0) { Fail "$m tests failed" "Inspect $result" }
  }
  Step 'Requested tests passed'
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
