param([string]$Godot = $env:GODOT_PATH)
. "$PSScriptRoot/Common.ps1"
$exe = Find-Godot $Godot
& $exe --path $ProjectRoot
