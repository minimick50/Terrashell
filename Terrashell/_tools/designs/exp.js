// usage: node exp.js '<job json>' out.glb
const { chromium } = require('playwright-core'); const fs = require('fs');
(async () => {
  const jobs = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  for (const [out, job] of Object.entries(jobs)) {
    const page = await browser.newPage({ viewport: { width: 400, height: 300 } });
    page.on('pageerror', e => console.log('[err]', out, e.message));
    const t0 = Date.now();
    await page.goto(`http://localhost:8765/export.html?job=${encodeURIComponent(JSON.stringify(job))}&w=400&h=300${job.q ? '&' + job.q : ''}`);
    try { await page.waitForFunction(() => window.__done, null, { timeout: 240000 }); } catch (e) { console.log('TIMEOUT', out); await page.close(); continue; }
    const err = await page.evaluate(() => window.__err);
    if (err) { console.log('ERR', out, err.slice(0, 400)); await page.close(); continue; }
    const lst = await page.evaluate(() => window.__list); if (lst) { console.log('LIST', out); console.log(lst); await page.close(); continue; }
    const glb = await page.evaluate(() => window.__glb); const pts = await page.evaluate(() => window.__pts);
    fs.writeFileSync(`glb/${out}.glb`, Buffer.from(glb, 'base64')); fs.writeFileSync(`glb/${out}.json`, pts);
    console.log('ok', out, Math.round(glb.length * .75 / 1024) + 'KB', (Date.now() - t0) + 'ms');
    await page.close();
  }
  await browser.close();
})();
