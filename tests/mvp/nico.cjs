// tools/Mvp.ps1 Export, then tools/Mvp.ps1 Serve on loopback.
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');
const expected = process.argv[2] || 'nico';
assert.ok(['nico','diego'].includes(expected));
const out = 'builds/mvp/qa';
const url = 'http://127.0.0.1:8070/';
const viewport = {width:1280,height:720};

(async () => {
 const browser = await chromium.launch({channel:'chrome',headless:false});
 const context = await browser.newContext({viewport, recordVideo:{dir:out,size:viewport}});
 const page = await context.newPage();
 const errors = [];
 page.on('pageerror', e => errors.push(String(e)));
 page.on('console', m => { if (m.type()==='error') errors.push(m.text()); });
 const wait = condition => page.waitForFunction(condition,null,{timeout:30000,polling:50});
 const state = () => page.evaluate(() => window.mvpQA);
 const pause = ms => page.waitForTimeout(ms);
 const capture = async label => {
  const {model,motion,x,z,yaw,pitch,arm,visible} = await state();
  console.log(label,model,motion,x,z,yaw,pitch,arm);
  assert.equal(model,expected);
  assert.ok(visible);
  await page.screenshot({path:out+'/'+expected+'-chrome-'+label+'.png'});
 };
 const move = async condition => {
  await page.keyboard.down('w');
  await wait(condition);
  await page.keyboard.up('w');
  await wait(()=>window.mvpQA.motion==='idle');
  await pause(250);
 };
 const door = async inside => {
  assert.ok((await state()).door);
  await page.keyboard.press('e');
  await page.waitForFunction(value=>window.mvpQA.inside===value && !window.mvpQA.switching,inside);
  await pause(350);
 };
 let mx=640,my=350;
 const face = async (yaw,pitch=-.08) => {
  for (let i=0;i<5;i++) {
   const s = await state();
   const dx=Math.round((s.yaw-yaw)/.0025),dy=Math.round((s.pitch-pitch)/.0025);
   if (Math.abs(dx)+Math.abs(dy)<3) return;
   mx+=dx; my+=dy;
   await page.mouse.move(mx,my,{steps:10});
   await pause(550);
  }
  assert.fail('camera rotation');
 };
 try {
  await page.bringToFront();
  await page.goto(url+'?qa=1&model='+expected);
  await wait(()=>window.mvpQA?.inside);
  console.log('Chrome',browser.version(),viewport);
  assert.equal((await state()).players,1);
  await page.mouse.click(mx,my,{delay:100});
  await wait(()=>window.mvpQA.active && document.pointerLockElement);
  await capture('studio');
  await move(()=>window.mvpQA.target==='leave_home');
  await door(false);
  await face(-Math.PI/2);
  await page.keyboard.down('w');
  await wait(()=>window.mvpQA.motion==='walk' && window.mvpQA.x>15);
  await capture('walk');
  await page.keyboard.down('Shift');
  await wait(()=>window.mvpQA.motion==='run' && window.mvpQA.x>21);
  await capture('run');
  await wait(()=>window.mvpQA.x>28.55);
  await page.keyboard.up('w');
  await page.keyboard.up('Shift');
  await pause(800);
  await capture('game');
  for (let i=0;i<3;i++) await page.mouse.wheel(0,-120);
  await wait(()=>Math.abs(window.mvpQA.zoom-2)<.01);
  for (const [label,yaw] of [['front',Math.PI/2],['profile',0],['back',-Math.PI/2]]) {
   await face(yaw,-.35);
   await capture(label);
  }
  await pause(4200);
  await page.keyboard.press('r');
  await wait(()=>window.mvpQA.zoom===3.2);
  await page.keyboard.down('Shift');
  await move(()=>window.mvpQA.x>57.95);
  await page.keyboard.up('Shift');
  await face(0);
  await move(()=>window.mvpQA.target==='market');
  await capture('door');
  await door(true);
  assert.ok((await state()).shop);
  await capture('market');
  await move(()=>window.mvpQA.target==='merchant');
  await capture('counter');
  await face(Math.PI,-.25);
  await move(()=>window.mvpQA.target==='leave_market');
  await door(false);
  await capture('return');
  assert.deepEqual(errors,[]);
  console.log(expected+' Chrome OK');
 } finally {
  console.log('Errors',errors);
  try {
   const video=page.video();
   await context.close();
   await video.saveAs(out+'/'+expected+'-chrome.webm');
   await video.delete();
  } finally {
   await browser.close();
  }
 }
})().catch(e=>{console.error(e);process.exitCode=1;});
