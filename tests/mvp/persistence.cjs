// Run from the repository root with port 8070 free. Never reuse a personal profile.
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { mkdtempSync } = require('node:fs');
const { resolve } = require('node:path');
const url = 'http://127.0.0.1:8070/';
const prefix = 'ulg.mvp.qa.brisa-d1.auto.';
const out = 'builds/mvp/qa/';
const profile = mkdtempSync(resolve(out,'chrome-d1-'));
const errors = [];
let page, initial, result;

async function run(label, test, probe) {
 const server = spawn('powershell.exe',['-NoProfile','-ExecutionPolicy','Bypass','-File','tools/Mvp.ps1','Serve'],{windowsHide:true});
 let context;
 try {
  server.stderr.on('data', data => console.error(String(data)));
  const [line] = await Promise.race([once(server.stdout,'data'),once(server,'exit')]);
  assert.ok(String(line).includes(url),'Serve failed, check port 8070');
  context = await chromium.launchPersistentContext(profile,{
   channel:'chrome',headless:false,viewport:{width:1280,height:720}
  });
  console.log(label, 'Serve PID', server.pid, 'Chrome', context.browser().version(),profile);
  page = context.pages()[0];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type()==='error') errors.push(m.text()); });
  if (probe) await page.addInitScript(probe);
  else await page.addInitScript(key => {
   const original = Storage.prototype.setItem;
   window.writes = [];
   Storage.prototype.setItem = function(name, value) {
    if (name.startsWith(key)) {
     window.writes.push(name.slice(key.length));
     if (window.failPromotion && name === key+'primary') throw new DOMException('Test','QuotaExceededError');
    }
    return original.call(this,name,value);
   };
  },prefix);
  await page.bringToFront();
  await page.goto(url+'?qa=1&legacy=1');
  await ready();
  await test({page,market,collect,deliver,move,face,door,press,wait,state});
  assert.deepEqual(errors,[]);
 } catch (error) {
  if (page && !page.isClosed()) {
   console.log(await state(),errors);
   if (!probe) await capture('failure');
  }
  throw error;
 } finally {
  if (context) await context.close();
  if (server.exitCode === null) {
   const stopped = once(server,'exit');
   server.kill();
   await stopped;
  }
  console.log('Closed Chrome and Serve',label);
 }
}

const state = () => page.evaluate(() => window.mvpQA);
const wait = (fn,arg) => page.waitForFunction(fn,arg,{timeout:30000,polling:70});
const ready = () => wait(() => !!window.mvpQA);
const press = key => page.keyboard.press(key);
const capture = name => (name === 'failure' || !process.argv.includes('--compact')) && page.screenshot({path:out+'save-'+name+'.png'});
const writes = () => page.evaluate(() => window.writes);
const read = () => page.evaluate(key => ['primary','backup','candidate'].map(k => localStorage.getItem(key+k)),prefix);
const reload = async () => { await page.reload(); await ready(); };

function progress(s, done, parcel=false) {
 assert.equal(s.players,1);
 assert.equal(s.date,'2027-01-01');
 assert.equal(s.time,'10:00');
 assert.equal(s.completed,done);
 assert.equal(s.restricted,!done);
 assert.equal(s.shopping,done);
 assert.equal(s.next,done);
 assert.equal(s.parcel,parcel);
 assert.equal(s.free,parcel ? 9 : 10);
 assert.equal(s.balance,done ? 20 : 0);
 assert.equal(s.xp,done ? 10 : 0);
}

async function home(done=false, status='OK') {
 const s = await state();
 progress(s,done);
 assert.equal(s.save,status);
 assert.equal(s.active,false);
 assert.ok(s.inside && !s.shop && !s.switching && s.x===0 && Math.abs(s.z-3.55)<.01);
 assert.equal(s.yaw,0);
 assert.equal(s.zoom,2.2);
 assert.equal(s.dialog,'NONE');
 assert.equal(s.notice,'');
 assert.equal(s.seconds,0);
 assert.equal(s.marker,!done);
 assert.equal(s.objective, done ? '' : 'Sal del apartamento');
 assert.equal(s.destination, done ? '' : 'leave_home');
 if (status==='OK') assert.equal(s.warning,'');
 else assert.match(s.warning,/Solo esta sesión/);
 console.log('Studio',status,s.date,s.time,s.balance,s.xp,s.free,s.objective);
}

let mouseX;
async function resume() {
 await page.bringToFront();
 await page.locator('canvas').focus();
 await wait(() => document.hasFocus());
 mouseX = 640;
 await page.mouse.click(mouseX,350,{delay:100});
 await wait(() => window.mvpQA.active && document.pointerLockElement);
}
async function face(yaw) {
 for (let i=0;i<5;i++) {
  const dx = Math.round(((await state()).yaw-yaw)/.0025);
  if (Math.abs(dx)<2) return;
  mouseX += dx;
  await page.mouse.move(mouseX,350,{steps:10});
  await page.waitForTimeout(600);
 }
 assert.ok(Math.abs((await state()).yaw-yaw)<.01);
}
async function move(key, condition, run=false) {
 if (run) await page.keyboard.down('Shift');
 await page.keyboard.down(key);
 await wait(condition);
 await page.keyboard.up(key);
 if (run) await page.keyboard.up('Shift');
 await page.waitForTimeout(350);
}
async function door(inside) {
 await move('w',()=>window.mvpQA.door);
 await press('e');
 await wait(value=>window.mvpQA.inside===value && !window.mvpQA.switching,inside);
}
async function street() {
 await resume();
 await door(false);
}
async function market() {
 await street();
 await face(-Math.PI/2);
 await move('w',()=>window.mvpQA.x>57.6,true);
 await face(0);
 await door(true);
 assert.ok((await state()).shop);
}
async function collect() {
 await move('w',()=>window.mvpQA.target==='merchant');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='MENU');
 await press('Enter');
 await wait(()=>window.mvpQA.dialog==='OFFER');
 await press('Enter');
 await wait(()=>window.mvpQA.parcel);
 progress(await state(),false,true);
 await face(Math.PI);
 await door(false);
}
async function plaza() {
 await face(-Math.PI/2);
 await move('w',()=>window.mvpQA.x>63,true);
 await move('d',()=>window.mvpQA.z>8,true);
 await move('w',()=>window.mvpQA.x>102,true);
 if ((await state()).z>9.1) await move('a',()=>window.mvpQA.z<9.1);
}
async function deliver() {
 await plaza();
 await move('w',()=>window.mvpQA.target==='neighbor');
 await press('e');
 await wait(()=>window.mvpQA.dialog==='THANKS');
 progress(await state(),true);
}

async function create() {
 await home();
 [initial] = await read();
 assert.ok(initial && JSON.parse(initial).completed.length===0);
 assert.deepEqual(await read(),[initial,initial,null]);
 assert.deepEqual(await writes(),['candidate','backup','primary']);
 await reload();
 await home();
 assert.deepEqual(await writes(),[]);
 assert.deepEqual(await read(),[initial,initial,null]);
}

async function journey() {
 await home();
 assert.deepEqual(await read(),[initial,initial,null]);
 await street();
 await face(0);
 await door(true);
 assert.equal((await state()).objective,'Ve a Mercado Brisa');
 assert.equal((await state()).destination,'leave_home');
 assert.deepEqual(await writes(),[]);
 await face(0);
 await door(false);
 await reload();
 await home();
 await market();
 assert.deepEqual(await writes(),[]);
 await reload();
 await home();
 await market();
 await collect();
 await face(0);
 await door(true);
 await move('w',()=>window.mvpQA.z<2.8);
 await press('e');
 await press('Enter');
 await press('g');
 await page.waitForTimeout(400);
 assert.equal((await state()).dialog,'NONE');
 progress(await state(),false,true);
 await face(Math.PI);
 await door(false);
 await face(Math.PI/2);
 await move('w',()=>window.mvpQA.x<14.4,true);
 await face(0);
 await door(true);
 await press('Escape');
 await wait(()=>!window.mvpQA.active);
 await resume();
 const other = await page.context().newPage();
 await other.bringToFront();
 await page.waitForTimeout(600);
 await page.bringToFront();
 await wait(()=>!window.mvpQA.active);
 await other.close();
 await resume();
 await press('g');
 progress(await state(),false,true);
 await capture('parcel-home');
 assert.deepEqual(await writes(),[]);
 assert.deepEqual(await read(),[initial,initial,null]);
 console.log('No progress writes before delivery');
 await reload();
 await home();
 await market();
 await collect();
 await deliver();
 assert.equal((await state()).save,'OK');
 assert.deepEqual(await writes(),['candidate','primary']);
 [result] = await read();
 assert.deepEqual(JSON.parse(result).completed,['MIS-001']);
 assert.deepEqual(await read(),[result,initial,null]);
 await capture('thanks');
 console.log('Verified during THANKS',result);
 for (let i=0;i<3;i++) {
  await reload();
  await home(true);
  assert.deepEqual(await writes(),[]);
  assert.deepEqual(await read(),[result,initial,null]);
 }
}

async function revisit() {
 await home(true);
 assert.deepEqual(await read(),[result,initial,null]);
 await capture('reopened');
 await market();
 await move('w',()=>window.mvpQA.z<2.8);
 await press('e');
 assert.equal((await state()).target,'');
 await face(Math.PI);
 await door(false);
 await plaza();
 await move('w',()=>window.mvpQA.x>106.9);
 for (const key of ['e','Enter','g','e']) await press(key);
 await page.waitForTimeout(400);
 const s = await state();
 progress(s,true);
 assert.equal(s.target,'');
 assert.equal(s.dialog,'NONE');
 assert.equal(s.notice,'');
 assert.deepEqual(await writes(),[]);
 assert.deepEqual(await read(),[result,initial,null]);
 console.log('Revisited both NPCs',s.balance,s.xp,s.free);
 await page.goto(url);
 await wait(()=>!!localStorage.getItem('ulg.mvp.brisa-d1.auto.primary'));
 assert.equal(await page.evaluate(()=>JSON.parse(localStorage.getItem('ulg.mvp.brisa-d1.auto.primary')).balance),0);
 assert.deepEqual(await read(),[result,initial,null]);
}

async function faults() {
 await home();
 [initial] = await read();
 await market();
 await collect();
 await page.evaluate(()=>{window.failPromotion=true;});
 await deliver();
 assert.equal((await state()).save,'WRITE_FAILED');
 await press('Enter');
 await wait(()=>window.mvpQA.dialog==='NONE');
 assert.match((await state()).notice,/No se pudo guardar/);
 assert.match((await state()).warning,/Solo esta sesión/);
 const candidate = (await read())[2];
 assert.deepEqual(await read(),[initial,initial,candidate]);
 await capture('interrupted');
 await press('e');
 await wait(()=>!window.mvpQA.notice);
 assert.match((await state()).warning,/Solo esta sesión/);
 await page.evaluate(()=>{window.failPromotion=false;});
 await press('g');
 await wait(()=>window.mvpQA.save==='OK');
 await press('g');
 progress(await state(),true);
 assert.equal((await state()).warning,'');
 assert.match((await state()).notice,/Partida guardada/);
 assert.deepEqual(await read(),[candidate,initial,null]);
 await reload();
 await home(true);
 for (const [bad,backup,status] of [
  ['{',initial,'RECOVERED'],['{',null,'INVALID'],
  [candidate.replace('"xp":10','"xp":999'),null,'INVALID'],
  [candidate.replace('"version":1','"version":2'),null,'INCOMPATIBLE']
 ]) {
  await page.evaluate(([key,raw,copy])=>{
   localStorage.setItem(key+'primary',raw);
   if (copy) localStorage.setItem(key+'backup',copy);
   else localStorage.removeItem(key+'backup');
  },[prefix,bad,backup]);
  await reload();
  await home(false,status);
  await capture(status);
  await resume();
  await press('g');
  assert.deepEqual(await read(),[bad,backup,null]);
  assert.deepEqual(await writes(),[]);
 }
 await page.addInitScript(()=>{
  const original = Storage.prototype.getItem;
  Storage.prototype.getItem = function(name) {
   if (name.startsWith('ulg.mvp.qa.')) throw new DOMException('Test','SecurityError');
   return original.call(this,name);
  };
 });
 await reload();
 await home(false,'UNAVAILABLE');
 await resume();
 await press('g');
 await page.waitForTimeout(400);
 assert.match((await state()).warning,/Solo esta sesión/);
 assert.deepEqual(await writes(),[]);
 console.log('Simulated storage failures OK');
}

module.exports = {run};
if (require.main === module) (async () => {
 if (process.argv.includes('--faults')) await run('faults',faults);
 else {
  await run('create',create);
  await run('reopen initial',journey);
  await run('reopen result',revisit);
 }
 console.log('Chrome persistence OK');
})().catch(error=>{console.error(error);process.exitCode=1;});
