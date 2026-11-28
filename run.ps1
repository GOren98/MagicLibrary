#requires -Version 5.1
. (Join-Path $PSScriptRoot 'Scripts\common.ps1')
try {
  Check-Windows
  Assert-Project
  $editor = Get-Editor
  if (-not $editor) { Fail 'Unity Editor unavailable' 'Run setup.ps1' }
  Step 'Opening Editor; close it before batch tests or builds'
  Start-Process -FilePath $editor -ArgumentList @('-projectPath',('"' + $script:Root + '"'))
} catch { Collect-Diagnostics; Write-Error $_; exit 1 }
