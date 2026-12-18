param([string]$Godot = $env:GODOT_PATH)
. "$PSScriptRoot/Common.ps1"
$webDir = Join-Path $ProjectRoot 'builds/web'
New-Item -ItemType Directory -Force -Path $webDir | Out-Null
Set-Content -LiteralPath (Join-Path $ProjectRoot 'builds/.gdignore') -Value ''
& "$PSScriptRoot/Validate.ps1" -Godot $Godot
$exe = Find-Godot $Godot
$webDir = Join-Path $ProjectRoot 'builds/web'
New-Item -ItemType Directory -Force -Path $webDir | Out-Null
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--export-release','Web',(Join-Path $webDir 'index.html')) 'export.log'
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--script','res://tools/Write-Notices.gd') 'notices.log'
foreach ($name in @('index.html','index.js','index.wasm','index.pck')) {
 if (!(Test-Path -LiteralPath (Join-Path $webDir $name))) { throw "Falta $name" }
}
Write-Host "Web generada en $webDir"
