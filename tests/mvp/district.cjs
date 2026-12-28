const assert = require('node:assert/strict');

module.exports = async function district({page,state,press,read,put,key,reload,capture}) {
 const wait = (predicate,arg = null) => page.waitForFunction(predicate,arg,{timeout:35000,polling:50});
 let mouseX = 640;
 const face = async yaw => {
  for (let i=0;i<5;i++) {
   const dx = Math.round(((await state()).yaw-yaw)/.0025);
   if (Math.abs(dx)<3) break;
   mouseX += dx;
   await page.mouse.move(mouseX,350,{steps:10});
   await page.waitForTimeout(420);
  }
  assert.ok(Math.abs((await state()).yaw-yaw)<.016,`yaw ${yaw}`);
 };
 const move = async (direction,predicate,arg = null,sprint = false) => {
  if (sprint) await page.keyboard.down('Shift');
  await page.keyboard.down(direction);
  try { await wait(predicate,arg); }
  finally {
   await page.keyboard.up(direction);
   if (sprint) await page.keyboard.up('Shift');
  }
  await page.waitForTimeout(300);
 };
 const go = async (x,z) => {
  const start = await state();
  await face(Math.atan2(start.x-x,start.z-z));
  try {
   await move('w',([x,z])=>Math.hypot(window.mvpQA.x-x,window.mvpQA.z-z)<.8,[x,z],
    Math.hypot(start.x-x,start.z-z)>7);
  } catch (error) {
   const s = await state();
   throw new Error(`route ${x},${z} from ${start.x},${start.z} stopped at ${s.x},${s.z}`,{cause:error});
  }
 };
 const outside = async () => {
  await page.bringToFront();
  await page.locator('canvas').focus();
  await page.mouse.click(640,350,{delay:100});
  mouseX = 640;
  await wait(()=>window.mvpQA.active && document.hasFocus() && document.pointerLockElement);
  await move('w',()=>window.mvpQA.target==='leave_home');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 };
 const seed = async (fixture,complete,minutes) => {
  const game = structuredClone(fixture);
  const completed = ['MIS-001','MIS-002'];
  if (complete) completed.push('MIS-003');
  Object.assign(game.auto,{completed,minutes,xp:complete?45:25});
  for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(game));
  await reload();
  await press('Enter');
  await wait(minute=>window.mvpQA.inside && window.mvpQA.daylight.minute===minute,minutes);
 };
 const push = async (yaw,milliseconds = 1200) => {
  await face(yaw);
  await page.keyboard.down('Shift');
  await page.keyboard.down('w');
  try { await page.waitForTimeout(milliseconds); }
  finally {
   await page.keyboard.up('w');
   await page.keyboard.up('Shift');
  }
  await page.waitForTimeout(300);
 };

 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 await seed(fixture,false,600);
 await outside();
 await go(64,2.5);
 await go(64,9);
 await go(94.5,9);
 await go(94.5,17.4);
 await push(Math.PI);
 let s = await state();
 assert.ok(s.z>18.6 && s.z<19.5,`tutorial gate ${s.z}`);
 assert.equal(s.time,'10:00');
 assert.deepEqual(s.unlocked_repeatables,[]);
 await press('Escape');
 await wait(()=>!document.pointerLockElement);

 await seed(fixture,true,600);
 await outside();
 for (const [x,z] of [[64,2.5],[64,9],[94.5,9],[94.5,49],[94.5,106],
  [190,106],[192,135],[192,166],[230,167],[233,164]]) await go(x,z);
 await face(0);
 await capture('district-muelles-dia');
 s = await state();
 assert.equal(s.destination,'');
 assert.equal(s.prompt,'');
 await press('Escape');
 await wait(()=>!document.pointerLockElement);

 await seed(fixture,true,1380);
 await outside();
 for (const [x,z] of [[103,2.5],[108,6.35],[115,6.35],[119,9],[161,9],
  [161,34],[192,34],[208,23],[220,20],[245,20]]) await go(x,z);
 await face(0);
 await capture('district-buzon-noche');
 assert.equal((await state()).daylight.lamps,true);
 for (const [x,z] of [[252,20],[262,35],[262,103],[266,106],[284,106]]) await go(x,z);
 await push(-Math.PI/2);
 s = await state();
 assert.ok(s.x>287 && s.x<288,`east closure ${s.x}`);
 await capture('district-br-e-noche');
 await face(Math.PI/2);
 await wait(()=>window.mvpQA.arm<2.1);
 await go(283,102);
 await go(278,102);
 assert.equal((await state()).destination,'');
 await press('Escape');
 await wait(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const savedMinute = (await read(1)).manual.minutes;
 assert.ok(savedMinute>=1380 || savedMinute<120);
 console.log('District Chrome OK: tutorial gate, both exits, four sectors, boardwalk, east closure and return, focus and save');
};
