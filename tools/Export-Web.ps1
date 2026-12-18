param([string]$Godot = $env:GODOT_PATH)
. "$PSScriptRoot/Common.ps1"
$webDir = Join-Path $ProjectRoot 'builds/poc-v0.0.3/web'
New-Item -ItemType Directory -Force -Path $webDir | Out-Null
& "$PSScriptRoot/Validate.ps1" -Godot $Godot
$exe = Find-Godot $Godot
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--export-release','Web',(Join-Path $webDir 'index.html')) 'export.log'
Invoke-Godot $exe @('--headless','--path',$ProjectRoot,'--script','res://tools/Write-Notices.gd') 'notices.log'
$packLog = Get-Content -LiteralPath (Join-Path $ProjectRoot 'builds/qa/export.log') -Raw
if ($packLog -notmatch 'rivermont_assets.gdc' -or $packLog -match 'mensajero_v5.glb|Brisa.glb|res://art_lab/') { throw 'Revise dependencias del preset Web' }
$licenseDir = Join-Path $webDir 'licenses/makehuman'
New-Item -ItemType Directory -Force -Path $licenseDir | Out-Null
foreach ($licenseName in @('LICENSE.md','LICENSE.ASSETS.md','procedencia.json')) {
 Copy-Item -LiteralPath (Join-Path $ProjectRoot "assets/characters/rivermont/licenses/$licenseName") -Destination $licenseDir -Force
}
Copy-Item "$ProjectRoot/art/licenses/*" "$webDir/licenses" -Force
foreach ($name in @('index.html','index.js','index.wasm','index.pck')) {
 if (!(Test-Path -LiteralPath (Join-Path $webDir $name))) { throw "Falta $name" }
}
Write-Host "Web generada en $webDir"
