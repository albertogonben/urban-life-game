const assert = require('node:assert/strict');

function courierControls(page,state,{relativeTurns = false} = {}) {
 const wait = (predicate,arg = null) => page.waitForFunction(predicate,arg,{timeout:35000,polling:50});
 const tolerance = relativeTurns ? .004 : .015;
 let mouseX = 640;
 let cursorOffset = 1;
 const lock = async tab => {
  await tab.bringToFront();
  await tab.locator('canvas').focus();
  await tab.waitForFunction(()=>document.hasFocus() && document.visibilityState==='visible');
  await tab.mouse.click(640,350,{delay:100});
  await tab.waitForFunction(()=>window.mvpQA.active && document.pointerLockElement);
  mouseX = 640;
 };
 const face = async yaw => {
  const differenceFrom = current => Math.atan2(Math.sin(current-yaw),Math.cos(current-yaw));
  for (let i=0;i<(relativeTurns ? 10 : 5);i++) {
   const before = (await state()).yaw;
   const difference = differenceFrom(before);
   if (Math.abs(difference)<tolerance) return;
   const dx = Math.round(difference/.0025);
   if (relativeTurns) {
    // Keep long circuits independent of the desktop pointer reaching a screen edge.
    cursorOffset *= -1;
    await page.evaluate(([movementX,clientX])=>{
     const canvas = document.querySelector('canvas');
     if (document.pointerLockElement!==canvas) throw new Error('Courier route lost pointer lock');
     const turn = new PointerEvent('pointermove',{bubbles:true,clientX,clientY:350,movementX});
     canvas.dispatchEvent(turn);
    },[dx,640+cursorOffset]);
   } else {
    mouseX += dx;
    await page.mouse.move(mouseX,350,{steps:10});
   }
   await page.waitForTimeout(330);
   if (relativeTurns && Math.abs((await state()).yaw-before)<.0025) {
    // Prime the browser's real pointer after re-entering from a panel.
    await page.mouse.move(640+Math.sign(dx)*Math.min(Math.abs(dx),250),350,{steps:5});
    await page.waitForTimeout(330);
   }
  }
  const actual = (await state()).yaw;
  assert.ok(Math.abs(differenceFrom(actual))<.02,`could not face ${yaw} from ${actual}`);
 };
 const move = async (direction,predicate,arg = null,sprint = false) => {
  if (sprint) await page.keyboard.down('Shift');
  await page.keyboard.down(direction);
  try { await wait(predicate,arg); }
  finally {
   await page.keyboard.up(direction);
   if (sprint) await page.keyboard.up('Shift');
  }
  await page.waitForTimeout(250);
 };
 const go = async (x,z,radius = .65) => {
  const start = await state();
  const distance = Math.hypot(start.x-x,start.z-z);
  if (distance<Math.min(.6,radius)) return;
  await face(Math.atan2(start.x-x,start.z-z));
  try {
   await move('w',([x,z,radius])=>Math.hypot(window.mvpQA.x-x,window.mvpQA.z-z)<radius,[x,z,radius],distance>7);
  } catch (error) {
   const s = await state();
   throw new Error(`courier route ${x},${z} from ${start.x},${start.z} stopped at ${s.x},${s.z}`,{cause:error});
  }
 };
 const pause = async tab => {
  await tab.keyboard.press('Escape');
  await tab.waitForFunction(()=>window.mvpQA.pause==='PAUSE' && !document.pointerLockElement);
 };
 return {wait,lock,face,move,go,pause};
}

module.exports = async function mail({page,state,press,read,put,key,reload,capture,reopen}) {
 const {wait,lock,face,move,go,pause} = courierControls(page,state);
 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 Object.assign(fixture.auto,{completed:['MIS-001','MIS-002','MIS-003'],minutes:1380,xp:45});
 for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(fixture));
 await reload();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.time==='23:00');
 const other = await page.context().newPage();
 await other.goto(page.url());
 await other.waitForFunction(()=>window.mvpQA?.step==='HOME');
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.time==='23:00');

 await lock(page);
 await move('w',()=>window.mvpQA.target==='leave_home');
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 for (const [x,z] of [[64,2.5],[64,9],[82.5,9],[86,10.35]]) await go(x,z);
 await face(-2.40);
 await wait(()=>window.mvpQA.target==='courier');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='MAIL_OFFER' && !document.pointerLockElement);
 const offer = await state();
 const walks = {
  neighbor: {pay:10,yaw:-.45,points:[[94.5,9],[108,9]]},
  bank: {pay:10,yaw:0,points:[[82.5,9],[82.5,2.5],[77.06,2.5]]},
  olmos_mailbox: {pay:15,yaw:0,points:[[94.5,9],[105,9],[108,6.35],[115,6.35],
   [119,9],[161,9],[161,34],[192,34],[189,39.5]]},
  pond_mailbox: {pay:20,yaw:0,points:[[94.5,9],[105,9],[108,6.35],[115,6.35],
   [119,9],[161,9],[161,34],[192,34],[208,23],[220,20],[245,20]]}
 };
 const delivery = walks[offer.mail_offer];
 assert.ok(delivery,offer.mail_offer);
 assert.match(offer.mail_speech,new RegExp(`Recompensa: ${delivery.pay} urbanitos y 5 XP.*Plus nocturno`));
 await capture('mail-oferta-noche');
 await press('Enter');
 await wait(()=>window.mvpQA.active && document.pointerLockElement && window.mvpQA.free===9);
 assert.equal((await state()).destination,offer.mail_offer);
 await pause(page);
 const paused = await state();
 await press('ArrowDown','Enter');
 assert.match((await state()).message,/misión activa/);
 assert.deepEqual(await read(1),fixture);
 assert.equal((await state()).time,paused.time);
 await press('Escape');
 await wait(()=>window.mvpQA.active && document.pointerLockElement);

 for (const [x,z] of delivery.points) await go(x,z);
 await face(delivery.yaw);
 await wait(id=>window.mvpQA.target===id,offer.mail_offer);
 assert.equal((await state()).prompt,offer.mail_offer.endsWith('_mailbox')?'[E] Depositar':'[E] Entregar');
 await capture('mail-destino-noche');
 await press('e');
 if (offer.mail_offer !== 'bank') await press('e');
 await wait(()=>window.mvpQA.notice.includes('Partida guardada'));
 const automatic = await read(1);
 assert.notEqual(automatic.auto.id,fixture.auto.id);
 assert.equal(automatic.auto.balance,delivery.pay);
 assert.equal(automatic.auto.xp,50);
 assert.equal(automatic.auto.inventory.items.length,0);
 assert.deepEqual(automatic.auto.mail,{deliveries:1,last:offer.mail_offer,wait_ms:90000});
 await capture('mail-entrega-noche');

 await lock(other);
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 const frozen = (await state()).mail_wait;
 await pause(other);
 await other.keyboard.press('ArrowDown');
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.message?.includes('cambiado'));
 assert.deepEqual(await read(1),automatic);
 assert.equal((await state()).mail_wait,frozen);
 await other.close();

 await lock(page);
 await wait(left=>window.mvpQA.mail_wait<left-2,frozen);
 await pause(page);
 const remaining = (await state()).mail_wait;
 await page.waitForTimeout(1100);
 assert.equal((await state()).mail_wait,remaining);
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const saved = await read(1);
 assert.deepEqual(saved.auto,automatic.auto);
 assert.ok(Math.abs(saved.manual.mail.wait_ms/1000-remaining)<=.00101);
 page = await reopen();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.xp===50);
 const restored = await state();
 assert.equal(restored.mail_wait,saved.manual.mail.wait_ms/1000);
 assert.equal(restored.balance,delivery.pay);
 assert.equal(restored.free,10);
 assert.equal(restored.active,false);
 assert.equal(restored.destination,'');
 assert.deepEqual(await read(1),saved);
 console.log(`Mail Chrome OK: night route to ${offer.mail_offer}, frozen wait, stale tab and persisted manual and auto`);
};

module.exports.courierControls = courierControls;
