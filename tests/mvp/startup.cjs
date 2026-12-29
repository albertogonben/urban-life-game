const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const { once } = require('node:events');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');

const port = process.argv.find(arg => arg.startsWith('--port='))?.slice(7) || '8070';
const origin = 'http://127.0.0.1:' + port;
const captures = !process.argv.includes('--compact');

async function run() {
 const server = spawn('powershell.exe',
  ['-NoProfile','-ExecutionPolicy','Bypass','-File','tools/Mvp.ps1','Serve','-Port',port],
  { windowsHide: true });
 let browser;
 try {
  const ready = await Promise.race([once(server.stdout,'data'),once(server.stderr,'data'),once(server,'exit')]);
  assert.ok(String(ready).includes(origin),String(ready));
  browser = await chromium.launch({ channel: 'chrome', headless: false });
  const context = await browser.newContext({ viewport: { width: 1280, height: 720 } });
  const page = await context.newPage();
  await page.bringToFront();
  const errors = [];
  page.on('pageerror', error => errors.push(String(error)));
  page.on('console', message => { if (message.type() === 'error') errors.push(message.text()); });
  const cdp = await context.newCDPSession(page);
  await cdp.send('Network.enable');
  await cdp.send('Network.clearBrowserCache');
  await cdp.send('Network.setCacheDisabled', { cacheDisabled: true });
  // Limit only the test connection so there is time to capture a real download.
  await cdp.send('Network.emulateNetworkConditions', {
   offline: false, latency: 30, downloadThroughput: 5 * 1024 * 1024, uploadThroughput: -1
  });
  const url = origin + '/?qa=1';
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  const first = await page.waitForFunction(() => {
   const bar = document.querySelector('#status-progress');
   const image = document.querySelector('#status img');
   return image?.naturalWidth > 0 && bar?.value > 0 && bar.value < bar.max
    && getComputedStyle(bar).display !== 'none' && bar.value;
  });
  assert.equal(await page.getByRole('heading', { name: 'Barrio Brisa' }).isVisible(),true);
  assert.equal(await page.getByRole('progressbar', { name: 'Cargando Urban Life…' }).isVisible(),true);
  assert.deepEqual(await page.evaluate(() => [innerWidth,innerHeight]),[1280,720]);
  await page.waitForFunction(previous => {
   const bar = document.querySelector('#status-progress');
   return bar?.value > previous && bar.value / bar.max >= 0.2 && bar.value < bar.max;
  },await first.jsonValue());
  if (captures) await page.screenshot({ path: 'builds/mvp/qa/web-startup-loading.png' });
  await page.waitForFunction(() => {
   const canvas = document.querySelector('canvas');
   return !document.querySelector('#status') && window.mvpQA?.step === 'HOME' &&
    document.activeElement === canvas && document.hasFocus();
  },null,{ timeout: 60000 });
  const menu = await page.evaluate(() => window.mvpQA);
  assert.equal(menu.camera,'MenuCamera');
  assert.equal(menu.focus,'N');
  assert.equal(await page.evaluate(() => document.pointerLockElement),null);
  if (captures) await page.screenshot({ path: 'builds/mvp/qa/web-startup-menu.png' });
  assert.equal(await page.evaluate(() => window.mvpQA.view),menu.view);
  await page.keyboard.press('Enter');
  await page.waitForFunction(() => window.mvpQA?.step === 'BROWSE');
  assert.deepEqual(errors,[]);
  console.log(`Chrome ${browser.version()} 1280x720: cold cache, image and advancing progress, fixed menu, initial canvas focus and Enter OK`);

  await cdp.send('Network.emulateNetworkConditions', {
   offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1
  });
  await page.route('**/index.wasm', route => route.fulfill({ status: 503 }));
  await page.reload({ waitUntil: 'domcontentloaded' });
  await page.getByText('No se pudo iniciar Urban Life. Vuelve a cargar la página.').waitFor();
  assert.equal(await page.locator('#status-progress').isVisible(),false);
  console.log('Engine download failure: Spanish notice and progress hidden OK');
 } finally {
  await browser?.close();
  server.kill();
 }
}

run().catch(error => {
 console.error(error);
 process.exitCode = 1;
});
