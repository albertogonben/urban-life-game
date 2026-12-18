$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path $PSScriptRoot -Parent
function Find-Godot([string]$Godot) {
 if ($Godot -and (Test-Path -LiteralPath $Godot)) { return $Godot }
 if ($env:GODOT_PATH -and (Test-Path -LiteralPath $env:GODOT_PATH)) { return $env:GODOT_PATH }
 $command = Get-Command godot -ErrorAction SilentlyContinue
 if ($command) { return $command.Source }
 throw 'Configure GODOT_PATH o pase -Godot con la ruta del ejecutable de Godot 4.8.'
}
function Invoke-Godot([string]$Executable, [string[]]$Arguments, [string]$LogName) {
 $logDir = Join-Path $ProjectRoot 'builds/qa'
 New-Item -ItemType Directory -Force -Path $logDir | Out-Null
 $log = Join-Path $logDir $LogName
 & $Executable @Arguments 2>&1 | Tee-Object -FilePath $log | Out-Host
 $exitCode = $LASTEXITCODE
 $contents = Get-Content -LiteralPath $log -Raw
 if ($exitCode -ne 0 -or $contents -match '(?m)(SCRIPT ERROR:|ERROR:|Parse Error|FAIL:)') {
  throw "Godot no supero la validacion. Exit=$exitCode. Log: $log"
 }
}
