// Real Web MVP menu, isolated Chrome profile.
const {spawn} = require('node:child_process');
const {once} = require('node:events');
const {mkdtempSync} = require('node:fs');
const {resolve} = require('node:path');
const assert = require('node:assert/strict');
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');

const port = process.argv.find(arg=>arg.startsWith('--port='))?.slice(7) || '8070';
const origin = 'http://127.0.0.1:'+port;
const url = origin+'/?qa=1';
const prefix = 'ulg.mvp.qa.slot-';
const key = (n,part='primary') => prefix+n+'.'+part;
const profile = mkdtempSync(resolve('builds/mvp/qa/games-profile-'));
const errors = [];
let context, page;
async function visit(tab) {
 tab.on('pageerror', e => errors.push(String(e)));
 tab.on('console', m => { if (m.type()==='error') errors.push(m.text()); });
 await tab.goto(url);
 await tab.waitForFunction(()=>window.mvpQA?.step==='HOME');
}
async function open(probe) {
 context = await chromium.launchPersistentContext(profile,{channel:'chrome',headless:false,viewport:{width:1280,height:720}});
 console.log(context.browser().version(),url);
 page = context.pages()[0];
 if (probe) await page.addInitScript(probe);
 await visit(page);
}
const state = () => page.evaluate(()=>window.mvpQA);
const wait = condition => page.waitForFunction(condition,null,{timeout:10000});
const press = async (...keys) => {
 for (const k of keys) await page.keyboard.press(k,{delay:45});
 await page.waitForTimeout(240);
};
const capture = async label => {
 if (label.endsWith('failure') || !process.argv.includes('--compact'))
  await page.screenshot({path:'builds/mvp/qa/web-games-'+label+'.png'});
};
const reload = async () => { await page.reload(); await wait(()=>window.mvpQA?.step==='HOME'); };
const raw = k => page.evaluate(k=>localStorage.getItem(k),k);
const read = async n => JSON.parse(await raw(key(n)));
const put = (k,v) => page.evaluate(([k,v])=>localStorage.setItem(k,v),[k,v]);
const records = () => page.evaluate(()=>({...localStorage}));
async function studio(game,kind) {
 await wait(()=>window.mvpQA?.inside);
 const s = await state(), p = game[kind];
 assert.equal(s.game,game.game);
 assert.equal(s.model,game.model);
 assert.equal(s.name,game.name);
 assert.equal(s.balance,p.balance);
 assert.equal(s.xp,p.xp);
 assert.equal(s.date,p.date);
 assert.equal(s.time,'10:00');
 assert.equal(s.free,p.capacity);
 assert.equal(s.played,p.played);
 assert.equal(s.parcel,false);
 assert.equal(s.active,false);
 assert.equal(s.completed,!!p.completed.length);
 assert.equal(s.next,s.completed);
 assert.equal(s.destination,s.completed?'':'leave_home');
 assert.equal(s.notice,'');
 console.log('studio',game.slot,game.model,kind,p.played,p.balance,p.xp,s.save);
}
async function card(game,kind) {
 const s = await state(), p = game[kind];
 assert.equal(s.slot,game.slot);
 assert.equal(s.title,game.title);
 assert.equal(s.person,game.name);
 assert.equal(s.heading,kind==='auto'?'Automático':'Manual');
 for (const text of [p.date,'10:00','Estudio','Barrio Brisa',p.balance+' urbanitos',p.xp+' XP',
  p.completed[0] || 'Sin encargos',new Date(p.written*1000).toISOString().slice(0,19).replace('T',' '),
  new Date(p.played*1000).toISOString().slice(11,19)]) assert.ok(s.info.includes(text),text);
}
async function fault(method,target) {
 await page.evaluate(([method,target])=>{
  const original = Storage.prototype[method];
  Storage.prototype[method] = function(k,...args) {
   if (k===target) {
    Storage.prototype[method] = original;
    throw new DOMException('QA','QuotaExceededError');
   }
   return original.call(this,k,...args);
  };
 },[method,target]);
}
async function rename(title) {
 await press('r');
 await page.keyboard.type(title,{delay:25});
 await press('Enter');
 await wait(()=>window.mvpQA.mode==='LIST');
}
async function concurrent(change) {
 const other = await context.newPage();
 await visit(other);
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('l');
 await other.waitForFunction(()=>window.mvpQA.mode==='LIST');
 await other.keyboard.press('r');
 await other.waitForFunction(()=>window.mvpQA.mode==='TITLE');
 await other.keyboard.type(change,{delay:30});
 await other.keyboard.press('Enter');
 await other.waitForFunction(t=>window.mvpQA.title===t,change);
 await other.close();
 await page.bringToFront();
 await page.locator('canvas').focus();
}

// Preserve canonical v2 field order. The real selector supplies the identity
// and initial automatic point. Only this profile gets a manual fixture.
async function seed(n,stamp) {
 const game = await read(n);
 const p = game.auto;
 Object.assign(p,{written:stamp,usec:1,played:12*n});
 game.manual = {...p,id:String(n).repeat(32),kind:'manual',played:61*n};
 Object.assign(p,{balance:20,xp:10,completed:['MIS-001'],played:3600+n});
 for (const part of ['primary','backup']) await put(key(n,part),JSON.stringify(game));
 return game;
}
// Narrow check of the transition from an edited card to the live controller.
async function focus() {
 await open();
 await press('l','ArrowUp','Enter','Enter','Enter','Enter');
 await wait(()=>window.mvpQA?.inside);
 const game = await seed(3,1798110000);
 game.manual.usec++;
 await put(key(3),JSON.stringify(game));
 await reload();
 await capture('home');
 await press('Enter');
 await studio(game,'manual');
 await reload();
 await press('l','ArrowUp','r');
 await page.keyboard.type('Brisa');
 await press('ArrowLeft','Delete','Escape');
 await card(game,'manual');
 await page.keyboard.down('Enter');
 await page.keyboard.down('Enter');
 await page.keyboard.up('Enter');
 await studio(game,'manual');
 const captureMouse = async () => {
  await page.bringToFront();
  await page.locator('canvas').focus();
  await wait(()=>document.hasFocus() && document.visibilityState==='visible');
  await page.mouse.click(640,350,{delay:100});
  await wait(()=>window.mvpQA.active && document.pointerLockElement);
 };
 await captureMouse();
 await page.keyboard.press('Escape');
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 await captureMouse();
 const other = await context.newPage();
 await other.bringToFront();
 await page.waitForTimeout(450);
 await page.bringToFront();
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 await other.close();
 assert.deepEqual(await read(3),game);
 assert.deepEqual(errors,[]);
 console.log('Third card, latest manual, editor, keyboard echo, pointer and focus OK');
}

async function bankCalendar() {
 await open();
 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA?.inside);
 const fixture = await read(1);
 const minuteAt = date => Date.parse(date+'T10:00:00Z')/60000+62135596800/60;
 const loan = (id,date,notices) => ({
  ages_from:minuteAt(date),collection_pending:false,id,interest:1,
  issued_at:minuteAt(date),notices,principal:10
 });
 Object.assign(fixture.auto,{
  balance:6,completed:['MIS-001','MIS-002','MIS-003'],date:'2027-01-08',minutes:599,xp:3,
  credit:{last_id:2,loans:[loan(1,'2027-01-01',12),loan(2,'2027-01-02',8)]}
 });
 for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(fixture));
 await reload();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.time==='09:59');
 const other = await context.newPage();
 await visit(other);
 await other.bringToFront();
 await other.locator('canvas').focus();
 await other.keyboard.press('Enter');
 await other.waitForFunction(()=>window.mvpQA?.inside && window.mvpQA.time==='09:59');
 await page.bringToFront();
 const captureMouse = async tab => {
  await tab.bringToFront();
  await tab.locator('canvas').focus();
  await tab.waitForFunction(()=>document.hasFocus() && document.visibilityState==='visible');
  await tab.mouse.click(640,350,{delay:100});
  await tab.waitForFunction(()=>window.mvpQA.active && document.pointerLockElement);
 };
 await captureMouse(page);
 await other.bringToFront();
 await page.waitForTimeout(3000);
 await page.bringToFront();
 await wait(()=>!window.mvpQA.active && !document.pointerLockElement);
 assert.equal((await state()).time,'09:59');
 assert.deepEqual(await read(1),fixture);

 await captureMouse(page);
 await wait(()=>window.mvpQA.xp===0 && window.mvpQA.notice.includes('Deuda cancelada por impago'));
 const result = await state();
 assert.match(result.notice,/Préstamo más antiguo #2[\s\S]*24 h 00 min[\s\S]*puedes perder XP/);
 assert.match(result.notice,/Deuda cancelada por impago: 11 urbanitos · XP perdida: 3/);
 assert.equal(result.balance,6);
 await capture('bank-calendar');
 await page.waitForFunction(()=>JSON.parse(localStorage.getItem('ulg.mvp.qa.slot-1.primary')).auto.xp===0);
 const saved = await read(1);
 assert.equal(saved.auto.minutes,600);
 assert.deepEqual(saved.auto.credit.loans,[loan(2,'2027-01-02',9)]);
 assert.deepEqual(JSON.parse(await raw(key(1,'backup'))),fixture);

 await other.bringToFront();
 await captureMouse(other);
 await other.waitForFunction(()=>window.mvpQA.xp===0 && window.mvpQA.save==='INVALID');
 assert.deepEqual(await read(1),saved);
 await context.close();
 await open();
 await press('Enter');
 await wait(()=>window.mvpQA.inside && window.mvpQA.time==='10:00');
 assert.equal((await state()).notice,'');
 assert.equal((await state()).balance,6);
 assert.equal((await state()).xp,0);
 await captureMouse(page);
 await wait(()=>window.mvpQA.time==='10:01');
 assert.equal((await state()).notice,'');
 assert.deepEqual(await read(1),saved);
 assert.deepEqual(errors,[]);
 console.log('Bank calendar Chrome OK: focus and pointer, grouped reminder and default, persistent automatic and stale tab');
}

async function run() {
 await open();
 await press('ArrowDown','Enter','ArrowDown','Enter','Escape');
 assert.equal((await state()).slot,2);
 await press('Enter','ArrowDown','Enter');
 await page.keyboard.type('Alex');
 await press('Enter','Enter');
 await studio(await read(2),'auto');
 assert.equal(await read(1),null);
 await reload();
 await press('n','Enter');
 await page.keyboard.type('Alex');
 await press('Enter','Enter');
 await studio(await read(1),'auto');
 const a = await seed(1,1798110000);
 const b = await seed(2,1798110000);
 assert.equal(a.name,b.name);
 assert.notEqual(a.game,b.game);
 assert.notEqual(a.model,b.model);
 await reload();
 await press('c');
 await studio(a,'auto'); // exact tie across slots and kinds
 await reload();
 await press('l');
 await card(a,'auto');
 await press('ArrowRight');
 await card(a,'manual');
 await press('r','Backspace','Space','Enter');
 assert.match((await state()).message,/blanco/);
 await press('ArrowDown','ArrowLeft','Escape');
 await card(a,'manual');
 await rename('La plaza');
 a.title = 'La plaza';
 assert.deepEqual(await read(1),a);
 await card(a,'manual');
 await capture('manual');
 await press('Enter');
 await studio(a,'manual');
 await context.close();
 await open();
 assert.deepEqual(await read(1),a);
 assert.deepEqual(await read(2),b);
 await press('l','ArrowDown');
 await card(b,'auto');
 await capture('auto');
 await press('Enter');
 await studio(b,'auto');
 await reload();
 console.log('cards, same names, tie, rename and reopening OK');

 // Stale free-slot selection. Another menu creates before final confirmation.
 await press('l','ArrowUp','Enter','Enter','Enter');
 const tab = await context.newPage();
 await visit(tab);
 for (const k of ['n','Enter','Enter','Enter']) await tab.keyboard.press(k);
 await tab.waitForFunction(()=>window.mvpQA?.inside);
 await tab.close();
 await page.bringToFront();
 const third = await read(3);
 await press('Enter');
 await wait(()=>window.mvpQA.message?.includes('cambiado'));
 assert.deepEqual(await read(3),third);
 await press('Escape','n');
 assert.match((await state()).message,/Supr/);
 const before = await records();
 await press('Delete');
 assert.match((await state()).choice,/^\[ Cancelar \]/);
 await capture('full-delete');
 await press('Enter','Delete','ArrowRight','Escape');
 assert.deepEqual(await records(),before);
 await press('r');
 await page.keyboard.type('Local');
 await concurrent('Otra ventana');
 await press('Enter');
 await wait(()=>window.mvpQA.message?.includes('otra pestaña'));
 a.title = 'Otra ventana';
 await card(a,'auto');
 assert.deepEqual(await read(1),a);
 await press('Delete','ArrowRight');
 await concurrent('Ultima');
 await press('Enter');
 await wait(()=>window.mvpQA.message?.includes('otra pestaña'));
 a.title = 'Ultima';
 await card(a,'auto');
 assert.deepEqual(await read(1),a);
 await press('ArrowRight');
 await concurrent('Cambio');
 await press('Enter');
 await wait(()=>window.mvpQA.message?.includes('antes de cargar'));
 a.title = 'Cambio';
 await card(a,'auto');
 console.log('full, cancel, stale creation, rename, delete and load OK');

 await fault('setItem',key(1));
 await rename('No grabar');
 assert.match((await state()).message,/No se pudo verificar/);
 assert.deepEqual(await read(1),a);
 assert.ok(await raw(key(1,'candidate')));
 await fault('removeItem',key(1,'backup'));
 await press('Delete','ArrowRight','Enter');
 await wait(()=>window.mvpQA.mode==='LIST');
 assert.match((await state()).message,/No se pudo verificar/);
 assert.deepEqual(await read(1),a);
 await put(key(1,'candidate'),JSON.stringify(a));
 await press('Escape','l');
 const full = await records();
 await press('Delete','ArrowRight','Enter');
 await wait(()=>window.mvpQA.message?.includes('liberada'));
 for (const part of ['primary','backup','candidate']) delete full[key(1,part)];
 assert.deepEqual(await records(),full);
 await context.close();
 await open();
 assert.deepEqual(await records(),full);
 console.log('write faults, verified deletion and reopening OK');

 const source = 'ulg.mvp.qa.brisa-d1.auto.primary';
 const legacy = JSON.stringify({balance:20,capacity:10,character:'lu_arantes',completed:['MIS-001'],
  date:'2027-01-01',game:'brisa-d1',minutes:600,point:'auto',version:1,written:1798110000,xp:10});
 await put(source,legacy);
 await reload();
 await fault('setItem','ulg.mvp.qa.migration-d1.primary');
 await press('r','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.warning?.includes('pendiente'));
 const migrated = await read(1);
 await reload();
 await press('r');
 await studio(migrated,'auto');
 assert.equal(await raw(source),legacy);
 assert.deepEqual(await read(1),migrated);
 await put(key(1),'{"version":3}');
 await put(key(2),'{');
 await reload();
 await press('l','r','Enter');
 assert.equal((await state()).mode,'LIST');
 assert.match((await state()).choice,/No se puede cargar/);
 await press('ArrowDown');
 await card(b,'auto');
 assert.match((await state()).info,/Copia recuperada/);
 await capture('recovery');
 await press('Enter');
 await studio(b,'auto');
 assert.equal((await state()).save,'RECOVERED');
 assert.equal(await raw(key(1)),'{"version":3}');
 assert.equal(await raw(key(2)),'{');
 assert.deepEqual(await read(3),third);
 assert.deepEqual(errors,[]);
 console.log('pending D1 retry, incompatible and recovered games OK');
}

(async () => {
 const server = spawn('powershell.exe',['-NoProfile','-ExecutionPolicy','Bypass','-File','tools/Mvp.ps1','Serve','-Port',port],{windowsHide:true});
 try {
  const ready = await Promise.race([once(server.stdout,'data'),once(server.stderr,'data'),once(server,'exit')]);
  assert.ok(String(ready).includes(origin),String(ready));
  if (process.argv.includes('--audio')) {
   const audio = require('./audio.cjs');
   await open(audio.install);
   await audio.run({page,state,press,read,put,key,reload,fault,capture});
   assert.deepEqual(errors,[]);
  }
  else if (process.argv.includes('--bank-calendar')) await bankCalendar();
  else if (process.argv.includes('--population-performance')) {
   const performance = require('./performance.cjs');
   await open(performance.install);
   await performance.population({page,state,press,read,put,key,reload});
   assert.deepEqual(errors,[]);
  }
  else if (process.argv.includes('--district')) {
   await open();
   await require('./district.cjs')({page,state,press,read,put,key,reload,capture});
   assert.deepEqual(errors,[]);
  }
  else if (['--daylight','--mail','--urgent','--weekly','--map'].some(arg=>process.argv.includes(arg))) {
   await open();
   assert.deepEqual(errors,[]);
   const suite = ['daylight','mail','urgent','weekly','map'].find(name=>process.argv.includes('--'+name));
   await require('./'+suite+'.cjs')({page,state,press,read,put,key,reload,capture,
    reopen:async () => { await context.close(); await open(); return page; }});
   assert.deepEqual(errors,[]);
  }
  else if (process.argv.includes('--focus')) await focus();
  else if (process.argv.includes('--menu')) {
   await open();
   await require('./menu.cjs')({page,state,press,read,studio,capture,
    reopen:async () => { await context.close(); await open(); return page; }});
   assert.deepEqual(errors,[]);
  }
  else if (process.argv.includes('--pause') || process.argv.includes('--pause-conflict')) {
   await open();
   await require('./pause.cjs')({page,state,press,read,card,studio,fault,concurrent,capture,
    reopen:async () => { await context.close(); await open(); return page; }});
   assert.deepEqual(errors,[]);
  } else await run();
  console.log('Games Chrome OK');
 } catch(e) {
  console.error(e,errors.slice(0,4));
  if (page && !page.isClosed()) {
   console.error(await state().catch(()=>null));
   if (!process.argv.includes('--population-performance'))
    await capture(process.argv.includes('--menu') ? 'menu-failure' :
     process.argv.some(arg=>arg.startsWith('--pause')) ? 'pause-failure' : 'failure');
  }
  throw e;
 } finally { server.kill(); await context?.close(); }
})();
