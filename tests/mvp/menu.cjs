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

 await focusCanvas();
 const first = await home('N');
 assert.equal(first.checkpoint,'');
 await capture('menu-new');
 await press('ArrowUp',enter);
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
};
