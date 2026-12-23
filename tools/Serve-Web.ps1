param([int]$Port = 8060, [switch]$Mvp)
. "$PSScriptRoot/Common.ps1"
$outputPath = if ($Mvp) { 'builds/mvp/web' } else { 'builds/poc-v0.0.3/web' }
$webDir = [IO.Path]::GetFullPath((Join-Path $ProjectRoot $outputPath))
if (!(Test-Path -LiteralPath (Join-Path $webDir 'index.html'))) { throw 'Exporte primero con Export-Web.ps1' }
# TcpListener on loopback avoids HTTP.sys URL reservations and administrator rights.
$server = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback,$Port)
$server.Start()
Write-Host "Urban Life: http://127.0.0.1:$Port/ - Ctrl+C para terminar"
$mime = @{ '.html'='text/html; charset=utf-8'; '.js'='application/javascript'; '.wasm'='application/wasm'; '.pck'='application/octet-stream'; '.png'='image/png'; '.svg'='image/svg+xml' }
try {
 while ($true) {
  $client = $server.AcceptTcpClient()
  try {
   $client.ReceiveTimeout = 5000
   $stream = $client.GetStream()
   $reader = New-Object IO.StreamReader($stream,[Text.Encoding]::ASCII,$false,1024,$true)
   $request = $reader.ReadLine()
   if (!$request) { continue }
   while ($reader.ReadLine()) { }
   $parts = $request.Split(' ')
   $urlPath = [Uri]::UnescapeDataString(($parts[1] -split '\?')[0]).TrimStart('/')
   if (!$urlPath) { $urlPath = 'index.html' }
   $file = [IO.Path]::GetFullPath((Join-Path $webDir $urlPath))
   $status = '200 OK'
   $type = $mime[[IO.Path]::GetExtension($file)]
   if (!$type) { $type = 'application/octet-stream' }
   if (!$file.StartsWith($webDir + [IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase) -or !(Test-Path -LiteralPath $file -PathType Leaf)) {
    $status = '404 Not Found'
    $bytes = [Text.Encoding]::UTF8.GetBytes('Not found')
   } elseif ($parts[0] -notin @('GET','HEAD')) {
    $status = '405 Method Not Allowed'
    $bytes = [byte[]]@()
   } else { $bytes = [IO.File]::ReadAllBytes($file) }
   $header = "HTTP/1.1 $status\r\nContent-Type: $type\r\nContent-Length: $($bytes.Length)\r\nConnection: close\r\nCache-Control: no-cache\r\n\r\n".Replace('\r',[string][char]13).Replace('\n',[string][char]10)
   $headBytes = [Text.Encoding]::ASCII.GetBytes($header)
   $stream.Write($headBytes,0,$headBytes.Length)
   if ($parts[0] -ne 'HEAD') { $stream.Write($bytes,0,$bytes.Length) }
   $stream.Flush()
  } catch { Write-Warning $_.Exception.Message } finally { $client.Close() }
 }
} finally { $server.Stop() }
