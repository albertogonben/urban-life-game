param([string]$Blender = $env:BLENDER_PATH)
. "$PSScriptRoot/Common.ps1"
if (!$Blender) { $Blender = Join-Path $ProjectRoot 'Rivermont/.tools/blender-4.5.9-windows-x64/blender.exe' }
if (!(Test-Path -LiteralPath $Blender)) { throw 'Pase -Blender o configure BLENDER_PATH.' }
& $Blender --background --python-exit-code 1 --python "$PSScriptRoot/build_rivermont.py"
if ($LASTEXITCODE -ne 0) { throw 'Fallo al generar recursos Rivermont' }
