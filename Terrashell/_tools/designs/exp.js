// node exp.js name [name ...]    export design models (jobs.json says how) to glb/<name>.glb, with their light and glow points in glb/<name>.json
const { chromium } = require('playwright-core'); const fs = require('fs'), path = require('path'), http = require('http');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.png': 'image/png', '.jpg': 'image/jpeg' };
const server = http.createServer((q, r) => {
  const f = path.join(__dirname, decodeURIComponent(q.url.split('?')[0]));
  fs.readFile(f, (e, d) => { if (e || !f.startsWith(__dirname)) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' }); r.end(d); });
});
const chrome = process.env.CHROME || ['/usr/bin/google-chrome', '/usr/bin/chromium', '/usr/bin/chromium-browser', 'C:/Program Files/Google/Chrome/Application/chrome.exe', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find(p => fs.existsSync(p));
(async () => {
  const all = JSON.parse(fs.readFileSync(path.join(__dirname, 'jobs.json'), 'utf8')); const jobs = {};
  for (const n of process.argv.slice(2)) { if (!all[n]) { console.log('no design called', n); process.exit(1); } jobs[n] = all[n]; }
  await new Promise(r => server.listen(0, '127.0.0.1', r)); const port = server.address().port;
  const browser = await chromium.launch({ executablePath: chrome, args: ['--no-sandbox', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  for (const [out, job] of Object.entries(jobs)) {
    const page = await browser.newPage({ viewport: { width: 400, height: 300 } });
    page.on('pageerror', e => console.log('[err]', out, e.message));
    const t0 = Date.now();
    await page.goto(`http://127.0.0.1:${port}/export.html?job=${encodeURIComponent(JSON.stringify(job))}&w=400&h=300${job.q ? '&' + job.q : ''}`);
    try { await page.waitForFunction(() => window.__done, null, { timeout: 240000 }); } catch (e) { console.log('TIMEOUT', out); await page.close(); continue; }
    const err = await page.evaluate(() => window.__err);
    if (err) { console.log('ERR', out, err.slice(0, 400)); await page.close(); continue; }
    const lst = await page.evaluate(() => window.__list); if (lst) { console.log('LIST', out); console.log(lst); await page.close(); continue; }
    const glb = await page.evaluate(() => window.__glb); const pts = await page.evaluate(() => window.__pts);
    fs.writeFileSync(`${__dirname}/glb/${out}.glb`, Buffer.from(glb, 'base64')); fs.writeFileSync(`${__dirname}/glb/${out}.json`, pts);
    console.log('ok', out, Math.round(glb.length * .75 / 1024) + 'KB', (Date.now() - t0) + 'ms');
    await page.close();
  }
  await browser.close(); server.close();
})();
