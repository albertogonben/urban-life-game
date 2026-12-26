// Play from the ordinary T07 menu. Only the failure injector touches the storage API.
const assert = require('node:assert/strict');

module.exports = async function pause({page,state,press,read,card,studio,fault,concurrent,capture,reopen}) {
 const wait = condition => page.waitForFunction(condition,null,{timeout:30000,polling:150});
 const down = 'ArrowDown', enter = 'Enter', esc = 'Escape';
 const active = () => wait(()=>window.mvpQA.active && document.pointerLockElement);
 const writeCount = () => page.evaluate(()=>window.primaryWrites);
 const frozen = ({x,z,yaw,zoom,view,time,played,destination,parcel,xp,balance}) =>
  ({x,z,yaw,zoom,view,time,played,destination,parcel,xp,balance});
 const menu = async () => {
  await press(esc);
  await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
  assert.equal((await state()).choice,0);
 };
 const exit = async () => {
  await press(down,down,enter);
  assert.equal((await state()).pause,'EXIT');
  assert.equal((await state()).choice,0);
 };
 const countWrites = () => page.evaluate(()=>{
  window.primaryWrites = 0;
  const set = Storage.prototype.setItem;
  Storage.prototype.setItem = function(key,value) {
   if (key==='ulg.mvp.qa.slot-1.primary') window.primaryWrites++;
   return set.call(this,key,value);
  };
 });
 const resume = async () => {
  await press(enter);
  await active();
 };
 const conflict = async () => {
  await menu();
  await exit();
  await press(down,down,enter);
  const before = frozen(await state());
  await concurrent('Otra ventana');
  const foreign = await read(1);
  assert.equal(foreign.title,'Otra ventana');
  await press(down,enter);
  assert.equal((await state()).pause,'PAUSE');
  assert.match((await state()).message,/cambiado/);
  assert.deepEqual(frozen(await state()),before);
  assert.deepEqual(await read(1),foreign);
  await exit();
  await press(down,enter);
  await wait(()=>window.mvpQA.step==='HOME');
  assert.equal(await read(2),null);
  assert.equal(await read(3),null);
  console.log('Concurrent rename retained. Stale save kept the session paused until explicit discard.');
 };
 await press('n',enter,enter,enter);
 await wait(()=>window.mvpQA.inside);
 if (process.argv.includes('--pause-conflict')) {
  await menu();
  await press(down,enter);
  assert.ok((await read(1)).manual);
  await exit();
  await press(down,enter);
  await wait(()=>window.mvpQA.step==='HOME');
  await press('c');
  await wait(()=>window.mvpQA.inside);
  await conflict();
  return;
 }
 await page.bringToFront();
 await page.locator('canvas').focus();
 await page.mouse.click(640,350,{delay:100});
 await active();
 await page.keyboard.down('w');
 await wait(()=>window.mvpQA.speed>1);
 await menu();
 const paused = frozen(await state());
 await page.waitForTimeout(1200);
 assert.deepEqual(frozen(await state()),paused);
 await capture('pause-studio');
 await countWrites();
 const initial = await read(1);
 await press(down,enter);
 assert.equal(await writeCount(),1);
 const manual = (await read(1)).manual;
 assert.deepEqual((await read(1)).auto,initial.auto);
 await exit();
 await press(enter);
 assert.equal((await state()).pause,'PAUSE');
 await resume();
 await page.waitForTimeout(300);
 assert.equal((await state()).z,paused.z);
 assert.equal((await state()).yaw,paused.yaw);
 await page.keyboard.up('w');
 await page.evaluate(()=>document.exitPointerLock());
 await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 await resume();
 const other = await page.context().newPage();
 await other.bringToFront();
 await page.waitForTimeout(450);
 await other.close();
 await page.bringToFront();
 await page.locator('canvas').focus();
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 await page.mouse.click(640,350,{delay:100});
 await active();
 assert.equal((await state()).z,paused.z);

 const move = async (key,condition) => {
  await page.keyboard.down(key);
  try { await wait(condition); } finally { await page.keyboard.up(key); }
  await page.waitForTimeout(250);
 };
 let mouseX = 640;
 const face = async yaw => {
  for (let i=0;i<5;i++) {
   const dx = Math.round(((await state()).yaw-yaw)/.0025);
   if (Math.abs(dx)<2) break;
   mouseX += dx;
   await page.mouse.move(mouseX,350,{steps:10});
   await page.waitForTimeout(600);
  }
  assert.ok(Math.abs((await state()).yaw-yaw)<.01);
 };
 await move('w',()=>window.mvpQA.door);
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 await face(-Math.PI/2);
 await page.keyboard.down('Shift');
 await move('w',()=>window.mvpQA.x>57.6);
 await page.keyboard.up('Shift');
 await face(0);
 await move('w',()=>window.mvpQA.target==='market');
 await press('e');
 await wait(()=>window.mvpQA.shop && !window.mvpQA.switching);
 await move('w',()=>window.mvpQA.target==='merchant');
 await press('e',enter,'Tab',esc);
 assert.equal((await state()).dialog,'OFFER');
 assert.equal((await state()).pause,'');
 await press(enter);
 await wait(()=>window.mvpQA.parcel);
 await menu();
 await press(down,enter);
 assert.match((await state()).message,/No puedes guardar mientras haya una misión activa/);
 await press(down,enter,down,down,enter);
 assert.equal((await state()).pause,'EXIT');
 assert.equal(await writeCount(),1);
 await capture('pause-active');
 await press(esc);
 await resume();
 await face(Math.PI);
 await move('w',()=>window.mvpQA.target==='leave_market');
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 await face(-Math.PI/2);
 await page.keyboard.down('Shift');
 await move('w',()=>window.mvpQA.x>63);
 await move('d',()=>window.mvpQA.z>8);
 await move('w',()=>window.mvpQA.x>102);
 await page.keyboard.up('Shift');
 if ((await state()).z>9.1) await move('a',()=>window.mvpQA.z<9.1);
 await move('w',()=>window.mvpQA.target==='neighbor');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='THANKS');
 await press(enter);
 await wait(()=>window.mvpQA.notice?.includes('Partida guardada'));
 const game = await read(1);
 assert.deepEqual(game.manual,manual);
 assert.equal(game.auto.balance,20);
 assert.equal(game.auto.xp,10);
 await menu();
 await exit();
 await press(down,enter);
 await wait(()=>window.mvpQA.step==='HOME');
 await press('l');
 await card(game,'auto');
 await press('ArrowLeft');
 await card(game,'manual');
 for (const kind of ['manual','auto']) {
  page = await reopen();
  await press('l');
  if (kind==='manual') await press('ArrowLeft');
  await press(enter);
  await studio(game,kind);
 }
 console.log('Real route, pointer, focus, manual and automatic restored after Chrome restart');

 await menu();
 await exit();
 await press(down,down,enter);
 assert.equal((await state()).pause,'OVERWRITE');
 assert.equal((await state()).choice,0);
 await capture('pause-overwrite');
 await press(enter);
 assert.equal((await state()).pause,'EXIT');
 await press(down,down,enter);
 const before = frozen(await state());
 await countWrites();
 await fault('setItem','ulg.mvp.qa.slot-1.candidate');
 await press(down,enter);
 assert.equal((await state()).pause,'PAUSE');
 assert.match((await state()).message,/No se pudo verificar/);
 assert.equal(await writeCount(),0);
 assert.deepEqual(frozen(await state()),before);
 assert.deepEqual(await read(1),game);
 await exit();
 await press(down,down,enter,down);
 await page.keyboard.down(enter);
 await page.keyboard.down(enter);
 await page.keyboard.up(enter);
 await wait(()=>window.mvpQA.step==='HOME');
 assert.equal(await writeCount(),1);
 const updated = await read(1);
 assert.notEqual(updated.manual.id,manual.id);
 assert.deepEqual(updated.auto,game.auto);
 await press('c');
 await wait(()=>window.mvpQA.inside);
 console.log('Verified save-and-exit, one primary promotion and failed write');
 await conflict();
};
