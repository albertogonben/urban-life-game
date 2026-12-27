// Run via node tests/mvp/saves.cjs --migration after Export -StorageProbe.
const assert = require('node:assert/strict');
const d1 = 'ulg.mvp.qa.brisa-d1.auto.';
const receipt = 'ulg.mvp.qa.migration-d1.';
const slot = 'ulg.mvp.qa.slot-';
const choice = {model:'diego',name:'Ángel',slot:2};
const legacy = done => JSON.stringify({
 balance:done?20:0,capacity:10,character:'lu_arantes',completed:done?['MIS-001']:[],
 date:'2027-01-01',game:'brisa-d1',minutes:600,point:'auto',version:1,written:1798110000,xp:done?10:0
});
const get = (page,key)=>page.evaluate(k=>localStorage.getItem(k),key);
const put = (page,entries)=>page.evaluate(rows=>{
 for(const [k,v] of Object.entries(rows)) {
  if(v===null) localStorage.removeItem(k);
  else localStorage.setItem(k,v);
 }
},entries);
const fail = (page,key)=>page.evaluate(blocked=>{
 const write = Storage.prototype.setItem;
 Storage.prototype.setItem = function(k,v) {
  if(k===blocked) throw new DOMException('Full','QuotaExceededError');
  return write.call(this,k,v);
 };
},key);

module.exports = async function({run,command,read,progress}) {
 const start = legacy(false), result = legacy(true);
 const empty = {primary:null,backup:null,candidate:null};
 const source = async page=>{
  assert.equal(await get(page,d1+'primary'),'{');
  assert.equal(await get(page,d1+'backup'),result);
  assert.equal(await get(page,d1+'candidate'),start);
  assert.equal(await get(page,'ulg.mvp.brisa-d1.auto.primary'),'personal');
  assert.equal(await get(page,'ulg.mvp.migration-d1.primary'),null);
 };
 let pending;
 await run('offer',async (page,tab)=>{
  await put(page,{[d1+'primary']:start,[d1+'backup']:start,'ulg.mvp.brisa-d1.auto.primary':'personal'});
  await command(page,'inspect',{},'CONFIRM');
  await command(page,'migrate',{...choice,model:'lu_arantes'},'INVALID');
  await command(page,'migrate',{...choice,name:''},'INVALID');
  await command(page,'cancel',{},'EMPTY');
  await command(page,'migrate',choice,'INVALID');
  assert.equal(await get(page,receipt+'candidate'),null);
  assert.deepEqual(await read(page,2),empty);
  await put(page,{[d1+'primary']:start.replace('"version":1','"version":2')});
  await command(page,'inspect',{},'INCOMPATIBLE');
  await put(page,{[d1+'primary']:'{',[d1+'backup']:null});
  await command(page,'inspect',{},'INVALID');
  await put(page,{[d1+'backup']:result,[d1+'candidate']:start});
  await command(page,'inspect',{},'RECOVERED');
  const second = await tab();
  await command(second,'inspect',{},'RECOVERED');
  await fail(page,slot+'2.primary');
  await command(page,'migrate',choice,'WRITE_FAILED');
  pending = await get(page,receipt+'candidate');
  assert.ok(pending);
  assert.deepEqual(await read(page,2),{...empty,candidate:pending});
  assert.equal(await get(page,receipt+'primary'),null);
  await command(second,'migrate',{slot:1,model:'nico',name:'Nico'},'CONFLICT');
  assert.deepEqual(await read(page,1),empty);
  await source(page);
  console.log('Cancellation, future, damage, valid backup, interrupted promotion and stale second tab OK');
 });
 await run('resume',async page=>{
  await command(page,'inspect',{},'PENDING');
  await fail(page,receipt+'primary');
  await command(page,'migrate',choice,'WRITE_FAILED');
  assert.deepEqual(await read(page,2),{primary:pending,backup:pending,candidate:null});
  assert.equal(await get(page,receipt+'primary'),null);
  await source(page);
  console.log('Identical retry after reopening, interruption after verification before receipt OK');
 });
 await run('verify',async page=>{
  await command(page,'inspect',{},'PENDING');
  await command(page,'migrate',choice);
  const data = JSON.parse(pending);
  assert.equal(data.model,'diego');
  assert.equal(data.name,choice.name);
  assert.equal(data.title,choice.name);
  assert.equal(data.manual,null);
  assert.equal(data.auto.written,1798110000);
  assert.equal(await get(page,receipt+'primary'),data.game);
  assert.equal(await get(page,receipt+'candidate'),null);
  await source(page);
  console.log('Receipt verified after second reopening, D1 bytes and personal namespace unchanged');
 });
 await run('reopen',async page=>{
  await command(page,'inspect',{},'MIGRATED');
  await command(page,'migrate',{...choice,slot:3},'MIGRATED');
  for(let i=0;i<3;i++) {
   const state = await command(page,'load',{slot:2});
   progress(state,true);
   assert.equal(state.played,0);
   progress(await command(page,'deliver'),true);
  }
  assert.deepEqual(await read(page,2),{primary:pending,backup:pending,candidate:null});
  for(const n of [1,3]) assert.deepEqual(await read(page,n),empty);
  await source(page);
  console.log('Three loads, no second reward or slot, both unlocks OK');
 });
 // A separate synthetic origin history within the disposable QA profile.
 await run('start',async page=>{
  await put(page,{[receipt+'primary']:null,[d1+'primary']:start,[d1+'backup']:start,[d1+'candidate']:null});
  await command(page,'inspect',{},'CONFIRM');
  await command(page,'migrate',choice,'CONFLICT');
  await command(page,'migrate',{slot:1,model:'nico',name:'Nicolás'});
  progress(await command(page,'load',{slot:1}),false);
  assert.equal(JSON.parse((await read(page)).primary).model,'nico');
  assert.equal(await get(page,d1+'primary'),start);
  assert.equal(await get(page,d1+'backup'),start);
  await command(page,'collect');
  progress(await command(page,'deliver'),true);
  progress(await command(page,'deliver'),true);
  assert.equal((await read(page,2)).primary,pending);
  console.log('Nico from Start, occupied slot protected, first delivery paid exactly once OK');
 });
};
