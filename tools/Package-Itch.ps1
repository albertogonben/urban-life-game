param()
. "$PSScriptRoot/Common.ps1"
$webDir = Join-Path $ProjectRoot 'builds/web'
if (!(Test-Path -LiteralPath (Join-Path $webDir 'index.html'))) { throw 'Exporte primero con Export-Web.ps1' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = Join-Path $ProjectRoot 'builds/urban-life-game-poc-0.0.1-web.zip'
# Replace only this known generated artifact; no recursive removal.
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip }
[IO.Compression.ZipFile]::CreateFromDirectory($webDir,$zip,[IO.Compression.CompressionLevel]::Optimal,$false)
$archive = [IO.Compression.ZipFile]::OpenRead($zip)
try { if (!$archive.GetEntry('index.html')) { throw 'index.html no esta en la raiz del ZIP' } } finally { $archive.Dispose() }
Get-Item -LiteralPath $zip
