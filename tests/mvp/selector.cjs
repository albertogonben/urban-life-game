// Run after tools/Mvp.ps1 Export with port 8070 free. Fresh QA-only storage.
const {spawn} = require('node:child_process');
const {once} = require('node:events');
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');

(async () => {
 const profile = require('node:fs').mkdtempSync(require('node:path').resolve('builds/mvp/qa/selector-profile-'));
 const server = spawn('powershell.exe',['-NoProfile','-ExecutionPolicy','Bypass','-File','tools/Mvp.ps1','Serve'],{windowsHide:true});
 const started = Promise.race([once(server.stdout,'data'),once(server,'exit')]);
 let context, page, input;
 const errors = [];
 const open = async () => {
  context = await chromium.launchPersistentContext(profile,{channel:'chrome',headless:false,viewport:{width:1280,height:720}});
  console.log(context.browser().version());
  page = context.pages()[0];
  page.on('pageerror', e => errors.push(String(e)));
  page.on('console', m => { if (m.type()==='error') errors.push(m.text()); });
  input = await context.newCDPSession(page);
  await page.goto('http://127.0.0.1:8070/?qa=1');
  await wait('HOME');
 };
 const state = () => page.evaluate(()=>window.mvpQA);
 const wait = step => page.waitForFunction(s=>window.mvpQA?.step===s,step,{timeout:15000});
 const key = async (...keys) => {
  for (const k of keys) await page.keyboard.press(k,{delay:40});
  await page.waitForTimeout(210);
 };
 const capture = label => {
  if (label==='failure' || !process.argv.includes('--compact'))
   return page.screenshot({path:'builds/mvp/qa/web-selector-'+label+'.png'});
 };
 const read = slot => page.evaluate(i=>JSON.parse(localStorage.getItem('ulg.mvp.qa.slot-'+i+'.primary')),slot);
 const reload = async () => { await page.reload(); await wait('HOME'); };
 const name = 'Ángel José';
 // Playwright type() uses insertText (no canvas keyboard event) outside ASCII.
 const typeName = async () => {
  for (const ch of name) {
   if (ch.charCodeAt(0)<128) await page.keyboard.press(ch);
   else {
    const base = ch.normalize('NFD')[0].toUpperCase();
    const event = {key:ch,code:'Key'+base,windowsVirtualKeyCode:base.charCodeAt(0)};
    await input.send('Input.dispatchKeyEvent',{...event,type:'keyDown',text:ch});
    await input.send('Input.dispatchKeyEvent',{...event,type:'keyUp'});
   }
  }
 };
 const studio = async id => {
  await page.waitForFunction(()=>window.mvpQA?.inside);
  const s = await state();
  assert.equal(s.name,name);
  assert.equal(s.model,id);
  assert.equal(s.players,1);
  assert.equal(s.active,false);
  console.log('studio',id,s.name,s.balance,s.xp);
 };
 try {
  assert.match(String(await started),/127.0.0.1:8070/);
  await open();
  await key('n','ArrowUp','ArrowDown','w','e','g');
  const initial = await state();
  assert.equal(initial.model,'nico');
  assert.equal(initial.active || initial.moving,false);
  await key('Enter','Backspace','Enter');
  assert.ok((await state()).error);
  await key('Space','Space','Enter');
  assert.equal((await state()).step,'EDIT');
  await key('Escape','Enter');
  await page.keyboard.type('1234567890123456789',{delay:24});
  await key('ArrowLeft','ArrowUp','ArrowDown');
  assert.equal((await state()).name,'123456789012345678');
  assert.equal((await state()).turn,initial.turn);
  await key('Escape');
  assert.equal((await state()).name,'Nico');
  await key('Enter','Enter','Escape','Escape');
  await wait('HOME');
  assert.equal(await read(1),null);
  for (const id of ['nico','diego']) {
   await key('n');
   if (id==='diego') await key('ArrowDown');
   for (const side of ['front','side','back']) {
    await capture(id+'-'+side);
    if (side!=='back') await key('ArrowRight','ArrowRight','ArrowRight');
   }
   await key('Enter');
   await typeName();
   await key('Enter');
   assert.equal((await state()).name,name);
   assert.equal((await state()).step,'READY');
   await key('Enter','Enter');
   await studio(id);
   await capture(id+'-studio');
   const slot = id==='nico'?1:2;
   assert.equal((await read(slot)).model,id);
   assert.equal(await read(slot+1),null);
   await context.close();
   await open();
   await key('c');
   await studio(id);
   await reload();
  }
  assert.notEqual((await read(1)).game,(await read(2)).game);
  const legacy = JSON.stringify({balance:20,capacity:10,character:'lu_arantes',completed:['MIS-001'],
   date:'2027-01-01',game:'brisa-d1',minutes:600,point:'auto',version:1,written:1798110000,xp:10});
  const source = 'ulg.mvp.qa.brisa-d1.auto.primary';
  await page.evaluate(([k,v])=>localStorage.setItem(k,v),[source,legacy]);
  await reload();
  await key('r','ArrowDown','Enter','Escape','Escape');
  await wait('HOME');
  assert.equal(await read(3),null);
  await key('r','ArrowDown','Enter');
  await typeName();
  await key('Enter','Enter');
  await studio('diego');
  assert.equal((await state()).balance,20);
  assert.equal((await state()).xp,10);
  assert.equal((await read(3)).name,name);
  assert.equal(await page.evaluate(k=>localStorage.getItem(k),source),legacy);
  assert.deepEqual(errors,[]);
  console.log('Selector Chrome OK');
 } catch(e) {
  console.error(e,errors.slice(0,5));
  if (page && !page.isClosed()) {
   console.error(await state().catch(()=>null));
   await capture('failure');
  }
  throw e;
 } finally { server.kill(); await context?.close(); }
})();
