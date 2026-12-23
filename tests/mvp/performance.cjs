// Visible release build, fresh QA profile. Run from the root with 8070 free.
const assert = require('node:assert/strict');
const { writeFileSync } = require('node:fs');
const { cpus, totalmem } = require('node:os');
const { run } = require('./persistence.cjs');

// Installed before Godot starts. frame_post_draw calls draw once per rendered frame.
function install() {
 const frames = [], incidents = [];
 let recording = false;
 function incident(reason) {
  if (recording) incidents.push([performance.now(),reason]);
 }
 for (const event of ['blur','pagehide','resize']) addEventListener(event,()=>incident(event));
 for (const event of ['visibilitychange','pointerlockchange','pointerlockerror','freeze'])
  document.addEventListener(event,()=>incident(event));
 window.mvpProbe = {
  start() {
   const canvas = document.querySelector('canvas');
   const gl = canvas.getContext('webgl2');
   const debug = gl.getExtension('WEBGL_debug_renderer_info');
   canvas.addEventListener('webglcontextlost',()=>incident('webglcontextlost'));
   const info = {
    renderer: debug && gl.getParameter(debug.UNMASKED_RENDERER_WEBGL),
    version: gl.getParameter(gl.VERSION),
    buffer: [gl.drawingBufferWidth,gl.drawingBufferHeight],
    css: [canvas.clientWidth,canvas.clientHeight],
    threads: GODOT_THREADS_ENABLED
   };
   recording = true;
   return info;
  },
  draw(meters,controlled,switching,inside,shop) {
   if (!recording) return;
   const now = performance.now();
   frames.push([now,meters,switching ? 'door' : shop ? 'market' : inside ? 'home' : 'street']);
   if (!controlled || document.hidden || !document.hasFocus() ||
       document.pointerLockElement !== document.querySelector('canvas')) incident('lost control');
  },
  stop() {
   recording = false;
   return {frames,incidents};
  }
 };
}

function report(info, {frames,incidents}) {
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
 writeFileSync('builds/mvp/qa/performance.json',JSON.stringify({info,summary,pauses,incidents,frames}));
 console.log(summary,pauses,incidents.slice(0,5));
 assert.deepEqual(incidents,[]);
 assert.ok(seconds>=120 && meters>190);
 for (const area of ['street','market','home','door']) assert.ok(frames.some(f=>f[2]===area));
}

async function route({page,market,collect,deliver,move,face,door,press,wait,state}) {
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
 assert.deepEqual(info.buffer,[1280,720]);
 assert.deepEqual(info.css,[1280,720]);
 assert.equal(info.threads,false);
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
 report(info,await page.evaluate(()=>window.mvpProbe.stop()));
 const end = await state();
 assert.ok(end.active && end.completed && end.time==='10:00' && end.save==='OK');
}

run('performance',route,install).catch(error=>{console.error(error);process.exitCode=1;});
