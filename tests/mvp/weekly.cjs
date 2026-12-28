const assert = require('node:assert/strict');
const {courierControls} = require('./mail.cjs');

module.exports = async function weekly({page,state,press,read,put,key,reload,capture,reopen}) {
 const {wait,lock,face,move,go,pause} = courierControls(page,state,{relativeTurns:true});
 const controlled = () => window.mvpQA.active && document.hasFocus() &&
  document.pointerLockElement === document.querySelector('canvas');
 const products = ['bread','water','apple','milk','rice','juice'];
 const prices = {bread:3,water:1,apple:2,milk:4,rice:5,juice:3};
 const plaza = async () => {
  await go(64,9);
  await go(105.4,9);
  await face(-Math.PI/2);
  await move('w',()=>window.mvpQA.target==='neighbor');
 };
 const openOffer = async () => {
  await press('e');
  await wait(()=>window.mvpQA.dialog==='WEEKLY_OFFER' && !document.pointerLockElement);
 };

 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 Object.assign(fixture.auto,{completed:['MIS-001','MIS-002','MIS-003'],balance:30,xp:99});
 fixture.auto.inventory.items = products.map((item,index)=>({id:index+1,item}));
 for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(fixture));
 await reload();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.free===4);
 const other = await page.context().newPage();
 await other.goto(page.url());
 await other.waitForFunction(()=>window.mvpQA?.step==='HOME');
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.free===4);

 await lock(page);
 await move('w',()=>window.mvpQA.target==='leave_home');
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 await go(64,2.5);
 await plaza();
 await openOffer();
 const offer = (await state()).weekly_offer;
 assert.equal(Object.keys(offer).length,2);
 assert.ok(Object.values(offer).every(n=>n>=1 && n<=3));
 await press('Escape');
 await wait(controlled);
 assert.deepEqual(await read(1),fixture);

 const owned = new Set(products);
 if (Object.values(offer).every(n=>n===1)) {
  // Even an initially covered draw can be exercised as a partial order.
  const consumed = Object.keys(offer)[0];
  await press('i');
  await wait(()=>window.mvpQA.dialog==='INVENTORY');
  await press(...Array(products.indexOf(consumed)).fill('ArrowDown'),'Enter');
  await wait(()=>window.mvpQA.free===5);
  owned.delete(consumed);
  await press('Escape');
  await wait(controlled);
 }
 await wait(()=>window.mvpQA.target==='neighbor');
 await openOffer();
 const missing = Object.fromEntries(Object.entries(offer).map(([item,n])=>[item,n-Number(owned.has(item))]).filter(([,n])=>n));
 const cost = Object.entries(missing).reduce((sum,[item,n])=>sum+prices[item]*n,0);
 const total = Object.values(offer).reduce((sum,n)=>sum+n,0);
 const value = Object.entries(offer).reduce((sum,[item,n])=>sum+prices[item]*n,0);
 const pay = value+2+2*(2+total);
 const experience = 3+2+total;
 const deadline = 240+30*(2+total);
 assert.deepEqual((await state()).weekly_offer,offer);
 assert.match((await state()).weekly_speech,new RegExp(`Coste pendiente: ${cost} urbanitos`));
 await capture('weekly-oferta');
 await press('Enter');
 await wait(controlled);
 const active = await state();
 assert.deepEqual(active.weekly_missing,missing);
 assert.ok(active.weekly_remaining>deadline-3 && active.weekly_remaining<=deadline);
 await pause(page);
 const frozen = (await state()).weekly_remaining;
 await press('ArrowDown','Enter');
 assert.match((await state()).message,/misión activa/);
 assert.equal((await state()).weekly_remaining,frozen);
 assert.deepEqual(await read(1),fixture);
 await press('Escape');
 await wait(controlled);

 for (const [x,z] of [[64,9],[64,2.5],[58.5,2.5]]) await go(x,z);
 await face(0);
 await move('w',()=>window.mvpQA.target==='market');
 await press('e');
 await wait(()=>window.mvpQA.shop && !window.mvpQA.switching);
 await move('w',()=>window.mvpQA.target==='merchant');
 await press('e','Enter');
 await wait(()=>window.mvpQA.dialog==='SHOP' && !document.pointerLockElement);
 const checkout = await state();
 let productIndex = 0;
 let cash = 30;
 for (const [item,n] of Object.entries(missing)) {
  const index = products.indexOf(item);
  await press(...Array(Math.abs(index-productIndex)).fill(index<productIndex?'ArrowUp':'ArrowDown'));
  productIndex = index;
  await press(...Array(n-1).fill('ArrowRight'),'Enter','ArrowRight','Enter');
  cash -= prices[item]*n;
  await wait(balance=>window.mvpQA.balance===balance,cash);
 }
 assert.equal(checkout.weekly_remaining>0,true);
 assert.equal((await state()).weekly_remaining,0);
 assert.deepEqual((await state()).weekly_missing,{});
 assert.deepEqual(await read(1),fixture);
 await press('Escape');
 await wait(controlled);
 await wait(()=>window.mvpQA.objective.includes('Sin límite'));
 await capture('weekly-lista-completa');
 await face(Math.PI);
 await move('w',()=>window.mvpQA.target==='leave_market');
 await press('e');
 await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 await go(64,2.5);
 await plaza();
 assert.equal((await state()).prompt,'[E] Entregar');
 await press('e');
 await wait(()=>window.mvpQA.notice.includes('Partida guardada'));
 const earned = await read(1);
 assert.notEqual(earned.auto.id,fixture.auto.id);
 assert.equal(earned.auto.weekly_wait_ms,180000);
 assert.equal(earned.auto.balance,30-cost+pay);
 assert.equal(earned.auto.xp,99+experience);
 assert.equal(earned.auto.capacity,11);
 assert.deepEqual(earned.auto.inventory.items,fixture.auto.inventory.items.filter(({item})=>!offer[item]));
 await capture('weekly-entrega');
 await openOffer();
 assert.match((await state()).weekly_speech,/Próximo pedido en [23]:\d\d/);
 await capture('weekly-espera');
 await press('Escape');
 await wait(controlled);

 await lock(other);
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 const stopped = (await state()).weekly_wait;
 await pause(other);
 await other.keyboard.press('ArrowDown');
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA.message?.includes('cambiado'));
 assert.deepEqual(await read(1),earned);
 assert.equal((await state()).weekly_wait,stopped);
 await other.close();

 await lock(page);
 await wait(left=>window.mvpQA.weekly_wait<left-2,stopped);
 await pause(page);
 const remaining = (await state()).weekly_wait;
 await press('ArrowDown','Enter');
 await wait(()=>window.mvpQA.message?.includes('Partida guardada'));
 const saved = await read(1);
 assert.deepEqual(saved.auto,earned.auto);
 assert.ok(Math.abs(saved.manual.weekly_wait_ms/1000-remaining)<=.00101);
 page = await reopen();
 await press('Enter');
 await page.waitForFunction(()=>window.mvpQA.inside && window.mvpQA.weekly_wait>0);
 assert.equal((await state()).weekly_wait,saved.manual.weekly_wait_ms/1000);
 assert.equal((await state()).active,false);
 assert.deepEqual(await read(1),saved);
 console.log(`Weekly Chrome OK: ${total} units, ${cost} paid, ${pay} reward and ${experience} XP, stale tab and persisted cooldown`);
};
