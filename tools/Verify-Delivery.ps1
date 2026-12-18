param()
. "$PSScriptRoot/Common.ps1"

$release = Join-Path $ProjectRoot 'builds/poc-v0.0.3'
$web = Join-Path $release 'web'
$hashes = @{
 'assets/characters/radio_host_lu.glb' = '98bacd3987f6e506035f288b6252e3374430b6c02f22cc6cccb6db92a9b01a9b'
 'assets/environment/street.glb' = '10398d0df4d55399cc4ba7dec2938e9dd5162434129a40ade353aa6d685b3c64'
}
foreach ($key in $hashes.Keys) {
 $actual = Get-FileHash -LiteralPath (Join-Path $ProjectRoot $key) -Algorithm SHA256
 if ($actual.Hash -ne $hashes[$key]) { throw "GLB distinto al aprobado: $key" }
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$path = Join-Path $release 'urban-life-game-poc-v0.0.3-web.zip'
$archive = [IO.Compression.ZipFile]::OpenRead($path)
try {
 $files = @(Get-ChildItem -LiteralPath $web -File -Recurse)
 if ($archive.Entries.Count -ne $files.Count) { throw 'El numero de entradas no coincide' }
 foreach ($file in $files) {
  $relative = $file.FullName.Substring($web.Length + 1).Replace('\','/')
  $entry = $archive.GetEntry($relative)
  if (!$entry) { throw "Falta $relative" }
  $stream = $entry.Open()
  try {
   $hash = Get-FileHash -InputStream $stream -Algorithm SHA256
   if ($hash.Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) { throw "Contenido distinto: $relative" }
  } finally { $stream.Dispose() }
 }
 Write-Host "GLB aprobados y $($files.Count) archivos web verificados."
} finally { $archive.Dispose() }
Get-FileHash -LiteralPath $path
