param()
. "$PSScriptRoot/Common.ps1"
$webDir = [IO.Path]::GetFullPath((Join-Path $ProjectRoot 'builds/poc-v0.0.3/web'))
if (!(Test-Path -LiteralPath (Join-Path $webDir 'index.html'))) { throw 'Exporte primero con Export-Web.ps1' }
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = Join-Path $ProjectRoot 'builds/poc-v0.0.3/urban-life-game-poc-v0.0.3-web.zip'
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip }
$archive = [IO.Compression.ZipFile]::Open($zip,[IO.Compression.ZipArchiveMode]::Create)
try {
 foreach ($file in Get-ChildItem -LiteralPath $webDir -File -Recurse) {
  # Windows PowerShell/.NET Framework otherwise writes backslashes in nested ZIP paths.
  $relative = $file.FullName.Substring($webDir.Length + 1).Replace('\','/')
  $entry = $archive.CreateEntry($relative,[IO.Compression.CompressionLevel]::Optimal)
  $inputFile = [IO.File]::OpenRead($file.FullName)
  $outputFile = $entry.Open()
  try { $inputFile.CopyTo($outputFile) } finally { $inputFile.Dispose(); $outputFile.Dispose() }
 }
} finally { $archive.Dispose() }
$archive = [IO.Compression.ZipFile]::OpenRead($zip)
try {
 foreach ($name in @('index.js','index.pck','index.wasm','THIRD_PARTY_NOTICES.txt','licenses/Street.md','licenses/CC0.txt')) {
  if (!$archive.GetEntry($name)) { throw "Falta $name" }
 }
 if (!$archive.GetEntry('index.html')) { throw 'index.html no esta en la raiz del ZIP' }
 if (!$archive.GetEntry('licenses/makehuman/LICENSE.ASSETS.md')) { throw 'Faltan avisos MakeHuman' }
 if (@($archive.Entries | Where-Object { $_.FullName.Contains('\') }).Count -gt 0) { throw 'Separadores ZIP no portables' }
} finally { $archive.Dispose() }
Get-Item -LiteralPath $zip
