param(
 [ValidateSet('Validate','Run','Export','Serve','Web')][string]$Action = 'Validate',
 [string]$Godot = $env:GODOT_PATH,
 [int]$Port = 8070,
 [int]$QuitAfter = 0,
 [switch]$StorageProbe,
 [switch]$Selector,
 [switch]$Games,
 [switch]$Pause,
 [switch]$Menu,
 [switch]$Stock,
 [switch]$Boxes,
 [switch]$Bank,
 [switch]$ListMission,
 [switch]$Daylight,
 [switch]$District,
 [switch]$Mail,
 [switch]$Urgent,
 [switch]$Weekly,
 [switch]$Map,
 [switch]$Phone,
 [switch]$Hud,
 [switch]$Nico,
 [switch]$Diego,
 [ValidateSet('All','Rules','Storage','Route')][string]$Scope = 'All',
 [ValidateSet('Journey','Persistence','Faults','Saves','Migration','Performance','Nico','Diego','Selector','Games','Pause','Menu','Stock','Boxes','ListMission','BankCalendar','Daylight','District','Mail','Urgent','Weekly','Map','Startup')][string]$Suite,
 [switch]$Captures
)
. "$PSScriptRoot/Common.ps1"
. "$PSScriptRoot/Mvp-Report.ps1"
if ($Scope -ne 'All' -and $Action -ne 'Validate') { throw 'Scope requires Validate' }
if (($Nico -or $Diego) -and $Scope -in @('Rules','Storage')) { throw 'Model requires route' }
if (($Action -eq 'Web') -ne [bool]$Suite) { throw 'Web requires -Suite and vice versa' }
if ($Captures -and $Action -ne 'Web') { throw 'Captures requires Web' }
if ($StorageProbe -and $Action -ne 'Export') { throw 'StorageProbe requires Export' }
if ($Nico -and $Diego) { throw 'Choose a single model' }
$model = if ($Diego) { 'diego' } elseif ($Nico) { 'nico' }
if ($model -and $Action -notin @('Run','Validate')) { throw 'Preview requires Run or Validate' }
$menuTests = @($Selector,$Games,$Pause,$Menu,$Stock,$Boxes,$Bank,$ListMission,$Daylight,$District,$Mail,$Urgent,$Weekly,$Map,$Phone,$Hud | Where-Object { $_ })
if ($menuTests.Count -and ($model -or $Action -ne 'Run' -or $menuTests.Count -gt 1)) { throw 'Choose one menu test for Run without model flags' }
if ($Action -eq 'Serve') {
 & "$PSScriptRoot/Serve-Web.ps1" -Mvp -Port $Port
 return
}
$source = $ProjectRoot
$out = Join-Path $source 'builds/mvp'
New-Item -ItemType Directory -Force -Path $out | Out-Null
if (!(Test-Path "$source/builds/.gdignore")) { New-Item "$source/builds/.gdignore" -ItemType File | Out-Null }
$timer = [Diagnostics.Stopwatch]::StartNew()
$catalog = @('import','Rules','Storage','Route','native','rig','export','notices',
 'Journey','Persistence','Faults','Saves','Migration','Performance','Nico','Diego','Selector','Games','Pause','Menu','Stock','Boxes','ListMission','BankCalendar','Daylight','District','Mail','Urgent','Weekly','Map','Startup')
$fast = $Scope -in @('Rules','Storage')
$cases = @(
 if ($Action -eq 'Web') { $Suite }
 else {
  if (!$fast) { 'import' }
  if ($Action -eq 'Run') {
   'native'; if (!$model -and !$menuTests.Count -and $QuitAfter -gt 0) { 'rig' }
  } elseif ($Scope -eq 'All') { 'Rules','Storage','Route' }
  else { $Scope }
  if ($Action -eq 'Export') { 'export','notices' }
 }
)
$report = Start-MvpReport $source $out $cases
try {
 if ($Action -eq 'Web') { Invoke-MvpWeb; return }
 $exe = (Resolve-Path -LiteralPath (Find-Godot $Godot)).Path
 $utf8 = New-Object Text.UTF8Encoding($false)
 $temp = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
 if ($temp.StartsWith($source + '\',[StringComparison]::OrdinalIgnoreCase)) { throw 'TEMP inside project' }
 $ProjectRoot = Join-Path $temp ("ulg-mvp-" + [guid]::NewGuid())
 New-Item -ItemType Directory -Path $ProjectRoot | Out-Null
try {
 # Copy runtime inputs only.
 $inputs = @('export_presets.cfg','assets/ui/icon.svg*','assets/ui/barrio-brisa.png*','assets/environment/street*','assets/environment/brisa_d1*','assets/environment/brisa_d5*',
   'assets/environment/market_d1*','assets/environment/loading_d3*','assets/environment/bank_d4*','assets/environment/urgent_bag_d5*','assets/environment/brisa_signs*',
   'assets/characters/d1','assets/characters/d2','assets/characters/d4','assets/characters/d5','assets/characters/radio_host_lu*',
   'assets/audio/mvp','scenes/player','scenes/world','scenes/camera','scenes/mvp',
   'scripts/mvp','scripts/player.gd*','scripts/orbit_camera.gd*','scripts/humanoid.gd*',
   'scripts/neighborhood.gd*','scripts/rivermont_assets.gd*','tests/mvp','tools/Write-Notices.gd*')
 if ($Action -eq 'Export') { $inputs += 'tools/mvp-web/loading.html' }
 if ($fast) { $inputs = @('scripts/mvp/session','scripts/mvp/storage','tests/mvp/*.gd') }
 foreach ($pattern in $inputs) {
  $parent = Split-Path $pattern
  $dest = if ($parent) { Join-Path $ProjectRoot $parent } else { $ProjectRoot }
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Copy-Item -Path "$source/$pattern" -Destination $dest -Recurse
 }
 $scene = 'res://scenes/mvp/main.tscn'
 if ($StorageProbe) {
  # Instrument only this temporary copy. Keep the ordinary web build intact.
  Copy-Item "$ProjectRoot/tests/mvp/save_probe.gd" "$ProjectRoot/scripts/mvp/save_probe.gd"
  $main = "$ProjectRoot/scenes/mvp/main.tscn"
  [IO.File]::WriteAllText($main,[IO.File]::ReadAllText($main).Replace('scripts/mvp/metrics.gd','scripts/mvp/save_probe.gd'),$utf8)
  $preset = "$ProjectRoot/export_presets.cfg"
  [IO.File]::WriteAllText($preset,[IO.File]::ReadAllText($preset).Replace('"res://scripts/mvp/storage/saves.gd"','"res://scripts/mvp/storage/saves.gd", "res://scripts/mvp/metrics.gd"'),$utf8)
 }
 $config = [IO.File]::ReadAllText("$source/project.godot").Replace('res://scenes/main/main.tscn',$scene)
 if (!$config.Contains('run/main_scene="' + $scene + '"')) { throw 'Unexpected main scene' }
 [IO.File]::WriteAllText("$ProjectRoot/project.godot",($config -replace 'config/name=.*','config/name="Urban Life MVP"'),$utf8)
 $base = @('--headless','--path',$ProjectRoot)
 New-Item -ItemType Directory -Force -Path "$ProjectRoot/builds/qa" | Out-Null
 if (!$fast) { Invoke-MvpGodot $exe ($base + @('--editor','--import','--quit')) 'import.log' }
 if ($Action -eq 'Run') {
  $options = @('--path',$ProjectRoot,$scene)
  if ($QuitAfter -gt 0) { $options += @('--quit-after',"$QuitAfter","--","--capture-mvp") }
  New-Item -ItemType Directory -Force -Path "$out/qa" | Out-Null
  if ($menuTests.Count) {
   $trial = if ($Hud) { 'hud' } elseif ($Phone) { 'phone_route' } elseif ($Map) { 'map_route' } elseif ($Weekly) { 'weekly_route' } elseif ($Urgent) { 'urgent_route' } elseif ($Mail) { 'mail_route' } elseif ($District) { 'district' } elseif ($Daylight) { 'daylight' } elseif ($ListMission) { 'list_route' } elseif ($Bank) { 'bank' } elseif ($Boxes) { 'boxes' } elseif ($Stock) { 'stock' } elseif ($Menu) { 'menu' } elseif ($Pause) { 'pause' } elseif ($Games) { 'games' } else { 'selector' }
   Invoke-MvpGodot $exe @('--path',$ProjectRoot,'--fixed-fps','60','--quit-after','600','--script',"res://tests/mvp/$trial.gd") "$trial.log"
   if (!(Select-String -Quiet -Path "$($report.directory)/$trial.log" -Pattern "$trial complete")) { throw "Incomplete $trial trial" }
   $prefix = if ($Phone) { 'phone' } elseif ($Map) { 'map' } elseif ($ListMission) { 'list' } elseif ($Mail) { 'mail' } elseif ($Urgent) { 'urgent' } elseif ($Weekly) { 'weekly' } else { $trial }
   Copy-Item "$ProjectRoot/builds/qa/$prefix-*.png" "$out/qa" -Force
   return
  }
  if ($model) {
   if ($QuitAfter -gt 0) {
    $options = @('--path',$ProjectRoot,'--fixed-fps','60','--quit-after',"$QuitAfter",'--script','res://tests/mvp/nico.gd','--',"--$model")
    Invoke-MvpGodot $exe $options "$model.log"
    if (!(Select-String -Quiet -Path "$($report.directory)/$model.log" -Pattern "$model complete")) { throw "Incomplete $model trial" }
    Copy-Item "$ProjectRoot/builds/qa/$model-*.png" "$out/qa" -Force
   } else {
    Invoke-MvpGodot $exe ($options + @('--',"--$model")) "$model.log"
   }
   return
  }
  Invoke-MvpGodot $exe $options 'native.log'
  if ($QuitAfter -gt 0) {
   Invoke-MvpGodot $exe @('--path',$ProjectRoot,'--quit-after','450','--fixed-fps','60','--script','res://tests/mvp/rig_trial.gd') 'rig.log'
   if (!(Select-String -Quiet -Path "$($report.directory)/rig.log" -Pattern 'Rig trial complete')) { throw 'Incomplete trial' }
   Copy-Item "$ProjectRoot/builds/qa/native*.png" "$out/qa" -Force
  }
  return
 }
 $runtime = $base + @('--fixed-fps','60','--script','res://tests/mvp/runtime.gd')
 $runtime += @('--',"--scope=$($Scope.ToLowerInvariant())")
 $runtimeLog = 'runtime.log'
 if ($model) { $runtime += "--$model"; $runtimeLog = "$model-runtime.log" }
 if ($Scope -ne 'All') { $runtimeLog = "$Scope-$runtimeLog" }
 Invoke-MvpGodot $exe $runtime $runtimeLog
 if ($Action -ne 'Export') { return }
 $web = "$ProjectRoot/builds/mvp/web"
 New-Item -ItemType Directory -Path "$web/licenses/makehuman" -Force | Out-Null
 Invoke-MvpGodot $exe ($base + @('--export-release','Web MVP',"$web/index.html")) 'export.log'
 Copy-Item "$source/assets/ui/barrio-brisa.png" "$web/barrio-brisa.png"
 $pack = Get-Content "$($report.directory)/export.log" -Raw
 foreach ($clip in Get-ChildItem "$source/assets/audio/mvp" -Filter '*.ogg') {
  if (!$pack.Contains("assets/audio/mvp/$($clip.Name).import")) { throw "Missing $($clip.Name)" }
 }
 if ($pack.Contains('scripts/mvp/save_probe.gdc') -ne [bool]$StorageProbe) { throw 'Unexpected storage probe configuration' }
 foreach ($script in @('audio','hud','phone','stock_panel','session/inventory','session/weekly','protagonists','selector','game_list','pause_menu','settings','storage/game_autosave')) {
  if (!$pack.Contains("scripts/mvp/$script.gdc")) { throw "Missing $script" }
 }
 foreach ($resource in @('daylight.gdc','brisa_sky.gdshader','window_lights.gdshader','brisa_routes.gdc','brisa_extension.gdc',
  'brisa_navigation.gdc','brisa_map_view.gdc','brisa_map.gdc')) {
  if (!$pack.Contains("scripts/mvp/$resource")) { throw "Missing $resource" }
 }
 if (!$pack.Contains('nico.glb.import') -or !$pack.Contains('nico.tscn')) { throw 'Missing Nico' }
 if (!$pack.Contains('diego.glb.import') -or !$pack.Contains('diego.tscn')) { throw 'Missing Diego' }
 if (!$pack.Contains('courier.glb.import')) { throw 'Missing courier' }
 if (!$pack.Contains('urgent_bag_d5.glb.import') -or !$pack.Contains('session/urgent.gdc')) { throw 'Missing urgent collection' }
 foreach ($resource in @('assets/ui/barrio-brisa.png.import','brisa_signs.glb.import')) {
  if (!$pack.Contains($resource)) { throw "Missing $resource" }
 }
 foreach ($script in @('autosave','browser','checkpoint','slots','slot_v2','saves','migration')) {
  if (!$pack.Contains("scripts/mvp/storage/$script.gdc")) { throw "Missing $script" }
 }
 foreach ($part in @('scripts/mvp/main.gdc','scripts/mvp/metrics.gdc','scripts/mvp/session/session.gdc','scripts/mvp/session/credit.gdc','scripts/mvp/bank_panel.gdc','rivermont_assets.gdc','brisa_d1.glb.import','brisa_d5.glb.import','market_d1.glb.import','loading_d3.glb.import','bank_d4.glb.import','bank_clerk.glb.import','merchant.glb.import','neighbor.glb.import','street.glb.import','radio_host_lu.glb.import')) {
  if (!$pack.Contains($part)) { throw "Missing $part" }
 }
 if ($pack -match 'tests/mvp/|art_lab/|scripts/main.gdc|mensajero_v5.glb|Brisa.glb') { throw 'Unexpected dependency' }
 Invoke-MvpGodot $exe ($base + @('--script','res://tools/Write-Notices.gd','--','mvp')) 'notices.log'
 Copy-Item "$source/art/licenses/*" "$web/licenses"
 'Barrio Brisa - Original instrumental music, ambience and effects generated with OpenAI Sound and edited for Urban Life Game.' |
   Set-Content "$web/licenses/Audio.txt" -Encoding ASCII
 Copy-Item "$source/assets/characters/rivermont/licenses/*" "$web/licenses/makehuman"
 'Lu Arantes - radio_host_lu.glb - Kayque Rotondo - CC0 1.0 (CC0.txt)' | Set-Content "$web/licenses/Lu.txt" -Encoding ASCII
 @('Nico - Urban Life Game - original mesh, atlas and idle',
   'Rig and adapted walk/run from Lu Arantes by Kayque Rotondo - CC0 1.0 (CC0.txt)') |
   Set-Content "$web/licenses/Nico.txt" -Encoding ASCII
 @('Diego - Urban Life Game - original mesh, atlas and idle',
   'Rig and adapted walk/run from Lu Arantes by Kayque Rotondo - CC0 1.0 (CC0.txt)') |
   Set-Content "$web/licenses/Diego.txt" -Encoding ASCII
 @('Rafa Okumura - Kayque Rotondo - merchant.glb (idle)',
   'Crowd Spectator, green jacket and jeans - Kayque Rotondo - bank_clerk.glb (idle)',
   'Woman Casual - Quaternius - neighbor.glb (idle)',
   'Man - Quaternius - courier.glb (idle)',
   'CC0 1.0 (CC0.txt)') | Set-Content "$web/licenses/NPC.txt" -Encoding ASCII
 foreach ($name in @('index.html','index.js','index.pck','index.wasm','barrio-brisa.png','THIRD_PARTY_NOTICES.txt',
  'licenses/Audio.txt','licenses/Diego.txt','licenses/Nico.txt','licenses/NPC.txt','licenses/Lu.txt','licenses/Street.md','licenses/CC0.txt','licenses/makehuman/LICENSE.md',
  'licenses/makehuman/LICENSE.ASSETS.md','licenses/makehuman/procedencia.json')) {
  if (!(Get-Item "$web/$name").Length) { throw "Missing $name" }
 }
 $destination = if ($StorageProbe) { "$out/qa/storage-web" } else { "$out/web" }
 if (Test-Path $destination) { Rename-Item -LiteralPath $destination -NewName ("previous-" + [guid]::NewGuid()) }
 Copy-Item -LiteralPath $web -Destination $destination -Recurse
 $report.packSha256 = (Get-FileHash "$destination/index.pck").Hash
 Write-Host "MVP: $destination/index.html"
} finally {
 if (Test-Path "$ProjectRoot/builds/qa") {
  New-Item -ItemType Directory -Path "$out/qa" -Force | Out-Null
  Copy-Item "$($report.directory)/*.log" "$out/qa" -Force
 }
 $resolved = (Resolve-Path -LiteralPath $ProjectRoot).Path
 if ((Split-Path $resolved) -eq $temp.TrimEnd('\') -and (Split-Path $resolved -Leaf) -match '^ulg-mvp-[a-f0-9-]{36}$') {
  Remove-Item -LiteralPath $resolved -Recurse -Force
 }
}
} catch {
 $report.error = $_.Exception.Message
 throw
} finally {
 if (!$report.error) { $report.result = 'PASS' }
 Complete-MvpReport
}
