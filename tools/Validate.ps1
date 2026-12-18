param([string]$Godot = $env:GODOT_PATH)
. "$PSScriptRoot/Common.ps1"
New-Item -ItemType Directory -Force -Path (Join-Path $ProjectRoot 'builds') | Out-Null
Set-Content -LiteralPath (Join-Path $ProjectRoot 'builds/.gdignore') -Value ''
$exe = Find-Godot $Godot
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--editor','--import','--quit') 'import.log'
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--fixed-fps','60','--script','res://tests/integration.gd') 'integration.log'
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--fixed-fps','60','--script','res://tests/motion.gd') 'motion.log'
