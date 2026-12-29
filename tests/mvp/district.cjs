const assert = require('node:assert/strict');

const {courierControls} = require('./mail.cjs');

module.exports = async function district({page,state,press,read,put,key,reload,capture}) {
 const {wait,lock,face,move,go} = courierControls(page,state,{relativeTurns:true});
 const outside = async () => {
  await lock(page);
  await move('w',()=>window.mvpQA.target==='leave_home');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 };
 const seed = async (fixture,complete,minutes,population) => {
  const game = structuredClone(fixture);
  const completed = ['MIS-001','MIS-002'];
  if (complete) completed.push('MIS-003');
  Object.assign(game.auto,{completed,minutes,xp:complete?45:25});
  for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(game));
  await page.evaluate(count=>{
   const url = new URL(location.href);
   url.searchParams.set('population',count);
   history.replaceState(null,'',url);
  },population);
  await reload();
  await press('Enter');
  await wait(minute=>window.mvpQA.inside && window.mvpQA.daylight.minute===minute,minutes);
  assert.equal((await state()).population,population);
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
 await seed(fixture,false,600,10);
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

 await seed(fixture,true,600,20);
 await outside();
 for (const [x,z] of [[64,2.5],[64,9],[94.5,9],[94.5,49],[94.5,106],
  [190,106],[192,135],[192,166],[230,167],[233,164]]) await go(x,z);
 await face(0);
 await capture('district-muelles-dia');
 assert.equal((await state()).population,20);
 s = await state();
 assert.equal(s.destination,'');
 assert.equal(s.prompt,'');
 await press('Escape');
 await wait(()=>!document.pointerLockElement);

 await seed(fixture,true,1380,20);
 await outside();
 for (const [x,z] of [[103,2.5],[108,6.35],[115,6.35],[119,9],[161,9],
  [161,34],[192,34],[208,23],[220,20],[245,20]]) await go(x,z);
 await face(0);
 await capture('district-buzon-noche');
 assert.equal((await state()).population,20);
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
 console.log('District Chrome OK: 10 tutorial, 20 day/night, tutorial gate, both exits, four sectors, boardwalk, east closure and return, focus and save');
};
