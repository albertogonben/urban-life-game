// Optional development tool. npm install playwright in your own tooling environment.
// PLAYWRIGHT_MODULE can point to an existing local playwright installation.
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const fs = require('fs');
const path = require('path');
const assert = require('assert/strict');
const root = path.resolve(__dirname,'..');
const out = path.join(root,'builds','qa');
fs.mkdirSync(out,{recursive:true});
const art = path.join(root,'docs','art','validation','poc-v0.0.2');
fs.mkdirSync(art,{recursive:true});
(async()=>{
 const channel = process.env.BROWSER_CHANNEL || 'chrome';
 assert.equal(channel,'chrome','Browser validation is restricted to Google Chrome');
 const browser = await chromium.launch({channel:channel==='chromium'?undefined:channel,headless:process.env.HEADLESS==='1',args:['--autoplay-policy=no-user-gesture-required']});
 const page = await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:1});
 const errors=[],warnings=[],checks=[];
 page.on('pageerror',e=>errors.push(String(e)));
 page.on('console',m=>{if(m.type()==='error')errors.push(m.text()); if(m.type()==='warning')warnings.push(m.text());});
 const check=(name,condition)=>{checks.push({name,passed:!!condition});assert.ok(condition,name);};
 try{
  await page.goto(process.env.GAME_URL || 'http://127.0.0.1:8060/?qa=1',{waitUntil:'load'});
  await page.waitForFunction(()=>window.urbanLifeQA?.fps>0,{timeout:120000});
  await page.waitForTimeout(3000);
  const gl=await page.evaluate(()=>{const gl=document.querySelector('canvas').getContext('webgl2');const ext=gl.getExtension('WEBGL_debug_renderer_info');return {renderer:ext?gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER),version:gl.getParameter(gl.VERSION),canvas:[gl.canvas.width,gl.canvas.height]};});
  const initial=await page.evaluate(()=>window.urbanLifeQA);
  check('WebGL 2 scene loaded and idle',initial.animation==='idle');
  check('Imported Rivermont animation playing',initial.bones===22 && initial.clip.includes('idle'));
  await page.screenshot({path:path.join(out,channel+'-initial.png')});
  await page.screenshot({path:path.join(art,'01-initial.png')});
  await page.mouse.click(640,350);
  await page.waitForTimeout(500);
  check('Click captures pointer',await page.evaluate(()=>!!document.pointerLockElement));
  for(let i=0;i<16;i++){await page.mouse.wheel(0,-120);await page.waitForTimeout(35);}
  await page.waitForTimeout(1000);
  let zoomed=await page.evaluate(()=>window.urbanLifeQA);
  check('Wheel zoom minimum',Math.abs(zoomed.zoom-1.8)<0.01 && Math.abs(zoomed.arm-1.8)<0.05);
  await page.screenshot({path:path.join(art,'05-zoom-min.png')});
  const scrollBefore=await page.evaluate(()=>scrollY);
  for(let i=0;i<16;i++){await page.mouse.wheel(0,120);await page.waitForTimeout(35);}
  await page.waitForTimeout(1000);
  zoomed=await page.evaluate(()=>window.urbanLifeQA);
  check('Wheel zoom maximum',Math.abs(zoomed.zoom-6)<0.01 && zoomed.arm>5.9);
  check('Focused wheel does not scroll page',await page.evaluate(()=>scrollY)===scrollBefore);
  await page.screenshot({path:path.join(art,'06-zoom-max.png')});
  await page.keyboard.press('r');
  await page.waitForTimeout(1000);
  check('R restores camera',Math.abs((await page.evaluate(()=>window.urbanLifeQA)).zoom-3.2)<0.01);
  await page.keyboard.press('F3');
  await page.waitForTimeout(500);
  check('F3 enables FPS HUD',(await page.evaluate(()=>window.urbanLifeQA)).fps_visible);
  await page.keyboard.down('w');
  await page.waitForTimeout(1100);
  const walk=await page.evaluate(()=>window.urbanLifeQA);
  check('W walks forward and animates',walk.z<initial.z-1 && walk.animation==='walk');
  await page.keyboard.down('Shift');
  await page.waitForTimeout(1100);
  const run=await page.evaluate(()=>window.urbanLifeQA);
  check('Shift runs and animates',run.z<walk.z-3 && run.animation==='run');
  await page.keyboard.up('Shift');
  await page.keyboard.up('w');
  await page.waitForTimeout(500);
  await page.screenshot({path:path.join(art,'02-main-street.png')});
  const before=await page.evaluate(()=>window.urbanLifeQA.yaw);
  await page.mouse.move(870,390,{steps:10});
  await page.waitForTimeout(500);
  check('Mouse rotates camera',Math.abs((await page.evaluate(()=>window.urbanLifeQA.yaw))-before)>0.1);
  await page.keyboard.press('Escape');
  await page.waitForTimeout(500);
  check('Escape releases pointer',await page.evaluate(()=>!document.pointerLockElement));
  const stopped=await page.evaluate(()=>window.urbanLifeQA);
  await page.keyboard.down('w');
  await page.waitForTimeout(800);
  await page.keyboard.up('w');
  check('Released pointer suspends movement',Math.abs((await page.evaluate(()=>window.urbanLifeQA.z))-stopped.z)<0.15);
  await page.mouse.click(640,350);
  await page.waitForTimeout(500);
  check('Click recaptures pointer',await page.evaluate(()=>!!document.pointerLockElement));
  await page.screenshot({path:path.join(out,channel+'-exploration.png')});
  await page.keyboard.press('r');
  await page.waitForTimeout(700);
  await page.keyboard.down('d');
  await page.waitForTimeout(1500);
  await page.keyboard.up('d');
  await page.waitForTimeout(400);
  // Look east at the shop from its approach, away from the tree trunk.
  await page.mouse.move(1498,390,{steps:10});
  await page.waitForTimeout(700);
  await page.screenshot({path:path.join(art,'03-shop.png')});
  for(let i=0;i<16;i++){await page.mouse.wheel(0,120);await page.waitForTimeout(35);}
  await page.mouse.move(1400,850,{steps:10});
  await page.waitForTimeout(1000);
  await page.screenshot({path:path.join(art,'04-elevated.png')});
  await page.keyboard.press('r');
  await page.waitForTimeout(1000);
  const samples=[];
  for(let i=0;i<30;i++){
   await page.waitForTimeout(500);
   samples.push((await page.evaluate(()=>window.urbanLifeQA)).fps);
  }
  await page.keyboard.press('F3');
  await page.waitForTimeout(500);
  check('F3 hides FPS HUD',!(await page.evaluate(()=>window.urbanLifeQA)).fps_visible);
  await page.keyboard.press('Escape');
  check('No browser/runtime errors',errors.length===0);
  const result={date:new Date().toISOString(),channel,browser:browser.version(),headed:process.env.HEADLESS!=='1',viewport:[1280,720],gl,checks,errors,warnings,engineFps:{sampling:'30 samples every 500 ms after warmup; stationary after short walk/run; no long endurance test',min:Math.min(...samples),max:Math.max(...samples),mean:samples.reduce((a,b)=>a+b,0)/samples.length,samples}};
  fs.writeFileSync(path.join(out,channel+'-browser.json'),JSON.stringify(result,null,2));
  console.log(JSON.stringify(result,null,2));
 }catch(e){await page.screenshot({path:path.join(out,channel+'-failure.png')}).catch(()=>{});fs.writeFileSync(path.join(out,channel+'-failure.json'),JSON.stringify({error:String(e),checks,errors,warnings},null,2));throw e;}
 finally{await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
