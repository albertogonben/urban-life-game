const assert = require('node:assert/strict');
const {courierControls} = require('./mail.cjs');

module.exports = async function urgent({page,state,press,read,put,key,reload,capture,reopen}) {
 const {wait,lock,face,move,go,pause} = courierControls(page,state,{relativeTurns:true});
 const controlled = () => window.mvpQA.active && document.pointerLockElement === document.querySelector('canvas');
 const walk = async points => { for (const [x,z] of points) await go(x,z); };
 const yard = [86,10.35];
 const south = [94.5,9];
 const west = [[94.5,140],[94.5,156],[82,155],[65,145]];
 const cross = [[152,140],[192,135]];
 const east = [south,[105,9],[108,6.35],[115,6.35],[119,9],[161,9],[161,34],[192,34]];
 const docks = [[192,167],[233,167]];
 const stops = {
  arcade_collection: [57,139,0], terrace_collection: [65,163,-Math.PI/2],
  boulevard_collection: [204,135,0], warehouse_collection: [233,164,0]
 };

 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 Object.assign(fixture.auto,{completed:['MIS-001','MIS-002','MIS-003'],minutes:1380,xp:45});
 fixture.auto.inventory.items = Array.from({length:10},(_,i)=>({id:i+1,item:'water'}));
 for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(fixture));
 await reload();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.free===0);
 const other = await page.context().newPage();
 await other.goto(page.url());
 await other.waitForFunction(()=>window.mvpQA?.step==='HOME');
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.free===0);
 console.log('Urgent fixture loaded by both Chrome tabs');

 await lock(page);
 await move('w',()=>window.mvpQA.target==='leave_home');
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 await walk([[64,2.5],[64,9],[82.5,9],yard]);
 await face(-2.40);
 await wait(()=>window.mvpQA.target==='courier');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='MAIL_OFFER' && !document.pointerLockElement);
 await press('ArrowRight');
 await wait(()=>window.mvpQA.dialog==='URGENT_OFFER');
 const offer = await state();
 const offered = offer.urgent_offer;
 assert.ok(offered.length>=2 && offered.length<=4);
 assert.equal(new Set(offered).size,offered.length);
 assert.match(offer.urgent_speech,/Huecos libres: 0.*−2 XP/);
 assert.match(offer.urgent_speech,/Plazo: \d+:\d\d/);
 const pay = offer.urgent_quote.pay*1.25;
 assert.match(offer.urgent_speech,new RegExp(`Recompensa: ${pay} urbanitos y ${offer.urgent_quote.xp} XP`));
 await capture('urgent-oferta-llena');
 await press('Enter');
 await wait(controlled);
 assert.deepEqual((await state()).urgent_pending,offered);
 await pause(page);
 const paused = (await state()).urgent_remaining;
 await press('ArrowDown','Enter');
 assert.match((await state()).message,/misión activa/);
 assert.equal((await state()).urgent_remaining,paused);
 assert.deepEqual(await read(1),fixture);
 await press('Escape');
 await wait(controlled);
 console.log(`Urgent active with ${offered.length} bags: ${offered.join(', ')}`);

 let first = true;
 const pick = async id => {
  const [x,z,yaw] = stops[id];
  await go(x,z,.43);
  await face(yaw);
  await wait(id=>window.mvpQA.target===id,id);
  if (first) {
   await press('e');
   const blocked = await state();
   assert.match(blocked.notice,/Mochila llena/);
   assert.deepEqual(blocked.urgent_pending,offered);
   await capture('urgent-bolsa-llena');
   await press('i');
   await wait(()=>window.mvpQA.dialog==='INVENTORY' && !document.pointerLockElement);
   const frozen = (await state()).urgent_remaining;
   await press(...Array(offered.length).fill('Enter'));
   assert.equal((await state()).free,offered.length);
   assert.equal((await state()).urgent_remaining,frozen);
   await press('Escape');
   await wait(controlled);
   first = false;
  }
  await press('e','e');
  await wait(id=>!window.mvpQA.urgent_pending.includes(id),id);
  console.log(`Urgent pickup ${id} with ${(await state()).urgent_remaining.toFixed(1)} s left`);
 };
 const western = offered.filter(id=>id.startsWith('terrace') || id.startsWith('arcade'));
 const eastern = offered.filter(id=>!western.includes(id));
 const turn = west.at(-1);
 if (western.length) {
  await walk([south,...west]);
  for (const id of western) {
   await pick(id);
   await go(...turn);
  }
  await walk(west.slice(0,-1).reverse());
  await walk(eastern.length ? cross : [south]);
 } else {
  await walk([...east,cross.at(-1)]);
 }
 for (const id of eastern) {
  if (id==='warehouse_collection') await walk(docks);
  await pick(id);
  if (id==='warehouse_collection') await walk([...docks].reverse());
  await go(...cross.at(-1));
 }
 if (eastern.length) await walk([...east].reverse());
 await go(...yard,.43);
 await face(-2.40);
 await wait(()=>window.mvpQA.target==='courier');
 assert.equal((await state()).prompt,'[E] Entregar bolsas');
 await press('e');
 await wait(()=>window.mvpQA.notice.includes('Partida guardada'));
 const earned = await read(1);
 assert.notEqual(earned.auto.id,fixture.auto.id);
 assert.equal(earned.auto.balance,pay);
 assert.equal(earned.auto.xp,45+offer.urgent_quote.xp);
 assert.equal(earned.auto.urgent_wait_ms,120000);
 assert.deepEqual(earned.auto.inventory.items,fixture.auto.inventory.items.slice(offered.length));
 await capture('urgent-entrega');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='MAIL_OFFER');
 assert.match((await state()).mail_speech,/Lleva este sobre/);
 await press('ArrowRight');
 const offeredAgain = await state();
 const left = Math.ceil(offeredAgain.urgent_wait);
 assert.equal(offeredAgain.urgent_speech,`Próxima recogida en ${Math.floor(left/60)}:${String(left%60).padStart(2,'0')}`);
 await press('Escape');
 await wait(controlled);

 await lock(other);
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 const frozen = (await state()).urgent_wait;
 await pause(other);
 await other.keyboard.press('ArrowDown');
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.message?.includes('cambiado'));
 assert.deepEqual(await read(1),earned);
 assert.equal((await state()).urgent_wait,frozen);
 await other.close();

 await lock(page);
 await wait(left=>window.mvpQA.urgent_wait<left-2,frozen);
 await pause(page);
 const remaining = (await state()).urgent_wait;
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const saved = await read(1);
 assert.deepEqual(saved.auto,earned.auto);
 assert.ok(Math.abs(saved.manual.urgent_wait_ms/1000-remaining)<=.00101);
 page = await reopen();
 await press('Enter');
 await page.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.urgent_wait>0);
 const restored = await state();
 assert.equal(restored.urgent_wait,saved.manual.urgent_wait_ms/1000);
 assert.equal(restored.active,false);
 assert.deepEqual(restored.urgent_pending,[]);
 assert.deepEqual(await read(1),saved);
 console.log(`Urgent Chrome OK: ${offered.length} bags, frozen deadline, exact nightly reward, stale tab and persisted cooldown`);
};
