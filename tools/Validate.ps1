param([string]$Godot = $env:GODOT_PATH)
. "$PSScriptRoot/Common.ps1"
$exe = Find-Godot $Godot
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--editor','--import','--quit') 'import.log'
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--script','res://tests/integration.gd') 'integration.log'
