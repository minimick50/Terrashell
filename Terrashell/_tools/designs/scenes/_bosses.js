// Shared helpers for the "bosses" group (B20, D11-12, E-series)
import * as L from '../lib.js';
const { THREE, rr, rand, pick } = L;

export function ctex(w, h, draw, rep = [1, 1], srgb = true) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
function canvas(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
function toTex(c, rep = [1, 1], srgb = true) {
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
export function noisePx(g, w, h, base, amt, sc, oct = 5, off = 0) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc + off, y * sc + off * 0.7, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function blot(g, w, h, n, col, r0, r1) {
  for (let i = 0; i < n; i++) {
    const x = rand() * w, y = rand() * h, r = rr(r0, r1);
    const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, col); gr.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = gr; g.fillRect(x - r, y - r, r * 2, r * 2);
  }
}
// a random carved glyph inside a cell
export function glyph(g, x, y, s, k = Math.floor(rand() * 6), a0 = rr(0, 3), a1 = rr(3.5, 6.2)) {
  g.beginPath();
  if (k === 0) { g.arc(x + s / 2, y + s / 2, s * 0.35, a0, a1); g.moveTo(x + s / 2, y + s * 0.1); g.lineTo(x + s / 2, y + s * 0.9); }
  else if (k === 1) { g.moveTo(x + s * 0.2, y + s * 0.9); g.lineTo(x + s / 2, y + s * 0.1); g.lineTo(x + s * 0.8, y + s * 0.9); g.moveTo(x + s * 0.3, y + s * 0.6); g.lineTo(x + s * 0.7, y + s * 0.6); }
  else if (k === 2) { g.rect(x + s * 0.25, y + s * 0.25, s * 0.5, s * 0.5); g.moveTo(x + s / 2, y); g.lineTo(x + s / 2, y + s * 0.25); g.moveTo(x + s / 2, y + s * 0.75); g.lineTo(x + s / 2, y + s); }
  else if (k === 3) { g.moveTo(x + s * 0.2, y + s * 0.2); g.lineTo(x + s * 0.8, y + s * 0.2); g.lineTo(x + s * 0.2, y + s * 0.8); g.lineTo(x + s * 0.8, y + s * 0.8); }
  else if (k === 4) { g.arc(x + s / 2, y + s * 0.35, s * 0.2, 0, 6.3); g.moveTo(x + s * 0.2, y + s * 0.85); g.lineTo(x + s * 0.8, y + s * 0.85); g.moveTo(x + s / 2, y + s * 0.55); g.lineTo(x + s / 2, y + s * 0.85); }
  else { g.moveTo(x + s * 0.15, y + s / 2); g.lineTo(x + s * 0.85, y + s / 2); g.moveTo(x + s * 0.3, y + s * 0.2); g.lineTo(x + s * 0.3, y + s * 0.8); g.moveTo(x + s * 0.7, y + s * 0.2); g.lineTo(x + s * 0.7, y + s * 0.8); }
  g.stroke();
}

const cache = {};
// Ancient stone/ceramic plating: pale cold surface, panel seams, carved glyphs; emissive map lights some glyph bands
export function ancientMaps(key = 'a', base = [196, 204, 216], glyphDensity = 0.35) {
  if (cache['anc' + key]) return cache['anc' + key];
  const w = 512, h = 512; const c = canvas(w, h), e = canvas(w, h), b = canvas(w, h);
  const g = c.getContext('2d'), ge = e.getContext('2d'), gb = b.getContext('2d');
  noisePx(g, w, h, base, 46, 0.02, 6, key.length * 13);
  ge.fillStyle = '#000'; ge.fillRect(0, 0, w, h);
  gb.fillStyle = '#808080'; gb.fillRect(0, 0, w, h);
  // staggered plates
  const ph = 64;
  for (let y = 0; y < h; y += ph) {
    const off = (y / ph) % 2 ? 48 : 0;
    for (let x = -off; x < w; x += 96) {
      const t = rr(-12, 12);
      g.fillStyle = `rgba(${t > 0 ? '255,255,255' : '30,34,44'},${Math.abs(t) / 80})`; g.fillRect(x + 2, y + 2, 92, ph - 4);
      g.strokeStyle = 'rgba(30,34,48,0.75)'; g.lineWidth = 2.5; g.strokeRect(x + 1, y + 1, 94, ph - 2);
      g.strokeStyle = 'rgba(255,255,255,0.35)'; g.lineWidth = 1; g.beginPath(); g.moveTo(x + 3, y + ph - 3); g.lineTo(x + 3, y + 3); g.lineTo(x + 93, y + 3); g.stroke();
      gb.strokeStyle = '#202020'; gb.lineWidth = 3; gb.strokeRect(x + 1, y + 1, 94, ph - 2);
    }
  }
  // glyph bands
  for (let y = 0; y < h; y += ph) {
    if (rand() > glyphDensity) continue;
    const lit = rand() < 0.6;
    for (let x = 8; x < w - 20; x += 22) {
      const k = Math.floor(rand() * 6), a0 = rr(0, 3), a1 = rr(3.5, 6.2);
      g.strokeStyle = 'rgba(40,44,60,0.8)'; g.lineWidth = 2; glyph(g, x, y + 22, 18, k, a0, a1);
      gb.strokeStyle = '#303030'; gb.lineWidth = 2; glyph(gb, x, y + 22, 18, k, a0, a1);
      if (lit) { ge.strokeStyle = 'rgba(255,255,255,0.95)'; ge.lineWidth = 2.2; glyph(ge, x, y + 22, 18, k, a0, a1); }
    }
  }
  // wear, cracks, frost
  blot(g, w, h, 30, 'rgba(40,46,70,0.22)', 10, 50);
  blot(g, w, h, 20, 'rgba(255,255,255,0.18)', 10, 40);
  for (let i = 0; i < 22; i++) { g.strokeStyle = `rgba(30,30,44,${rr(0.3, 0.6)})`; g.lineWidth = rr(0.6, 1.4); let x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); for (let j = 0; j < 5; j++) { x += rr(-16, 16); y += rr(-16, 16); g.lineTo(x, y); } g.stroke(); }
  return (cache['anc' + key] = { map: toTex(c), emissiveMap: toTex(e), bumpMap: toTex(b, [1, 1], false) });
}
export function ancientMat(key = 'a', { tint = 0xffffff, glow = 0x9fd0ff, gi = 1.4, rep = [1, 1], base, density, rough = 0.55, metal = 0.25 } = {}) {
  const k = `ancM${key}${tint}${glow}${gi}${rep}`;
  if (cache[k]) return cache[k];
  const mp = ancientMaps(key, base, density);
  const m = new THREE.MeshStandardMaterial({ map: mp.map.clone(), emissiveMap: mp.emissiveMap.clone(), bumpMap: mp.bumpMap.clone(), bumpScale: 1.2, color: tint, emissive: glow, emissiveIntensity: gi, roughness: rough, metalness: metal });
  for (const t of [m.map, m.emissiveMap, m.bumpMap]) { t.repeat.set(...rep); t.needsUpdate = true; }
  return (cache[k] = m);
}

// Bone: ivory with pores, growth lines, cracks
export function boneMat(key = 'b', { tint = 0xffffff, rep = [1, 1], base = [222, 208, 184] } = {}) {
  const k = 'bone' + key + rep + tint;
  if (cache[k]) return cache[k];
  const w = 256, h = 256; const c = canvas(w, h), b = canvas(w, h);
  const g = c.getContext('2d'), gb = b.getContext('2d');
  noisePx(g, w, h, base, 50, 0.03, 6, 7);
  noisePx(gb, w, h, [128, 128, 128], 90, 0.08, 4, 3);
  for (let y = 0; y < h; y += rr(4, 12)) { g.fillStyle = `rgba(120,96,70,${rr(0.05, 0.18)})`; g.fillRect(0, y, w, rr(1, 2)); }
  for (let i = 0; i < 260; i++) { const x = rand() * w, y = rand() * h; g.fillStyle = 'rgba(80,60,44,0.5)'; g.fillRect(x, y, 1.5, 1.5); gb.fillStyle = '#000'; gb.fillRect(x, y, 2, 2); }
  for (let i = 0; i < 14; i++) { g.strokeStyle = 'rgba(60,40,30,0.55)'; gb.strokeStyle = '#000'; g.lineWidth = gb.lineWidth = rr(0.6, 1.5); let x = rand() * w, y = rand() * h; g.beginPath(); gb.beginPath(); g.moveTo(x, y); gb.moveTo(x, y); for (let j = 0; j < 6; j++) { x += rr(-14, 14); y += rr(-14, 14); g.lineTo(x, y); gb.lineTo(x, y); } g.stroke(); gb.stroke(); }
  blot(g, w, h, 18, 'rgba(90,60,40,0.25)', 8, 40);
  const m = new THREE.MeshStandardMaterial({ map: toTex(c, rep), bumpMap: toTex(b, rep, false), bumpScale: 1.5, color: tint, roughness: 0.72, metalness: 0.05 });
  return (cache[k] = m);
}

// Dominion armour: black plates, red slits and warning marks
export function domMaps(key = 'd', slits = 0.4) {
  if (cache['dom' + key]) return cache['dom' + key];
  const w = 512, h = 512; const c = canvas(w, h), e = canvas(w, h), b = canvas(w, h);
  const g = c.getContext('2d'), ge = e.getContext('2d'), gb = b.getContext('2d');
  noisePx(g, w, h, [40, 36, 38], 26, 0.03, 5, key.length * 5);
  ge.fillStyle = '#000'; ge.fillRect(0, 0, w, h); gb.fillStyle = '#808080'; gb.fillRect(0, 0, w, h);
  const cells = [];
  function split(x, y, cw, ch, d) {
    if (d > 3 || (d > 1 && rand() < 0.3)) { cells.push([x, y, cw, ch]); return; }
    if (cw > ch) { const s = cw * rr(0.35, 0.65); split(x, y, s, ch, d + 1); split(x + s, y, cw - s, ch, d + 1); }
    else { const s = ch * rr(0.35, 0.65); split(x, y, cw, s, d + 1); split(x, y + s, cw, ch - s, d + 1); }
  }
  split(0, 0, w, h, 0);
  for (const [x, y, cw, ch] of cells) {
    const t = rr(-14, 10);
    g.fillStyle = `rgba(${t > 0 ? '120,110,110' : '0,0,0'},${Math.abs(t) / 50})`; g.fillRect(x + 2, y + 2, cw - 4, ch - 4);
    g.strokeStyle = 'rgba(0,0,0,0.85)'; g.lineWidth = 3; g.strokeRect(x + 1, y + 1, cw - 2, ch - 2);
    g.strokeStyle = 'rgba(150,130,130,0.25)'; g.lineWidth = 1; g.strokeRect(x + 4, y + 4, cw - 8, ch - 8);
    gb.strokeStyle = '#101010'; gb.lineWidth = 4; gb.strokeRect(x + 1, y + 1, cw - 2, ch - 2);
    g.fillStyle = 'rgba(170,150,140,0.5)';
    for (const [rx, ry] of [[x + 7, y + 7], [x + cw - 7, y + 7], [x + 7, y + ch - 7], [x + cw - 7, y + ch - 7]]) { g.beginPath(); g.arc(rx, ry, 2, 0, 7); g.fill(); }
    if (rand() < slits && cw > 40) {
      const sy = y + ch * rr(0.3, 0.7), sw = cw * rr(0.3, 0.7), sx = x + (cw - sw) / 2;
      g.fillStyle = '#ff5a44'; g.fillRect(sx, sy, sw, 4); ge.fillStyle = '#fff'; ge.fillRect(sx, sy, sw, 4);
    }
    if (rand() < 0.08 && cw > 50 && ch > 30) { // red chevron warning
      for (let i = 0; i < 4; i++) { g.fillStyle = 'rgba(160,30,20,0.8)'; g.beginPath(); const xx = x + 10 + i * 12; g.moveTo(xx, y + 10); g.lineTo(xx + 6, y + 10); g.lineTo(xx + 12, y + 18); g.lineTo(xx + 6, y + 26); g.lineTo(xx, y + 26); g.lineTo(xx + 6, y + 18); g.fill(); }
    }
  }
  blot(g, w, h, 25, 'rgba(90,20,10,0.18)', 8, 40);
  blot(g, w, h, 20, 'rgba(0,0,0,0.35)', 10, 40);
  for (let i = 0; i < 80; i++) { g.fillStyle = `rgba(200,180,170,${rr(0.05, 0.2)})`; g.fillRect(rand() * w, rand() * h, rr(2, 12), 1); }
  return (cache['dom' + key] = { map: toTex(c), emissiveMap: toTex(e), bumpMap: toTex(b, [1, 1], false) });
}
export function domMat(key = 'd', { rep = [1, 1], tint = 0xffffff, gi = 2.2, slits, rough = 0.5, metal = 0.6 } = {}) {
  const k = `domM${key}${rep}${tint}${gi}`;
  if (cache[k]) return cache[k];
  const mp = domMaps(key, slits);
  const m = new THREE.MeshStandardMaterial({ map: mp.map.clone(), emissiveMap: mp.emissiveMap.clone(), bumpMap: mp.bumpMap.clone(), bumpScale: 1, color: tint, emissive: 0xff5a44, emissiveIntensity: gi, roughness: rough, metalness: metal });
  for (const t of [m.map, m.emissiveMap, m.bumpMap]) { t.repeat.set(...rep); t.needsUpdate = true; }
  return (cache[k] = m);
}
// Dominion facade: black wall with narrow red slit windows (map + emissive)
export function domFacade(cols, rows, key = '', lit = 0.6) {
  const k = `domfac${cols}x${rows}${key}`;
  if (cache[k]) return cache[k];
  const w = cols * 32, h = rows * 40; const c = canvas(w, h), e = canvas(w, h);
  const g = c.getContext('2d'), ge = e.getContext('2d');
  noisePx(g, w, h, [38, 34, 36], 26, 0.05, 4, cols + rows);
  ge.fillStyle = '#000'; ge.fillRect(0, 0, w, h);
  for (let y = 0; y < h; y += 40) { g.fillStyle = 'rgba(0,0,0,0.6)'; g.fillRect(0, y, w, 3); g.fillStyle = 'rgba(140,120,120,0.25)'; g.fillRect(0, y + 3, w, 1); }
  for (let x = 0; x < w; x += 32) { g.fillStyle = 'rgba(0,0,0,0.35)'; g.fillRect(x, 0, 2, h); }
  for (let r = 0; r < rows; r++) for (let cc = 0; cc < cols; cc++) {
    const x = cc * 32 + 12, y = r * 40 + 8;
    g.fillStyle = '#0a0808'; g.fillRect(x - 2, y - 2, 10, 28);
    if (rand() < lit) {
      const col = `rgb(255,${Math.floor(rr(60, 100))},${Math.floor(rr(40, 70))})`;
      g.fillStyle = col; g.fillRect(x, y, 6, 24); ge.fillStyle = col; ge.fillRect(x, y, 6, 24);
      // pointed arch top
      g.beginPath(); g.moveTo(x, y); g.lineTo(x + 3, y - 4); g.lineTo(x + 6, y); g.fill(); ge.beginPath(); ge.moveTo(x, y); ge.lineTo(x + 3, y - 4); ge.lineTo(x + 6, y); ge.fill();
    }
  }
  blot(g, w, h, 8, 'rgba(0,0,0,0.3)', 6, 20);
  const t1 = toTex(c), t2 = toTex(e);
  return (cache[k] = { map: t1, emissiveMap: t2 });
}

// Warm stone (for the Cathedral)
export function stoneMat(key = 's', { base = [150, 136, 118], rep = [1, 1], block = [48, 24], tint = 0xffffff } = {}) {
  const k = 'stone' + key + rep;
  if (cache[k]) return cache[k];
  const w = 256, h = 256; const c = canvas(w, h), b = canvas(w, h);
  const g = c.getContext('2d'), gb = b.getContext('2d');
  noisePx(g, w, h, base, 50, 0.04, 5, key.length * 3);
  gb.fillStyle = '#909090'; gb.fillRect(0, 0, w, h);
  const [bw, bh] = block;
  for (let y = 0; y < h; y += bh) {
    const off = (y / bh) % 2 ? bw / 2 : 0;
    for (let x = -off; x < w; x += bw) {
      const t = rr(-18, 14); g.fillStyle = `rgba(${t > 0 ? '255,240,220' : '20,14,10'},${Math.abs(t) / 90})`; g.fillRect(x + 1, y + 1, bw - 2, bh - 2);
      g.strokeStyle = 'rgba(30,22,16,0.7)'; g.lineWidth = 2; g.strokeRect(x, y, bw, bh);
      gb.strokeStyle = '#202020'; gb.lineWidth = 3; gb.strokeRect(x, y, bw, bh);
    }
  }
  blot(g, w, h, 30, 'rgba(30,24,18,0.3)', 6, 30);
  blot(g, w, h, 12, 'rgba(70,90,60,0.18)', 6, 26);
  for (let i = 0; i < 300; i++) { g.fillStyle = `rgba(20,14,10,${rr(0.1, 0.4)})`; g.fillRect(rand() * w, rand() * h, 1.5, 1.5); }
  const m = new THREE.MeshStandardMaterial({ map: toTex(c, rep), bumpMap: toTex(b, rep, false), bumpScale: 1.2, color: tint, roughness: 0.9 });
  return (cache[k] = m);
}

export function glowMat(color, intensity = 2.5) {
  const k = 'glow' + color + intensity;
  return cache[k] || (cache[k] = new THREE.MeshStandardMaterial({ color, emissive: color, emissiveIntensity: intensity, roughness: 0.4 }));
}
export function basicGlow(color, opacity = 1) {
  const k = 'bg' + color + opacity;
  return cache[k] || (cache[k] = new THREE.MeshBasicMaterial({ color, transparent: opacity < 1, opacity, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
}
export function halo(color, size, opacity = 0.7) {
  const m = new THREE.SpriteMaterial({ map: L.tex.glowRamp(), color, transparent: true, opacity, blending: THREE.AdditiveBlending, depthWrite: false });
  const s = new THREE.Sprite(m); s.scale.set(size, size, 1); return s;
}
// radial gradient disc texture (for portal surfaces)
export function radialTex(stops, key) {
  const k = 'rad' + key; if (cache[k]) return cache[k];
  const t = ctex(256, 256, (g, w, h) => { const gr = g.createRadialGradient(128, 128, 0, 128, 128, 128); for (const [p, c] of stops) gr.addColorStop(p, c); g.fillStyle = gr; g.fillRect(0, 0, w, h); });
  return (cache[k] = t);
}

export function mesh(geo, m, x = 0, y = 0, z = 0) { const me = new THREE.Mesh(geo, m); me.position.set(x, y, z); return me; }
export function lathe(pts, m, seg = 48) { return new THREE.Mesh(new THREE.LatheGeometry(pts.map(([r, y]) => new THREE.Vector2(r, y)), seg), m); }
export function tube(points, r, m, seg = 48, rseg = 10) {
  const c = new THREE.CatmullRomCurve3(points.map(p => p.isVector3 ? p : new THREE.Vector3(...p)));
  return new THREE.Mesh(new THREE.TubeGeometry(c, seg, r, rseg, false), m);
}
// tapering tube (horn / spike / rib)
export function taperTube(points, r0, r1, m, seg = 40, rseg = 10) {
  const c = new THREE.CatmullRomCurve3(points.map(p => p.isVector3 ? p : new THREE.Vector3(...p)));
  const geo = new THREE.TubeGeometry(c, seg, 1, rseg, false);
  const pos = geo.attributes.position; const n = new THREE.Vector3();
  for (let i = 0; i <= seg; i++) {
    const t = i / seg, r = r0 + (r1 - r0) * t, ctr = c.getPointAt(t);
    for (let j = 0; j <= rseg; j++) {
      const idx = i * (rseg + 1) + j;
      n.set(pos.getX(idx), pos.getY(idx), pos.getZ(idx)).sub(ctr).multiplyScalar(r).add(ctr);
      pos.setXYZ(idx, n.x, n.y, n.z);
    }
  }
  geo.computeVertexNormals();
  return new THREE.Mesh(geo, m);
}
export function ring(r, tubeR, m, seg = 96, rseg = 12, arc = Math.PI * 2) { return new THREE.Mesh(new THREE.TorusGeometry(r, tubeR, rseg, seg, arc), m); }
export function rivetRing(group, r, y, n, size, m) {
  const geo = new THREE.SphereGeometry(size, 6, 4);
  for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; group.add(mesh(geo, m, Math.cos(a) * r, y, Math.sin(a) * r)); }
}
// small greebles scattered on a rectangle in a plane (local xz, facing +y)
export function greebles(n, w, d, m, maxH = 0.3, s = 1) {
  const g = new THREE.Group();
  for (let i = 0; i < n; i++) {
    const t = rand();
    if (t < 0.6) g.add(L.box(rr(0.1, 0.5) * s, rr(0.05, maxH), rr(0.1, 0.5) * s, m, rr(-w / 2, w / 2), 0, rr(-d / 2, d / 2)));
    else g.add(L.cyl(rr(0.04, 0.14) * s, rr(0.04, 0.14) * s, rr(0.05, maxH), m, 8, rr(-w / 2, w / 2), 0, rr(-d / 2, d / 2)));
  }
  return g;
}
// faint starfield shell
export function stars(scene, n = 600, R = 600) {
  const geo = new THREE.BufferGeometry(); const p = [];
  for (let i = 0; i < n; i++) { const u = rand() * 2 - 1, a = rand() * 6.283; const s = Math.sqrt(1 - u * u); p.push(Math.cos(a) * s * R, u * R, Math.sin(a) * s * R); }
  geo.setAttribute('position', new THREE.Float32BufferAttribute(p, 3));
  scene.add(new THREE.Points(geo, new THREE.PointsMaterial({ color: 0x8890a8, size: 1.2, sizeAttenuation: false, transparent: true, opacity: 0.55 })));
}
// standard stage
export function stage({ exposure = 0.8, bloom = [0.5, 0.45, 0.85], key = 1.6, warm = 0xfff0e0, fill = 0x88aaff, fillI = 0.5, amb = 0.15, size = 40, fov = 30, starN = 500 } = {}) {
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
  const S = L.setup({ width: W, height: H, fov, exposure, bloom, bg: 0x05060a });
  const sun = L.lights(S.scene, { key, warm, fill, fillI, size, amb });
  if (starN) stars(S.scene, starN);
  S.sun = sun;
  return S;
}
// point camera from direction dir (toward object) at distance fitting the bounding sphere
export function frame(camera, obj, dir = [-0.55, 0.45, 1], margin = 1.12, shift = [0, 0, 0]) {
  const box = new THREE.Box3().setFromObject(obj); const sph = box.getBoundingSphere(new THREE.Sphere());
  const d = new THREE.Vector3(...dir).normalize();
  const dist = sph.radius * margin / Math.sin(THREE.MathUtils.degToRad(camera.fov / 2));
  const c = sph.center.clone().add(new THREE.Vector3(...shift));
  camera.position.copy(c).addScaledVector(d, dist); camera.lookAt(c);
  camera.near = dist / 50; camera.far = dist * 10; camera.updateProjectionMatrix();
  return { center: c, radius: sph.radius, dist };
}
// player ship (small brass skiff) for scale
export function playerShip(s = 1) {
  const g = new THREE.Group();
  const hull = lathe([[0, -1.4], [0.35, -1.2], [0.5, -0.4], [0.45, 0.6], [0.2, 1.3], [0, 1.5]], L.M.brass(), 16); hull.rotation.x = Math.PI / 2; g.add(hull);
  g.add(L.box(2.0, 0.08, 0.6, L.mat('cream', { color: 0xe8dcc0, roughness: 0.6 }), 0, 0, -0.3));
  for (const x of [-0.9, 0.9]) { const e = L.cyl(0.14, 0.18, 0.7, L.M.copper(), 10, x, 0, -0.4); e.rotation.x = Math.PI / 2; g.add(e); g.add(mesh(new THREE.SphereGeometry(0.12, 8, 6), glowMat(0x8fc8e8, 3), x, 0, -0.78)); }
  g.add(mesh(new THREE.SphereGeometry(0.22, 12, 8), L.mat('canopy', { color: 0x8fc8e8, emissive: 0x8fc8e8, emissiveIntensity: 0.6, roughness: 0.1, metalness: 0.5 }), 0, 0.25, 0.5));
  g.add(mesh(new THREE.SphereGeometry(0.2, 8, 6), glowMat(0x8fc8e8, 4), 0, 0, -1.45));
  g.scale.setScalar(s);
  return L.shadowAll(g);
}
export { L, THREE };

// lumpy asteroid rock
export function rock(r, m, detail = 3, seedOff = 0, squash = [1, 1, 1]) {
  const geo = new THREE.IcosahedronGeometry(r, detail);
  const p = geo.attributes.position; const v = new THREE.Vector3();
  for (let i = 0; i < p.count; i++) {
    v.fromBufferAttribute(p, i); const n = v.clone().normalize();
    const k = L.noise3(n.x * 2 + seedOff, n.y * 2, n.z * 2) - 0.5;
    const k2 = L.noise3(n.x * 6, n.y * 6 + seedOff, n.z * 6) - 0.5;
    v.multiplyScalar(1 + k * 0.7 + k2 * 0.2); v.x *= squash[0]; v.y *= squash[1]; v.z *= squash[2];
    p.setXYZ(i, v.x, v.y, v.z);
  }
  geo.computeVertexNormals();
  const me = new THREE.Mesh(geo, m); me.castShadow = me.receiveShadow = true; return me;
}
export function coldRockMat() {
  return L.mat('coldRock', { map: L.tex.rock([2, 2]), bumpMap: L.tex.rock([2, 2]), bumpScale: 3, color: 0x7a7c88, roughness: 0.95 });
}

// ---------- the Hush: ancient hunter ships (pale plated carapace, violet eye, blue drive) ----------
export const VIOLET = 0xc79bff, ICE = 0x9fd8ff;
const cyl = L.cyl, box = L.box;
export function hushShip({ big = false } = {}) {
  const g = new THREE.Group();
  const plate = ancientMat('hush', { glow: ICE, gi: 1.6, rep: [1, 1], tint: 0xc4ccdc });
  const plateB = ancientMat('hushB', { glow: ICE, gi: 1.2, rep: [1, 1], tint: 0x8c94aa, base: [170, 176, 190] }); plateB.side = THREE.DoubleSide;
  const plate2 = ancientMat('hush2', { glow: VIOLET, gi: 1.4, rep: [2, 1], base: [150, 156, 172], tint: 0x9098b0 }); plate2.side = THREE.DoubleSide;
  const dark = L.mat('hushDark', { map: L.tex.metal([1, 1], [40, 44, 56]), roughness: 0.4, metalness: 0.8 });
  const eyeM = glowMat(VIOLET, 4), driveM = glowMat(ICE, 4);
  const len = 6;
  // core hull (forward = +z)
  const core = lathe([[0, -3.2], [0.6, -3.0], [1.0, -2.0], [1.15, -0.5], [1.05, 1.0], [0.75, 2.2], [0.35, 3.0], [0, 3.3]], dark, 20);
  core.rotation.x = Math.PI / 2; core.scale.set(1, 1, 0.65); g.add(core);
  // segmented carapace plates, overlapping like a pill-bug
  const nPl = big ? 9 : 6;
  for (let i = 0; i < nPl; i++) {
    const t = i / (nPl - 1), z = 2.4 - t * 5.0;
    const r = 1.05 + Math.sin(t * Math.PI) * 0.55;
    const geo = new THREE.CylinderGeometry(r, r * 0.94, len / nPl * 1.35, 24, 1, true, -Math.PI * 0.62, Math.PI * 1.24);
    const pl = new THREE.Mesh(geo, i % 2 ? plateB : plate); plate.side = THREE.DoubleSide;
    pl.rotation.x = -Math.PI / 2 + 0.1; pl.position.set(0, 0.12, z); pl.scale.set(1, 1, 0.72); g.add(pl);
    // ridge with glowing seam
    g.add(L.box(0.18, 0.16, len / nPl * 1.1, plate2, 0, r * 0.72 + 0.12, z));
    g.add(L.box(0.05, 0.05, len / nPl * 1.0, glowMat(ICE, 2.5), 0, r * 0.72 + 0.22, z));
    // edge studs
    for (const s of [-1, 1]) g.add(mesh(new THREE.SphereGeometry(0.07, 6, 4), dark, s * r * 0.9, -0.2, z));
  }
  // head: brow plate + violet eye + forward mandibles
  const head = new THREE.Group(); head.position.z = 3.0; g.add(head);
  const brow = new THREE.Mesh(new THREE.SphereGeometry(0.9, 20, 12, 0, Math.PI * 2, 0, Math.PI / 2), plate); brow.scale.set(1.1, 0.55, 1.2); brow.position.y = 0.1; head.add(brow);
  head.add(mesh(new THREE.SphereGeometry(0.34, 16, 12), eyeM, 0, -0.08, 0.75));
  head.add(ring(0.38, 0.06, dark, 24, 6)); head.children.at(-1).position.set(0, -0.08, 0.72);
  for (const s of [-1, 1]) {
    head.add(taperTube([[s * 0.55, -0.2, 0.2], [s * 1.1, -0.25, 1.2], [s * 0.9, -0.3, 2.4], [s * 0.35, -0.3, 3.0]], 0.22, 0.02, plate2, 30, 8));
    head.add(taperTube([[s * 0.55, -0.12, 0.3], [s * 1.05, -0.12, 1.25], [s * 0.85, -0.18, 2.3]], 0.05, 0.01, glowMat(VIOLET, 2.5), 20, 5));
    head.add(mesh(new THREE.SphereGeometry(0.11, 8, 6), eyeM, s * 0.55, 0.12, 0.6));
  }
  // folded blade-wings (two pairs), glyph glowing edges
  for (const s of [-1, 1]) for (const [z, sz, ang] of [[0.8, 1.0, 0.5], [-1.4, 0.8, 0.7]]) {
    const sh = new THREE.Shape(); sh.moveTo(0, 0); sh.lineTo(3.0 * sz, -1.4 * sz); sh.lineTo(3.4 * sz, -2.3 * sz); sh.lineTo(1.0 * sz, -1.6 * sz); sh.lineTo(0, -1.0 * sz); sh.closePath();
    const wg = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.08, bevelEnabled: true, bevelSize: 0.03, bevelThickness: 0.03, bevelSegments: 1 }), plate2);
    wg.rotation.set(Math.PI / 2, 0, 0); const holder = new THREE.Group(); holder.add(wg);
    holder.position.set(s * 0.9, -0.05, z); holder.rotation.set(0, 0, s * -0.22); holder.scale.x = s;
    holder.rotation.y = s * (ang - 0.5) * -0.6; g.add(holder);
    const edge = new THREE.Mesh(new THREE.BoxGeometry(3.2 * sz, 0.05, 0.05), glowMat(VIOLET, 2.2)); edge.position.set(1.5 * sz, 0.02, -0.7 * sz); edge.rotation.y = 0.44; holder.add(edge);
    for (let k = 0; k < 4; k++) holder.add(L.box(0.25, 0.12, 0.25, dark, 0.5 + k * 0.6 * sz, -0.1, -(0.5 + k * 0.3 * sz)));
  }
  // belly keel with violet core lens and gun ports
  g.add(L.box(0.5, 0.5, 3.6, dark, 0, -0.75, 0.2));
  g.add(mesh(new THREE.SphereGeometry(0.42, 16, 10), eyeM, 0, -0.95, 0.2));
  g.add(ring(0.46, 0.07, plate2, 24, 6)); g.children.at(-1).rotation.x = Math.PI / 2; g.children.at(-1).position.set(0, -0.95, 0.2);
  // drive: tail ring + blue-white exhaust
  const tail = new THREE.Group(); tail.position.z = -3.2; g.add(tail);
  tail.add(ring(0.62, 0.16, plate2, 32, 8));
  tail.add(cyl(0.55, 0.62, 0.5, dark, 20, 0, 0, 0.1)); tail.children.at(-1).rotation.x = Math.PI / 2;
  tail.add(mesh(new THREE.CircleGeometry(0.5, 24), driveM, 0, 0, -0.18)); tail.children.at(-1).rotation.y = Math.PI;
  const h = halo(ICE, 3.2, 0.8); h.position.z = -0.5; tail.add(h);
  for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; tail.add(L.box(0.12, 0.12, 0.6, plate, Math.cos(a) * 0.75, Math.sin(a) * 0.75, 0.2)); }
  if (big) {
    // flagship extras: side pods, dorsal halo crest, lens battery, triple drive
    for (const s of [-1, 1]) {
      const pod = lathe([[0, -1.6], [0.45, -1.4], [0.55, 0], [0.4, 1.4], [0, 1.7]], plate, 16); pod.rotation.x = Math.PI / 2; pod.position.set(s * 2.2, -0.35, -0.6); g.add(pod);
      g.add(L.box(1.4, 0.2, 0.5, dark, s * 1.5, -0.35, -0.6));
      for (let k = 0; k < 5; k++) g.add(mesh(new THREE.SphereGeometry(0.1, 8, 6), eyeM, s * 2.72, -0.35, 0.6 - k * 0.5));
      const pt = halo(ICE, 1.8, 0.8); pt.position.set(s * 2.2, -0.35, -2.4); g.add(pt);
      g.add(mesh(new THREE.CircleGeometry(0.35, 16), driveM, s * 2.2, -0.35, -2.31)); g.children.at(-1).rotation.y = Math.PI;
    }
    const crest = ring(1.5, 0.09, plate2, 64, 8, Math.PI * 1.2); crest.position.set(0, 1.0, -0.8); crest.rotation.set(0, Math.PI / 2, Math.PI * -0.1); g.add(crest);
    const crestG = ring(1.5, 0.03, glowMat(VIOLET, 3), 64, 4, Math.PI * 1.2); crestG.position.set(0.1, 1.0, -0.8); crestG.rotation.copy(crest.rotation); g.add(crestG);
    for (let k = 0; k < 7; k++) { const a = Math.PI * -0.1 + k / 6 * Math.PI * 1.2; g.add(cyl(0, 0.09, 0.6, plate, 6, 0, 1.0 + Math.sin(a) * 1.75, -0.8 + Math.cos(a) * 1.75)); g.children.at(-1).rotation.x = -(a - Math.PI / 2); }
  }
  return L.shadowAll(g);
}
// ancient carved stone block material (ruins)
export function ruinMat() { return ancientMat('ruin', { glow: VIOLET, gi: 1.8, rep: [1, 1], base: [150, 152, 166], density: 0.5, rough: 0.9, metal: 0.05 }); }
