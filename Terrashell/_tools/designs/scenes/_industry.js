// Shared helpers for the "industry" group (ships C15/C16/C19, trams C20/I8, people, mechs, trucks, airship)
import * as L from '../lib.js';
const { THREE, M, rr, rand, pick } = L;
export { L, THREE, M, rr, rand, pick };

// ---------- studio ----------
export function studio({ exposure = 0.85, bloom = [0.45, 0.45, 0.9], fov = 30, key = 2.0, size = 40, amb = 0.16, fillI = 0.5, bg = 0x07070a } = {}) {
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
  const S = L.setup({ width: W, height: H, fov, exposure, bloom, bg });
  const sun = L.lights(S.scene, { key, size, amb, fillI });
  // rim light from behind for silhouettes
  const rim = new THREE.DirectionalLight(0x9ab8e0, 0.6); rim.position.set(20, 30, -60); S.scene.add(rim);
  S.sun = sun; S.W = W; S.H = H;
  return S;
}

// faint starfield far behind
export function stars(scene, n = 400, R = 600) {
  const g = new THREE.BufferGeometry(); const pts = [];
  for (let i = 0; i < n; i++) {
    const a = rand() * Math.PI * 2, b = rr(-0.6, 0.9);
    pts.push(Math.cos(a) * Math.cos(b) * R, Math.sin(b) * R, Math.sin(a) * Math.cos(b) * R);
  }
  g.setAttribute('position', new THREE.Float32BufferAttribute(pts, 3));
  scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: 0x8a8a9a, size: 1.4, sizeAttenuation: false })));
}

// ---------- canvas helpers ----------
const cache = {};
export function ctex(key, w, h, draw, rep = [1, 1], srgb = true) {
  const k = key + rep.join(',');
  if (cache[k]) return cache[k];
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  cache[k] = t; return t;
}
function noise(g, w, h, base, amt, sc, oct = 4) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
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
const rgb = (c) => [(c >> 16) & 255, (c >> 8) & 255, c & 255];

// Painted hull plating: irregular panels, seams, rivets, chipped paint showing metal, streaks, stencils
export function plateTex(color, { key = '', panel = 64, chips = 1, stencil = true, stripe = null } = {}) {
  const k = 'plate' + color + key + panel + chips + stencil + stripe;
  if (cache[k]) return cache[k];
  const S = 512;
  const draw = (g, w, h, bump) => {
    if (bump) { g.fillStyle = '#808080'; g.fillRect(0, 0, w, h); }
    else noise(g, w, h, rgb(color), 34, 0.02, 4);
    // panel grid with random subdivisions
    const seams = [];
    for (let y = 0; y < h; y += panel) {
      let x = 0; const off = rand() < 0.5 ? 0 : panel / 2;
      seams.push([0, y, w, y]);
      for (x = off; x < w; x += panel * pick([1, 1, 1.5, 2])) seams.push([x, y, x, y + panel]);
      if (rand() < 0.35) seams.push([rand() * w, y + panel / 2, rand() * w, y + panel / 2]);
    }
    if (!bump) {
      // slightly different tone per panel
      for (let y = 0; y < h; y += panel / 2) for (let x = 0; x < w; x += panel / 2) {
        if (rand() < 0.3) { g.fillStyle = `rgba(${rand() < 0.5 ? '0,0,0' : '255,240,220'},${rr(0.03, 0.08)})`; g.fillRect(x, y, panel / 2, panel / 2); }
      }
    }
    g.strokeStyle = bump ? '#303030' : 'rgba(20,14,10,0.7)'; g.lineWidth = 2;
    for (const [a, b, c, d] of seams) { g.beginPath(); g.moveTo(a, b); g.lineTo(c, d); g.stroke(); }
    if (!bump) { g.strokeStyle = 'rgba(255,240,210,0.12)'; g.lineWidth = 1; for (const [a, b, c, d] of seams) { g.beginPath(); g.moveTo(a + 1.5, b + 1.5); g.lineTo(c + 1.5, d + 1.5); g.stroke(); } }
    // rivets along seams
    g.fillStyle = bump ? '#d0d0d0' : 'rgba(230,215,190,0.5)';
    for (const [a, b, c, d] of seams) {
      const len = Math.hypot(c - a, d - b), n = Math.floor(len / 10);
      for (let i = 1; i < n; i++) { const t = i / n; g.beginPath(); g.arc(a + (c - a) * t + (d === b ? 0 : 4), b + (d - b) * t + (d === b ? 4 : 0), 1.3, 0, 7); g.fill(); }
    }
    if (bump) return;
    if (stripe) { g.fillStyle = stripe; g.fillRect(0, h * 0.62, w, h * 0.05); g.fillRect(0, h * 0.69, w, h * 0.015); }
    // paint chips to bare metal / rust
    for (let i = 0; i < 70 * chips; i++) {
      const x = rand() * w, y = rand() * h;
      g.fillStyle = rand() < 0.5 ? `rgba(150,140,130,${rr(0.4, 0.8)})` : `rgba(110,55,25,${rr(0.4, 0.8)})`;
      g.beginPath(); g.moveTo(x, y); for (let j = 0; j < 5; j++) g.lineTo(x + rr(-6, 6), y + rr(-5, 5)); g.fill();
    }
    // vertical streaks of grime
    for (let i = 0; i < 40 * chips; i++) { const x = rand() * w, y = rand() * h; const gr = g.createLinearGradient(x, y, x, y + 60); gr.addColorStop(0, 'rgba(40,25,15,0.35)'); gr.addColorStop(1, 'rgba(40,25,15,0)'); g.fillStyle = gr; g.fillRect(x, y, rr(1, 3), 60); }
    blot(g, w, h, 18 * chips, 'rgba(20,12,6,0.25)', 10, 40);
    if (stencil) {
      g.font = 'bold 22px monospace'; g.fillStyle = 'rgba(240,230,210,0.55)';
      for (let i = 0; i < 4; i++) g.fillText(pick(['T-', 'MK', 'No.', 'K', 'S-', 'Rv']) + Math.floor(rr(1, 99)), rand() * (w - 60), rr(30, h - 10));
      // small hazard tags and arrows
      for (let i = 0; i < 3; i++) { const x = rand() * (w - 40), y = rand() * (h - 20); for (let j = 0; j < 4; j++) { g.fillStyle = j % 2 ? '#1a1a1a' : '#d8a020'; g.fillRect(x + j * 8, y, 8, 8); } }
    }
  };
  const c1 = document.createElement('canvas'); c1.width = c1.height = S; draw(c1.getContext('2d'), S, S, false);
  const c2 = document.createElement('canvas'); c2.width = c2.height = S; draw(c2.getContext('2d'), S, S, true);
  const t1 = new THREE.CanvasTexture(c1), t2 = new THREE.CanvasTexture(c2);
  t1.colorSpace = THREE.SRGBColorSpace; for (const t of [t1, t2]) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.anisotropy = 8; }
  cache[k] = { map: t1, bumpMap: t2 }; return cache[k];
}
const mcache = {};
export function paint(color, { key = '', rough = 0.6, metal = 0.35, rep = 1, panel = 64, chips = 1, stencil = true, stripe = null } = {}) {
  const k = color + key + rough + metal + rep + panel + chips + stencil + stripe;
  if (mcache[k]) return mcache[k];
  const t = plateTex(color, { key, panel, chips, stencil, stripe });
  const map = t.map.clone(), bm = t.bumpMap.clone(); map.needsUpdate = bm.needsUpdate = true;
  map.repeat.set(rep, rep); bm.repeat.set(rep, rep);
  mcache[k] = new THREE.MeshStandardMaterial({ map, bumpMap: bm, bumpScale: 1.2, roughness: rough, metalness: metal });
  return mcache[k];
}
export const P = {
  cream: (rep = 1) => paint(0xc4ae84, { key: 'cr', rep }),
  ochre: (rep = 1) => paint(0xc89838, { key: 'oc', rep }),
  rustRed: (rep = 1) => paint(0x8e3a22, { key: 'rr', rep, rough: 0.7 }),
  brick: (rep = 1) => paint(0xa04a2a, { key: 'br', rep }),
  steel: (rep = 1) => paint(0x5a5a5e, { key: 'st', rep, metal: 0.6, rough: 0.5 }),
  dark: (rep = 1) => paint(0x2e2c2c, { key: 'dk', rep, metal: 0.6, rough: 0.55, stencil: false }),
  teal: (rep = 1) => paint(0x3f6e6a, { key: 'tl', rep }),
  navy: (rep = 1) => paint(0x34465c, { key: 'nv', rep }),
  olive: (rep = 1) => paint(0x5e6232, { key: 'ol', rep }),
  copperP: (rep = 1) => paint(0xb06a40, { key: 'cp', rep, metal: 0.7, rough: 0.4, stencil: false }),
};
export const glassM = () => L.mat('indGlass', { color: 0x3a5870, emissive: 0x16303f, emissiveIntensity: 1, roughness: 0.08, metalness: 0.6, envMapIntensity: 2 });
export const clearGlass = () => L.mat('indClear', { color: 0xa8d0f0, transparent: true, opacity: 0.18, roughness: 0.05, metalness: 0.2, depthWrite: false, side: THREE.DoubleSide });
export const glow = (c = 0xffc070, i = 2.2) => L.mat('indGlow' + c + i, { color: c, emissive: c, emissiveIntensity: i });
export const BLUE = 0x8fc8e8;

// lit window strip texture (cols x rows)
export function windowsM(cols, rows, { wall = [40, 34, 30], lit = 0.8, key = '', inten = 1.2 } = {}) {
  const f = L.facadeMaps(cols, rows, wall, lit, 'ind' + key);
  return new THREE.MeshStandardMaterial({ map: f.map, emissiveMap: f.emissiveMap, emissive: 0xffffff, emissiveIntensity: inten, roughness: 0.6 });
}

// corrugated container texture
export function containerM(color, key = '') {
  const k = 'cont' + color + key; if (mcache[k]) return mcache[k];
  const t = ctex(k, 256, 128, (g, w, h) => {
    noise(g, w, h, rgb(color), 30, 0.04, 3);
    for (let x = 0; x < w; x += 8) { g.fillStyle = 'rgba(0,0,0,0.22)'; g.fillRect(x, 0, 3, h); g.fillStyle = 'rgba(255,255,255,0.08)'; g.fillRect(x + 4, 0, 2, h); }
    g.fillStyle = 'rgba(20,14,10,0.8)'; g.fillRect(0, 0, w, 6); g.fillRect(0, h - 6, w, 6); g.fillRect(0, 0, 6, h); g.fillRect(w - 6, 0, 6, h);
    g.font = 'bold 18px monospace'; g.fillStyle = 'rgba(240,235,220,0.7)'; g.fillText(pick(['TSH', 'KRV', 'ORE', 'AGR', 'H2O', 'CU']) + ' ' + Math.floor(rr(100, 999)), 16, 30);
    for (let i = 0; i < 30; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '110,50,20' : '30,20,10'},${rr(0.2, 0.5)})`; g.fillRect(rand() * w, rand() * h, rr(2, 10), rr(4, 30)); }
  });
  mcache[k] = new THREE.MeshStandardMaterial({ map: t, roughness: 0.7, metalness: 0.3 }); return mcache[k];
}

// ---------- geometry helpers (all add to parent and return the mesh) ----------
export function B(p, w, h, d, m, x = 0, y = 0, z = 0) { const me = L.box(w, h, d, m, x, y, z); p.add(me); return me; }
export function C(p, rt, rb, h, m, seg = 20, x = 0, y = 0, z = 0) { const me = L.cyl(rt, rb, h, m, seg, x, y, z); p.add(me); return me; }
export function CX(p, r, len, m, x = 0, y = 0, z = 0, seg = 20, r2 = r) { const me = L.cyl(r, r2, len, m, seg, x, y, z); me.rotation.z = Math.PI / 2; p.add(me); return me; }
export function CZ(p, r, len, m, x = 0, y = 0, z = 0, seg = 20, r2 = r) { const me = L.cyl(r, r2, len, m, seg, x, y, z); me.rotation.x = Math.PI / 2; p.add(me); return me; }
export function S(p, r, m, x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1, seg = 16) { const me = new THREE.Mesh(new THREE.SphereGeometry(r, seg, Math.max(8, seg * 0.6)), m); me.position.set(x, y, z); me.scale.set(sx, sy, sz); p.add(me); return me; }
export function tube(p, a, b, r, m, seg = 10) {
  a = new THREE.Vector3(...a); b = new THREE.Vector3(...b);
  const dir = new THREE.Vector3().subVectors(b, a); const len = dir.length();
  const me = new THREE.Mesh(new THREE.CylinderGeometry(r, r, len, seg), m);
  me.position.copy(a).add(b).multiplyScalar(0.5); me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize());
  p.add(me); return me;
}
// pipe along a polyline with joint collars
export function pipe(p, pts, r, m, collar = M.brass()) {
  for (let i = 0; i < pts.length - 1; i++) tube(p, pts[i], pts[i + 1], r, m);
  for (let i = 0; i < pts.length; i++) S(p, r * 1.35, collar, ...pts[i], 1, 1, 1, 10);
}
// rounded box via extruded rounded rectangle (w along x, h along y, depth d along z)
export function rbox(p, w, h, d, r, m, x = 0, y = 0, z = 0) {
  const bv = Math.min(r * 0.5, d * 0.2); w -= bv * 2; h -= bv * 2; r = Math.max(0.01, Math.min(r, w / 2 - 0.01, h / 2 - 0.01));
  const s = new THREE.Shape(); const hw = w / 2 - r, hh = h / 2 - r;
  s.moveTo(-hw, -h / 2); s.lineTo(hw, -h / 2); s.quadraticCurveTo(w / 2, -h / 2, w / 2, -hh); s.lineTo(w / 2, hh); s.quadraticCurveTo(w / 2, h / 2, hw, h / 2);
  s.lineTo(-hw, h / 2); s.quadraticCurveTo(-w / 2, h / 2, -w / 2, hh); s.lineTo(-w / 2, -hh); s.quadraticCurveTo(-w / 2, -h / 2, -hw, -h / 2);
  const bev = Math.min(r * 0.5, d * 0.2);
  const g = new THREE.ExtrudeGeometry(s, { depth: d - bev * 2, bevelEnabled: true, bevelSize: bev, bevelThickness: bev, bevelSegments: 2, curveSegments: 4 });
  g.translate(0, 0, -(d - bev * 2) / 2);
  // planar uv on xy scaled
  boxUV(g, 0.3);
  const me = new THREE.Mesh(g, m); me.position.set(x, y, z); p.add(me); return me;
}
// box-projected UVs (by dominant normal axis), k = texture repeats per unit
export function boxUV(g, k = 0.3) {
  g.computeVertexNormals();
  const pos = g.attributes.position, uv = g.attributes.uv, n = g.attributes.normal;
  for (let i = 0; i < pos.count; i++) {
    const ax = Math.abs(n.getX(i)), ay = Math.abs(n.getY(i)), az = Math.abs(n.getZ(i));
    const x = pos.getX(i), y = pos.getY(i), z = pos.getZ(i);
    if (ay >= ax && ay >= az) uv.setXY(i, x * k, z * k); else if (ax >= az) uv.setXY(i, z * k, y * k); else uv.setXY(i, x * k, y * k);
  }
  uv.needsUpdate = true; return g;
}
export const rockMat = () => L.mat('indRock', { map: L.tex.dirt([2, 2]), color: 0xa89080, bumpMap: L.tex.dirt([3, 3]), bumpScale: 4, roughness: 0.95, flatShading: true });
// row of rivet heads between two points
export function rivets(p, a, b, n, r = 0.03, m = M.brass()) {
  for (let i = 0; i <= n; i++) { const t = i / n; S(p, r, m, a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, 1, 1, 1, 6); }
}
// scatter greebles on a horizontal rectangle top (centre x,z; size w,d; at height y)
export function greebles(p, x, y, z, w, d, n, mats = [M.darkMetal(), M.metal(), M.copper(), M.rust()], s = 1) {
  for (let i = 0; i < n; i++) {
    const gx = x + rr(-w / 2, w / 2) * 0.9, gz = z + rr(-d / 2, d / 2) * 0.9, t = rand(), m = pick(mats);
    if (t < 0.45) { const bw = rr(0.1, 0.35) * s, bh = rr(0.05, 0.25) * s, bd = rr(0.1, 0.35) * s; B(p, bw, bh, bd, m, gx, y + bh / 2, gz); }
    else if (t < 0.7) { const h = rr(0.08, 0.3) * s; C(p, rr(0.04, 0.14) * s, rr(0.04, 0.14) * s, h, m, 10, gx, y + h / 2, gz); }
    else if (t < 0.85) { // vent grille
      const vw = rr(0.2, 0.4) * s; B(p, vw, 0.05 * s, vw, M.darkMetal(), gx, y + 0.025 * s, gz);
      for (let k = 0; k < 4; k++) B(p, vw * 0.9, 0.03 * s, 0.02 * s, M.metal(), gx, y + 0.06 * s, gz - vw * 0.35 + k * vw * 0.23);
    } else { const h = rr(0.3, 0.7) * s; C(p, 0.012 * s, 0.012 * s, h, M.darkMetal(), 4, gx, y + h / 2, gz); S(p, 0.03 * s, glow(pick([0xff5030, 0xffc070, BLUE]), 3), gx, y + h, gz, 1, 1, 1, 6); }
  }
}
// small navigation/marker light
export function lamp(p, x, y, z, c = 0xffc070, r = 0.05, i = 3) { return S(p, r, glow(c, i), x, y, z, 1, 1, 1, 8); }
// thruster pointing toward -z (exhaust out the back). returns group
export function thruster(p, r, len, { x = 0, y = 0, z = 0, body = M.darkMetal(), band = M.brass(), flame = true } = {}) {
  const g = new THREE.Group(); g.position.set(x, y, z); p.add(g);
  CZ(g, r, len, body, 0, 0, 0, 24);
  CZ(g, r * 1.12, len * 0.12, band, 0, 0, len * 0.3, 24); CZ(g, r * 1.12, len * 0.12, band, 0, 0, -len * 0.1, 24);
  const bell = new THREE.Mesh(new THREE.CylinderGeometry(r * 0.85, r * 1.15, len * 0.4, 24, 1, true), L.mat('bellIn', { color: 0x2a2624, metalness: 0.8, roughness: 0.4, side: THREE.DoubleSide }));
  bell.rotation.x = -Math.PI / 2; bell.position.z = -len / 2 - len * 0.18; g.add(bell);
  CZ(g, r * 1.16, len * 0.05, band, 0, 0, -len / 2 - len * 0.38, 24);
  const disc = CZ(g, r * 0.8, 0.02, glow(BLUE, 3.0), 0, 0, -len / 2 - len * 0.1, 24);
  if (flame) {
    const f = new THREE.Mesh(new THREE.ConeGeometry(r * 0.75, len * 0.9, 20, 1, true), new THREE.MeshBasicMaterial({ color: 0x6aaad8, transparent: true, opacity: 0.28, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide }));
    f.rotation.x = -Math.PI / 2; f.position.z = -len / 2 - len * 0.6; g.add(f);
  }
  // cooling fins
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; const fin = B(g, 0.04 * r * 4, r * 0.22, len * 0.4, body, Math.cos(a) * r * 1.05, Math.sin(a) * r * 1.05, len * 0.05); fin.rotation.z = a; }
  return g;
}
// chunky asteroid rock with noise displacement
export function rock(p, r, { x = 0, y = 0, z = 0, detail = 3, ore = 0, seedOff = 0, m = null } = {}) {
  const g = new THREE.IcosahedronGeometry(r, detail);
  const pos = g.attributes.position; const v = new THREE.Vector3();
  for (let i = 0; i < pos.count; i++) {
    v.fromBufferAttribute(pos, i); const n = v.clone().normalize();
    const d = 1 + (L.noise3(n.x * 2 + seedOff, n.y * 2, n.z * 2) - 0.5) * 0.9 + (L.noise3(n.x * 6, n.y * 6 + seedOff, n.z * 6) - 0.5) * 0.25;
    v.copy(n).multiplyScalar(r * d); pos.setXYZ(i, v.x, v.y, v.z);
  }
  g.computeVertexNormals();
  const me = new THREE.Mesh(g, m || rockMat()); me.position.set(x, y, z); p.add(me);
  // ore veins: glowing crystal nubs
  for (let i = 0; i < ore; i++) {
    const n = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize();
    const c = new THREE.Mesh(new THREE.OctahedronGeometry(r * rr(0.06, 0.12)), glow(pick([0xffa040, 0xe8c060]), 1.6));
    c.position.copy(n.multiplyScalar(r * 0.92)); c.scale.y = 1.6; c.lookAt(0, 0, 0); me.add(c);
  }
  return me;
}
export function sparks(p, x, y, z, n = 14, s = 1, col = 0xffc060) {
  const m = glow(col, 4);
  for (let i = 0; i < n; i++) {
    const d = new THREE.Vector3(rr(-1, 1), rr(-0.2, 1), rr(-1, 1)).normalize().multiplyScalar(rr(0.1, 0.8) * s);
    const sp = new THREE.Mesh(new THREE.BoxGeometry(0.015 * s, 0.015 * s, rr(0.08, 0.25) * s), m);
    sp.position.set(x + d.x, y + d.y, z + d.z); sp.lookAt(x, y, z); p.add(sp);
  }
}
export function dust(p, x, y, z, n = 6, s = 1, col = 0x8a7a6a, op = 0.4) {
  const m = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: col, transparent: true, opacity: op, depthWrite: false });
  for (let i = 0; i < n; i++) { const sp = new THREE.Sprite(m); sp.position.set(x + rr(-0.5, 0.5) * s, y + rr(-0.3, 0.5) * s, z + rr(-0.5, 0.5) * s); const k = rr(0.6, 1.4) * s; sp.scale.set(k, k, 1); p.add(sp); }
}
// dark presentation plinth for ground objects
export function plinth(p, r, { x = 0, z = 0, top = null } = {}) {
  const g = new THREE.Group(); g.position.set(x, 0, z); p.add(g);
  const t = C(g, r, r, 0.25, top || L.M.darkMetal(), 64, 0, -0.125, 0);
  C(g, r + 0.08, r + 0.12, 0.12, M.brass(), 64, 0, -0.3, 0);
  C(g, r + 0.02, r * 0.95, 0.4, M.darkMetal(), 64, 0, -0.56, 0);
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; lamp(g, Math.cos(a) * (r + 0.13), -0.3, Math.sin(a) * (r + 0.13), 0xffc070, 0.025, 2); }
  return g;
}
export function shadow(o) { o.traverse(m => { if (m.isMesh && !m.material.transparent) { m.castShadow = true; m.receiveShadow = true; } }); return o; }
export const v3 = (x, y, z) => new THREE.Vector3(x, y, z);

// ================= PEOPLE =================
// fabric texture: weave + seams + wear, optional plaid / stripes
export function fabricM(color, { pattern = 'plain', rough = 0.92, key = '' } = {}) {
  const k = 'fab' + color + pattern + key; if (mcache[k]) return mcache[k];
  const base = rgb(color);
  const t = ctex(k, 128, 128, (g, w, h) => {
    noise(g, w, h, base, 26, 0.08, 3);
    for (let y = 0; y < h; y += 2) { g.fillStyle = 'rgba(0,0,0,0.07)'; g.fillRect(0, y, w, 1); }
    for (let x = 0; x < w; x += 2) { g.fillStyle = 'rgba(255,255,255,0.04)'; g.fillRect(x, 0, 1, h); }
    if (pattern === 'plaid') {
      for (let i = 0; i < w; i += 32) { g.fillStyle = 'rgba(20,10,10,0.35)'; g.fillRect(i, 0, 10, h); g.fillRect(0, i, w, 10); g.fillStyle = 'rgba(255,230,200,0.18)'; g.fillRect(i + 20, 0, 3, h); g.fillRect(0, i + 20, w, 3); }
    } else if (pattern === 'stripe') {
      for (let i = 0; i < h; i += 16) { g.fillStyle = 'rgba(240,230,210,0.45)'; g.fillRect(0, i, w, 5); }
    } else if (pattern === 'denim') {
      for (let i = -h; i < w; i += 3) { g.strokeStyle = 'rgba(255,255,255,0.06)'; g.beginPath(); g.moveTo(i, 0); g.lineTo(i + h, h); g.stroke(); }
    } else if (pattern === 'leather') {
      blot(g, w, h, 30, 'rgba(0,0,0,0.25)', 4, 14); blot(g, w, h, 20, 'rgba(255,220,180,0.12)', 4, 10);
    }
    // stitched seam lines and wear
    g.strokeStyle = 'rgba(0,0,0,0.35)'; g.setLineDash([3, 3]); g.lineWidth = 1; g.beginPath(); g.moveTo(0, h - 4); g.lineTo(w, h - 4); g.stroke(); g.setLineDash([]);
    blot(g, w, h, 6, 'rgba(0,0,0,0.12)', 8, 24);
  });
  mcache[k] = new THREE.MeshStandardMaterial({ map: t, roughness: rough, metalness: pattern === 'leather' ? 0.1 : 0 });
  return mcache[k];
}
export const skinM = (c) => L.mat('skinI' + c, { color: c, roughness: 0.62 });
function lathe(p, pts, m, x = 0, y = 0, z = 0, sx = 1, sz = 1, seg = 20) {
  const me = new THREE.Mesh(new THREE.LatheGeometry(pts.map(([r, yy]) => new THREE.Vector2(r, yy)), seg), m);
  me.position.set(x, y, z); me.scale.set(sx, 1, sz); p.add(me); return me;
}
// tapered limb between two points with joint ball
function limb(p, a, b, r1, r2, m, joint = true) {
  a = new THREE.Vector3(...a); b = new THREE.Vector3(...b);
  const dir = new THREE.Vector3().subVectors(b, a); const len = dir.length();
  const me = new THREE.Mesh(new THREE.CylinderGeometry(r2, r1, len, 12), m);
  me.position.copy(a).add(b).multiplyScalar(0.5); me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize()); p.add(me);
  if (joint) S(p, r2 * 1.02, m, b.x, b.y, b.z, 1, 1, 1, 10);
  return me;
}
const POSES = {
  relaxed: (s) => [[s * 0.27, 1.22, 0.0], [s * 0.3, 0.96, 0.06]],
  hold: (s) => [[s * 0.28, 1.24, 0.06], [s * 0.2, 1.08, 0.3]],
  hip: (s) => [[s * 0.43, 1.27, -0.06], [s * 0.24, 1.02, 0.04]],
  wave: (s) => [[s * 0.42, 1.6, 0.04], [s * 0.46, 1.88, 0.08]],
  cane: (s) => [[s * 0.3, 1.22, 0.1], [s * 0.33, 0.98, 0.3]],
  carry: (s) => [[s * 0.3, 1.25, 0.12], [s * 0.18, 1.2, 0.36]],
  shoulder: (s) => [[s * 0.35, 1.32, 0.05], [s * 0.26, 1.62, 0.06]],
};
/* figure options:
   skin, hair:{style,color}, hat, top:{color,pattern,type:'shirt'|'jacket'|'coat'|'parka'|'overall'|'uniform'|'apron'},
   sleeve:'long'|'rolled', legs:{color,pattern}, skirt, boots, poseL, poseR, extras:[], scale, build (width factor) */
export function figure(o = {}) {
  const g = new THREE.Group();
  const sk = skinM(o.skin || 0xd8a878);
  const top = fabricM(o.top?.color ?? 0x7a3a26, { pattern: o.top?.pattern || 'plain' });
  const legM = fabricM(o.legs?.color ?? 0x3a3a48, { pattern: o.legs?.pattern || 'plain' });
  const bootM = fabricM(o.boots ?? 0x2a1c14, { pattern: 'leather', rough: 0.6 });
  const bw = o.build || 1;
  const type = o.top?.type || 'shirt';
  // ---- legs + boots ----
  for (const s of [-1, 1]) {
    const hip = [s * 0.1 * bw, 0.93, 0], knee = [s * 0.11 * bw, 0.52, 0.03], ank = [s * 0.12 * bw, 0.13, 0];
    limb(g, hip, knee, 0.085 * bw, 0.065, legM); limb(g, knee, ank, 0.065, 0.05, legM);
    // boot: shaft + foot with toe cap and sole
    C(g, 0.062, 0.058, 0.18, bootM, 12, ank[0], 0.13, 0);
    const foot = rbox(g, 0.13, 0.1, 0.27, 0.04, bootM, ank[0], 0.07, 0.06);
    S(g, 0.06, bootM, ank[0], 0.07, 0.17, 1.05, 0.8, 1.1, 10);
    B(g, 0.14, 0.03, 0.3, L.M.black(), ank[0], 0.015, 0.06);
    B(g, 0.13, 0.02, 0.02, M.brass(), ank[0], 0.17, 0.065); // lace bar
  }
  // ---- pelvis + torso (lathe) ----
  lathe(g, [[0, 0], [0.16, 0], [0.19, 0.06], [0.18, 0.14]], legM, 0, 0.86, 0, bw, 0.72);
  const torsoPts = [[0, 0], [0.18, 0], [0.17, 0.12], [0.165, 0.22], [0.19, 0.36], [0.215, 0.46], [0.215, 0.52], [0.17, 0.58], [0.07, 0.62], [0, 0.63]];
  const torsoM = type === 'overall' ? fabricM(o.top.under ?? 0xb04030, { pattern: o.top.underPattern || 'plaid' }) : top;
  lathe(g, torsoPts, torsoM, 0, 0.98, 0, bw, 0.68);
  const ch = 0.98; // chest base height
  if (type === 'overall') {
    // bib + straps in the trouser fabric
    const bib = rbox(g, 0.26 * bw, 0.26, 0.05, 0.03, legM, 0, ch + 0.17, 0.115); bib.rotation.x = -0.08;
    for (const s of [-1, 1]) { B(g, 0.045, 0.42, 0.03, legM, s * 0.1, ch + 0.35, 0.11).rotation.x = -0.15; B(g, 0.045, 0.42, 0.03, legM, s * 0.1, ch + 0.35, -0.12).rotation.x = 0.15; S(g, 0.018, M.brass(), s * 0.1, ch + 0.28, 0.135, 1, 1, 1, 6); }
    B(g, 0.1, 0.07, 0.02, legM, 0, ch + 0.2, 0.145);
  }
  if (type === 'coat' || type === 'parka' || type === 'uniform' || type === 'jacket') {
    // lapels/front opening and buttons
    B(g, 0.012, 0.5, 0.012, L.M.black(), 0, ch + 0.25, 0.13);
    for (let i = 0; i < 4; i++) S(g, 0.014, type === 'uniform' ? M.brass() : L.M.black(), 0.03, ch + 0.08 + i * 0.12, 0.135, 1, 1, 0.5, 6);
    for (const s of [-1, 1]) { const lap = B(g, 0.07, 0.16, 0.02, top, s * 0.06, ch + 0.48, 0.12); lap.rotation.z = s * 0.4; lap.rotation.x = -0.2; }
    for (const s of [-1, 1]) { rbox(g, 0.09, 0.08, 0.02, 0.01, top, s * 0.09, ch + 0.34, 0.13).rotation.x = -0.15; }
  }
  if (type === 'coat' || type === 'parka') {
    // flared coat skirt to the knee
    lathe(g, [[0.2, 0], [0.26, -0.3], [0.29, -0.48], [0.27, -0.5]], top, 0, ch + 0.02, 0, bw, 0.78, 20).material.side = THREE.DoubleSide;
  }
  if (type === 'parka') {
    // fur trim at hem and hood ring
    const fur = fabricM(0xb8ac98, { key: 'fur' });
    const hem = new THREE.Mesh(new THREE.TorusGeometry(0.28, 0.04, 6, 20), fur); hem.rotation.x = Math.PI / 2; hem.position.y = ch - 0.47; hem.scale.set(bw, 0.8, 1); g.add(hem);
    // quilted bands
    for (let i = 0; i < 3; i++) { const q = new THREE.Mesh(new THREE.TorusGeometry(0.19 + i * 0.008, 0.015, 4, 20), top); q.rotation.x = Math.PI / 2; q.position.y = ch + 0.15 + i * 0.12; q.scale.set(bw, 0.72, 1); g.add(q); }
  }
  if (o.skirt) lathe(g, [[0.18, 0], [0.25, -0.25], [0.3, -0.45], [0.28, -0.46]], fabricM(o.skirt, { pattern: o.skirtPattern || 'plain' }), 0, 0.98, 0, bw, 0.8, 20).material.side = THREE.DoubleSide;
  // belt
  if (o.belt !== false) {
    const belt = new THREE.Mesh(new THREE.TorusGeometry(0.18, 0.022, 6, 24), fabricM(0x2a1a10, { pattern: 'leather', rough: 0.5 })); belt.rotation.x = Math.PI / 2; belt.position.y = ch + 0.02; belt.scale.set(bw, 0.72, 1); g.add(belt);
    B(g, 0.06, 0.05, 0.02, M.brass(), 0, ch + 0.02, 0.135);
  }
  // collar
  const col = new THREE.Mesh(new THREE.TorusGeometry(0.075, 0.025, 6, 16), type === 'parka' ? fabricM(0xb8ac98, { key: 'fur' }) : top); col.rotation.x = Math.PI / 2; col.position.y = ch + 0.6; g.add(col);
  // ---- arms ----
  const sh = 1.5;
  for (const s of [-1, 1]) {
    const pose = POSES[(s < 0 ? o.poseR : o.poseL) || 'relaxed'](s);
    const shoulder = [s * 0.2 * bw, sh, 0]; const elbow = pose[0].map((v, i) => i === 0 ? v * bw : v); const hand = pose[1].map((v, i) => i === 0 ? v * bw : v);
    S(g, 0.068, top, ...shoulder, 1, 0.85, 1, 10);
    limb(g, shoulder, elbow, 0.068, 0.056, top);
    const rolled = o.sleeve === 'rolled';
    limb(g, elbow, hand, rolled ? 0.045 : 0.054, rolled ? 0.038 : 0.046, rolled ? sk : top, false);
    if (rolled) { const cf = new THREE.Mesh(new THREE.TorusGeometry(0.056, 0.018, 6, 12), top); cf.position.set(...elbow); cf.lookAt(new THREE.Vector3(...hand)); g.add(cf); }
    else { const cf = new THREE.Mesh(new THREE.TorusGeometry(0.048, 0.012, 6, 12), L.M.black()); const hv = new THREE.Vector3(...hand), ev = new THREE.Vector3(...elbow); cf.position.copy(ev.clone().lerp(hv, 0.92)); cf.lookAt(hv); g.add(cf); }
    // hand: palm + thumb (glove optional)
    const hm = o.gloves ? fabricM(o.gloves, { pattern: 'leather', rough: 0.6 }) : sk;
    const hv = new THREE.Vector3(...hand), dir = hv.clone().sub(new THREE.Vector3(...elbow)).normalize();
    const palm = S(g, 0.05, hm, ...hv.clone().add(dir.clone().multiplyScalar(0.05)).toArray(), 0.75, 1.15, 0.95, 10);
    palm.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir);
    const th = S(g, 0.02, hm, ...hv.clone().add(dir.clone().multiplyScalar(0.03)).add(new THREE.Vector3(-s * 0.035, 0, 0.02)).toArray(), 1, 1.6, 1, 6);
    g.userData['hand' + (s < 0 ? 'R' : 'L')] = hv.clone().add(dir.clone().multiplyScalar(0.06));
  }
  // ---- neck + head ----
  C(g, 0.05, 0.055, 0.1, sk, 12, 0, ch + 0.64, 0);
  const head = new THREE.Group(); head.position.set(0, ch + 0.66, 0.0); g.add(head);
  lathe(head, [[0, 0], [0.04, 0.004], [0.07, 0.03], [0.09, 0.075], [0.1, 0.12], [0.104, 0.165], [0.098, 0.21], [0.08, 0.245], [0.045, 0.268], [0, 0.274]], sk, 0, 0, 0, 0.92, 1.08, 22);
  // jaw and cheeks
  S(head, 0.06, sk, 0, 0.045, 0.035, 1.2, 0.7, 1, 10);
  // nose, ears, eyes, brows, mouth
  const nose = S(head, 0.027, sk, 0, 0.112, 0.105, 0.85, 1.15, 1.25, 10);
  S(head, 0.018, sk, 0, 0.098, 0.118, 1.3, 0.8, 1, 8);
  for (const s of [-1, 1]) {
    S(head, 0.026, sk, s * 0.095, 0.13, -0.005, 0.5, 1, 0.8, 8);
    S(head, 0.019, L.mat('eyeW', { color: 0xf0ece4, roughness: 0.3 }), s * 0.037, 0.145, 0.09, 1.15, 0.9, 0.6, 10);
    S(head, 0.012, L.mat('eyeP', { color: 0x1a1410, roughness: 0.2 }), s * 0.037, 0.145, 0.1, 1, 1, 0.5, 8);
    S(head, 0.004, L.mat('eyeH', { color: 0xffffff, emissive: 0xffffff, emissiveIntensity: 0.3 }), s * 0.037 + 0.004, 0.149, 0.106, 1, 1, 0.5, 4);
    B(head, 0.04, 0.012, 0.012, fabricM(o.hair?.color ?? 0x3a2418), s * 0.036, 0.168, 0.098).rotation.z = -s * 0.15;
  }
  B(head, 0.05, 0.012, 0.014, L.mat('lip', { color: 0x8a4a3a, roughness: 0.6 }), 0, 0.072, 0.098);
  // hair
  const hairM = fabricM(o.hair?.color ?? 0x3a2418, { key: 'hair', rough: 0.8 });
  const hs = o.hair?.style || 'short';
  if (hs !== 'bald') {
    const cap = new THREE.Mesh(new THREE.SphereGeometry(0.12, 18, 10, 0, Math.PI * 2, 0, Math.PI * 0.52), hairM);
    cap.position.set(0, 0.163, -0.01); cap.rotation.x = -0.1; cap.scale.set(0.95, 1, 1.08); head.add(cap);
    if (hs === 'bun') S(head, 0.05, hairM, 0, 0.25, -0.08, 1, 1, 1, 10);
    if (hs === 'pony') { S(head, 0.035, hairM, 0, 0.2, -0.11, 1, 1, 1, 8); limb(head, [0, 0.19, -0.12], [0, 0.03, -0.14], 0.03, 0.015, hairM, false); }
    if (hs === 'long') { rbox(head, 0.2, 0.26, 0.06, 0.03, hairM, 0, 0.06, -0.08); for (const s of [-1, 1]) rbox(head, 0.03, 0.2, 0.08, 0.015, hairM, s * 0.09, 0.08, 0.0); }
    if (hs === 'curly') for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2; S(head, 0.035, hairM, Math.cos(a) * 0.085, 0.2 + rr(0, 0.05), Math.sin(a) * 0.085 - 0.02, 1, 1, 1, 8); }
  }
  if (o.beard) { const b = new THREE.Mesh(new THREE.SphereGeometry(0.095, 16, 8, Math.PI * 0.15, Math.PI * 0.7, Math.PI * 0.5, Math.PI * 0.4), hairM); b.position.set(0, 0.11, 0.0); b.scale.set(1, 1.15, 1.15); head.add(b); B(head, 0.07, 0.016, 0.02, hairM, 0, 0.088, 0.1); }
  if (o.mustache) { for (const s of [-1, 1]) { const m = B(head, 0.04, 0.014, 0.02, hairM, s * 0.02, 0.09, 0.103); m.rotation.z = s * 0.25; } }
  if (o.glasses) for (const s of [-1, 1]) { const r = new THREE.Mesh(new THREE.TorusGeometry(0.022, 0.004, 6, 14), M.brass()); r.position.set(s * 0.036, 0.145, 0.108); head.add(r); }
  // hats
  const hat = o.hat;
  if (hat === 'hard') { const hm = new THREE.Mesh(new THREE.SphereGeometry(0.12, 16, 8, 0, 7, 0, 1.55), L.M.yellow()); hm.position.y = 0.17; hm.scale.z = 1.12; head.add(hm); const br = C(head, 0.135, 0.135, 0.012, L.M.yellow(), 20, 0, 0.17, 0.01); br.scale.z = 1.2; B(head, 0.02, 0.05, 0.24, L.M.yellow(), 0, 0.28, 0); const lampG = CZ(head, 0.026, 0.03, glow(0xfff0c0, 3), 0, 0.22, 0.125, 10); CZ(head, 0.032, 0.04, M.darkMetal(), 0, 0.22, 0.11, 10); }
  if (hat === 'wide') { C(head, 0.21, 0.21, 0.012, fabricM(0xa88850, { key: 'straw' }), 24, 0, 0.19, 0); C(head, 0.085, 0.1, 0.1, fabricM(0xa88850, { key: 'straw' }), 16, 0, 0.245, 0); C(head, 0.101, 0.101, 0.025, fabricM(0x6a2a1a), 16, 0, 0.21, 0); }
  if (hat === 'flat') { const c = S(head, 0.11, fabricM(0x5a4a3a, { pattern: 'plaid', key: 'tw' }), 0, 0.215, -0.005, 1, 0.45, 1.1, 14); B(head, 0.15, 0.012, 0.07, fabricM(0x5a4a3a, { pattern: 'plaid', key: 'tw' }), 0, 0.205, 0.1).rotation.x = 0.2; }
  if (hat === 'beanie') { const c = new THREE.Mesh(new THREE.SphereGeometry(0.112, 16, 8, 0, 7, 0, 1.55), fabricM(o.hatColor ?? 0xb04030, { pattern: 'stripe', key: 'bn' })); c.position.y = 0.17; c.scale.z = 1.08; head.add(c); C(head, 0.115, 0.115, 0.04, fabricM(o.hatColor ?? 0xb04030, { key: 'bn2' }), 18, 0, 0.18, 0).scale.z = 1.08; S(head, 0.035, fabricM(0xe8e0d0), 0, 0.3, 0, 1, 1, 1, 8); }
  if (hat === 'pilot') { const c = new THREE.Mesh(new THREE.SphereGeometry(0.115, 16, 8, 0, 7, 0, 1.7), fabricM(0x5a3a22, { pattern: 'leather' })); c.position.y = 0.16; c.scale.z = 1.08; head.add(c); for (const s of [-1, 1]) { rbox(head, 0.03, 0.11, 0.07, 0.015, fabricM(0x5a3a22, { pattern: 'leather' }), s * 0.1, 0.1, 0); const gg = new THREE.Mesh(new THREE.TorusGeometry(0.026, 0.009, 6, 14), M.brass()); gg.position.set(s * 0.04, 0.235, 0.09); gg.rotation.x = -0.6; head.add(gg); const gl = S(head, 0.022, glassM(), s * 0.04, 0.235, 0.09, 1, 1, 0.4, 10); gl.rotation.x = -0.6; } B(head, 0.24, 0.015, 0.02, fabricM(0x2a1a10), 0, 0.235, 0.075).rotation.x = -0.6; }
  if (hat === 'officer') { C(head, 0.115, 0.105, 0.08, fabricM(0x2a3446), 18, 0, 0.25, 0); C(head, 0.12, 0.12, 0.02, fabricM(0x2a3446), 18, 0, 0.29, 0); B(head, 0.14, 0.012, 0.07, L.M.black(), 0, 0.21, 0.1).rotation.x = 0.25; S(head, 0.02, M.brass(), 0, 0.255, 0.115, 1, 1, 0.5, 8); C(head, 0.107, 0.107, 0.015, M.brass(), 18, 0, 0.225, 0); }
  if (hat === 'hood') { const fur = fabricM(0xb8ac98, { key: 'fur' }); const ring = new THREE.Mesh(new THREE.TorusGeometry(0.13, 0.04, 8, 20), fur); ring.position.set(0, 0.14, 0.04); ring.scale.set(0.95, 1.15, 1); head.add(ring); const hd = new THREE.Mesh(new THREE.SphereGeometry(0.15, 16, 10, 0, 7, 0, 2.0), top); hd.position.set(0, 0.13, -0.03); hd.rotation.x = -1.2; hd.scale.set(1, 1.1, 1); head.add(hd); }
  if (hat === 'mask') { // welding mask flipped up
    const c = new THREE.Mesh(new THREE.SphereGeometry(0.115, 16, 8, 0, 7, 0, 1.5), fabricM(0x2a2a2a, { pattern: 'leather' })); c.position.y = 0.17; head.add(c);
    const mk = rbox(head, 0.22, 0.2, 0.05, 0.04, P.dark(0.2), 0, 0.33, 0.04); mk.rotation.x = -1.2; B(head, 0.12, 0.04, 0.02, glow(0x40a060, 0.6), 0, 0.37, 0.08).rotation.x = -1.2; }
  // extras
  const ex = o.extras || [];
  const hL = g.userData.handL, hR = g.userData.handR;
  if (ex.includes('pick') && hR) { limb(g, hR.clone().add(new THREE.Vector3(0, -0.4, -0.05)).toArray(), hR.clone().add(new THREE.Vector3(0, 0.55, 0.05)).toArray(), 0.02, 0.02, L.M.wood(), false); const ph = B(g, 0.5, 0.05, 0.05, M.metal(), hR.x, hR.y + 0.55, hR.z + 0.05); ph.rotation.z = 0.2; }
  if (ex.includes('fork') && hR) { limb(g, [hR.x, 0.02, hR.z], [hR.x, hR.y + 0.55, hR.z], 0.016, 0.016, L.M.wood(), false); B(g, 0.2, 0.03, 0.03, M.metal(), hR.x, hR.y + 0.56, hR.z); for (const dx of [-0.09, -0.03, 0.03, 0.09]) C(g, 0.008, 0.004, 0.22, M.metal(), 4, hR.x + dx, hR.y + 0.68, hR.z); }
  if (ex.includes('wrench') && hL) { const w = B(g, 0.03, 0.34, 0.015, M.metal(), hL.x, hL.y - 0.1, hL.z + 0.02); const wh = new THREE.Mesh(new THREE.TorusGeometry(0.04, 0.014, 6, 12, 5), M.metal()); wh.position.set(hL.x, hL.y - 0.28, hL.z + 0.02); g.add(wh); }
  if (ex.includes('cane') && hR) { limb(g, [hR.x, 0.01, hR.z + 0.04], [hR.x, hR.y, hR.z], 0.015, 0.015, L.M.wood(), false); const hk = new THREE.Mesh(new THREE.TorusGeometry(0.04, 0.014, 6, 12, Math.PI), L.M.wood()); hk.position.set(hR.x, hR.y, hR.z - 0.04); hk.rotation.y = Math.PI / 2; g.add(hk); }
  if (ex.includes('clipboard') && hL) { const cb = B(g, 0.18, 0.24, 0.015, L.M.wood(), hL.x - 0.03, hL.y + 0.08, hL.z + 0.04); cb.rotation.x = -0.5; const pp = B(g, 0.15, 0.18, 0.005, L.mat('paper', { color: 0xe8e0cc }), hL.x - 0.03, hL.y + 0.07, hL.z + 0.05); pp.rotation.x = -0.5; }
  if (ex.includes('lantern') && hL) { limb(g, hL.toArray(), [hL.x, hL.y - 0.1, hL.z], 0.005, 0.005, M.darkMetal(), false); C(g, 0.045, 0.05, 0.12, glow(0xffb050, 2.2), 8, hL.x, hL.y - 0.17, hL.z); C(g, 0.055, 0.055, 0.02, M.brass(), 8, hL.x, hL.y - 0.1, hL.z); C(g, 0.055, 0.055, 0.02, M.brass(), 8, hL.x, hL.y - 0.24, hL.z); }
  if (ex.includes('crate') ) { const c = B(g, 0.34, 0.26, 0.26, L.M.wood(), 0, 1.15, 0.38); }
  if (ex.includes('backpack')) { rbox(g, 0.3 * bw, 0.38, 0.16, 0.05, fabricM(0x5a4a2a, { pattern: 'leather', key: 'bp' }), 0, ch + 0.3, -0.21); C(g, 0.06, 0.06, 0.28, fabricM(0x8a2a1a, { key: 'roll' }), 10, 0, ch + 0.52, -0.21).rotation.z = Math.PI / 2; B(g, 0.12, 0.1, 0.04, M.brass(), 0, ch + 0.22, -0.3); }
  if (ex.includes('satchel')) { const st = B(g, 0.03, 0.6, 0.02, fabricM(0x5a3a22, { pattern: 'leather' }), 0.02, ch + 0.3, 0.13); st.rotation.z = 0.7; rbox(g, 0.18, 0.15, 0.07, 0.03, fabricM(0x6a4426, { pattern: 'leather', key: 'sat' }), -0.2 * bw, ch + 0.02, 0.08); }
  if (ex.includes('scarf')) { const sc = new THREE.Mesh(new THREE.TorusGeometry(0.085, 0.035, 8, 16), fabricM(o.scarfColor ?? 0xc8a040, { pattern: 'stripe', key: 'sc' })); sc.rotation.x = Math.PI / 2 - 0.2; sc.position.y = ch + 0.6; g.add(sc); const tail = rbox(g, 0.07, 0.3, 0.025, 0.01, fabricM(o.scarfColor ?? 0xc8a040, { pattern: 'stripe', key: 'sc' }), 0.07, ch + 0.42, 0.135); tail.rotation.z = 0.15; }
  if (ex.includes('apron')) { const ap = rbox(g, 0.32 * bw, 0.62, 0.03, 0.04, fabricM(o.apronColor ?? 0x6a4426, { pattern: 'leather', key: 'ap' }), 0, ch + 0.05, 0.14); ap.rotation.x = 0.05; B(g, 0.12, 0.08, 0.015, fabricM(0x4a2a16, { pattern: 'leather' }), 0.06, ch - 0.02, 0.16); }
  if (ex.includes('toolbelt')) { for (const [x, h] of [[-0.15, 0.12], [0.16, 0.1], [0.0, 0.08]]) rbox(g, 0.08, h, 0.06, 0.02, fabricM(0x6a4426, { pattern: 'leather', key: 'tb' }), x * bw, ch - 0.04, 0.12 + (x === 0 ? 0.02 : -0.02)); C(g, 0.012, 0.012, 0.18, M.metal(), 6, 0.16 * bw, ch + 0.02, 0.12); }
  if (ex.includes('hivis')) { for (const y of [0.18, 0.36]) { const b = new THREE.Mesh(new THREE.TorusGeometry(0.19, 0.02, 4, 24), L.mat('hivisM', { color: 0xc8d050, emissive: 0x606a10, emissiveIntensity: 0.6, roughness: 0.5 })); b.rotation.x = Math.PI / 2; b.position.y = ch + y; b.scale.set(bw * 1.0, 0.7, 1); g.add(b); } }
  if (ex.includes('medal')) { S(g, 0.025, M.brass(), -0.1, ch + 0.42, 0.135, 1, 1, 0.4, 8); B(g, 0.03, 0.04, 0.01, fabricM(0x8a2a1a), -0.1, ch + 0.47, 0.135); }
  if (ex.includes('epaulettes')) for (const s of [-1, 1]) { B(g, 0.12, 0.025, 0.1, M.brass(), s * 0.19 * bw, sh + 0.06, 0); }
  if (ex.includes('mittens')) {}
  const ck = o.chunk || 1, hsz = o.headScale || 1;
  if (ck !== 1 || hsz !== 1) { head.scale.set(hsz / ck, hsz, hsz / ck); }
  const sc = o.scale || 1;
  g.scale.set(sc * ck, sc, sc * ck);
  return shadow(g);
}
