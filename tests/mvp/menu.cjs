const assert = require('node:assert/strict');
const {execFileSync} = require('node:child_process');

module.exports = async function menu({page,state,press,read,studio,capture,reopen}) {
 const wait = condition => page.waitForFunction(condition,null,{timeout:30000,polling:150});
 const enter = 'Enter', esc = 'Escape', down = 'ArrowDown';
 const active = () => wait(()=>window.mvpQA.active && document.pointerLockElement);
 const home = async focus => {
  await wait(()=>window.mvpQA.step==='HOME' && !document.pointerLockElement);
  const {audio, ...s} = await state();
  assert.equal(s.focus,focus);
  assert.equal(s.camera,'MenuCamera');
  return s;
 };
 const focusCanvas = async () => {
  await page.bringToFront();
  await page.locator('canvas').focus();
  await wait(()=>document.hasFocus() && document.activeElement===document.querySelector('canvas'));
 };
 const leave = async () => {
  await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
  await press(down,down,enter);
  await wait(()=>window.mvpQA.pause==='EXIT' && window.mvpQA.choice===0);
  await press(down,enter);
 };
 const references = async (label,view) => {
  const up = 'ArrowUp';
  await press(up,up,up,enter);
  await wait(()=>window.mvpQA.reference?.title==='Ayuda y controles');
  let reading = await state();
  assert.equal(reading.view,view);
  assert.equal(reading.reference.scroll,0);
  for (const text of [
   'W y S avanzan','A y D desplazan','Mayús','ratón','rueda','R para recentrar',
   'Pulsa E','Intro para confirmar','Tab muestra','Esc cierra primero','Pulsa I','Supr',
   'Pulsa M','pone o quita el marcador','Pulsa 0','Pulsa T','Re Pág y Av Pág',
   'Arriba y Abajo seleccionan','Izquierda y Derecha ajustan'
  ]) assert.ok(reading.reference.text.includes(text),text);
  await capture(label+'-help');
  await press(down);
  await wait(()=>window.mvpQA.reference?.scroll>0);
  await press('PageDown');
  await wait(()=>window.mvpQA.reference?.scroll>42);
  if (label==='menu-new') await capture('menu-help-scroll');
  const middle = (await state()).reference.scroll;
  await press('PageDown');
  await page.waitForFunction(offset=>window.mvpQA.reference?.scroll>offset,middle,{timeout:10000});
  if (label==='menu-new') await capture('menu-help-end');
  await press('PageUp','PageUp',up);
  await wait(()=>window.mvpQA.reference?.scroll===0);
  await press(esc);
  assert.equal((await home('Ayuda y controles')).view,view);
  await press(down,enter);
  await wait(()=>window.mvpQA.reference?.title==='Créditos');
  reading = await state();
  assert.equal(reading.view,view);
  assert.equal(reading.reference.scroll,0);
  for (const credit of ['Urban Life Game','Rivermont','Kayque Rotondo','Lu Arantes','Rafa Okumura',
   'Quaternius','Woman Casual','Dimitrios Savva','Clean Asphalt','Sound de OpenAI',
   'Godot Engine','THIRD_PARTY_NOTICES.txt','MakeHuman'])
   assert.ok(reading.reference.text.includes(credit),credit);
  await capture(label+'-credits');
  await press('PageDown');
  await wait(()=>window.mvpQA.reference?.scroll>0);
  if (label==='menu-new') await capture('menu-credits-scroll');
  await press(esc);
  assert.equal((await home('Créditos')).view,view);
 };

 await focusCanvas();
 const first = await home('N');
 assert.equal(first.checkpoint,'');
 await capture('menu-new');
 await references('menu-new',first.view);
 await press(down,enter);
 await wait(()=>window.mvpQA.settings?.choice===0);
 assert.equal((await state()).audio.volume,80);
 assert.equal((await state()).settings.sensitivity,100);
 await press('ArrowLeft',down,'ArrowRight',down,enter);
 await wait(()=>document.fullscreenElement===document.querySelector('canvas') &&
  window.mvpQA.settings?.fullscreen && document.hasFocus() && document.activeElement===document.querySelector('canvas'));
 assert.match((await state()).settings.text,/Sí$/);
 assert.equal((await state()).audio.volume,70);
 assert.equal((await state()).settings.sensitivity,125);
 await capture('menu-settings-fullscreen');
 await press(enter);
 await wait(()=>!document.fullscreenElement && window.mvpQA.settings?.fullscreen===false);
 await press(enter);
 await wait(()=>!!document.fullscreenElement && window.mvpQA.settings?.fullscreen);
 // CDP input targets the renderer. Send Esc to the Chrome window to exercise its browser shortcut.
 execFileSync('powershell.exe',['-NoProfile','-NonInteractive','-Command',`
  Add-Type -AssemblyName System.Windows.Forms
  Add-Type -Name Foreground -Namespace QA -MemberDefinition '
   [System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
   [System.Runtime.InteropServices.DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(System.IntPtr h, out uint pid);'
  [uint32]$owner = 0
  [void][QA.Foreground]::GetWindowThreadProcessId([QA.Foreground]::GetForegroundWindow(),[ref]$owner)
  if ((Get-Process -Id $owner).Name -ne 'chrome') { throw 'Chrome must be in the foreground' }
  [System.Windows.Forms.SendKeys]::SendWait('{ESC}')
 `],{windowsHide:true});
 await wait(()=>!document.fullscreenElement && window.mvpQA.settings?.fullscreen===false);
 assert.match((await state()).settings.text,/No$/);
 assert.equal(await page.evaluate(()=>document.pointerLockElement),null);
 await capture('menu-settings');
 await press(esc);
 await wait(()=>window.mvpQA.step==='HOME' && !window.mvpQA.settings);
 assert.equal((await state()).view,first.view);
 await press(enter);
 await wait(()=>window.mvpQA.settings?.choice===0);
 assert.equal((await state()).audio.volume,70);
 await press(esc,down);
 await home('N');
 console.log('Settings in Chrome: real canvas fullscreen, Enter and browser Esc exit, effective label and restored focus');
 await page.keyboard.down(enter);
 await wait(()=>window.mvpQA.step==='BROWSE');
 await page.keyboard.down(enter);
 await page.keyboard.up(enter);
 assert.equal((await state()).step,'BROWSE');
 await page.keyboard.down(esc);
 await home('N');
 await page.keyboard.down(esc);
 await page.keyboard.up(esc);
 await home('N');
 await press(down,enter);
 await wait(()=>window.mvpQA.mode==='LIST');
 await press(esc);
 assert.equal((await home('L')).view,first.view);

 await press('ArrowUp',enter,enter);
 await wait(()=>window.mvpQA.step==='EDIT');
 await page.keyboard.type('Brisa');
 await press(enter,enter);
 await wait(()=>window.mvpQA.inside);
 const game = await read(1);
 await studio(game,'auto');
 assert.equal(game.name,'Brisa');
 assert.equal((await state()).audio.volume,70);
 assert.notEqual((await state()).camera,'MenuCamera');
 await press(esc);
 await leave();
 const saved = await home('C');
 assert.equal(saved.view,first.view);
 assert.equal(saved.checkpoint,'Brisa\nBarrio Brisa · Día 1 · 0 urbanitos · 0 XP');
 await capture('menu-continue');
 await references('menu-continue',saved.view);
 await press(down,down);
 await home('C');
 await press(down,down,enter);
 await wait(()=>window.mvpQA.mode==='LIST');
 assert.equal((await state()).person,game.name);
 await press(esc);
 await home('L');
 await press(enter,enter);
 await studio(game,'auto');
 assert.notEqual((await state()).view,first.view);

 await focusCanvas();
 await page.mouse.click(640,350,{delay:100});
 await active();
 const yaw = (await state()).yaw;
 await page.mouse.move(675,350);
 await wait(()=>Math.abs(window.mvpQA.yaw)>0.01);
 assert.notEqual((await state()).yaw,yaw);
 await page.keyboard.down('w');
 await wait(()=>window.mvpQA.speed>1);
 await press(esc);
 await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 const paused = await state();
 await press(enter);
 await active();
 await page.waitForTimeout(300);
 const resumed = await state();
 assert.deepEqual([resumed.x,resumed.z,resumed.speed],[paused.x,paused.z,0]);
 assert.equal(resumed.yaw,paused.yaw);
 await page.keyboard.up('w');
 await press(esc);
 await leave();
 assert.deepEqual(await home('C'),saved);

 page = await reopen();
 await focusCanvas();
 assert.deepEqual(await home('C'),saved);
 assert.deepEqual(await read(1),game);
 await press(enter);
 await studio(game,'auto');
 assert.notEqual((await state()).camera,'MenuCamera');
 console.log('Fixed view, default and restored focus, key echo, study orbit, pointer capture, resume and real Chrome reopening OK');

 // Startup warnings use only this suite's disposable QA profile.
 await page.evaluate(()=>{
  const legacy = {balance:0,capacity:10,character:'lu_arantes',completed:[],date:'2027-01-01',
   game:'brisa-d1',minutes:600,point:'auto',version:1,written:1798110000,xp:0};
  localStorage.setItem('ulg.mvp.qa.brisa-d1.auto.backup',JSON.stringify(legacy));
 });
 await page.reload();
 await focusCanvas();
 assert.match((await home('C')).warning,/copia de seguridad de Lu/);
 await capture('menu-recovered-warning');
 await page.evaluate(()=>{
  window.blockedRecoveryWrite = 'ulg.mvp.qa.migration-d1.candidate';
  const write = Storage.prototype.setItem;
  Storage.prototype.setItem = function(key,value) {
   if (key===window.blockedRecoveryWrite) throw new DOMException('Full','QuotaExceededError');
   return write.call(this,key,value);
  };
 });
 await press('r',enter,enter,enter);
 await wait(()=>window.mvpQA.warning.includes('No se pudo verificar'));
 assert.match((await home('C')).warning,/No se pudo verificar.*copia de seguridad de Lu/s);
 await capture('menu-recovery-error-warning');
 await page.evaluate(()=>{ window.blockedRecoveryWrite = 'ulg.mvp.qa.slot-2.primary'; });
 await press('r',enter,enter,enter);
 await wait(()=>window.mvpQA.warning.includes('Recuperación pendiente'));
 assert.match((await home('R')).warning,/No se pudo verificar.*Recuperación pendiente/s);
 await capture('menu-pending-warning');
 await page.addInitScript(()=>{
  const read = Storage.prototype.getItem;
  Storage.prototype.getItem = function(key) {
   if (key.startsWith('ulg.mvp.qa.')) throw new DOMException('Unavailable','SecurityError');
   return read.call(this,key);
  };
 });
 await page.reload();
 await focusCanvas();
 assert.match((await home('N')).warning,/Solo esta sesión/);
 await capture('menu-session-only-warning');
 console.log('Help and credits, keyboard scrolling, restored focus and startup warnings OK');
};
