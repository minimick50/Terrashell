// Shared helpers for the "worlds" group (B3 Agri, B19 Ice, B7 Reactor variant)
import * as L from '../lib.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

// ---------- textures ----------
const cache = {};
export function ctex(key, w, h, draw, rep = [1, 1], srgb = true) {
  const k = key + rep.join(',');
  if (cache[k]) return cache[k];
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(rep[0], rep[1]);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  cache[k] = t; return t;
}
export function noisePx(g, w, h, base, amt, sc, oct = 5) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function spots(g, w, h, n, cols, r0, r1) {
  for (let i = 0; i < n; i++) { g.fillStyle = pick(cols); g.globalAlpha = rr(0.15, 0.5); g.beginPath(); g.arc(rand() * w, rand() * h, rr(r0, r1), 0, 7); g.fill(); }
  g.globalAlpha = 1;
}

export const T = {
  // dressed stone blocks with mortar
  stone: (rep) => ctex('stone', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [70, 60, 52], 30, 0.05);
    for (let y = 0, r = 0; y < h; y += 32, r++) for (let x = -(r % 2) * 24; x < w; x += 48) {
      const v = rr(-18, 18); g.fillStyle = `rgb(${132 + v},${114 + v},${92 + v})`; g.fillRect(x + 2, y + 2, 44, 28);
      g.fillStyle = 'rgba(255,230,190,0.18)'; g.fillRect(x + 2, y + 2, 44, 3);
      g.fillStyle = 'rgba(0,0,0,0.25)'; g.fillRect(x + 2, y + 27, 44, 3);
      if (rand() < 0.3) { g.fillStyle = 'rgba(60,80,40,0.35)'; g.fillRect(x + rr(0, 30), y + 20, rr(6, 16), 8); }
    }
    spots(g, w, h, 40, ['#2a2018', '#5a4a3a'], 2, 8);
  }, rep),
  plaster: (rep) => ctex('plaster', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [214, 196, 160], 34, 0.04);
    spots(g, w, h, 30, ['#8a7050', '#b09070'], 4, 16);
    g.fillStyle = 'rgba(80,60,40,0.25)'; g.fillRect(0, h - 26, w, 26);
  }, rep),
  planks: (rep, base = [128, 52, 36], key = 'r') => ctex('planks' + key, 256, 256, (g, w, h) => {
    noisePx(g, w, h, base, 40, 0.03);
    for (let x = 0; x < w; x += 21) {
      g.fillStyle = 'rgba(20,10,6,0.7)'; g.fillRect(x, 0, 2, h);
      g.fillStyle = `rgba(${rand() < 0.5 ? '255,220,180' : '0,0,0'},${rr(0.04, 0.12)})`; g.fillRect(x + 2, 0, 19, h);
      g.fillStyle = 'rgba(200,190,170,0.5)'; g.fillRect(x + 9, rr(10, 40), 2, 2); g.fillRect(x + 9, rr(150, 220), 2, 2);
    }
    for (let i = 0; i < 200; i++) { g.fillStyle = 'rgba(30,14,6,0.2)'; g.fillRect(rand() * w, rand() * h, 1, rr(10, 50)); }
  }, rep),
  shingle: (rep, base = [92, 58, 44], key = 'a') => ctex('shingle' + key, 256, 256, (g, w, h) => {
    noisePx(g, w, h, base, 30, 0.06);
    for (let y = 0, r = 0; y < h; y += 16, r++) for (let x = -(r % 2) * 10; x < w; x += 20) {
      const v = rr(-20, 20); g.fillStyle = `rgb(${base[0] + v},${base[1] + v * 0.8},${base[2] + v * 0.6})`; g.fillRect(x + 1, y + 1, 18, 14);
      g.fillStyle = 'rgba(0,0,0,0.45)'; g.fillRect(x + 1, y + 13, 18, 3);
    }
    spots(g, w, h, 25, ['#4a5a30', '#2a2018'], 4, 14);
  }, rep),
  thatch: (rep) => ctex('thatch', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [160, 124, 70], 40, 0.05);
    for (let i = 0; i < 2500; i++) { g.strokeStyle = `rgba(${pick(['90,60,30', '210,180,110', '130,96,50'])},0.6)`; g.lineWidth = 1; const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(-2, 2), y + rr(8, 22)); g.stroke(); }
    for (let y = 0; y < h; y += 32) { g.fillStyle = 'rgba(40,24,10,0.45)'; g.fillRect(0, y, w, 3); }
  }, rep),
  canvas: (rep) => ctex('canvasCloth', 128, 128, (g, w, h) => {
    noisePx(g, w, h, [170, 150, 118], 30, 0.08);
    g.fillStyle = 'rgba(120,90,60,0.35)'; for (let x = 0; x < w; x += 32) g.fillRect(x, 0, 2, h);
    spots(g, w, h, 12, ['#8a6a4a'], 3, 10);
  }, rep),
  soil: (rep) => ctex('soil', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [74, 50, 34], 40, 0.05);
    for (let y = 0; y < h; y += 16) { g.fillStyle = 'rgba(20,12,6,0.55)'; g.fillRect(0, y, w, 5); g.fillStyle = 'rgba(150,110,80,0.25)'; g.fillRect(0, y + 7, w, 3); }
  }, rep),
  grass: (rep) => ctex('grassW', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [70, 96, 46], 50, 0.03);
    for (let i = 0; i < 1500; i++) { g.fillStyle = `rgba(${pick(['40,70,24', '120,140,60', '90,120,40', '150,130,70'])},0.6)`; g.fillRect(rand() * w, rand() * h, 1, rr(2, 5)); }
    spots(g, w, h, 20, ['#5a4a2a', '#2a4018'], 6, 20);
  }, rep),
  gravel: (rep) => ctex('gravelW', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [128, 112, 92], 40, 0.08);
    for (let i = 0; i < 1500; i++) { g.fillStyle = `rgba(${pick(['60,50,40', '190,170,140', '100,90,80'])},0.7)`; g.fillRect(rand() * w, rand() * h, rr(1, 3), rr(1, 3)); }
  }, rep),
  water: (rep) => ctex('waterW', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [40, 110, 160], 50, 0.03);
    for (let i = 0; i < 80; i++) { g.strokeStyle = `rgba(200,240,255,${rr(0.15, 0.5)})`; g.lineWidth = rr(1, 2); const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(10, 40), y); g.stroke(); }
  }, rep),
  rivetPlate: (rep, tint = [60, 62, 70], key = 'a') => ctex('rplate' + key, 256, 256, (g, w, h) => {
    noisePx(g, w, h, tint, 30, 0.05);
    for (let y = 0; y < h; y += 64) for (let x = 0; x < w; x += 128) {
      g.strokeStyle = 'rgba(0,0,0,0.6)'; g.lineWidth = 2; g.strokeRect(x + 1, y + 1, 126, 62);
      g.fillStyle = 'rgba(255,240,210,0.08)'; g.fillRect(x + 2, y + 2, 124, 3);
      g.fillStyle = 'rgba(220,210,190,0.5)'; for (let i = 8; i < 128; i += 15) { g.fillRect(x + i, y + 6, 2, 2); g.fillRect(x + i, y + 56, 2, 2); }
    }
    spots(g, w, h, 30, ['rgba(120,60,20,1)', 'rgba(0,0,0,1)'], 3, 14);
  }, rep),
};
export const WM = {
  stone: (rx = 1, ry = 1) => L.mat('wstone' + rx + ',' + ry, { map: T.stone([rx, ry]), bumpMap: T.stone([rx, ry]), bumpScale: 1.2, roughness: 0.92 }),
  plaster: () => L.mat('wplaster', { map: T.plaster([1, 1]), roughness: 0.9 }),
  planks: (tint = 'r') => L.mat('wplanks' + tint, { map: tint === 'r' ? T.planks([1, 1]) : tint === 'g' ? T.planks([1, 1], [70, 84, 60], 'g') : T.planks([1, 1], [140, 100, 60], 'y'), roughness: 0.88 }),
  shingle: (k = 'a') => L.mat('wshing' + k, { map: k === 'a' ? T.shingle([1, 1]) : k === 'b' ? T.shingle([1, 1], [60, 70, 80], 'b') : T.shingle([1, 1], [130, 70, 40], 'c'), roughness: 0.85 }),
  thatch: () => L.mat('wthatch', { map: T.thatch([1, 1]), roughness: 1 }),
  canvas: () => L.mat('wcanvas', { map: T.canvas([1, 1]), color: 0xb0a088, roughness: 0.95, side: THREE.DoubleSide }),
  soil: () => L.mat('wsoil', { map: T.soil([1, 1]), roughness: 1 }),
  timber: () => L.mat('wtimber', { color: 0x3a2416, roughness: 0.85, map: L.tex.wood() }),
  glass: () => L.mat('wglass', { color: 0x9ab8c8, roughness: 0.05, metalness: 0.1, transparent: true, opacity: 0.28, depthWrite: false }),
  win: (c = 0xffb860) => L.mat('wwin' + c, { color: c, emissive: c, emissiveIntensity: 1.6, roughness: 0.4 }),
};

// ---------- small parts ----------
function addTo(g, m) { g.add(m); return m; }
export function litWindow(g, x, y, z, w = 0.42, h = 0.55, ry = 0, { shutters = true, lit = true, col = 0xffb860 } = {}) {
  const p = new THREE.Group(); p.position.set(x, y, z); p.rotation.y = ry; g.add(p);
  p.add(box(w + 0.1, h + 0.1, 0.06, WM.timber(), 0, 0, 0));
  p.add(box(w, h, 0.05, lit ? WM.win(col) : L.mat('darkwin', { color: 0x1a1c22, roughness: 0.2 }), 0, 0, 0.02));
  p.add(box(0.04, h, 0.07, WM.timber(), 0, 0, 0.03)); p.add(box(w, 0.04, 0.07, WM.timber(), 0, 0, 0.03));
  p.add(box(w + 0.2, 0.06, 0.14, WM.timber(), 0, -h / 2 - 0.06, 0.05));
  if (shutters) for (const s of [-1, 1]) p.add(box(w * 0.48, h + 0.04, 0.04, WM.planks('g'), s * (w * 0.74 + 0.04), 0, 0.03));
  return p;
}
export function pitchedRoof(w, d, rh, m, over = 0.25) {
  const sh = new THREE.Shape(); sh.moveTo(-d / 2 - over, 0); sh.lineTo(d / 2 + over, 0); sh.lineTo(0, rh); sh.closePath();
  const rg = new THREE.ExtrudeGeometry(sh, { depth: w + over * 2, bevelEnabled: false });
  rg.translate(0, 0, -(w + over * 2) / 2); rg.rotateY(Math.PI / 2);
  const uv = rg.attributes.uv; for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * 0.4, uv.getY(i) * 0.4);
  return new THREE.Mesh(rg, m);
}
function gambrelRoof(w, d, rh, m, over = 0.2) {
  const sh = new THREE.Shape(); const hd = d / 2 + over;
  sh.moveTo(-hd, 0); sh.lineTo(hd, 0); sh.lineTo(hd * 0.62, rh * 0.62); sh.lineTo(0, rh); sh.lineTo(-hd * 0.62, rh * 0.62); sh.closePath();
  const rg = new THREE.ExtrudeGeometry(sh, { depth: w + over * 2, bevelEnabled: false });
  rg.translate(0, 0, -(w + over * 2) / 2); rg.rotateY(Math.PI / 2);
  const uv = rg.attributes.uv; for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * 0.4, uv.getY(i) * 0.4);
  return new THREE.Mesh(rg, m);
}
export function chimney(g, x, y, z, h = 1.2) {
  g.add(box(0.4, h, 0.4, WM.stone(0.3, 0.4), x, y + h / 2, z));
  g.add(box(0.5, 0.1, 0.5, M.darkMetal(), x, y + h, z));
  g.add(cyl(0.08, 0.08, 0.25, M.copper(), 8, x, y + h + 0.12, z));
}

// ---------- farm buildings (all face +z) ----------
// timber-framed farmhouse: stone plinth, plaster + timber frame, shingle roof, porch, chimney
export function farmhouse({ w = 3.2, d = 2.4, h = 2.0, roof = 'a', porch = true, upper = true } = {}) {
  const g = new THREE.Group();
  g.add(box(w + 0.2, 0.45, d + 0.2, WM.stone(1.2, 0.2), 0, 0.22, 0));
  const body = box(w, h, d, WM.plaster(), 0, 0.45 + h / 2, 0); g.add(body);
  const tm = WM.timber(), top = 0.45 + h;
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) g.add(box(0.14, h, 0.14, tm, sx * w / 2, 0.45 + h / 2, sz * d / 2));
  for (const yy of [0.5, 0.45 + h * 0.5, top - 0.05]) { g.add(box(w + 0.04, 0.1, 0.04, tm, 0, yy, d / 2 + 0.02)); g.add(box(0.04, 0.1, d + 0.04, tm, w / 2 + 0.02, yy, 0)); g.add(box(0.04, 0.1, d + 0.04, tm, -w / 2 - 0.02, yy, 0)); }
  // braces on the front
  for (const s of [-1, 1]) g.add(L.beamBetween(new THREE.Vector3(s * w / 2, 0.5, d / 2 + 0.03), new THREE.Vector3(s * (w / 2 - 0.6), 0.45 + h * 0.5, d / 2 + 0.03), 0.07, tm));
  // windows front + sides
  const nw = Math.max(2, Math.round(w / 1.1));
  for (let i = 0; i < nw; i++) {
    const x = -w / 2 + (i + 0.5) * w / nw; if (Math.abs(x) < 0.4) continue;
    litWindow(g, x, 0.45 + h * 0.3, d / 2 + 0.04, 0.38, 0.45, 0, { lit: rand() < 0.85 });
    if (upper) litWindow(g, x, 0.45 + h * 0.76, d / 2 + 0.04, 0.34, 0.4, 0, { lit: rand() < 0.6, shutters: false });
  }
  for (const s of [-1, 1]) litWindow(g, s * (w / 2 + 0.04), 0.45 + h * 0.5, 0, 0.36, 0.42, s * Math.PI / 2, { lit: rand() < 0.7 });
  // door + lamp
  g.add(box(0.55, 0.95, 0.06, WM.planks('g'), 0, 0.45 + 0.48, d / 2 + 0.04));
  g.add(box(0.65, 0.08, 0.08, tm, 0, 1.43, d / 2 + 0.05));
  g.add(box(0.12, 0.16, 0.1, M.lampGlow(0xffc070), 0.45, 1.3, d / 2 + 0.08));
  // roof
  const rm = WM.shingle(roof); const rf = pitchedRoof(w, d, Math.min(1.5, d * 0.55), rm, 0.3); rf.position.y = top; g.add(rf);
  g.add(box(w + 0.7, 0.08, 0.1, tm, 0, top + Math.min(1.5, d * 0.55) + 0.02, 0));
  // dormer
  if (w > 2.8) {
    const dm = new THREE.Group(); dm.position.set(-w * 0.2, top + 0.25, d / 4); g.add(dm);
    dm.add(box(0.7, 0.6, 0.6, WM.plaster(), 0, 0.3, 0)); litWindow(dm, 0, 0.32, 0.31, 0.32, 0.34, 0, { shutters: false });
    const dr = pitchedRoof(0.6, 0.7, 0.35, rm, 0.08); dr.rotation.y = Math.PI / 2; dr.position.y = 0.6; dm.add(dr);
  }
  chimney(g, w * 0.3, top, -d * 0.15, 1.5);
  if (porch) {
    g.add(box(w * 0.6, 0.12, 0.9, M.wood(), 0, 0.5, d / 2 + 0.5));
    for (const s of [-1, 1]) g.add(box(0.1, 1.2, 0.1, tm, s * w * 0.28, 1.1, d / 2 + 0.88));
    const pr = box(w * 0.66, 0.08, 1.05, rm, 0, 1.75, d / 2 + 0.5); pr.rotation.x = 0.22; g.add(pr);
    // flower boxes
    for (const s of [-1, 1]) { g.add(box(0.5, 0.15, 0.18, WM.timber(), s * w * 0.36, 0.95, d / 2 + 0.15)); for (let i = 0; i < 4; i++) g.add(new THREE.Mesh(new THREE.SphereGeometry(0.06, 6, 4), L.mat('flw' + (i % 3), { color: [0xe05050, 0xf0d040, 0xd070d0][i % 3], roughness: 0.6 }))).children.at(-1).position.set(s * w * 0.36 - 0.18 + i * 0.12, 1.05, d / 2 + 0.17); }
  }
  return L.shadowAll(g);
}
// red plank barn with gambrel roof, big X doors, hay loft
export function barn({ w = 3.0, d = 3.6, h = 2.0, tint = 'r' } = {}) {
  const g = new THREE.Group();
  g.add(box(w + 0.15, 0.3, d + 0.15, WM.stone(1, 0.15), 0, 0.15, 0));
  g.add(box(w, h, d, WM.planks(tint), 0, 0.3 + h / 2, 0));
  const rh = 1.8; const rf = gambrelRoof(d, w, rh, WM.shingle('b'), 0.2); rf.rotation.y = Math.PI / 2; rf.position.y = 0.3 + h; g.add(rf);
  // gable front fill
  const sh = new THREE.Shape(); const hw = w / 2; sh.moveTo(-hw, 0); sh.lineTo(hw, 0); sh.lineTo(hw * 0.62, rh * 0.62); sh.lineTo(0, rh); sh.lineTo(-hw * 0.62, rh * 0.62); sh.closePath();
  for (const s of [-1, 1]) { const gf = new THREE.Mesh(new THREE.ShapeGeometry(sh), WM.planks(tint)); gf.position.set(0, 0.3 + h, s * (d / 2 - 0.01)); if (s < 0) gf.rotation.y = Math.PI; g.add(gf); }
  const trim = L.mat('barnTrim', { color: 0xe8dcc0, roughness: 0.8 });
  // big doors with X braces
  for (const s of [-1, 1]) {
    const dx = s * 0.45; g.add(box(0.86, 1.5, 0.06, WM.planks(tint), dx, 1.05, d / 2 + 0.03));
    g.add(box(0.9, 0.07, 0.08, trim, dx, 1.8, d / 2 + 0.05)); g.add(box(0.9, 0.07, 0.08, trim, dx, 0.32, d / 2 + 0.05));
    g.add(box(0.07, 1.5, 0.08, trim, dx + s * 0.42, 1.05, d / 2 + 0.05));
    for (const t of [-1, 1]) { const b = box(0.06, 1.7, 0.05, trim, dx, 1.05, d / 2 + 0.07); b.rotation.z = t * 0.52; g.add(b); }
  }
  g.add(box(0.07, 1.55, 0.08, trim, 0, 1.05, d / 2 + 0.06));
  // warm light from inside through a door gap
  g.add(box(0.06, 1.3, 0.04, M.lampGlow(0xffb050), 0, 1.0, d / 2 + 0.08));
  // hay loft
  g.add(box(0.7, 0.6, 0.06, L.mat('loftDark', { color: 0x1a120a }), 0, 0.3 + h + 0.55, d / 2 + 0.02));
  for (let i = 0; i < 6; i++) g.add(box(rr(0.1, 0.4), 0.06, 0.3, L.mat('hay', { map: T.thatch([0.3, 0.3]), color: 0xe0c070 }), rr(-0.25, 0.25), 0.3 + h + 0.3 + rr(0, 0.15), d / 2 + 0.1)).children.at(-1).rotation.y = rr(-1, 1);
  g.add(box(0.9, 0.08, 0.1, trim, 0, 0.3 + h + 0.88, d / 2 + 0.04));
  g.add(cyl(0.05, 0.05, 0.6, M.darkMetal(), 6, 0, 0.3 + h + 1.1, d / 2 + 0.5)).children.at(-1).rotation.x = Math.PI / 2;
  // side windows + cupola + vane
  for (const s of [-1, 1]) for (const z of [-d / 4, d / 4]) litWindow(g, s * (w / 2 + 0.03), 1.3, z, 0.3, 0.3, s * Math.PI / 2, { shutters: false, lit: rand() < 0.7 });
  g.add(box(0.5, 0.5, 0.5, WM.planks(tint), 0, 0.3 + h + rh + 0.15, 0));
  const cr = pitchedRoof(0.6, 0.6, 0.3, WM.shingle('b'), 0.08); cr.position.y = 0.3 + h + rh + 0.4; g.add(cr);
  g.add(cyl(0.02, 0.02, 0.6, M.darkMetal(), 4, 0, 0.3 + h + rh + 0.9, 0));
  g.add(box(0.4, 0.12, 0.02, M.brass(), 0.05, 0.3 + h + rh + 1.1, 0));
  // lean-to with stacked hay
  g.add(box(1.0, 0.06, d * 0.7, WM.shingle('b'), w / 2 + 0.5, 1.6, 0)).children.at(-1).rotation.z = -0.25;
  for (const z of [-d * 0.3, d * 0.3]) g.add(box(0.08, 1.3, 0.08, WM.timber(), w / 2 + 0.95, 0.75, z));
  for (let i = 0; i < 3; i++) { const hb = hayBale(); hb.position.set(w / 2 + 0.5, 0.25 + (i === 2 ? 0.5 : 0), -0.6 + (i % 2) * 1.0 + (i === 2 ? 0.5 : 0)); hb.rotation.y = Math.PI / 2; g.add(hb); }
  return L.shadowAll(g);
}
export function hayBale(round = true) {
  const m = L.mat('baleM', { map: T.thatch([0.6, 0.4]), color: 0xe8c878, roughness: 1 });
  const g = new THREE.Group();
  if (round) { const c = cyl(0.3, 0.3, 0.5, m, 14, 0, 0.3, 0); c.rotation.z = Math.PI / 2; g.add(c); for (const x of [-0.12, 0.12]) { const b = cyl(0.31, 0.31, 0.03, L.mat('twine', { color: 0x8a5a2a }), 14, x, 0.3, 0); b.rotation.z = Math.PI / 2; g.add(b); } }
  else g.add(box(0.6, 0.35, 0.4, m, 0, 0.18, 0));
  return L.shadowAll(g);
}
// grain silo with ring bands, copper dome, ladder and chute
export function silo({ r = 0.8, h = 4.2, tint = [150, 150, 140] } = {}) {
  const g = new THREE.Group();
  const sm = L.mat('siloM' + tint, { map: T.rivetPlate([2, 3], tint, 'silo' + tint), roughness: 0.55, metalness: 0.5 });
  g.add(cyl(r + 0.1, r + 0.15, 0.3, WM.stone(1, 0.2), 20, 0, 0.15, 0));
  g.add(cyl(r, r, h, sm, 24, 0, 0.3 + h / 2, 0));
  for (let y = 0.8; y < h; y += 0.7) g.add(cyl(r + 0.03, r + 0.03, 0.06, M.darkMetal(), 24, 0, y, 0));
  const dome = new THREE.Mesh(new THREE.SphereGeometry(r + 0.04, 24, 10, 0, 7, 0, 1.4), M.copper()); dome.position.y = 0.3 + h; dome.scale.y = 0.7; g.add(dome);
  g.add(cyl(0.12, 0.15, 0.3, M.brass(), 10, 0, 0.3 + h + r * 0.75, 0));
  // ladder
  for (const s of [-1, 1]) g.add(box(0.04, h, 0.04, M.darkMetal(), s * 0.15, 0.3 + h / 2, r + 0.12));
  for (let y = 0.5; y < h; y += 0.25) g.add(box(0.32, 0.03, 0.03, M.darkMetal(), 0, y, r + 0.12));
  // hatch + gauge
  g.add(box(0.4, 0.5, 0.06, M.darkMetal(), r * 0.7, 0.7, r * 0.72)).children.at(-1).rotation.y = Math.PI / 4;
  g.add(box(0.12, 0.12, 0.05, M.lampGlow(0xffd080), -r * 0.7, 1.5, r * 0.72));
  return L.shadowAll(g);
}
export function greenhouse({ w = 2.6, d = 1.6, h = 1.2 } = {}) {
  const g = new THREE.Group();
  g.add(box(w + 0.1, 0.3, d + 0.1, WM.stone(1, 0.15), 0, 0.15, 0));
  const fm = M.darkMetal();
  for (let x = -w / 2; x <= w / 2 + 0.01; x += w / 4) { g.add(box(0.05, h, 0.05, fm, x, 0.3 + h / 2, d / 2)); g.add(box(0.05, h, 0.05, fm, x, 0.3 + h / 2, -d / 2)); }
  g.add(box(w, h, d, WM.glass(), 0, 0.3 + h / 2, 0));
  const rf = pitchedRoof(w, d, 0.6, WM.glass(), 0.05); rf.position.y = 0.3 + h; g.add(rf);
  for (let x = -w / 2; x <= w / 2 + 0.01; x += w / 4) { g.add(L.beamBetween(new THREE.Vector3(x, 0.3 + h, -d / 2), new THREE.Vector3(x, 0.9 + h, 0), 0.05, fm)); g.add(L.beamBetween(new THREE.Vector3(x, 0.3 + h, d / 2), new THREE.Vector3(x, 0.9 + h, 0), 0.05, fm)); }
  g.add(box(w, 0.05, 0.05, fm, 0, 0.9 + h, 0));
  // plants + grow lights inside
  for (let i = 0; i < 10; i++) { const s = new THREE.Mesh(new THREE.SphereGeometry(rr(0.12, 0.22), 8, 6), L.mat('ghp' + (i % 3), { color: [0x4a8a30, 0x6aa040, 0x3a7030][i % 3], roughness: 0.8 })); s.position.set(rr(-w / 2 + 0.2, w / 2 - 0.2), 0.45, rr(-d / 2 + 0.2, d / 2 - 0.2)); g.add(s); }
  for (const x of [-w / 4, w / 4]) g.add(box(0.6, 0.05, 0.12, M.lampGlow(0xffd8a0), x, 0.3 + h - 0.1, 0));
  return L.shadowAll(g);
}
export function fence(len, m = WM.timber()) {
  const g = new THREE.Group();
  for (let x = 0; x <= len + 0.01; x += 0.6) g.add(box(0.06, 0.45, 0.06, m, x, 0.22, 0));
  g.add(box(len, 0.05, 0.04, m, len / 2, 0.38, 0)); g.add(box(len, 0.05, 0.04, m, len / 2, 0.2, 0));
  return L.shadowAll(g);
}

// ---------- windmill with sails ----------
export function windmill({ h = 6.5, r0 = 2.0, r1 = 1.4, sailRot = 0.3 } = {}) {
  const g = new THREE.Group();
  const tower = new THREE.Mesh(new THREE.CylinderGeometry(r1, r0, h, 28, 1, true), WM.stone(6, 3)); tower.position.y = h / 2; g.add(tower);
  g.add(cyl(r0 + 0.15, r0 + 0.2, 0.4, WM.stone(4, 0.3), 28, 0, 0.2, 0));
  // bands, windows spiralling up, door
  for (const y of [h * 0.35, h * 0.7]) { const rr_ = r0 + (r1 - r0) * (y / h); g.add(cyl(rr_ + 0.05, rr_ + 0.05, 0.12, M.darkMetal(), 28, 0, y, 0)); }
  for (let i = 0; i < 7; i++) {
    const y = 1.2 + i * 0.75, a = i * 1.3 + 0.6, rad = r0 + (r1 - r0) * (y / h) + 0.02;
    if (y > h - 0.6) break;
    litWindow(g, Math.cos(a) * rad, y, Math.sin(a) * rad, 0.3, 0.42, Math.PI / 2 - a, { shutters: false, lit: i % 3 !== 2 });
  }
  { const dd = new THREE.Group(); dd.position.set(0, 0, r0 + 0.05); g.add(dd);
    dd.add(box(0.8, 1.3, 0.12, WM.planks('g'), 0, 0.65 + 0.4, 0)); dd.add(box(1.0, 0.12, 0.2, WM.stone(0.3, 0.1), 0, 1.75, 0)); dd.add(box(0.14, 0.18, 0.1, M.lampGlow(), 0.6, 1.5, 0.08)); }
  // gallery (reefing stage) with railings
  const gy = h * 0.42, gr = r0 + (r1 - r0) * 0.42 + 0.9;
  g.add(cyl(gr, gr, 0.1, M.wood(), 32, 0, gy, 0));
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; g.add(box(0.04, 0.5, 0.04, WM.timber(), Math.cos(a) * gr, gy + 0.25, Math.sin(a) * gr)); g.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * (gr - 0.85), gy - 0.8, Math.sin(a) * (gr - 0.85)), new THREE.Vector3(Math.cos(a) * gr, gy, Math.sin(a) * gr), 0.05, WM.timber())); }
  { const t = new THREE.Mesh(new THREE.TorusGeometry(gr, 0.03, 4, 48), WM.timber()); t.rotation.x = Math.PI / 2; t.position.y = gy + 0.5; g.add(t); }
  // cap
  const cap = new THREE.Group(); cap.position.y = h; g.add(cap);
  cap.add(cyl(r1 + 0.2, r1 + 0.2, 0.2, M.darkMetal(), 28, 0, 0.1, 0));
  const dome = new THREE.Mesh(new THREE.SphereGeometry(r1 + 0.15, 24, 12, 0, 7, 0, 1.55), WM.shingle('c')); dome.scale.y = 1.15; dome.position.y = 0.2; cap.add(dome);
  cap.add(cyl(0.08, 0.12, 0.5, M.brass(), 8, 0, r1 * 1.25 + 0.4, 0));
  cap.add(new THREE.Mesh(new THREE.SphereGeometry(0.12, 10, 8), M.brass())).children.at(-1).position.set(0, r1 * 1.25 + 0.7, 0);
  // tail pole + fantail at the back
  cap.add(L.beamBetween(new THREE.Vector3(0, 0.6, -r1), new THREE.Vector3(0, -2.2, -r1 - 2.0), 0.1, WM.timber()));
  // windshaft + hub + sails (face +z)
  const shaft = cyl(0.18, 0.18, 1.4, M.darkMetal(), 12, 0, 0.9, r1 + 0.3); shaft.rotation.x = Math.PI / 2 - 0.1; cap.add(shaft);
  const hub = new THREE.Group(); hub.position.set(0, 0.95, r1 + 1.0); hub.rotation.x = -0.1; cap.add(hub);
  hub.add(cyl(0.35, 0.35, 0.45, M.brass(), 16, 0, 0, 0)).children.at(-1).rotation.x = Math.PI / 2;
  hub.add(new THREE.Mesh(new THREE.SphereGeometry(0.25, 12, 8), M.copper())).children.at(-1).position.z = 0.25;
  const sails = new THREE.Group(); sails.rotation.z = sailRot; hub.add(sails);
  const tm = WM.timber(), cm = WM.canvas(); const L_ = 5.0, sw = 1.1;
  for (let i = 0; i < 4; i++) {
    const arm = new THREE.Group(); arm.rotation.z = i * Math.PI / 2; sails.add(arm);
    arm.add(box(0.16, L_, 0.14, tm, 0, L_ / 2, 0.1));                       // whip / stock
    arm.add(box(0.06, L_ - 1.0, 0.06, tm, sw, 1.0 + (L_ - 1.0) / 2, 0.12));  // outer hemlath
    arm.add(box(0.05, L_ - 1.0, 0.05, tm, -0.35, 1.0 + (L_ - 1.0) / 2, 0.12));
    for (let y = 1.0; y <= L_ + 0.01; y += 0.42) arm.add(box(sw + 0.4, 0.05, 0.05, tm, sw / 2 - 0.17, y, 0.13)); // sail bars
    // canvas: partly reefed on some arms
    const fill = i % 2 === 0 ? 1 : 0.62;
    const cl = new THREE.Mesh(new THREE.PlaneGeometry(sw - 0.1, (L_ - 1.2) * fill), cm); cl.position.set(sw / 2 + 0.02, 1.1 + (L_ - 1.2) * fill / 2, 0.17); arm.add(cl);
    if (fill < 1) { const roll = cyl(0.07, 0.07, sw - 0.1, cm, 8, sw / 2, 1.1 + (L_ - 1.2) * fill, 0.18); roll.rotation.z = Math.PI / 2; arm.add(roll); }
  }
  return L.shadowAll(g);
}

// ---------- vehicles ----------
export function tractor({ tint = 0xb03a24 } = {}) {
  const g = new THREE.Group();
  const paint = L.mat('trac' + tint, { map: L.tex.metal([1, 1], [180, 170, 160]), color: tint, roughness: 0.5, metalness: 0.3 });
  const tyre = L.mat('tyre', { color: 0x1a1816, roughness: 0.95 });
  const hubM = L.mat('hubY', { color: 0xe0b030, roughness: 0.5, metalness: 0.3 });
  function wheel(r, wdt, x, y, z) {
    const w = new THREE.Mesh(new THREE.CylinderGeometry(r, r, wdt, 18), tyre); w.rotation.z = Math.PI / 2; w.position.set(x, y, z); g.add(w);
    for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; const lug = box(wdt * 0.9, 0.07, 0.1, tyre, x, y + Math.sin(a) * r, z + Math.cos(a) * r); lug.rotation.x = -a; g.add(lug); }
    const h = cyl(r * 0.55, r * 0.55, wdt + 0.02, hubM, 12, x, y, z); h.rotation.z = Math.PI / 2; g.add(h);
    const n = cyl(r * 0.15, r * 0.15, wdt + 0.08, M.darkMetal(), 8, x, y, z); n.rotation.z = Math.PI / 2; g.add(n);
  }
  wheel(0.5, 0.3, -0.48, 0.5, -0.45); wheel(0.5, 0.3, 0.48, 0.5, -0.45);
  wheel(0.28, 0.2, -0.38, 0.28, 0.75); wheel(0.28, 0.2, 0.38, 0.28, 0.75);
  g.add(box(0.5, 0.3, 1.8, M.darkMetal(), 0, 0.5, 0.15));
  g.add(box(0.56, 0.45, 0.9, paint, 0, 0.82, 0.55));                      // hood
  for (let i = 0; i < 5; i++) g.add(box(0.58, 0.03, 0.5, M.darkMetal(), 0, 0.68 + i * 0.07, 0.62)); // vents
  g.add(box(0.46, 0.34, 0.05, L.mat('grille', { color: 0x2a2826, metalness: 0.6, roughness: 0.4 }), 0, 0.8, 1.01));
  for (const s of [-1, 1]) g.add(box(0.1, 0.07, 0.04, M.lampGlow(0xfff0c0), s * 0.18, 0.95, 1.03));
  g.add(cyl(0.05, 0.06, 0.7, M.darkMetal(), 8, 0.18, 1.35, 0.75)); g.add(cyl(0.07, 0.05, 0.08, M.darkMetal(), 8, 0.18, 1.72, 0.75));
  // cab
  g.add(box(0.8, 0.12, 0.85, paint, 0, 0.82, -0.4));
  for (const [x, z] of [[-0.38, -0.02], [0.38, -0.02], [-0.38, -0.8], [0.38, -0.8]]) g.add(box(0.05, 0.85, 0.05, M.darkMetal(), x, 1.3, z));
  g.add(box(0.86, 0.08, 0.9, paint, 0, 1.75, -0.4));
  g.add(box(0.74, 0.7, 0.8, L.mat('cabGlass', { color: 0x40607a, roughness: 0.1, metalness: 0.5, transparent: true, opacity: 0.45 }), 0, 1.3, -0.4));
  g.add(box(0.12, 0.08, 0.06, M.lampGlow(0xff9030), 0.3, 1.83, -0.4));
  // mudguards
  for (const s of [-1, 1]) { const mg = new THREE.Mesh(new THREE.CylinderGeometry(0.58, 0.58, 0.34, 16, 1, true, 0, Math.PI), paint); mg.rotation.z = Math.PI / 2; mg.rotation.y = 0; mg.position.set(s * 0.48, 0.5, -0.45); mg.rotation.x = Math.PI / 2; mg.rotation.set(0, 0, Math.PI / 2); g.add(mg); }
  // driver
  const d = L.person({ hat: 'cap' }); d.position.set(0, 0.85, -0.45); d.scale.multiplyScalar(0.95); g.add(d);
  return L.shadowAll(g);
}
export function trailer({ load = 'hay', tint = 0x6a4a2a } = {}) {
  const g = new THREE.Group();
  g.add(box(1.0, 0.1, 1.6, M.wood(), 0, 0.42, 0));
  for (const s of [-1, 1]) { g.add(box(0.05, 0.3, 1.6, M.wood(), s * 0.5, 0.6, 0)); const w = cyl(0.25, 0.25, 0.14, L.mat('tyre', { color: 0x1a1816, roughness: 0.95 }), 14, s * 0.58, 0.25, 0); w.rotation.z = Math.PI / 2; g.add(w); const hb = cyl(0.1, 0.1, 0.16, M.brass(), 8, s * 0.58, 0.25, 0); hb.rotation.z = Math.PI / 2; g.add(hb); }
  g.add(box(1.0, 0.3, 0.05, M.wood(), 0, 0.6, -0.8));
  g.add(box(0.08, 0.08, 0.8, M.darkMetal(), 0, 0.35, 1.1));
  if (load === 'hay') { for (let i = 0; i < 3; i++) { const b = hayBale(false); b.position.set((i % 2) * 0.45 - 0.22, 0.47, -0.5 + i * 0.5); g.add(b); } const b = hayBale(false); b.position.set(0, 0.82, 0); g.add(b); }
  else { produceCrates(g, load); }
  return L.shadowAll(g);
}
const PRODUCE = { pumpkin: 0xe07a20, cabbage: 0x7ab048, tomato: 0xd83020, corn: 0xf0c040, carrot: 0xe86a1a, apple: 0xc02a20 };
function produceCrates(g, kind) {
  const pm = L.mat('prod' + kind, { color: PRODUCE[kind] || 0xd08030, roughness: 0.6 });
  for (const [x, z] of [[-0.24, -0.4], [0.24, -0.4], [-0.24, 0.3], [0.24, 0.3]]) {
    g.add(box(0.44, 0.3, 0.6, M.wood(), x, 0.62, z));
    for (let i = 0; i < 5; i++) g.add(new THREE.Mesh(new THREE.SphereGeometry(0.08, 8, 6), pm)).children.at(-1).position.set(x + rr(-0.12, 0.12), 0.8, z + rr(-0.2, 0.2));
  }
}
export function produceCrate(kind) { const g = new THREE.Group(); produceCrates(g, kind); g.children.forEach(c => c.position.y -= 0.47); return L.shadowAll(g); }
export function harvester({ tint = 0x3a7a3a } = {}) {
  const g = new THREE.Group();
  const paint = L.mat('harv' + tint, { map: L.tex.metal([1, 1], [180, 170, 160]), color: tint, roughness: 0.5, metalness: 0.3 });
  const tyre = L.mat('tyre', { color: 0x1a1816, roughness: 0.95 });
  for (const [r, z] of [[0.55, 0.3], [0.35, -1.0]]) for (const s of [-1, 1]) { const w = cyl(r, r, 0.32, tyre, 16, s * 0.75, r, z); w.rotation.z = Math.PI / 2; g.add(w); const h = cyl(r * 0.5, r * 0.5, 0.34, M.yellow(), 10, s * 0.75, r, z); h.rotation.z = Math.PI / 2; g.add(h); }
  g.add(box(1.3, 1.1, 2.0, paint, 0, 1.2, -0.3));
  for (let i = 0; i < 4; i++) g.add(box(1.32, 0.04, 0.3, M.darkMetal(), 0, 0.9 + i * 0.18, -1.0));
  // grain tank on top
  g.add(box(1.1, 0.6, 1.1, paint, 0, 2.05, -0.5)); g.add(box(1.0, 0.05, 1.0, L.mat('grain', { color: 0xe8c060, roughness: 1 }), 0, 2.36, -0.5));
  // cab
  g.add(box(0.8, 0.75, 0.7, L.mat('cabGlass', { color: 0x40607a, roughness: 0.1, metalness: 0.5, transparent: true, opacity: 0.45 }), 0, 2.15, 0.45));
  g.add(box(0.9, 0.08, 0.8, paint, 0, 2.55, 0.45));
  for (const s of [-1, 1]) g.add(box(0.14, 0.08, 0.05, M.lampGlow(0xfff0c0), s * 0.3, 2.62, 0.86));
  g.add(box(0.1, 0.08, 0.08, M.lampGlow(0xff9030), 0, 2.65, 0.3));
  // header with reel
  g.add(box(3.0, 0.3, 0.6, paint, 0, 0.35, 1.3));
  g.add(box(3.0, 0.04, 0.5, M.darkMetal(), 0, 0.2, 1.55));
  for (let x = -1.45; x <= 1.46; x += 0.15) g.add(box(0.03, 0.03, 0.18, M.metal(), x, 0.2, 1.85));
  for (const s of [-1, 1]) g.add(box(0.05, 0.5, 0.6, paint, s * 1.5, 0.55, 1.4));
  const reel = new THREE.Group(); reel.position.set(0, 0.85, 1.45); g.add(reel);
  reel.add(cyl(0.06, 0.06, 2.9, M.darkMetal(), 8, 0, 0, 0)).children.at(-1).rotation.z = Math.PI / 2;
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; reel.add(box(2.8, 0.05, 0.05, M.yellow(), 0, Math.sin(a) * 0.35, Math.cos(a) * 0.35)); }
  for (const x of [-1.2, 0, 1.2]) for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; reel.add(L.beamBetween(new THREE.Vector3(x, 0, 0), new THREE.Vector3(x, Math.sin(a) * 0.35, Math.cos(a) * 0.35), 0.03, M.darkMetal())); }
  // unloading auger
  g.add(L.beamBetween(new THREE.Vector3(0.6, 2.1, -0.6), new THREE.Vector3(2.2, 2.5, -0.4), 0.16, paint));
  g.add(cyl(0.05, 0.06, 0.6, M.darkMetal(), 8, -0.4, 2.6, -1.1));
  return L.shadowAll(g);
}

// people extras
export function strawHat(p) { const b = cyl(0.2, 0.2, 0.02, L.mat('straw', { map: T.thatch([0.2, 0.2]), color: 0xe8c880 }), 14, 0, 1.13, 0); p.add(b); p.add(cyl(0.1, 0.11, 0.08, L.mat('straw', {}), 10, 0, 1.17, 0)); return p; }
export function basket(p) { p.add(cyl(0.12, 0.09, 0.14, M.wood(), 10, 0.2, 0.55, 0.12)); p.add(new THREE.Mesh(new THREE.SphereGeometry(0.05, 6, 4), L.mat('prodtomato', { color: 0xd83020, roughness: 0.6 }))).children.at(-1).position.set(0.2, 0.64, 0.12); return p; }

// ---------- instanced crop rows ----------
// each crop type = list of parts [geometry, material, localMatrix]
function part(geo, m, x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1, rx = 0, rz = 0) {
  const mm = new THREE.Matrix4().compose(new THREE.Vector3(x, y, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(rx, 0, rz)), new THREE.Vector3(sx, sy, sz));
  return [geo, m, mm];
}
let CT = null;
function cropTypes() {
  if (CT) return CT;
  const sph = new THREE.SphereGeometry(1, 10, 7), cone = new THREE.ConeGeometry(1, 1, 7), cy = new THREE.CylinderGeometry(1, 1, 1, 6);
  const leafTex = ctex('leaf', 64, 64, (g, w, h) => { noisePx(g, w, h, [200, 200, 200], 90, 0.12, 3); g.strokeStyle = 'rgba(255,255,255,0.6)'; for (let i = 0; i < 6; i++) { g.beginPath(); g.moveTo(32, 32); g.lineTo(rand() * w, rand() * h); g.stroke(); } });
  const m = (k, c, o = {}) => L.mat('crop' + k, { color: c, roughness: 0.75, map: leafTex, ...o });
  CT = {
    cabbage: [part(sph, m('cab', 0x9ac860), 0, 0.12, 0, 0.18, 0.13, 0.18), part(sph, m('cabo', 0x4a8a34), 0, 0.06, 0, 0.26, 0.07, 0.26)],
    redcab: [part(sph, m('rcab', 0x8a4a8a), 0, 0.12, 0, 0.17, 0.13, 0.17), part(sph, m('rcabo', 0x5a3a6a), 0, 0.06, 0, 0.25, 0.07, 0.25)],
    pumpkin: [part(sph, m('pump', 0xe8781e, { map: null, roughness: 0.55 }), 0.05, 0.12, 0, 0.2, 0.15, 0.2), part(sph, m('pleaf', 0x3a6a2a), -0.1, 0.05, 0.08, 0.22, 0.05, 0.2), part(cy, m('pstem', 0x4a6a2a), 0.05, 0.28, 0, 0.025, 0.08, 0.025)],
    wheat: [part(cone, m('wheat', 0xd8b048, { map: T.thatch([0.3, 0.3]) }), 0, 0.27, 0, 0.12, 0.55, 0.12), part(cone, m('wheat2', 0xc89838, { map: T.thatch([0.3, 0.3]) }), 0.08, 0.22, 0.05, 0.08, 0.45, 0.08)],
    corn: [part(cy, m('cornS', 0x5a8a30), 0, 0.5, 0, 0.04, 1.0, 0.04), part(cone, m('cornL', 0x6a9a38), 0, 0.55, 0, 0.18, 0.8, 0.18), part(cy, m('cob', 0xf0c040, { map: null }), 0.08, 0.6, 0, 0.04, 0.2, 0.04, 0, -0.4), part(cone, m('tassel', 0xc8a050), 0, 1.08, 0, 0.05, 0.18, 0.05)],
    lavender: [part(sph, m('lavB', 0x4a6a4a), 0, 0.1, 0, 0.17, 0.12, 0.17), part(cone, m('lav', 0x9a70d0, { map: null }), 0, 0.3, 0, 0.13, 0.3, 0.13)],
    tomato: [part(cy, m('stake', 0x8a6a40, { map: null }), 0, 0.35, 0, 0.015, 0.7, 0.015), part(sph, m('tbush', 0x3e7a2a), 0, 0.35, 0, 0.17, 0.3, 0.17), part(sph, m('tom', 0xe03020, { map: null, roughness: 0.4 }), 0.12, 0.3, 0.08, 0.05, 0.05, 0.05), part(sph, m('tom', 0xe03020), -0.08, 0.45, 0.12, 0.05, 0.05, 0.05), part(sph, m('tom', 0xe03020), 0.02, 0.2, -0.14, 0.05, 0.05, 0.05)],
    sunflower: [part(cy, m('sfS', 0x5a8a30), 0, 0.5, 0, 0.03, 1.0, 0.03), part(cy, m('sfP', 0xf0c020, { map: null, emissive: 0x302000 }), 0, 1.02, 0.05, 0.16, 0.03, 0.16, 1.2), part(cy, m('sfC', 0x4a2a10, { map: null }), 0, 1.03, 0.07, 0.08, 0.04, 0.08, 1.2), part(sph, m('sfL', 0x4a7a2a), 0, 0.5, 0, 0.14, 0.05, 0.1)],
    carrot: [part(cone, m('carT', 0x6aaa3a), 0, 0.12, 0, 0.09, 0.24, 0.09), part(sph, m('carO', 0xe86a1a, { map: null }), 0, 0.02, 0, 0.05, 0.03, 0.05)],
    berry: [part(sph, m('bb', 0x2e5a2a), 0, 0.2, 0, 0.22, 0.2, 0.22), part(sph, m('bbr', 0x3040a0, { map: null }), 0.12, 0.25, 0.12, 0.04, 0.04, 0.04), part(sph, m('bbr', 0x3040a0), -0.14, 0.2, 0.06, 0.04, 0.04, 0.04), part(sph, m('bbr', 0x3040a0), 0.02, 0.36, -0.1, 0.04, 0.04, 0.04)],
  };
  return CT;
}
export class Crops {
  constructor() { this.list = {}; }
  add(type, x, y, z, s = 1, ry = 0) { (this.list[type] ||= []).push(new THREE.Matrix4().compose(new THREE.Vector3(x, y, z), new THREE.Quaternion().setFromAxisAngle(new THREE.Vector3(0, 1, 0), ry), new THREE.Vector3(s, s, s))); }
  build(parent) {
    const ct = cropTypes(); const tmp = new THREE.Matrix4();
    for (const [type, mats] of Object.entries(this.list)) for (const [geo, m, pm] of ct[type]) {
      const im = new THREE.InstancedMesh(geo, m, mats.length);
      mats.forEach((M_, i) => { tmp.multiplyMatrices(M_, pm); im.setMatrixAt(i, tmp); });
      im.castShadow = true; im.receiveShadow = true; parent.add(im);
    }
  }
}
// polar field sector (angles in world: x=cos a, z=sin a)
export function fieldSector(parent, crops, type, rIn, rOut, a0, a1, y, { rowGap = 0.42, spacing = 0.38, soil = true, scale = 1 } = {}) {
  if (soil) {
    const geo = new THREE.RingGeometry(rIn, rOut, 64, 1, -a1, a1 - a0);
    const pos = geo.attributes.position, uv = geo.attributes.uv;
    for (let i = 0; i < pos.count; i++) { const x = pos.getX(i), yy = pos.getY(i); uv.setXY(i, Math.atan2(yy, x) * (rIn + rOut) * 0.5 * 0.5, Math.hypot(x, yy) * 1.2); }
    const me = new THREE.Mesh(geo, WM.soil()); me.rotation.x = -Math.PI / 2; me.position.y = y + 0.015; me.receiveShadow = true; parent.add(me);
    // low timber edging
  }
  for (let r = rIn + rowGap * 0.6; r < rOut - rowGap * 0.3; r += rowGap) {
    const da = spacing / r;
    for (let a = a0 + da * 0.6; a < a1 - da * 0.4; a += da) {
      if (rand() < 0.04) continue;
      crops.add(type, Math.cos(a) * r + rr(-0.03, 0.03), y, Math.sin(a) * r + rr(-0.03, 0.03), scale * rr(0.85, 1.15), rand() * 6);
    }
  }
}

// ---------- ice ----------
export const IceT = {
  snow: () => ctex('isnow', 256, 256, (g, w, h) => {
    noisePx(g, w, h, [188, 198, 214], 44, 0.03);
    for (let i = 0; i < 500; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '255,255,255' : '150,170,200'},${rr(0.2, 0.6)})`; g.fillRect(rand() * w, rand() * h, rr(1, 2), rr(1, 2)); }
    for (let i = 0; i < 40; i++) { g.strokeStyle = 'rgba(130,150,190,0.3)'; g.lineWidth = rr(2, 4); const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(10, 40), y + rr(-3, 3)); g.stroke(); }
  }, [8, 8]),
  // igloo snow blocks: staggered courses
  igloo: () => ctex('iglooBlocks', 512, 256, (g, w, h) => {
    noisePx(g, w, h, [200, 214, 232], 26, 0.05);
    const rows = 7; const rh = h / rows;
    for (let r = 0; r < rows; r++) {
      const n = Math.max(6, Math.round(16 * Math.cos((r / rows) * 1.3))); const bw = w / n; const off = (r % 2) * bw / 2;
      g.fillStyle = 'rgba(90,120,170,0.55)'; g.fillRect(0, r * rh, w, 3);
      for (let i = 0; i <= n; i++) { g.fillRect(off + i * bw, r * rh, 3, rh); }
      for (let i = 0; i < n; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.05, 0.25)})`; g.fillRect(off + i * bw + 4, r * rh + 4, bw - 8, 5); g.fillStyle = `rgba(120,150,200,${rr(0.05, 0.2)})`; g.fillRect(off + i * bw + 4, r * rh + rh - 9, bw - 8, 5); }
    }
  }),
  lake: () => ctex('ilake', 512, 512, (g, w, h) => {
    noisePx(g, w, h, [70, 140, 210], 60, 0.012, 6);
    for (let i = 0; i < 40; i++) { g.strokeStyle = `rgba(230,245,255,${rr(0.08, 0.25)})`; g.lineWidth = rr(0.6, 1.8); let x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); for (let j = 0; j < 6; j++) { x += rr(-30, 30); y += rr(-30, 30); g.lineTo(x, y); } g.stroke(); }
    for (let i = 0; i < 300; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.2, 0.6)})`; g.beginPath(); g.arc(rand() * w, rand() * h, rr(0.5, 2), 0, 7); g.fill(); }
    for (let i = 0; i < 25; i++) { const x = rand() * w, y = rand() * h, r = rr(20, 60); const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, 'rgba(230,240,255,0.35)'); gr.addColorStop(1, 'rgba(230,240,255,0)'); g.fillStyle = gr; g.fillRect(x - r, y - r, r * 2, r * 2); }
  }),
};
export function igloo({ r = 2.2, doorAngle = 0, glow = 1.0 } = {}) {
  const g = new THREE.Group();
  const bm = L.mat('iglooM', { map: IceT.igloo(), bumpMap: IceT.igloo(), bumpScale: 1.5, roughness: 0.75, color: 0xf4f8ff, emissive: 0x203040, emissiveIntensity: 0.15 });
  const dome = new THREE.Mesh(new THREE.SphereGeometry(r, 40, 18, 0, Math.PI * 2, 0, Math.PI / 2), bm); g.add(dome);
  g.add(cyl(r + 0.12, r + 0.25, 0.25, L.mat('isnowM', { map: IceT.snow(), roughness: 0.9, color: 0xdce4f0 }), 40, 0, 0.1, 0));
  // entrance tunnel (half cylinder) toward +z (rotated by doorAngle)
  const ent = new THREE.Group(); ent.rotation.y = doorAngle; g.add(ent);
  const tl = 1.4, tr = 0.85;
  const tun = new THREE.Mesh(new THREE.CylinderGeometry(tr, tr, tl, 24, 1, true, -Math.PI / 2, Math.PI), L.mat('iglooT', { map: IceT.igloo(), roughness: 0.75, color: 0x8ea8c8, side: THREE.DoubleSide }));
  tun.rotation.x = -Math.PI / 2; tun.position.set(0, 0, r * 0.92 + tl / 2 - 0.3); ent.add(tun);
  // arch rim of blocks
  for (let i = 0; i <= 8; i++) { const a = i / 8 * Math.PI; const b = box(0.32, 0.3, 0.3, L.mat('iceBlockW', { color: 0xa8d0f8, roughness: 0.3, emissive: 0x2050a0, emissiveIntensity: 0.3 }), Math.cos(a) * (tr + 0.05), Math.sin(a) * (tr + 0.05), r * 0.92 + tl - 0.3); b.rotation.z = a; ent.add(b); }
  { const rim = new THREE.Mesh(new THREE.TorusGeometry(tr + 0.2, 0.09, 8, 20, Math.PI), L.mat('tunRim', { color: 0x4a6080, roughness: 0.6 })); rim.position.set(0, 0, r * 0.92 + tl - 0.12); ent.add(rim); }
  { const sh = new THREE.Mesh(new THREE.TorusGeometry(r + 0.02, 0.06, 6, 24, Math.PI / 4), L.mat('tunRim', {})); sh.rotation.x = -Math.PI / 2; sh.rotation.z = Math.PI / 2 - Math.PI / 8; sh.position.y = 0.05; ent.add(sh); }
  // warm glowing doorway + curtain
  const doorGlow = new THREE.Mesh(new THREE.CircleGeometry(tr - 0.08, 20, 0, Math.PI), L.mat('iglooDoor', { color: 0xffa040, emissive: 0xff8a30, emissiveIntensity: 1.4 * glow, side: THREE.DoubleSide }));
  doorGlow.position.set(0, 0.0, r * 0.92 + tl - 0.55); ent.add(doorGlow);
  const cur = new THREE.Mesh(new THREE.PlaneGeometry(0.5, 0.7), L.mat('furCurtain', { color: 0x7a4a2a, roughness: 1, side: THREE.DoubleSide })); cur.position.set(-0.45, 0.4, r * 0.92 + tl - 0.5); cur.rotation.y = 0.3; ent.add(cur);
  // little lamp on a pole by the door
  ent.add(cyl(0.03, 0.04, 1.4, M.darkMetal(), 6, tr + 0.4, 0.7, r * 0.92 + tl - 0.2));
  ent.add(box(0.18, 0.22, 0.18, M.lampGlow(0xffc070), tr + 0.4, 1.45, r * 0.92 + tl - 0.2));
  // stove pipe with cap + small ice window
  g.add(cyl(0.1, 0.1, 1.0, M.darkMetal(), 10, -r * 0.35, r * 0.85 + 0.3, -r * 0.3));
  g.add(cyl(0.2, 0.12, 0.12, M.darkMetal(), 10, -r * 0.35, r * 0.85 + 0.85, -r * 0.3));
  for (const a of [doorAngle + 1.3, doorAngle - 1.4]) {
    const wx = Math.sin(a) * r * 0.86, wz = Math.cos(a) * r * 0.86;
    const w = new THREE.Mesh(new THREE.CircleGeometry(0.28, 16), L.mat('iglooWin', { color: 0xffc070, emissive: 0xffa040, emissiveIntensity: 1.2 * glow, side: THREE.DoubleSide }));
    w.position.set(wx, r * 0.5, wz); w.lookAt(wx * 2, r * 0.5 + 0.6, wz * 2); g.add(w);
  }
  // snow drift on top
  const cap = new THREE.Mesh(new THREE.SphereGeometry(r * 0.55, 20, 8, 0, 7, 0, 1.2), L.mat('isnowM', {})); cap.position.y = r * 0.72; cap.scale.y = 0.45; g.add(cap);
  return L.shadowAll(g);
}
