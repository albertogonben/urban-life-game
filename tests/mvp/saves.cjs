// Run after tools/Mvp.ps1 Export -StorageProbe. Use only a fresh Chrome profile.
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');
const {mkdtempSync} = require('node:fs');
const {resolve} = require('node:path');
const out = resolve('builds/mvp/qa');
const migration = process.argv.includes('--migration');
const profile = mkdtempSync(resolve(out,migration?'chrome-d2-t03-':'chrome-d2-t02-'));
const url = 'http://127.0.0.1:8070/';
const prefix = 'ulg.mvp.qa.slot-';
const errors = [];

async function run(label, test) {
 const context = await chromium.launchPersistentContext(profile,{
  channel:'chrome',headless:false,viewport:{width:1280,height:720}
 });
 try {
  console.log(label,context.browser().version(),profile);
  const open = async page => {
   page.on('pageerror',error => errors.push(String(error)));
   page.on('console',m => { if (m.type()==='error') {errors.push(m.text()); console.error(m.text());} });
   await page.bringToFront();
   await page.goto(url+'?qa=1&legacy=1');
   await page.waitForFunction(()=>window.mvpQA?.inside, null, {timeout:30000});
   return page;
  };
  await test(await open(context.pages()[0]),async()=>open(await context.newPage()));
  assert.deepEqual(errors,[]);
 } finally {
  await context.close();
  console.log('Closed Chrome',label);
 }
}

async function command(page,op,options={},status='VALID') {
 await page.bringToFront();
 await page.evaluate(request=>{
  window.saveResponse = null;
  window.saveRequest = JSON.stringify(request);
 },{op,...options});
 await page.waitForFunction(()=>window.saveResponse, null, {timeout:10000});
 const state = await page.evaluate(()=>JSON.parse(window.saveResponse));
 assert.equal(state.status,status,op+' '+JSON.stringify(state));
 return state;
}
const read = (page,slot=1)=>page.evaluate(key=>Object.fromEntries(['primary','backup','candidate']
 .map(k=>[k,localStorage.getItem(key+k)])),prefix+slot+'.');
const save = (page,kind,seconds,confirmed=false,status)=>command(page,'save',{kind,seconds,confirmed},status);

function progress(s,done) {
 assert.equal(s.completed,done);
 assert.equal(s.shopping,done);
 assert.equal(s.next,done);
 assert.equal(s.balance,done?20:0);
 assert.equal(s.xp,done?10:0);
 assert.equal(s.parcel,false);
 assert.equal(s.free,10);
 assert.equal(s.date,'2027-01-01');
 assert.equal(s.time,'10:00');
}
async function main() {
 if (migration) return require('./migration.cjs')({run,command,read,progress});
 let result;
 await run('create',async page=>{
  await page.evaluate(()=>localStorage.setItem('ulg.mvp.slot-1.primary','personal'));
  await command(page,'start',{slot:1});
  await save(page,'manual',12);
  await save(page,'manual',13,false,'CONFIRM');
  const before = await read(page);
  assert.ok((await command(page,'collect')).parcel);
  for(const kind of ['auto','manual']) await save(page,kind,20,true,'ACTIVE');
  assert.deepEqual(await read(page),before);
  progress(await command(page,'deliver'),true);
  result = await read(page);
  assert.equal(result.candidate,null);
  assert.deepEqual(JSON.parse(result.primary).manual,JSON.parse(before.primary).manual);
  assert.deepEqual(JSON.parse(result.backup).auto,JSON.parse(before.primary).auto);
  console.log('Manual before auto, confirmation, active block, delivery OK');
 });
 await run('reopen',async (page,tab)=>{
  assert.deepEqual(await read(page),result);
  assert.equal(await page.evaluate(()=>localStorage.getItem('ulg.mvp.slot-1.primary')),'personal');
  for(let i=0;i<3;i++) {
   progress(await command(page,'load',{slot:1,kind:'manual'}),false);
   progress(await command(page,'load'),true);
  }
  assert.deepEqual(await read(page),result);
  console.log('Persistent profile, repeated loads and personal isolation OK');
  const other = await tab();
  progress(await command(other,'load',{slot:1}),true);
  await page.evaluate(key=>new Promise(ready=>{
   navigator.locks.request(key,()=>new Promise(release=>{
    window.unlock = release;
    ready();
   }));
  }),prefix+'1.');
  const blocked = await save(other,'auto',55,false,'UNAVAILABLE');
  assert.ok(blocked.only);
  assert.deepEqual(await read(other),result);
  await page.evaluate(()=>window.unlock());
  await save(page,'manual',54,true);
  const updated = await read(page);
  assert.deepEqual(JSON.parse(updated.backup).manual,JSON.parse(result.primary).manual);
  assert.deepEqual(JSON.parse(updated.backup).auto,JSON.parse(result.backup).auto);
  const conflict = await command(other,'retry',{},'CONFLICT');
  assert.equal(conflict.only,true);
  progress(conflict,true);
  await command(other,'retry',{},'CONFLICT');
  assert.deepEqual(await read(other),updated);
  console.log('Two tabs, held lock, stale save and retry rejected OK');
  await other.close();
  for(const slot of [2,3]) {
   const fresh = await tab();
   await command(fresh,'start',{slot});
   await fresh.close();
  }
  assert.deepEqual(await read(page),updated);
  const two = await read(page,2), three = await read(page,3);
  assert.notEqual(JSON.parse(two.primary).game,JSON.parse(three.primary).game);
  progress(await command(page,'load'),false);
  await save(page,'manual',11);
  assert.equal(JSON.parse((await read(page,3)).primary).manual.played,11);
  assert.deepEqual(await read(page,2),two);
  console.log('Three independent slots, newest across slots OK');
  await faults(page,updated);
  assert.deepEqual(await read(page,2),two);
 });
}
async function faults(page,original) {
 const key = prefix+'1.';
 const set = data=>page.evaluate(({key,data})=>{
  for (const [k,v] of Object.entries(data)) {
   if (v === null) localStorage.removeItem(key+k);
   else localStorage.setItem(key+k,v);
  }
 },{key,data});
 await page.evaluate(key=>{
  const get = Storage.prototype.getItem;
  const put = Storage.prototype.setItem;
  Storage.prototype.getItem = function(k) {
   if (window.deny && k.startsWith(key)) throw new DOMException('Denied','SecurityError');
   return get.call(this,k);
  };
  Storage.prototype.setItem = function(k,v) {
   if (window.full && k===key+'primary') throw new DOMException('Full','QuotaExceededError');
   return put.call(this,k,v);
  };
 },key);
 const load = (kind,status)=>command(page,'load',{slot:1,kind},status);
 await page.evaluate(()=>window.deny=true);
 const denied = await load('auto','UNAVAILABLE');
 assert.ok(denied.only);
 assert.equal(denied.played,11);
 await page.evaluate(()=>window.deny=false);
 assert.deepEqual(await read(page),original);
 for (const k of ['primary','backup','candidate']) {
  const unknown = {...original,[k]:original.primary.replace('"version":2','"version":3')};
  await set(unknown);
  await load('auto',k==='primary'?'INCOMPATIBLE':'READ_ONLY');
  assert.deepEqual(await read(page),unknown);
 }
 const damaged = {...original,primary:original.primary.replace('"xp":10','"xp":110')};
 await set(damaged);
 progress(await load('manual','READ_ONLY'),true);
 const recovered = await load('auto','RECOVERED');
 assert.ok(recovered.only);
 progress(recovered,false);
 await save(page,'auto',60,false,'READ_ONLY');
 assert.deepEqual(await read(page),damaged);
 await set({primary:'{',backup:null});
 await load('auto','INVALID');
 assert.equal((await read(page)).primary,'{');
 await set({backup:original.backup});
 progress(await load('manual','RECOVERED'),false);
 console.log('Denied read, v3 in all keys, independent and whole-document recovery OK');
 await set(original);
 progress(await load('auto'),true);
 await page.evaluate(()=>window.full=true);
 const failed = await save(page,'auto',61,false,'WRITE_FAILED');
 assert.ok(failed.only);
 progress(failed,true);
 const interrupted = await read(page);
 assert.equal(interrupted.primary,original.primary);
 assert.equal(JSON.parse(interrupted.candidate).auto.played,61);
 await page.evaluate(()=>window.full=false);
 const retried = await command(page,'retry');
 progress(retried,true);
 assert.equal(retried.only,false);
 const verified = await read(page);
 assert.equal(verified.primary,interrupted.candidate);
 assert.equal(verified.candidate,null);
 await command(page,'retry');
 assert.deepEqual(await read(page),verified);
 console.log('Interrupted primary, memory retained, exact retry without replay OK');
}

// Serve only this fixture on loopback. Do not reuse a running game server.
const types = {html:'text/html',js:'application/javascript',wasm:'application/wasm',png:'image/png',pck:'application/octet-stream'};
const server = require('node:http').createServer((req,res)=>{
 const file = req.url.split('?')[0].slice(1) || 'index.html';
 if (!/^index[.a-z]+$/.test(file)) return res.writeHead(204).end();
 const data = require('node:fs').createReadStream(resolve(out,'storage-web',file));
 data.on('error',()=>res.writeHead(404).end());
 res.setHeader('Content-Type',types[file.split('.').pop()] || 'application/octet-stream');
 res.setHeader('Cache-Control','no-store');
 data.pipe(res);
});
server.listen(8070,'127.0.0.1',()=>{
 main().catch(e=>{ console.error(e); process.exitCode=1; }).finally(()=>server.close());
});
