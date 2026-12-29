const assert = require('node:assert/strict');
const {createHash} = require('node:crypto');
const {readFileSync,writeFileSync,mkdtempSync} = require('node:fs');
const {courierControls} = require('./mail.cjs');

// Tap the signal reaching the real destination. No resume(), synthetic sound
// or autoplay exception. The recorder itself outputs only zeros.
exports.install = () => {
 const connect = AudioNode.prototype.connect;
 AudioNode.prototype.connect = function (target,...args) {
  const result = connect.call(this,target,...args);
  if (target === this.context.destination && !window.mix) {
   const ctx = this.context;
   const tap = ctx.createScriptProcessor(2048,2,2);
   const monitor = window.mix = {ctx,frames:[],tap,checkSilence:false,leak:false};
   tap.onaudioprocess = ({inputBuffer}) => {
    monitor.frames.push([0,1].map(i=>inputBuffer.getChannelData(i).slice()));
    if (monitor.checkSilence && monitor.frames.at(-1).some(data=>data.some(v=>v!==0))) monitor.leak=true;
    if (monitor.frames.length>72) monitor.frames.shift();
   };
   connect.call(tap,target);
  }
  // Godot connects both the sample bus and the stream worklet.
  if (target===this.context.destination && this.context===window.mix.ctx) connect.call(this,window.mix.tap);
  return result;
 };
};

exports.run = async ({page,state,press,read,put,key,reload,fault,capture}) => {
 const {wait,lock,move,go,face,pause} = courierControls(page,state,{relativeTurns:true});
 const dir = mkdtempSync('builds/mvp/qa/audio-');
 const test = process.argv.find(s=>s.startsWith('--case='))?.slice(7) || 'all';
 assert.ok(['all','expiry','parcel','list','mute','garden'].includes(test));
 const active = () => window.mvpQA.active && !!document.pointerLockElement && document.hasFocus();
 const sample = async (label,ms=900,silent=false,windowMs=ms) => {
  await page.waitForTimeout(ms);
  const a = await page.evaluate(ms=>{
   const {ctx,frames} = window.mix;
   const recent = frames.slice(-Math.floor(ctx.sampleRate*ms/2048000));
   let peak=0;
   const sum=[0,0], high=[0,0];
   const pcm = new Int16Array(recent.length*4096);
   recent.forEach((channels,index)=>channels.forEach((data,c)=>{
    data.forEach((v,i)=>{
     peak=Math.max(peak,Math.abs(v));
     sum[c]+=v*v;
     if (i) high[c]+=(v-data[i-1])**2;
     pcm[index*4096+i*2+c]=v*32767;
    });
   }));
   const rms = values=>values.map(v=>+Math.sqrt(2*v/pcm.length).toFixed(6));
   let encoded='';
   const bytes=new Uint8Array(pcm.buffer);
   for (let i=0;i<bytes.length;i+=8192) encoded+=String.fromCharCode(...bytes.subarray(i,i+8192));
   return {rate:ctx.sampleRate,state:ctx.state,n:recent.length,rms:rms(sum),high:rms(high),
    peak:+peak.toFixed(5),pcm:btoa(encoded)};
  },windowMs);
  const {pcm,...levels}=a;
  writeFileSync(dir+'/'+label+'.pcm',Buffer.from(pcm,'base64'));
  console.log(label,JSON.stringify(levels),JSON.stringify((await state()).audio));
  assert.equal(a.state,'running');
  assert.ok(a.n>4 && a.peak<1 && (silent ? a.peak===0 : Math.min(...a.rms)>.0005),label);
  return a;
 };
 const outside = async () => {
  if (!(await state()).active) await lock(page);
  await move('w',()=>window.mvpQA.target==='leave_home');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
 };
 const fingerprint=()=>createHash('sha256').update(readFileSync('builds/mvp/web/index.pck')).digest('hex');
 const pck=fingerprint();
 console.log('07H',dir,test,pck);
 assert.equal(await read(1),null);
 await wait(()=>window.mvpQA.audio.track==='menu');
 console.log('clean startup',await page.evaluate(()=>window.mix?.ctx.state));
 await page.mouse.click(640,350);
 await page.waitForTimeout(500);
 await sample('menu',1500);
 if (['all','parcel','mute'].includes(test)) {
  await capture('audio-menu');
  await press('ArrowUp','Enter',...Array(8).fill('ArrowLeft'));
  assert.equal((await state()).audio.volume,0);
  await sample('muted-menu',700,true);
  await press(...Array(8).fill('ArrowRight'),'Escape','l','Escape');
  await sample('ui',900,false,1500);
  const menu=(await state()).audio;
  assert.equal(menu.counts.back,2);
  assert.equal(menu.counts.confirm,2);
  assert.equal(menu.counts.navigate,17);
 }
 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 const seed = async (minutes,completed=3) => {
  const game=structuredClone(fixture);
  Object.assign(game.auto,{completed:['MIS-001','MIS-002','MIS-003'].slice(0,completed),minutes,xp:completed===2?25:45});
  if (minutes===1380) {
   // A single 24-hour reminder at 23:01. Only this profile has the loan.
   const issued=Date.parse('2027-01-01T23:01:00Z')/60000+62135596800/60;
   game.auto.date='2027-01-02';
   game.auto.credit={last_id:1,loans:[{ages_from:issued,collection_pending:false,id:1,
    interest:1,issued_at:issued,notices:0,principal:10}]};
  }
  if (completed===2) game.auto.inventory.items=[{id:1,item:'bread'},{id:2,item:'milk'}];
  for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(game));
  await reload();
  await press('Enter');
  await wait(()=>window.mvpQA.inside);
  assert.equal((await state()).population,15);
 };
 const plaza = async () => {
  for (const [x,z] of [[64,2.5],[64,9],[105.4,9]]) await go(x,z);
  await face(-Math.PI/2);
  await move('w',()=>window.mvpQA.target==='neighbor');
 };
 const volume = async value => {
  await press('ArrowUp','Enter');
  await wait(()=>window.mvpQA.settings?.choice===0);
  const change = value-(await state()).audio.volume;
  await press(...Array(Math.abs(change)/10).fill(change>0?'ArrowRight':'ArrowLeft'));
  assert.equal((await state()).audio.volume,value);
  await press('Escape','ArrowDown');
 };
 if (['all','parcel'].includes(test)) {
  await wait(()=>window.mvpQA.audio.beds.studio>.10);
  await sample('studio');
  await outside();
  await face(-Math.PI/2);
  const beforeWalk=(await state()).audio.counts.walk || 0;
  await page.keyboard.down('w');
  await sample('walk',1800);
  const walked=(await state()).audio.counts.walk-beforeWalk;
  await page.keyboard.down('Shift');
  await sample('run',1800);
  await page.keyboard.up('w');
  await page.keyboard.up('Shift');
  await page.waitForTimeout(500);
  const stopped=(await state()).audio;
  await sample('stopped');
  console.log('Footfalls over 1.8 s',walked,stopped.counts.run);
  assert.ok(walked>=3 && stopped.counts.run>walked);
  assert.deepEqual((await state()).audio.counts,stopped.counts);
  assert.equal(stopped.steps,false);
  await wait(()=>window.mvpQA.audio.track==='explore');
  await sample('explore');
  await go(58.5,2.5);
  await face(0);
  await move('w',()=>window.mvpQA.target==='market');
  await press('e');
  await wait(()=>window.mvpQA.shop && window.mvpQA.audio.beds.market>.14 && !window.mvpQA.audio.track);
  await sample('market');
  await move('w',()=>window.mvpQA.target==='merchant');
  await press('e','Enter','Enter');
  await wait(()=>window.mvpQA.audio.track==='delivery');
  await sample('delivery');
  assert.equal((await state()).audio.counts.info,1);
  await face(Math.PI);
  await move('w',()=>window.mvpQA.target==='leave_market');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
  await plaza();
  await press('e');
  await wait(()=>window.mvpQA.dialog==='THANKS');
  assert.equal((await state()).audio.counts.success,undefined);
  await press('Enter');
  await sample('success',1200);
  await wait(()=>window.mvpQA.completed && window.mvpQA.notice.includes('Partida guardada'));
  assert.equal((await state()).audio.counts.success,1);
  await pause(page);
  await volume(0);
  await capture('audio-pause');
  await sample('muted-pause',700,true);
  await press('Enter');
  await wait(active);
  await press('t','ArrowDown','Enter');
  assert.match((await state()).phone.detail,/ningún encargo activo/);
  await sample('muted-phone',700,true);
  await press('t');
  await wait(active);
  await pause(page);
 }
 for (const muted of [false,true]) {
  if (test!=='all' && test!==(muted?'mute':'list')) continue;
  await seed(600,2);
  if (muted) {
   await press('Escape');
   await wait(()=>window.mvpQA.pause==='PAUSE');
   await volume(0);
   if (test==='mute') await sample('muted-pause',700,true);
   await page.evaluate(()=>window.mix.checkSilence=true);
   await lock(page);
   if (test==='mute') {
    await press('t');
    await sample('muted-phone',700,true);
    await press('t');
    await wait(active);
   }
  }
  await outside();
  await plaza();
  await press('e','Enter');
  await wait(()=>window.mvpQA.list_step==='DELIVER' && window.mvpQA.audio.track==='shopping');
  await wait(active);
  await sample(muted?'muted-shopping':'shopping',1100,muted);
  assert.match((await state()).prompt,/Entregar/);
  await fault('setItem',key(1));
  await press('e');
  await sample(muted?'muted-tutorial-critical':'tutorial-critical',2600,muted);
  const result=await state();
  if (muted) {
   await capture('audio-readable');
   assert.equal(await page.evaluate(()=>window.mix.leak),false);
  }
  assert.match(result.notice,/Ya formas parte/);
  assert.match(result.warning,/Solo esta sesión/);
  assert.equal(result.audio.counts.success,undefined);
  assert.equal(result.audio.counts.tutorial,muted?undefined:1);
  assert.equal(result.audio.counts.critical,muted?undefined:1);
  await press('g');
  await wait(()=>window.mvpQA.save==='OK' && !window.mvpQA.warning);
  assert.deepEqual((await state()).audio.counts,result.audio.counts);
  await pause(page);
 }
 if (['all','garden'].includes(test)) {
  // One continuous walk across the evening boundary. Measure water when
  // the intermittent score is silent and the street bed is identical L/R.
  await seed(1040);
  await outside();
  for (const [x,z] of [[64,2.5],[64,9],[94.5,9]]) await go(x,z);
  await face(0);
  await wait(()=>!window.mvpQA.audio.track && window.mvpQA.audio.water);
  await page.waitForTimeout(600);
  const far=await sample('far');
  await go(105,9);
  await face(0);
  await page.waitForTimeout(500);
  const right=await sample('right');
  await face(Math.PI);
  await page.waitForTimeout(500);
  const left=await sample('left');
  assert.ok(right.high[1]>right.high[0]*1.3 && left.high[0]>left.high[1]*1.3,'pan');
  assert.ok(right.high[1]>far.high[1]*1.6,'attenuation');
  for (const [x,z] of [[105,6.35],[108,6.35],[115,6.35],[119,9],[161,9],[161,34],[192,34],[208,23],[220,20]]) await go(x,z);
  await wait(()=>window.mvpQA.audio.beds.birds>.30 && !window.mvpQA.audio.water);
  await sample('birds',2200);
  await page.waitForFunction(()=>window.mvpQA.audio.beds.crickets>.12 && !window.mvpQA.audio.beds.birds,null,{timeout:75000});
  await sample('crickets',2200);
  assert.equal((await state()).daylight.minute>=1080,true);
  await pause(page);
 }
 if (['all','expiry'].includes(test)) {
  await seed(1380);
  await lock(page);
  await wait(()=>window.mvpQA.notice.includes('Deuda total'));
  await sample('warning',1100,false,1400);
  assert.equal((await state()).audio.counts.warning,1);
  await outside();
  for (const [x,z] of [[64,2.5],[64,9],[82.5,9]]) await go(x,z);
  // The default .65 m tolerance can leave the courier outside interaction range.
  await go(86,10.35,.30);
  await face(-2.40);
  await wait(()=>window.mvpQA.target==='courier');
  await press('e');
  await wait(()=>window.mvpQA.dialog==='MAIL_OFFER' && !document.pointerLockElement);
  await press('ArrowRight');
  await wait(()=>window.mvpQA.dialog==='URGENT_OFFER');
  await press('Enter');
  await wait(active);
  await wait(()=>window.mvpQA.audio.track==='collection');
  await sample('collection');
  const remaining=(await state()).urgent_remaining;
  console.log('Waiting for live expiry',remaining);
  await page.waitForFunction(()=>window.mvpQA.urgent_remaining===0 && window.mvpQA.notice.includes('Se acabó'),null,{timeout:(remaining+45)*1000});
  await sample('expiry',1300,false,1600);
  const s=await state();
  assert.match(s.notice,/Se acabó el plazo/);
  assert.equal(s.audio.counts.failure,1);
  assert.equal(s.audio.counts.warning,1);
  assert.equal(s.audio.track,'');
  await pause(page);
 }
 assert.equal(fingerprint(),pck);
 console.log('07H Chrome OK',test,pck);
};
