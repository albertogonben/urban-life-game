// Visible release build, fresh QA profile. Run from the root with 8070 free.
const assert = require('node:assert/strict');
const { mkdtempSync, writeFileSync } = require('node:fs');
const { cpus, release, totalmem } = require('node:os');
const { courierControls } = require('./mail.cjs');

// Installed before Godot starts. frame_post_draw calls draw once per rendered frame.
function install() {
 const frames = [], incidents = [];
 let recording = false;
 let duration, lamps;
 function incident(reason) {
  if (recording) incidents.push([performance.now(),reason]);
 }
 for (const event of ['blur','pagehide','resize']) addEventListener(event,()=>incident(event));
 for (const event of ['visibilitychange','pointerlockchange','pointerlockerror','freeze'])
  document.addEventListener(event,()=>incident(event));
 window.mvpProbe = {
  start(options = {}) {
   const canvas = document.querySelector('canvas');
   const gl = canvas.getContext('webgl2');
   const debug = gl.getExtension('WEBGL_debug_renderer_info');
   canvas.addEventListener('webglcontextlost',()=>incident('webglcontextlost'));
   const info = {
    renderer: debug && gl.getParameter(debug.UNMASKED_RENDERER_WEBGL),
    version: gl.getParameter(gl.VERSION),
    buffer: [gl.drawingBufferWidth,gl.drawingBufferHeight],
    css: [canvas.clientWidth,canvas.clientHeight],
    threads: GODOT_THREADS_ENABLED,
    screen: [screen.width,screen.height],
    devicePixelRatio
   };
   duration = options.duration;
   lamps = options.lamps;
   recording = true;
   return info;
  },
  draw(meters,controlled,switching,inside,shop) {
   if (!recording) return;
   const now = performance.now();
   frames.push([now,meters,switching ? 'door' : shop ? 'market' : inside ? 'home' : 'street']);
   if (!controlled || document.hidden || !document.hasFocus() ||
       document.pointerLockElement !== document.querySelector('canvas')) incident('lost control');
   if (duration) {
    if (switching || inside || shop || window.mvpQA.daylight.lamps!==lamps)
     incident('changed light phase or left exterior');
    if (now-frames[0][0]>=duration) recording = false;
   }
  },
  done() {
   return !recording;
  },
  stop() {
   recording = false;
   return {frames,incidents};
  }
 };
}

function report(info, {frames,incidents}, file = 'builds/mvp/qa/performance.json') {
 assert.ok(frames.length>1,'Missing rendered frames');
 const first = frames[0], last = frames.at(-1);
 const seconds = (last[0]-first[0])/1000;
 const meters = last[1]-first[1];
 const intervals = frames.slice(1).map(([time],i)=>time-frames[i][0]);
 const sorted = [...intervals].sort((a,b)=>a-b);
 const percentile = p => sorted[Math.ceil(p*sorted.length)-1];
 const pauses = [];
 intervals.forEach((ms,i)=>{
  if (ms>100) pauses.push({at:(frames[i][0]-first[0])/1000,ms,area:frames[i][2]});
 });
 const summary = {seconds,meters,intervals:intervals.length,fps:intervals.length/seconds,
  p95:percentile(.95),p99:percentile(.99),max:sorted.at(-1),
  over33ms:intervals.filter(ms=>ms>1000/30).length,
  pauses:pauses.length,totalPauseMs:pauses.reduce((sum,p)=>sum+p.ms,0),
  incidents:incidents.length};
 writeFileSync(file,JSON.stringify({info,summary,pauses,incidents,frames}));
 console.log(summary,pauses,incidents.slice(0,5));
 return summary;
}

function checkRender(info) {
 assert.deepEqual(info.buffer,[1280,720]);
 assert.deepEqual(info.css,[1280,720]);
 assert.equal(info.threads,false);
}

async function population({page,state,press,read,put,key,reload}) {
 const {wait,lock,face,move,go} = courierControls(page,state,{relativeTurns:true});
 const output = mkdtempSync('builds/mvp/qa/performance-population-');
 const cases = [10,15,20].flatMap(count=>['day','night'].map(phase=>({count,phase})));
 const only = process.argv.find(arg=>arg.startsWith('--case='))?.slice(7);
 const selected = cases.filter(({count,phase})=>!only || only===count+'-'+phase);
 assert.ok(selected.length,'Expected --case=10-day, 10-night, 15-day, 15-night, 20-day or 20-night');
 console.log('Population performance evidence',output);
 await press('n','Enter','Enter','Enter');
 await wait(()=>window.mvpQA.inside);
 const fixture = await read(1);
 const start = [104,9];
 const outward = [[94.5,9],[94.5,156],[82,155],[65,145],[65,163]];
 const circuit = [...outward,...outward.slice(0,-1).reverse(),start];
 const circuitWalk = async () => {
  for (const [x,z] of circuit) await go(x,z);
  await face(-Math.PI/2);
 };
 let camera;
 for (const {count,phase} of selected) {
  const label = count+'-'+phase;
  const lamps = phase==='night';
  const minute = lamps ? 1320 : 600;
  const game = structuredClone(fixture);
  Object.assign(game.auto,{completed:['MIS-001','MIS-002','MIS-003'],minutes:minute-60,xp:45});
  for (const part of ['primary','backup']) await put(key(1,part),JSON.stringify(game));
  await page.evaluate(count=>{
   const url = new URL(location.href);
   url.searchParams.set('population',count);
   history.replaceState(null,'',url);
  },count);
  await reload();
  await press('Enter');
  await wait(at=>window.mvpQA.inside && window.mvpQA.daylight.minute===at,minute-60);
  await lock(page);
  await move('w',()=>window.mvpQA.target==='leave_home');
  await press('e');
  await wait(()=>!window.mvpQA.inside && !window.mvpQA.switching);
  for (const [x,z] of [[64,2.5],[64,9],start]) await go(x,z);
  console.log(label,'warming up plaza and terraces');
  await circuitWalk();
  // Match the clock across densities after the same out-and-back warm-up.
  await page.waitForFunction(at=>window.mvpQA.daylight.minute>=at,minute,{timeout:160000,polling:50});
  const initial = await state();
  assert.equal(initial.population,count);
  assert.deepEqual(initial.daylight.minute,minute);
  assert.equal(initial.daylight.lamps,lamps);
  assert.equal(initial.model,fixture.model);
  assert.equal(initial.players,1);
  assert.equal(initial.metrics,false);
  assert.ok(initial.active && !initial.inside && !initial.restricted);
  const settings = {model:initial.model,zoom:initial.zoom,pitch:initial.pitch,metrics:initial.metrics};
  camera ??= settings;
  assert.deepEqual(settings,camera);
  const info = {label,chrome:page.context().browser().version(),node:process.version,
   os:release(),cpu:cpus()[0].model,ram:totalmem(),settings,circuit,initial,
   ...await page.evaluate(lamps=>window.mvpProbe.start({duration:120000,lamps}),lamps)};
  console.log(label,'measuring',initial.time,initial.daylight,settings,info.renderer,info.buffer);
  try {
   checkRender(info);
   await circuitWalk();
   assert.equal(await page.evaluate(()=>window.mvpProbe.done()),false,'Circuit exceeded the measurement window');
   await page.waitForFunction(()=>window.mvpProbe.done(),null,{timeout:130000,polling:250});
   info.end = await state();
  } finally {
   const data = await page.evaluate(()=>window.mvpProbe.stop());
   const summary = report(info,data,output+'/'+label+'.json');
   assert.deepEqual(data.incidents,[]);
   assert.ok(summary.seconds>=120 && summary.meters>375);
  }
 }
}

async function legacy({page,market,collect,deliver,move,face,door,press,wait,state}) {
 // Warm up all areas with a complete delivery using only keyboard and mouse.
 await market();
 await collect();
 await deliver();
 await press('Enter');
 await wait(()=>window.mvpQA.dialog==='NONE' && !window.mvpQA.notice);
 await face(Math.PI/2);
 const info = {chrome:page.context().browser().version(),cpu:cpus()[0].model,ram:totalmem(),
  ...await page.evaluate(()=>window.mvpProbe.start())};
 console.log('Start at plaza',info);
 checkRender(info);
 await move('w',()=>window.mvpQA.x<64.25);
 await move('d',()=>window.mvpQA.z<2.8);
 await move('w',()=>window.mvpQA.x<58.75);
 await face(0);
 await door(true);
 assert.ok((await state()).shop);
 await move('w',()=>window.mvpQA.z<2.8);
 await face(Math.PI);
 await door(false);
 console.log('Leaving market');
 await face(Math.PI/2);
 await move('w',()=>window.mvpQA.x<13.75);
 await face(0);
 await door(true);
 assert.ok(!(await state()).shop);
 await face(0);
 await door(false);
 console.log('Leaving home');
 await face(-Math.PI/2);
 await move('w',()=>window.mvpQA.x>58);
 await move('w',()=>window.mvpQA.x>63.8);
 await move('d',()=>window.mvpQA.z>8.6);
 await move('w',()=>window.mvpQA.x>106);
 const data = await page.evaluate(()=>window.mvpProbe.stop());
 const {seconds,meters} = report(info,data);
 assert.deepEqual(data.incidents,[]);
 assert.ok(seconds>=120 && meters>190);
 for (const area of ['street','market','home','door']) assert.ok(data.frames.some(f=>f[2]===area));
 const end = await state();
 assert.ok(end.active && end.completed && end.time==='10:00' && end.save==='OK');
}

module.exports = {install,population};
if (require.main === module)
 require('./persistence.cjs').run('performance',legacy,install)
  .catch(error=>{console.error(error);process.exitCode=1;});
