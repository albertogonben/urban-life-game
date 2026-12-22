const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const assert = require('node:assert/strict');

(async () => {
 const browser = await chromium.launch({channel:'chrome', headless:false});
 const context = await browser.newContext({viewport:{width:1280,height:720}});
 const page = await context.newPage();
 const errors = [];
 page.on('pageerror', e => errors.push(String(e)));
 page.on('console', m => {
  if (m.type() === 'error') errors.push(m.text());
  if (['warning','error'].includes(m.type())) console.log(m.text());
 });
 const wait = condition => page.waitForFunction(condition, null, {timeout:30000,polling:150});
 const state = () => page.evaluate(() => window.mvpQA);
 const resume = async () => {
  await page.bringToFront();
  await page.locator('canvas').focus();
  await wait(() => document.hasFocus());
  await page.mouse.click(640,350,{delay:100});
  await wait(() => window.mvpQA.active && document.pointerLockElement);
 };
 try {
  await page.bringToFront();
  await page.goto('http://127.0.0.1:8070/?qa=1');
  await wait(() => !!window.mvpQA);
  const initial = await state();
  console.log(browser.version(), initial);
  assert.equal(initial.scene,'res://scenes/mvp/main.tscn');
  assert.equal(initial.players,1);
  assert.equal(initial.active,false);
  await page.screenshot({path:'builds/mvp/qa/chrome.png'});
  await resume();
  await page.mouse.wheel(0,-120);
  await wait(() => window.mvpQA.zoom < 2.2);
  await page.mouse.move(730,350,{steps:5});
  await wait(() => Math.abs(window.mvpQA.yaw) > .01);
  await page.keyboard.press('r');
  await wait(() => window.mvpQA.zoom === 2.2);
  await page.keyboard.press('F3');
  await wait(() => window.mvpQA.metrics);
  await page.keyboard.down('w');
  await wait(() => window.mvpQA.speed > 1.5 && window.mvpQA.z < 3.4);
  await page.keyboard.down('Shift');
  await wait(() => window.mvpQA.speed > 4);
  await page.keyboard.press('Escape');
  await wait(() => !window.mvpQA.active && !document.pointerLockElement);
  const paused = await state();
  await resume();
  await page.waitForTimeout(500);
  assert.equal((await state()).z,paused.z);
  await page.keyboard.up('Shift');
  await page.keyboard.up('w');
  await page.evaluate(() => document.exitPointerLock());
  await wait(() => !window.mvpQA.active);
  await resume();
  const other = await page.context().newPage();
  await other.bringToFront();
  await page.waitForTimeout(500);
  await page.bringToFront();
  await wait(() => !window.mvpQA.active);
  await resume();
  await page.keyboard.down('w');
  await wait(() => window.mvpQA.door);
  await page.keyboard.up('w');
  const capture = async name => page.screenshot({path:'builds/mvp/qa/'+name+'.png'});
  await capture('exit');
  await page.keyboard.down('e');
  await wait(() => !window.mvpQA.inside && !window.mvpQA.switching);
  await page.waitForTimeout(500);
  assert.equal((await state()).inside,false);
  await page.keyboard.up('e');
  await page.keyboard.press('F3');
  await capture('street');
  // Relative mouse input while Chrome holds the pointer.
  let mouseX = 640;
  const face = async yaw => {
   for (let i=0;i<5;i++) {
    const dx = Math.round(((await state()).yaw-yaw)/.0025);
    if (Math.abs(dx)<2) break;
    mouseX += dx;
    await page.mouse.move(mouseX,350,{steps:10});
    await page.waitForTimeout(650);
    console.log('yaw',yaw,(await state()).yaw);
   }
   assert.ok(Math.abs((await state()).yaw-yaw)<.01);
  };
  const move = async (key,condition) => {
   await page.keyboard.down(key);
   await wait(condition);
   await page.keyboard.up(key);
   await page.waitForTimeout(350);
  };
  await face(-Math.PI/2);
  await page.keyboard.down('Shift');
  await move('w',()=>window.mvpQA.x>57.6);
  await face(0);
  await capture('market');
  await face(-Math.PI/2);
  await move('w',()=>window.mvpQA.x>63);
  await move('d',()=>window.mvpQA.z>8);
  await move('w',()=>window.mvpQA.x>102);
  await capture('plaza');
  await move('s',()=>window.mvpQA.x<65);
  await move('a',()=>window.mvpQA.z<3.6);
  await move('s',()=>window.mvpQA.x<14.5);
  await page.keyboard.up('Shift');
  await face(0);
  await move('w',()=>window.mvpQA.door);
  await capture('home');
  await page.keyboard.press('e');
  await wait(()=>window.mvpQA.inside && !window.mvpQA.switching);
  await capture('return');
  assert.equal((await state()).time,'10:00');
  assert.deepEqual(errors,[]);
  console.log('Chrome MVP OK');
 } finally {
  console.log(await state(), await page.evaluate(() => [document.hasFocus(),document.hidden,window.mvpLost,!!document.pointerLockElement]));
  await browser.close();
 }
})().catch(e => {console.error(e); process.exitCode = 1;});
