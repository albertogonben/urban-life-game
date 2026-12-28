const assert = require('node:assert/strict');

module.exports = async function daylight({page,state,press,read,put,key,reload,capture,reopen}) {
 const wait = (condition,arg = null) => page.waitForFunction(condition,arg,{timeout:30000,polling:150});
 const lock = async tab => {
  await tab.bringToFront();
  await tab.locator('canvas').focus();
  await tab.waitForFunction(()=>document.hasFocus() && document.visibilityState==='visible');
  await tab.mouse.click(640,350,{delay:100});
  await tab.waitForFunction(()=>window.mvpQA.active && document.pointerLockElement);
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
 const move = async (direction,condition) => {
  await page.keyboard.down(direction);
  try { await wait(condition); } finally { await page.keyboard.up(direction); }
  await page.waitForTimeout(350);
 };
 const stepOutside = async () => {
  await lock(page);
  await move('w',()=>window.mvpQA.target==='leave_home');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 };
 const menu = async () => {
  await press('Escape');
  await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 };
 const resume = async () => {
  await press('Enter');
  await wait(()=>window.mvpQA.active && !!document.pointerLockElement);
 };
 const seed = async (game,minutes) => {
  Object.assign(game.auto,{completed:['MIS-001','MIS-002','MIS-003'],minutes,xp:45});
  for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(game));
  await reload();
  await press('Enter');
  await wait(value=>window.mvpQA.inside && window.mvpQA.daylight.minute===value,minutes);
 };
 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 await stepOutside();
 const day = (await state()).daylight;
 assert.equal(day.minute,600);
 assert.equal(day.lamps,false);
 await capture('daylight-street-day');
 await menu();

 await seed(fixture,1199);
 const other = await page.context().newPage();
 await other.goto(page.url());
 await other.waitForFunction(()=>window.mvpQA?.step==='HOME');
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.time==='19:59');
 await page.bringToFront();
 await page.waitForTimeout(2800);
 assert.equal((await state()).time,'19:59');
 assert.equal((await state()).daylight.showcase,day.showcase);
 await lock(page);
 await wait(()=>window.mvpQA.daylight.minute===1200);
 assert.ok((await state()).daylight.showcase < day.showcase);
 await menu();
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const closed = await read(1);
 assert.ok(closed.manual.minutes>=1200);

 await lock(other);
 await other.keyboard.press('Escape');
 await other.waitForFunction(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 await other.keyboard.press('ArrowDown');
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.message?.includes('cambiado'));
 assert.deepEqual(await read(1),closed);
 await other.close();

 await seed(fixture,23*60);
 assert.equal((await state()).daylight.lamps,true);
 await stepOutside();
 await capture('daylight-street-night');
 await face(-Math.PI/2);
 await page.keyboard.down('Shift');
 await move('w',()=>window.mvpQA.x>57.6);
 await page.keyboard.up('Shift');
 await face(0);
 await move('w',()=>window.mvpQA.target==='market');
 assert.match((await state()).prompt,/Cerrado.*08:00/);
 await capture('daylight-market-night');
 await press('e');
 assert.equal((await state()).inside,false);
 await face(-Math.PI/2);
 await page.keyboard.down('Shift');
 await move('w',()=>window.mvpQA.x>63);
 await move('d',()=>window.mvpQA.z>8);
 await move('w',()=>window.mvpQA.x>101);
 await page.keyboard.up('Shift');
 await capture('daylight-plaza-night');
 const blank = await page.context().newPage();
 await blank.bringToFront();
 await page.bringToFront();
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 const frozen = (await state()).daylight;
 await page.waitForTimeout(2800);
 assert.deepEqual((await state()).daylight,frozen);
 await blank.close();
 if ((await state()).pause !== 'PAUSE') await menu();
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const night = await read(1);
 assert.equal(night.manual.minutes,frozen.minute);
 page = await reopen();
 await press('Enter');
 await wait(value=>window.mvpQA.inside && window.mvpQA.daylight.minute===value,night.manual.minutes);
 assert.deepEqual((await state()).daylight,frozen);
 assert.deepEqual(await read(1),night);
 await lock(page);
 await menu();
 await resume();
 console.log('Daylight Chrome OK: closing at 20:00, night route, focus and pointer, stale tab and persisted night');
};
