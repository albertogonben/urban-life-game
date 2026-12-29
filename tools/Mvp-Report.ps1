# MVP only. Keep the PoC runner and its output unchanged.
function Start-MvpReport($Root, $OutputPath, $Cases) {
 $version = 'unversioned'
 if ((Test-Path "$Root/.git") -and (Get-Command git -ErrorAction SilentlyContinue)) {
  $version = git -C $Root rev-parse HEAD
  if (git -C $Root status --porcelain) { $version += ' + local changes' }
 }
 $dir = Join-Path $OutputPath ('qa/runs/' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + $Action)
 New-Item -ItemType Directory -Path $dir -Force | Out-Null
 [ordered]@{
  directory = $dir
  started = [DateTime]::UtcNow.ToString('o')
  version = $version
  os = [Environment]::OSVersion.VersionString
  powershell = $PSVersionTable.PSVersion.ToString()
  action = $Action
  model = [string]$model
  probe = [bool]$StorageProbe
  quitAfter = $QuitAfter
  selected = @($Cases)
  executed = @()
  omitted = @()
  logs = @()
  elapsedMs = 0
  result = 'FAIL'
 }
}

function Complete-MvpReport {
 $report.omitted = @($catalog | Where-Object { $_ -notin $report.executed })
 $report.elapsedMs = $timer.ElapsedMilliseconds
 $report | ConvertTo-Json -Depth 4 | Set-Content "$($report.directory)/summary.json" -Encoding UTF8
 Write-Host "$($report.result) $Action [$($report.executed -join ',')] $($report.elapsedMs) ms | $($report.directory)"
}

function Invoke-MvpGodot([string]$Executable, [string[]]$Arguments, [string]$LogName) {
 $log = Join-Path $report.directory $LogName
 $report.logs += $LogName
 $step = [IO.Path]::GetFileNameWithoutExtension($LogName)
 if ($Action -eq 'Run' -and $step -notin @('import','rig')) { $step = 'native' }
 if ($step -notlike '*runtime') { $report.executed += $step }
 # PS 5.1 can turn stderr into a terminating error before the log is written.
 $ErrorActionPreference = 'Continue'
 & $Executable @Arguments 2>&1 | Out-File -LiteralPath $log -Encoding utf8 -ErrorAction Stop
 $code = $LASTEXITCODE
 $ErrorActionPreference = 'Stop'
 if ($step -eq 'import' -or $step -like '*runtime') {
  $report.engine = [string](Get-Content $log -First 1)
 }
 if ($step -like '*runtime') {
  foreach ($line in (Select-String -Path $log -Pattern '^BEGIN (Rules|Storage|Route)$')) {
   $report.executed += $line.Matches[0].Groups[1].Value
  }
 }
 $errorLine = Select-String -Path $log -Pattern 'SCRIPT ERROR:|ERROR:|Parse Error|FAIL:' | Select-Object -First 1
 if ($code -ne 0 -or $errorLine) {
  throw "Godot exit=$code $($errorLine.Line) | $log"
 }
 if ($step -like '*runtime') {
  $expected = @($report.selected | Where-Object { $_ -in @('Rules','Storage','Route') })
  $actual = @($report.executed | Where-Object { $_ -in @('Rules','Storage','Route') })
  if (($actual -join ',') -ne ($expected -join ',') -or !(Select-String -Quiet -Path $log -Pattern '^MVP OK( rules| storage)?$')) {
   throw "Incomplete runtime | $log"
  }
 }
}

function Invoke-MvpWeb {
 $tests = @{
  Journey = @('chrome.cjs')
  Stock = @('chrome.cjs','--stock','--compact')
  Boxes = @('chrome.cjs','--boxes','--compact')
  ListMission = @('chrome.cjs','--list-mission','--compact')
  BankCalendar = @('games.cjs','--bank-calendar')
  Daylight = @('games.cjs','--daylight')
  District = @('games.cjs','--district')
  Mail = @('games.cjs','--mail')
  Urgent = @('games.cjs','--urgent')
  Weekly = @('games.cjs','--weekly')
  Map = @('games.cjs','--map')
  Selector = @('selector.cjs')
  Startup = @('startup.cjs')
  Pause = @('games.cjs','--pause')
  Menu = @('games.cjs','--menu')
  Games = @('games.cjs')
  Persistence = @('persistence.cjs')
  Faults = @('persistence.cjs','--faults')
  Saves = @('saves.cjs')
  Migration = @('saves.cjs','--migration')
  Performance = @('performance.cjs')
  Nico = @('nico.cjs','nico')
  Diego = @('nico.cjs','diego')
 }
 $params = $tests[$Suite]
 $params[0] = 'tests/mvp/' + $params[0]
 if ($Suite -in @('Journey','Persistence','Faults','Selector','Games','Pause','Menu','BankCalendar','Daylight','District','Mail','Urgent','Weekly','Map','Startup') -and !$Captures) { $params += '--compact' }
 if ($Suite -eq 'Boxes' -and $Captures) { $params += '--boxes-captures' }
 if ($Suite -eq 'ListMission' -and $Captures) { $params += '--list-captures' }
 if ($Suite -in @('BankCalendar','Daylight','District','Mail','Urgent','Weekly','Map','Startup')) { $params += "--port=$Port" }
 $log = Join-Path $report.directory 'chrome.log'
 Push-Location $source
 try {
  $build = if ($Suite -in @('Saves','Migration')) { "$out/qa/storage-web" } else { "$out/web" }
  $report.packSha256 = (Get-FileHash "$build/index.pck" -ErrorAction Stop).Hash
  $report.command = "node $params"
  $report.node = node --version
  $report.logs += 'chrome.log'
  $report.executed += $Suite
  $ErrorActionPreference = 'Continue'
  & node @params 2>&1 | Out-File -LiteralPath $log -Encoding utf8 -ErrorAction Stop
  $code = $LASTEXITCODE
  $ErrorActionPreference = 'Stop'
  if ($code -ne 0) {
   Get-Content $log -Tail 8 | Out-Host
   throw "Playwright exit=$code | $log"
  }
 } finally { Pop-Location }
}
