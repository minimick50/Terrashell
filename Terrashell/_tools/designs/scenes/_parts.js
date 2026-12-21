// Ship parts (section H) – shared builders + presenter for the "parts" group.
import * as L from '../lib.js';
const { THREE, rr, rand, pick } = L;
export { L, THREE };

const PI = Math.PI;

// ---------------- textures ----------------
const TC = {};
function ctex(key, w, h, draw, rep = [1, 1], srgb = true) {
  if (TC[key]) return TC[key];
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  return (TC[key] = t);
}
function noise(g, w, h, base, amt, sc, oct = 4) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt * 0.85; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function blot(g, w, h, n, col, r0, r1) {
  for (let i = 0; i < n; i++) {
    const x = rand() * w, y = rand() * h, r = rr(r0, r1);
    const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, col); gr.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = gr; g.fillRect(x - r, y - r, 2 * r, 2 * r);
  }
}
// painted / bare plate with seams, rivets, chips, grime and stencils
function plateDraw(base, cells, { chips = 1, stencil = true, rivets = true } = {}) {
  return (g, w, h) => {
    noise(g, w, h, base, 34, 0.035);
    for (let i = 0; i < 70; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.02, 0.07)})`; g.fillRect(rand() * w, rand() * h, rr(1, 3), rr(20, 90)); }
    const cw = w / cells, ch = h / cells;
    for (let r = 0; r < cells; r++) {
      const y = r * ch;
      g.fillStyle = 'rgba(15,10,6,0.65)'; g.fillRect(0, y, w, 2); g.fillStyle = 'rgba(255,240,215,0.18)'; g.fillRect(0, y + 2, w, 1);
      const off = (r % 2) * cw / 2;
      for (let c = -1; c <= cells; c++) {
        const x = off + c * cw;
        g.fillStyle = 'rgba(15,10,6,0.65)'; g.fillRect(x, y, 2, ch); g.fillStyle = 'rgba(255,240,215,0.15)'; g.fillRect(x + 2, y, 1, ch);
        if (rivets) for (let k = 5; k < cw - 3; k += 9) {
          for (const yy of [y + 5, y + ch - 5]) {
            g.fillStyle = 'rgba(20,14,8,0.6)'; g.beginPath(); g.arc(x + k + 0.6, yy + 0.6, 1.6, 0, 7); g.fill();
            g.fillStyle = 'rgba(240,225,200,0.45)'; g.beginPath(); g.arc(x + k, yy, 1.2, 0, 7); g.fill();
          }
        }
      }
    }
    for (let i = 0; i < 140 * chips; i++) {
      const x = rand() * w, y = rand() * h, s = rr(1, 4);
      g.fillStyle = `rgba(${rand() < 0.5 ? '70,60,52' : '190,185,175'},${rr(0.3, 0.7)})`; g.fillRect(x, y, s, s * rr(0.5, 1.5));
    }
    blot(g, w, h, 14, 'rgba(60,30,10,0.22)', 6, 26);
    blot(g, w, h, 10, 'rgba(0,0,0,0.25)', 10, 40);
    if (stencil) {
      g.font = 'bold 13px sans-serif';
      for (let i = 0; i < 3; i++) { g.fillStyle = 'rgba(40,28,18,0.6)'; g.fillText(pick(['A-7', '04', 'TS-2', '12', 'B2', '07', 'K9', '31']), rand() * (w - 40) + 6, rand() * (h - 20) + 16); }
      if (rand() < 0.6) { const y = rand() * (h - 20); for (let x = 0; x < 50; x += 10) { g.fillStyle = 'rgba(40,28,18,0.55)'; g.fillRect(8 + x, y, 5, 6); } }
    }
  };
}
const ventDraw = (g, w, h) => {
  g.fillStyle = '#2a2622'; g.fillRect(0, 0, w, h);
  for (let y = 4; y < h; y += 10) { g.fillStyle = '#0a0908'; g.fillRect(4, y, w - 8, 5); g.fillStyle = 'rgba(200,180,150,0.35)'; g.fillRect(4, y + 5, w - 8, 1); }
  blot(g, w, h, 6, 'rgba(0,0,0,0.4)', 6, 20);
};
const coilDraw = (g, w, h) => {
  noise(g, w, h, [176, 100, 58], 40, 0.08);
  for (let y = 0; y < h; y += 4) { g.fillStyle = 'rgba(40,18,6,0.55)'; g.fillRect(0, y, w, 1); g.fillStyle = 'rgba(255,200,150,0.25)'; g.fillRect(0, y + 2, w, 1); }
};
const plumeDraw = (g, w, h) => {
  const gr = g.createLinearGradient(0, 0, 0, h);
  gr.addColorStop(1, 'rgba(255,255,255,0)'); gr.addColorStop(0.45, 'rgba(255,255,255,0.3)'); gr.addColorStop(0.1, 'rgba(255,255,255,0.8)'); gr.addColorStop(0, 'rgba(255,255,255,1)');
  g.fillStyle = gr; g.fillRect(0, 0, w, h);
  for (let i = 0; i < 40; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.05, 0.2)})`; g.fillRect(rand() * w, 0, rr(2, 8), h); }
};
const screenDraw = (col) => (g, w, h) => {
  g.fillStyle = '#04100a'; g.fillRect(0, 0, w, h);
  g.strokeStyle = col; g.globalAlpha = 0.35; g.lineWidth = 1;
  for (let x = 0; x < w; x += 16) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke(); }
  for (let y = 0; y < h; y += 16) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
  g.globalAlpha = 1; g.lineWidth = 2;
  g.beginPath(); g.arc(w * 0.38, h * 0.5, h * 0.32, 0, 7); g.stroke();
  g.beginPath(); g.arc(w * 0.38, h * 0.5, h * 0.16, 0, 7); g.stroke();
  g.beginPath(); g.moveTo(w * 0.38, h * 0.1); g.lineTo(w * 0.38, h * 0.9); g.moveTo(w * 0.38 - h * 0.4, h * 0.5); g.lineTo(w * 0.38 + h * 0.4, h * 0.5); g.stroke();
  g.fillStyle = col; g.beginPath(); g.arc(w * 0.45, h * 0.38, 4, 0, 7); g.fill();
  for (let i = 0; i < 7; i++) g.fillRect(w * 0.72, h * 0.14 + i * h * 0.1, rr(w * 0.08, w * 0.22), 4);
};
const runeDraw = (g, w, h) => {
  g.fillStyle = '#000'; g.fillRect(0, 0, w, h);
  g.strokeStyle = '#ffffff'; g.lineWidth = 2.2; g.lineCap = 'round';
  for (let r = 0; r < 6; r++) for (let c = 0; c < 8; c++) {
    const x = c * w / 8 + 8, y = r * h / 6 + 8, s = w / 8 - 16;
    g.beginPath();
    for (let k = 0; k < 4; k++) { const a = rand() < 0.5; const px = x + Math.floor(rand() * 3) * s / 2, py = y + Math.floor(rand() * 3) * s / 2; if (k === 0) g.moveTo(px, py); else if (a) g.lineTo(px, py); else g.moveTo(px, py); }
    g.stroke();
    if (rand() < 0.4) { g.beginPath(); g.arc(x + s / 2, y + s / 2, s * 0.2, 0, 7); g.stroke(); }
  }
  for (let y = 0; y < h; y += h / 6) { g.globalAlpha = 0.6; g.fillStyle = '#fff'; g.fillRect(0, y, w, 1.5); g.globalAlpha = 1; }
};
const stoneDraw = (g, w, h) => {
  noise(g, w, h, [78, 88, 104], 46, 0.03, 5);
  for (let i = 0; i < 60; i++) { g.strokeStyle = `rgba(150,170,200,${rr(0.08, 0.25)})`; g.lineWidth = 1; let x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); for (let j = 0; j < 4; j++) { x += rr(-14, 14); y += rr(-14, 14); g.lineTo(x, y); } g.stroke(); }
};
const hazardDraw = (g, w, h) => {
  g.fillStyle = '#d0a028'; g.fillRect(0, 0, w, h); g.fillStyle = '#1c1a18';
  for (let x = -h; x < w + h; x += 24) { g.beginPath(); g.moveTo(x, h); g.lineTo(x + 12, h); g.lineTo(x + 12 + h, 0); g.lineTo(x + h, 0); g.fill(); }
  blot(g, w, h, 8, 'rgba(0,0,0,0.35)', 4, 14);
};

// ---------------- materials ----------------
const MC = {};
const mk = (k, f) => MC[k] || (MC[k] = f());
function plateMat(key, base, cells, o = {}) {
  return mk(key, () => {
    const t = ctex(key, 256, 256, plateDraw(base, cells, o));
    return new THREE.MeshStandardMaterial({ map: t, bumpMap: t, bumpScale: 0.6, roughness: o.rough ?? 0.6, metalness: o.metal ?? 0.3, side: o.side || THREE.FrontSide });
  });
}
export const P = {
  cream: () => plateMat('cream', [206, 190, 156], 3, { rough: 0.62, metal: 0.15 }),
  cream2: () => plateMat('cream2', [196, 182, 150], 5, { rough: 0.62, metal: 0.15 }),
  brass: () => plateMat('brassP', [188, 140, 70], 2, { rough: 0.38, metal: 0.8, chips: 0.4, stencil: false }),
  brassPlain: () => mk('brassPlain', () => new THREE.MeshStandardMaterial({ map: L.tex.brass(), roughness: 0.34, metalness: 0.85 })),
  copper: () => plateMat('copperP', [170, 98, 62], 2, { rough: 0.4, metal: 0.75, chips: 0.4, stencil: false }),
  gun: () => plateMat('gunP', [74, 70, 68], 3, { rough: 0.5, metal: 0.6, chips: 0.8 }),
  dark: () => plateMat('darkP', [42, 40, 40], 3, { rough: 0.55, metal: 0.6, chips: 0.6, stencil: false }),
  rust: () => plateMat('rustP', [120, 74, 46], 3, { rough: 0.8, metal: 0.3 }),
  steel: () => mk('steel', () => { const t = ctex('steelT', 128, 128, (g, w, h) => { noise(g, w, h, [150, 150, 152], 40, 0.06); for (let i = 0; i < 60; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.05, 0.2)})`; g.fillRect(0, rand() * h, w, 1); } }); return new THREE.MeshStandardMaterial({ map: t, roughness: 0.32, metalness: 0.9 }); }),
  black: () => mk('blackP', () => new THREE.MeshStandardMaterial({ color: 0x151313, roughness: 0.7, metalness: 0.3 })),
  rubber: () => mk('rubber', () => new THREE.MeshStandardMaterial({ color: 0x1c1a19, roughness: 0.9 })),
  vent: () => mk('vent', () => new THREE.MeshStandardMaterial({ map: ctex('ventT', 64, 64, ventDraw), roughness: 0.7, metalness: 0.5 })),
  coil: () => mk('coil', () => { const t = ctex('coilT', 64, 64, coilDraw); return new THREE.MeshStandardMaterial({ map: t, bumpMap: t, bumpScale: 1, roughness: 0.35, metalness: 0.85 }); }),
  hazard: () => mk('hazardP', () => new THREE.MeshStandardMaterial({ map: ctex('hazT', 256, 32, hazardDraw), roughness: 0.6 })),
  glow: (c = 0x8fc8e8, i = 1.4) => mk('glow' + c + i, () => new THREE.MeshStandardMaterial({ color: c, emissive: c, emissiveIntensity: i, roughness: 0.4 })),
  glass: (c = 0x9cc8e8, o = 0.18) => mk('glass' + c + o, () => new THREE.MeshStandardMaterial({ color: c, transparent: true, opacity: o, roughness: 0.05, metalness: 0.2, depthWrite: false, side: THREE.DoubleSide })),
  lens: (c = 0x3a8ab8) => mk('lens' + c, () => new THREE.MeshStandardMaterial({ color: 0x0c1820, emissive: c, emissiveIntensity: 0.8, roughness: 0.05, metalness: 0.9 })),
  screen: (col = '#7fe0a0') => mk('screen' + col, () => { const t = ctex('scr' + col, 256, 160, screenDraw(col)); return new THREE.MeshStandardMaterial({ map: t, emissiveMap: t, emissive: 0xffffff, emissiveIntensity: 0.9, roughness: 0.2 }); }),
  rune: () => mk('rune', () => { const s = ctex('stoneT', 256, 256, stoneDraw); const r = ctex('runeT', 256, 256, runeDraw); return new THREE.MeshStandardMaterial({ map: s, emissiveMap: r, emissive: 0x7fb8ee, emissiveIntensity: 1.5, roughness: 0.5, metalness: 0.2 }); }),
  stone: () => mk('stone', () => new THREE.MeshStandardMaterial({ map: ctex('stoneT', 256, 256, stoneDraw), roughness: 0.7, metalness: 0.1 })),
  plume: (c) => mk('plume' + c, () => new THREE.MeshBasicMaterial({ map: ctex('plumeT', 64, 128, plumeDraw), color: c, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })),
  wire: (c, o) => mk('wire' + c + o, () => new THREE.MeshBasicMaterial({ color: c, transparent: true, opacity: o, blending: THREE.AdditiveBlending, depthWrite: false, wireframe: true })),
  porthole: () => mk('porthole', () => new THREE.MeshStandardMaterial({ color: 0xffc888, emissive: 0xffb060, emissiveIntensity: 1.2, roughness: 0.3 })),
  add: (c, o = 0.5) => mk('add' + c + o, () => new THREE.MeshBasicMaterial({ color: c, transparent: true, opacity: o, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })),
};
const BLUE = 0x8fc8e8, WARM = 0xffb060;

// ---------------- primitives ----------------
function me(geo, m, x = 0, y = 0, z = 0) { const o = new THREE.Mesh(geo, m); o.position.set(x, y, z); return o; }
export const B = (w, h, d, m, x, y, z) => me(new THREE.BoxGeometry(w, h, d), m, x, y, z);
export const C = (rt, rb, h, m, seg = 24, x, y, z, open = false) => me(new THREE.CylinderGeometry(rt, rb, h, seg, 1, open), m, x, y, z);
export const CZ = (rt, rb, h, m, seg = 24, x, y, z, open = false) => { const o = C(rt, rb, h, m, seg, x, y, z, open); o.rotation.x = PI / 2; return o; };
export const CX = (rt, rb, h, m, seg = 24, x, y, z, open = false) => { const o = C(rt, rb, h, m, seg, x, y, z, open); o.rotation.z = -PI / 2; return o; };
export const S = (r, m, x, y, z, ws = 20, hs = 14) => me(new THREE.SphereGeometry(r, ws, hs), m, x, y, z);
export const TOR = (R, r, m, x, y, z, seg = 48, arc = PI * 2) => me(new THREE.TorusGeometry(R, r, 10, seg, arc), m, x, y, z);
export const TORY = (R, r, m, x, y, z, seg = 48) => { const o = TOR(R, r, m, x, y, z, seg); o.rotation.x = PI / 2; return o; };
function put(g, ...objs) { for (const o of objs) g.add(o); return objs[objs.length - 1]; }
function rot(o, x = 0, y = 0, z = 0) { o.rotation.set(x, y, z); return o; }
function noShadow(o) { o.userData.noShadow = true; o.traverse?.(c => (c.userData.noShadow = true)); return o; }
export function tube(pts, r, m, seg = 40) {
  const curve = new THREE.CatmullRomCurve3(pts.map(p => new THREE.Vector3(...p)));
  return me(new THREE.TubeGeometry(curve, seg, r, 8, false), m);
}
// prism: profile [[z,y],...] extruded along X, centred, small bevel
export function prism(profile, width, m, bevel = 0.03) {
  const s = new THREE.Shape(); profile.forEach(([u, v], i) => (i ? s.lineTo(u, v) : s.moveTo(u, v)));
  const geo = new THREE.ExtrudeGeometry(s, { depth: width - 2 * bevel, bevelEnabled: bevel > 0, bevelThickness: bevel, bevelSize: bevel, bevelSegments: 2 });
  geo.translate(0, 0, -(width - 2 * bevel) / 2);
  const o = me(geo, m); o.rotation.y = -PI / 2; return o;
}
export function lathe(pts, m, seg = 40) { return me(new THREE.LatheGeometry(pts.map(([r, y]) => new THREE.Vector2(r, y)), seg), m); }
function boltRing(g, r, n, y, m = P.brassPlain(), s = 0.035) { for (let i = 0; i < n; i++) { const a = i / n * PI * 2; put(g, C(s, s, s * 1.2, m, 6, Math.cos(a) * r, y, Math.sin(a) * r)); } }
function boltRingZ(g, r, n, z, m = P.brassPlain(), s = 0.03, cx = 0, cy = 0) { for (let i = 0; i < n; i++) { const a = i / n * PI * 2; put(g, CZ(s, s, s * 1.2, m, 6, cx + Math.cos(a) * r, cy + Math.sin(a) * r, z)); } }
function light(g, x, y, z, c = BLUE, r = 0.035, i = 1.6) { return put(g, S(r, P.glow(c, i), x, y, z, 10, 8)); }
function rivRow(g, x0, x1, y, z, n, m = P.brassPlain(), s = 0.022) { for (let i = 0; i < n; i++) put(g, S(s, m, x0 + (x1 - x0) * i / (n - 1), y, z, 6, 4)); }

// ---------------- turret mount base ----------------
function mountBase(r = 1.1, h = 0.32) {
  const g = new THREE.Group();
  put(g, C(r * 1.12, r * 1.16, 0.1, P.dark(), 40, 0, 0.05, 0));
  boltRing(g, r * 1.07, 20, 0.12, P.brassPlain(), 0.035);
  put(g, C(r, r * 1.04, h, P.gun(), 40, 0, 0.1 + h / 2, 0));
  put(g, C(r * 1.01, r * 1.01, 0.05, P.hazard(), 40, 0, 0.1 + h * 0.35, 0));
  put(g, TORY(r * 0.98, 0.045, P.brassPlain(), 0, 0.1 + h, 0, 48));
  for (let i = 0; i < 40; i++) { const a = i / 40 * PI * 2; put(g, rot(B(0.05, 0.06, 0.04, P.steel(), Math.cos(a) * r * 0.9, 0.12 + h, Math.sin(a) * r * 0.9), 0, -a, 0)); }
  // access hatch + status lamps on the drum
  for (const a of [0.5, 2.6, 4.4]) {
    const x = Math.sin(a) * r * 1.0, z = Math.cos(a) * r * 1.0;
    put(g, rot(B(0.26, h * 0.55, 0.03, P.dark(), x, 0.1 + h * 0.62, z), 0, a, 0));
    light(g, Math.sin(a + 0.18) * r * 1.02, 0.1 + h * 0.75, Math.cos(a + 0.18) * r * 1.02, a > 3 ? 0xff7a40 : 0x7fe0a0, 0.022, 2);
  }
  g.userData.top = 0.1 + h;
  return g;
}

// detailed barrel along +Z from z=0
function barrel(len, r, { fins = 0, finR = 1.7, finAt = [0.25, 0.6], muzzle = 'glow', mz = BLUE, shroudM = null } = {}) {
  const g = new THREE.Group();
  put(g, CZ(r * 1.6, r * 1.6, 0.16, P.brassPlain(), 20, 0, 0, 0.08));
  put(g, CZ(r, r * 1.12, len, P.steel(), 20, 0, 0, len / 2));
  if (shroudM) put(g, CZ(r * 1.35, r * 1.35, len * (finAt[1] - finAt[0]), shroudM, 20, 0, 0, len * (finAt[0] + finAt[1]) / 2));
  for (let i = 0; i < fins; i++) put(g, CZ(r * finR, r * finR, 0.025, P.dark(), 20, 0, 0, len * (finAt[0] + (finAt[1] - finAt[0]) * i / Math.max(1, fins - 1))));
  for (const t of [0.15, 0.72]) put(g, CZ(r * 1.25, r * 1.25, 0.05, P.brassPlain(), 20, 0, 0, len * t));
  if (muzzle === 'glow') {
    put(g, CZ(r * 1.25, r * 1.45, len * 0.1, P.dark(), 20, 0, 0, len * 0.95));
    for (let i = 0; i < 4; i++) { const a = i / 4 * PI * 2 + PI / 4; put(g, B(0.03, 0.03, len * 0.07, P.black(), Math.cos(a) * r * 1.42, Math.sin(a) * r * 1.42, len * 0.95)); }
    put(g, CZ(r * 0.8, r * 0.8, 0.02, P.glow(mz, 1.6), 20, 0, 0, len + 0.002));
    put(g, CZ(r * 0.55, r * 0.55, 0.02, P.glow(0xd8f0ff, 1.2), 20, 0, 0, len + 0.008));
  } else if (muzzle === 'brake') {
    const mb = new THREE.Group(); mb.position.z = len;
    put(mb, B(r * 2.6, r * 1.7, len * 0.12, P.gun(), 0, 0, 0));
    for (const s of [-1, 1]) for (const k of [-1, 1]) put(mb, B(0.02, r * 1.1, len * 0.025, P.black(), s * r * 1.31, 0, k * len * 0.03));
    put(mb, CZ(r * 0.75, r * 0.75, len * 0.122, P.black(), 16, 0, 0, 0));
    put(g, mb);
  } else {
    put(g, CZ(r * 1.2, r * 1.2, len * 0.06, P.dark(), 20, 0, 0, len * 0.97));
    put(g, CZ(r * 0.7, r * 0.7, 0.02, P.black(), 16, 0, 0, len + 0.01));
  }
  return g;
}

// ======================= GUNS =======================
export function phaser() {
  const g = new THREE.Group();
  const base = put(g, mountBase(0.55, 0.18)); const t = base.userData.top;
  const head = new THREE.Group(); head.position.y = t; put(g, head);
  put(head, C(0.12, 0.16, 0.3, P.gun(), 12, 0, 0.15, 0));
  put(head, B(0.3, 0.06, 0.18, P.dark(), 0, 0.3, 0));
  const gun = new THREE.Group(); gun.position.set(0, 0.45, -0.1); gun.rotation.x = -0.12; put(head, gun);
  put(gun, prism([[-0.3, -0.12], [0.22, -0.12], [0.3, 0.0], [0.2, 0.13], [-0.28, 0.12]], 0.3, P.cream(), 0.02));
  put(gun, B(0.06, 0.12, 0.3, P.brassPlain(), -0.17, 0, -0.02));
  put(gun, B(0.06, 0.08, 0.2, P.dark(), 0.17, 0.02, -0.05));
  const br = put(gun, barrel(0.7, 0.055, { fins: 0 })); br.position.z = 0.25;
  for (let i = 0; i < 3; i++) put(gun, TOR(0.08, 0.018, P.coil(), 0, 0, 0.45 + i * 0.12, 16));
  put(gun, CZ(0.035, 0.035, 0.3, P.glow(BLUE, 0.9), 10, 0, 0.0, 0.57));
  put(gun, B(0.08, 0.07, 0.12, P.dark(), 0, 0.16, 0.05)); put(gun, CZ(0.025, 0.025, 0.02, P.lens(), 8, 0, 0.16, 0.115));
  put(gun, B(0.2, 0.14, 0.12, P.copper(), 0, 0.02, -0.38));
  light(gun, 0.08, 0.1, -0.44, 0x7fe0a0, 0.02);
  put(g, tube([[0.1, t - 0.05, -0.45], [0.2, t + 0.15, -0.5], [0.06, t + 0.45, -0.48]], 0.022, P.rubber(), 16));
  return g;
}

export function pulseGuns() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.05, 0.3)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(0.75, 0.8, 0.12, P.dark(), 32, 0, 0.06, 0));
  put(tur, prism([[-0.75, 0], [0.55, 0], [0.85, 0.3], [0.65, 0.72], [-0.55, 0.78], [-0.8, 0.45]], 1.25, P.cream()));
  // cheek armour
  for (const s of [-1, 1]) {
    const ch = put(tur, prism([[-0.55, 0.08], [0.45, 0.08], [0.7, 0.32], [0.5, 0.62], [-0.45, 0.62]], 0.08, P.brass(), 0.015)); ch.position.x = s * 0.67;
    rivRow(tur, -0.4, 0.4, 0.56, 0, 6); // dummy row (hidden inside) kept simple
    for (let i = 0; i < 6; i++) put(tur, S(0.022, P.brassPlain(), s * 0.72, 0.14, -0.4 + i * 0.16, 6, 4));
    for (let i = 0; i < 6; i++) put(tur, S(0.022, P.brassPlain(), s * 0.72, 0.56, -0.38 + i * 0.15, 6, 4));
  }
  // rear vents and power box
  for (let i = 0; i < 3; i++) put(tur, B(0.9, 0.12, 0.02, P.vent(), 0, 0.2 + i * 0.17, -0.81));
  put(tur, B(0.5, 0.3, 0.25, P.copper(), 0.2, 0.22, -0.95));
  put(g, tube([[0.35, t + 0.25, -0.95], [0.6, t - 0.05, -1.1], [0.75, 0.25, -1.0]], 0.04, P.rubber(), 20));
  put(g, tube([[0.05, t + 0.2, -0.95], [0.25, t - 0.1, -1.2], [0.4, 0.25, -1.1]], 0.035, P.rubber(), 20));
  // hatch + commander sight
  put(tur, C(0.2, 0.22, 0.06, P.gun(), 20, -0.2, 0.8, -0.2)); put(tur, B(0.2, 0.03, 0.03, P.steel(), -0.2, 0.85, -0.2));
  put(tur, B(0.22, 0.18, 0.3, P.dark(), 0.25, 0.87, 0.05)); put(tur, CZ(0.06, 0.06, 0.03, P.lens(), 12, 0.25, 0.89, 0.21));
  put(tur, C(0.008, 0.008, 0.8, P.steel(), 4, -0.45, 1.15, -0.5)); light(tur, -0.45, 1.56, -0.5, 0xff7a40, 0.025);
  // mantlet + twin barrels
  put(tur, B(0.95, 0.32, 0.14, P.gun(), 0, 0.38, 0.75));
  rivRow(tur, -0.42, 0.42, 0.5, 0.83, 8);
  for (const s of [-1, 1]) {
    const b = put(tur, barrel(1.6, 0.09, { fins: 9, finAt: [0.2, 0.55], shroudM: P.dark() })); b.position.set(s * 0.26, 0.38, 0.8); b.rotation.x = -0.06;
    const c = put(tur, tube([[s * 0.26, 0.5, 0.82], [s * 0.3, 0.55, 1.2], [s * 0.26, 0.48, 1.55]], 0.025, P.copper(), 16));
  }
  return g;
}

export function repeater() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.1, 0.3)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(0.7, 0.78, 0.5, P.gun(), 32, 0, 0.25, 0));
  put(tur, C(0.55, 0.7, 0.18, P.cream(), 32, 0, 0.59, 0));
  put(tur, C(0.2, 0.22, 0.08, P.dark(), 16, 0.15, 0.72, -0.1));
  put(tur, B(0.6, 0.22, 0.5, P.dark(), 0, 0.35, -0.55));
  for (let i = 0; i < 3; i++) put(tur, B(0.58, 0.04, 0.02, P.vent(), 0, 0.3 + i * 0.06, -0.81));
  for (const s of [-1, 1]) {
    const gun = new THREE.Group(); gun.position.set(s * 0.95, 0.42, 0.05); put(tur, gun);
    put(gun, CX(0.16, 0.16, 0.35, P.brassPlain(), 16, -s * 0.2, 0, 0));
    put(gun, CZ(0.22, 0.24, 0.55, P.gun(), 20, 0, 0, -0.1));
    put(gun, CZ(0.25, 0.25, 0.04, P.brassPlain(), 20, 0, 0, 0.18));
    put(gun, CZ(0.25, 0.25, 0.04, P.brassPlain(), 20, 0, 0, -0.36));
    for (let i = 0; i < 6; i++) { const a = i / 6 * PI * 2; put(gun, CZ(0.045, 0.045, 1.25, P.steel(), 10, Math.cos(a) * 0.14, Math.sin(a) * 0.14, 0.75)); put(gun, CZ(0.028, 0.028, 0.02, P.black(), 8, Math.cos(a) * 0.14, Math.sin(a) * 0.14, 1.38)); }
    for (const z of [0.6, 1.0, 1.33]) { put(gun, CZ(0.21, 0.21, 0.05, P.brassPlain(), 20, 0, 0, z)); }
    put(gun, CZ(0.04, 0.04, 1.3, P.dark(), 8, 0, 0, 0.7));
    // drum magazine + feed chute
    const dr = put(gun, CX(0.32, 0.32, 0.22, P.copper(), 28, s * 0.28, -0.05, -0.2));
    put(gun, CX(0.1, 0.1, 0.24, P.dark(), 12, s * 0.28, -0.05, -0.2));
    boltRingZ; for (let i = 0; i < 10; i++) { const a = i / 10 * PI * 2; put(gun, CX(0.02, 0.02, 0.24, P.brassPlain(), 6, s * 0.28, -0.05 + Math.sin(a) * 0.26, -0.2 + Math.cos(a) * 0.26)); }
    put(gun, tube([[s * 0.2, 0.15, -0.2], [s * 0.1, 0.25, -0.05], [0, 0.2, 0.05]], 0.05, P.dark(), 16));
    for (let i = 0; i < 6; i++) put(gun, B(0.09, 0.03, 0.05, P.brassPlain(), s * (0.18 - i * 0.03), 0.18 + i * 0.012, -0.18 + i * 0.04));
    light(gun, s * 0.24, 0.2, 0.12, 0xff7a40, 0.02);
  }
  return g;
}

export function heavyCannon() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.3, 0.36)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(0.95, 1.0, 0.14, P.dark(), 36, 0, 0.07, 0));
  { const dome = put(tur, me(new THREE.SphereGeometry(1.0, 40, 20, 0, PI * 2, 0, PI / 2), P.gun(), 0, 0.12, -0.05)); dome.scale.set(1.0, 0.9, 1.15); }
  put(tur, C(1.02, 1.02, 0.14, P.brass(), 40, 0, 0.12, -0.05)).scale.z = 1.15;
  boltRing(tur, 1.0, 26, 0.2, P.brassPlain(), 0.03);
  { const cap = put(tur, me(new THREE.SphereGeometry(1.01, 40, 8, 0, PI * 2, 0, 0.62), P.cream(), 0, 0.12, -0.05)); cap.scale.set(1.0, 0.9, 1.15); }
  for (let i = 0; i < 16; i++) { const a = i / 16 * PI * 2; put(tur, S(0.03, P.brassPlain(), Math.cos(a) * 0.59, 0.86, -0.05 + Math.sin(a) * 0.68, 6, 4)); }
  for (let i = 0; i < 5; i++) put(tur, rot(B(0.5, 0.03, 0.03, P.brassPlain(), 0, 0.5 + i * 0.08, -0.6 - i * 0.06), 0, 0, 0)).visible = false;
  // shell rack on the left
  const rack = new THREE.Group(); rack.position.set(-0.95, 0.15, -0.55); put(tur, rack);
  put(rack, B(0.12, 0.5, 0.7, P.dark(), 0, 0.25, 0));
  for (let i = 0; i < 4; i++) { put(rack, C(0.07, 0.07, 0.38, P.copper(), 12, -0.12, 0.22, -0.25 + i * 0.17)); put(rack, C(0.0, 0.07, 0.14, P.brassPlain(), 12, -0.12, 0.48, -0.25 + i * 0.17)); }
  put(rack, B(0.04, 0.04, 0.72, P.steel(), -0.2, 0.3, 0));
  // periscope, hatch, vents, aerial
  put(tur, B(0.26, 0.22, 0.34, P.dark(), 0.35, 1.08, -0.15)); put(tur, B(0.2, 0.08, 0.03, P.lens(), 0.35, 1.1, 0.03));
  put(tur, C(0.24, 0.26, 0.07, P.gun(), 20, -0.3, 1.03, -0.35)); put(tur, B(0.24, 0.035, 0.035, P.steel(), -0.3, 1.09, -0.35));
  for (let i = 0; i < 4; i++) put(tur, B(1.1, 0.12, 0.02, P.vent(), 0, 0.2 + i * 0.18, -1.06));
  put(tur, C(0.01, 0.01, 1.0, P.steel(), 4, 0.6, 1.4, -0.8)); light(tur, 0.6, 1.9, -0.8, 0xff7a40, 0.03);
  // mantlet, recoil cylinders, barrel
  const man = put(tur, CX(0.48, 0.48, 1.0, P.cream(), 28, 0, 0.5, 0.85)); man.scale.set(1, 1, 0.75);
  boltRingZ(tur, 0.3, 10, 1.18, P.brassPlain(), 0.03, 0, 0.5);
  const bar = new THREE.Group(); bar.position.set(0, 0.5, 1.05); bar.rotation.x = -0.07; put(tur, bar);
  put(bar, barrel(2.8, 0.22, { muzzle: 'brake' }));
  put(bar, CZ(0.36, 0.36, 0.55, P.cream(), 24, 0, 0, 1.35));
  put(bar, CZ(0.37, 0.37, 0.05, P.brassPlain(), 24, 0, 0, 1.08)); put(bar, CZ(0.37, 0.37, 0.05, P.brassPlain(), 24, 0, 0, 1.62));
  for (const k of [0.5, 0.8, 2.0, 2.35]) put(bar, CZ(0.27, 0.27, 0.07, P.copper(), 20, 0, 0, k));
  for (const y of [0.32, -0.32]) { put(bar, CZ(0.07, 0.07, 0.8, P.steel(), 10, 0, y, 0.45)); put(bar, CZ(0.11, 0.11, 0.35, P.brass(), 10, 0, y, 0.15)); }
  return g;
}

export function lance() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.1, 0.3)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(0.7, 0.75, 0.14, P.dark(), 32, 0, 0.07, 0));
  // capacitor bank (upright cells with thin glowing bands)
  for (let i = 0; i < 4; i++) {
    const x = -0.45 + i * 0.3, z = -0.45;
    put(tur, C(0.13, 0.13, 0.7, P.cream(), 16, x, 0.5, z));
    put(tur, C(0.14, 0.14, 0.04, P.brassPlain(), 16, x, 0.2, z)); put(tur, C(0.14, 0.14, 0.04, P.brassPlain(), 16, x, 0.84, z));
    put(tur, C(0.135, 0.135, 0.05, P.glow(BLUE, 1.0), 16, x, 0.6, z));
    put(tur, C(0.05, 0.05, 0.08, P.copper(), 8, x, 0.89, z));
  }
  put(tur, tube([[-0.45, 0.93, -0.45], [-0.15, 1.0, -0.45], [0.15, 1.0, -0.45], [0.45, 0.93, -0.45]], 0.025, P.copper(), 20));
  // cradle
  for (const s of [-1, 1]) put(tur, prism([[-0.3, 0.1], [0.35, 0.1], [0.25, 0.75], [-0.2, 0.75]], 0.12, P.brass(), 0.015)).position.x = s * 0.32;
  const L_ = new THREE.Group(); L_.position.set(0, 0.62, 0); L_.rotation.x = -0.05; put(tur, L_);
  put(L_, CX(0.12, 0.12, 0.8, P.steel(), 16, 0, 0, 0));
  put(L_, B(0.4, 0.4, 0.8, P.gun(), 0, 0, -0.15));
  put(L_, B(0.42, 0.06, 0.6, P.vent(), 0, 0.21, -0.15));
  // emitter body: inner core + focusing coils + rails
  put(L_, CZ(0.07, 0.07, 2.6, P.glow(BLUE, 0.75), 12, 0, 0, 1.35));
  for (let i = 0; i < 8; i++) { const z = 0.4 + i * 0.27; put(L_, CZ(0.17 - i * 0.006, 0.17 - i * 0.006, 0.16, P.coil(), 20, 0, 0, z)); put(L_, CZ(0.2 - i * 0.006, 0.2 - i * 0.006, 0.025, P.dark(), 20, 0, 0, z - 0.09)); }
  for (const s of [-1, 1]) { put(L_, B(0.05, 0.08, 2.4, P.gun(), s * 0.22, 0, 1.3)); for (let i = 0; i < 9; i++) put(L_, B(0.48, 0.03, 0.04, P.dark(), 0, s * 0.03 - 0.0, 0.32 + i * 0.27)).visible = s > 0; }
  put(L_, B(0.06, 0.06, 2.4, P.gun(), 0, 0.22, 1.3));
  put(L_, CZ(0.2, 0.26, 0.2, P.brassPlain(), 20, 0, 0, 2.75));
  put(L_, CZ(0.13, 0.18, 0.04, P.lens(0x5aa8d8), 20, 0, 0, 2.86));
  put(L_, CZ(0.07, 0.07, 0.02, P.glow(0xc8e8ff, 1.3), 16, 0, 0, 2.885));
  put(g, tube([[0.45, t + 0.85, -0.45], [0.35, t + 0.95, 0.1], [0.12, t + 0.8, 0.6]], 0.03, P.copper(), 20));
  put(g, tube([[-0.45, t + 0.85, -0.45], [-0.35, t + 0.95, 0.1], [-0.12, t + 0.8, 0.6]], 0.03, P.copper(), 20));
  return g;
}

// NEW late heavy: triple-barrel battery
export function siegeBattery() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.6, 0.4)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(1.25, 1.3, 0.16, P.dark(), 40, 0, 0.08, 0));
  put(tur, prism([[-1.3, 0], [0.9, 0], [1.3, 0.4], [1.0, 1.1], [-0.9, 1.15], [-1.35, 0.7]], 2.1, P.gun()));
  put(tur, prism([[-0.9, 1.1], [0.95, 1.08], [0.75, 1.24], [-0.8, 1.26]], 1.7, P.brass(), 0.02));
  for (const s of [-1, 1]) {
    put(tur, prism([[-1.05, 0.06], [0.8, 0.06], [1.2, 0.4], [0.9, 1.0], [-0.8, 1.0]], 0.1, P.brass(), 0.015)).position.x = s * 1.1;
    for (let i = 0; i < 10; i++) { put(tur, S(0.028, P.brassPlain(), s * 1.16, 0.13, -0.95 + i * 0.2, 6, 4)); put(tur, S(0.028, P.brassPlain(), s * 1.16, 0.93, -0.75 + i * 0.17, 6, 4)); }
    // rangefinder arms
    put(tur, CX(0.1, 0.1, 0.5, P.gun(), 14, s * 1.4, 1.1, -0.3)); put(tur, CX(0.13, 0.13, 0.04, P.lens(), 14, s * 1.66, 1.1, -0.3));
    put(tur, B(0.08, 0.35, 0.08, P.dark(), s * 1.25, 0.95, -0.3));
  }
  put(tur, B(0.5, 0.3, 0.45, P.dark(), 0, 1.38, -0.4)); put(tur, B(0.4, 0.08, 0.03, P.lens(), 0, 1.4, -0.17));
  for (let i = 0; i < 4; i++) put(tur, B(1.6, 0.14, 0.02, P.vent(), 0, 0.22 + i * 0.22, -1.36));
  for (const x of [-0.7, 0.7]) { put(tur, C(0.012, 0.012, 1.1, P.steel(), 4, x, 1.8, -0.9)); light(tur, x, 2.35, -0.9, 0xff7a40, 0.03); }
  put(tur, B(1.95, 0.7, 0.16, P.brass(), 0, 0.55, 1.0));
  for (let i = 0; i < 12; i++) put(tur, S(0.025, P.brassPlain(), -0.9 + i * 0.165, 0.8, 1.09, 6, 4));
  for (const x of [-0.55, 0, 0.55]) {
    const bar = new THREE.Group(); bar.position.set(x, 0.55, 1.05); bar.rotation.x = -0.09; put(tur, bar);
    put(bar, CZ(0.24, 0.26, 0.3, P.black(), 16, 0, 0, 0.1));
    for (let k = 0; k < 4; k++) put(bar, CZ(0.265, 0.265, 0.015, P.dark(), 16, 0, 0, 0.0 + k * 0.07));
    const b = put(bar, barrel(3.4, 0.17, { muzzle: 'plain' })); b.position.z = 0.2;
    put(bar, CZ(0.25, 0.25, 0.9, P.cream(), 16, 0, 0, 0.75));
    for (const k of [0.32, 1.18, 1.9, 2.7]) put(bar, CZ(0.26, 0.26, 0.07, P.brassPlain(), 16, 0, 0, k));
  }
  return g;
}

// NEW late heavy: rail driver
export function railDriver() {
  const g = new THREE.Group();
  const base = put(g, mountBase(1.4, 0.36)); const t = base.userData.top;
  const tur = new THREE.Group(); tur.position.y = t; put(g, tur);
  put(tur, C(1.05, 1.1, 0.16, P.dark(), 36, 0, 0.08, 0));
  // capacitor house with cooling fins
  put(tur, B(1.5, 0.75, 1.0, P.cream(), 0, 0.5, -0.45));
  for (let i = 0; i < 9; i++) put(tur, B(0.035, 0.35, 0.95, P.copper(), -0.64 + i * 0.16, 1.05, -0.45));
  put(tur, B(1.4, 0.05, 1.0, P.brass(), 0, 0.88, -0.45));
  for (const s of [-1, 1]) {
    for (let i = 0; i < 3; i++) { put(tur, C(0.14, 0.14, 0.6, P.copper(), 16, s * 0.9, 0.45, -0.75 + i * 0.32)); put(tur, C(0.145, 0.145, 0.05, P.glow(BLUE, 1.0), 16, s * 0.9, 0.55, -0.75 + i * 0.32)); put(tur, C(0.15, 0.15, 0.04, P.brassPlain(), 16, s * 0.9, 0.77, -0.75 + i * 0.32)); }
  }
  put(tur, B(1.52, 0.1, 1.02, P.hazard(), 0, 0.17, -0.45));
  // rails
  const R = new THREE.Group(); R.position.set(0, 0.68, 0.1); R.rotation.x = -0.06; put(tur, R);
  put(R, B(0.7, 0.55, 0.6, P.gun(), 0, 0, 0));
  for (const s of [-1, 1]) {
    put(R, B(0.12, 0.34, 3.6, P.dark(), s * 0.17, 0, 2.0));
    put(R, B(0.03, 0.2, 3.55, P.copper(), s * 0.105, 0, 2.0));
  }
  for (let i = 0; i < 12; i++) {
    const z = 0.45 + i * 0.29;
    put(R, B(0.56, 0.1, 0.1, P.coil(), 0, 0.22, z)); put(R, B(0.56, 0.1, 0.1, P.coil(), 0, -0.22, z));
    put(R, B(0.08, 0.5, 0.1, P.brassPlain(), 0.29, 0, z)); put(R, B(0.08, 0.5, 0.1, P.brassPlain(), -0.29, 0, z));
  }
  put(R, CZ(0.022, 0.022, 3.4, P.glow(BLUE, 1.2), 8, 0, 0, 2.0));
  put(R, B(0.12, 0.12, 0.25, P.glow(0xc8e8ff, 1.0), 0, 0, 0.6));
  put(R, B(0.66, 0.56, 0.16, P.brass(), 0, 0, 3.85)); put(R, B(0.16, 0.16, 0.18, P.black(), 0, 0, 3.86));
  for (const z of [1.2, 2.4]) put(R, B(0.7, 0.6, 0.14, P.cream(), 0, 0, z));
  for (const s of [-1, 1]) put(g, tube([[s * 0.75, t + 0.6, -0.1], [s * 0.6, t + 0.95, 0.3], [s * 0.3, t + 0.75, 0.35]], 0.045, P.rubber(), 16));
  return g;
}

// ======================= SHIELDS =======================
function shieldBase(r = 1.0, h = 0.45) {
  const g = new THREE.Group();
  put(g, C(r * 1.12, r * 1.18, 0.1, P.dark(), 40, 0, 0.05, 0));
  boltRing(g, r * 1.12, 22, 0.12);
  put(g, C(r, r * 1.06, h, P.cream(), 40, 0, 0.1 + h / 2, 0));
  for (let i = 0; i < 8; i++) { const a = i / 8 * PI * 2; put(g, rot(B(0.05, h, 0.05, P.brassPlain(), Math.cos(a) * r * 1.03, 0.1 + h / 2, Math.sin(a) * r * 1.03), 0, -a, 0)); }
  for (let i = 0; i < 4; i++) { const a = i / 4 * PI * 2 + 0.4; put(g, rot(B(0.3, h * 0.5, 0.02, P.vent(), Math.sin(a) * r * 1.035, 0.1 + h * 0.5, Math.cos(a) * r * 1.035), 0, a, 0)); }
  put(g, C(r * 0.95, r, 0.06, P.gun(), 40, 0, 0.13 + h, 0));
  g.userData.top = 0.16 + h;
  return g;
}
export function bubbleShield() {
  const g = new THREE.Group();
  const b = put(g, shieldBase(1.0, 0.4)); const t = b.userData.top;
  put(g, TORY(0.82, 0.07, P.brassPlain(), 0, t + 0.05, 0, 48));
  // projector prongs around the rim
  for (let i = 0; i < 6; i++) {
    const a = i / 6 * PI * 2, x = Math.cos(a) * 0.82, z = Math.sin(a) * 0.82;
    const pr = new THREE.Group(); pr.position.set(x, t + 0.05, z); pr.rotation.y = -a; put(g, pr);
    put(pr, B(0.16, 0.12, 0.16, P.gun(), 0, 0.06, 0));
    const arm = put(pr, C(0.04, 0.05, 0.35, P.steel(), 10, -0.06, 0.25, 0)); arm.rotation.z = 0.35;
    put(pr, S(0.06, P.glow(BLUE, 1.2), -0.13, 0.43, 0, 12, 10));
    put(pr, TOR(0.07, 0.015, P.brassPlain(), -0.13, 0.43, 0, 16)).rotation.y = PI / 2;
  }
  // core emitter
  put(g, C(0.3, 0.38, 0.25, P.gun(), 24, 0, t + 0.12, 0));
  put(g, C(0.18, 0.25, 0.2, P.copper(), 24, 0, t + 0.34, 0));
  put(g, C(0.12, 0.12, 0.08, P.glow(BLUE, 1.2), 16, 0, t + 0.48, 0));
  // projected bubble: faint glass dome + hex lattice
  const dome = put(g, me(new THREE.SphereGeometry(1.35, 48, 24, 0, PI * 2, 0, PI / 2), P.glass(0x8fc8e8, 0.12), 0, t + 0.05, 0));
  noShadow(dome);
  const lat = put(g, me(new THREE.IcosahedronGeometry(1.36, 3), P.wire(0x5a9ac8, 0.35), 0, t + 0.05, 0)); noShadow(lat);
  lat.geometry = lat.geometry.clone(); { const pos = lat.geometry.attributes.position; for (let i = 0; i < pos.count; i++) if (pos.getY(i) < -0.02) pos.setY(i, -0.02); }
  noShadow(put(g, TORY(1.35, 0.02, P.glow(BLUE, 1.0), 0, t + 0.06, 0, 64)));
  // side generator with gauge
  put(g, B(0.4, 0.35, 0.3, P.copper(), 0.75, 0.3, 0.72)); put(g, CZ(0.08, 0.08, 0.02, P.cream(), 16, 0.75, 0.33, 0.88)); put(g, B(0.005, 0.06, 0.01, P.black(), 0.75, 0.35, 0.895)).rotation.z = 0.6;
  put(g, tube([[0.6, 0.45, 0.6], [0.45, t + 0.1, 0.45], [0.25, t + 0.2, 0.25]], 0.03, P.rubber(), 16));
  return g;
}
export function deepShield() {
  const g = new THREE.Group();
  const b = put(g, shieldBase(1.0, 0.35)); let y = b.userData.top;
  const radii = [0.8, 0.72, 0.64, 0.56];
  for (let k = 0; k < 4; k++) {
    const r = radii[k], h = 0.42;
    put(g, C(r + 0.1, r + 0.12, 0.08, P.brass(), 36, 0, y + 0.04, 0));
    boltRing(g, r + 0.07, 18, y + 0.09, P.dark(), 0.022);
    put(g, C(r, r, h, P.dark(), 36, 0, y + 0.08 + h / 2, 0));
    put(g, C(r + 0.005, r + 0.005, h * 0.5, P.glow(0x5a9cc8, 0.6), 36, 0, y + 0.08 + h / 2, 0));
    for (let i = 0; i < 14; i++) { const a = i / 14 * PI * 2; put(g, rot(B(0.05, h, 0.06, P.gun(), Math.cos(a) * (r + 0.02), y + 0.08 + h / 2, Math.sin(a) * (r + 0.02)), 0, -a, 0)); }
    y += 0.08 + h;
  }
  put(g, C(0.6, 0.7, 0.1, P.brass(), 36, 0, y + 0.05, 0));
  const cap = put(g, me(new THREE.SphereGeometry(0.55, 32, 12, 0, PI * 2, 0, PI / 2.6), P.cream(), 0, y + 0.08, 0));
  put(g, C(0.03, 0.05, 0.6, P.steel(), 8, 0, y + 0.65, 0));
  for (let i = 0; i < 3; i++) put(g, TORY(0.12 - i * 0.03, 0.012, P.brassPlain(), 0, y + 0.55 + i * 0.12, 0, 20));
  light(g, 0, y + 0.97, 0, BLUE, 0.04);
  // coolant risers + ladder + gauge box
  for (const a of [0.7, 2.2]) put(g, tube([[Math.cos(a) * 1.0, 0.3, Math.sin(a) * 1.0], [Math.cos(a) * 0.95, 1.2, Math.sin(a) * 0.95], [Math.cos(a) * 0.8, y - 0.2, Math.sin(a) * 0.8]], 0.04, P.copper(), 30));
  for (let i = 0; i < 8; i++) put(g, B(0.25, 0.025, 0.025, P.steel(), -0.85 + i * 0.0, 0.7 + i * 0.22, 0.5 - i * 0.0)).visible = false;
  const lad = new THREE.Group(); lad.visible = false;
  for (const s of [-1, 1]) put(lad, B(0.03, 1.8, 0.03, P.steel(), s * 0.12, 1.2, 0));
  for (let i = 0; i < 9; i++) put(lad, B(0.24, 0.02, 0.02, P.steel(), 0, 0.4 + i * 0.2, 0));
  put(g, B(0.35, 0.28, 0.2, P.copper(), 0.62, 0.33, 0.82)); put(g, CZ(0.07, 0.07, 0.02, P.cream(), 16, 0.62, 0.36, 0.93));
  light(g, 0.75, 0.26, 0.93, 0x7fe0a0, 0.02);
  return g;
}
export function quickShield() {
  const g = new THREE.Group();
  const b = put(g, shieldBase(0.9, 0.35)); const t = b.userData.top;
  put(g, C(0.18, 0.28, 0.5, P.gun(), 16, 0, t + 0.25, 0));
  put(g, C(0.2, 0.2, 0.05, P.brassPlain(), 16, 0, t + 0.5, 0));
  const cy = t + 1.2;
  // fork holding the outer ring
  for (const s of [-1, 1]) put(g, tube([[0, t + 0.45, 0], [s * 0.5, t + 0.5, 0], [s * 0.95, cy - 0.4, 0], [s * 1.0, cy, 0]], 0.05, P.brassPlain(), 24));
  // core (soft, not white)
  put(g, S(0.2, P.glow(0x4f9ccc, 0.9), 0, cy, 0, 24, 18));
  put(g, S(0.24, P.wire(0x8fc8e8, 0.25), 0, cy, 0, 12, 8));
  for (const s of [-1, 1]) put(g, C(0.06, 0.09, 0.14, P.dark(), 12, 0, cy + s * 0.27, 0)).rotation.x = s < 0 ? 0 : PI;
  // three gimbal rings with light strips + counterweights
  const rings = [[0.95, 0, 0, 0], [0.78, PI / 2, 0.5, 0], [0.6, 0.4, PI / 2, 0.3]];
  for (const [R, rx, ry, rz] of rings) {
    const rg = new THREE.Group(); rg.position.y = cy; rg.rotation.set(rx, ry, rz); put(g, rg);
    const ring = put(rg, me(new THREE.TorusGeometry(R, 0.055, 12, 64), P.brass()));
    ring.scale.z = 1.6;
    for (let i = 0; i < 16; i++) { const a = i / 16 * PI * 2; const seg = put(rg, B(0.11, 0.02, 0.03, P.glow(BLUE, 1.1), Math.cos(a) * (R + 0.055), Math.sin(a) * (R + 0.055), 0)); seg.rotation.z = a + PI / 2; }
    for (const a of [0, PI]) { put(rg, B(0.12, 0.12, 0.16, P.gun(), Math.cos(a + 0.8) * R, Math.sin(a + 0.8) * R, 0)).rotation.z = a + 0.8; }
    for (const a of [PI / 2, -PI / 2]) put(rg, CX(0.04, 0.04, 0.2, P.steel(), 8, Math.cos(a) * R, Math.sin(a) * R, 0)).rotation.set(0, 0, a);
  }
  put(g, tube([[0.6, 0.35, 0.6], [0.4, t + 0.1, 0.3], [0.15, t + 0.35, 0.1]], 0.03, P.rubber(), 16));
  return g;
}

// ======================= ARMOUR =======================
// shared backing frame (hull rib section) – plates stand like a wall section seen from the front
function hullFrame(w = 2.4, h = 1.7) {
  const g = new THREE.Group();
  put(g, B(w + 0.2, 0.14, 0.5, P.dark(), 0, 0.07, -0.1));
  for (const x of [-w / 2, 0, w / 2]) put(g, B(0.1, h, 0.12, P.gun(), x, h / 2 + 0.1, -0.22));
  put(g, B(w, 0.08, 0.1, P.gun(), 0, h + 0.1, -0.22));
  return g;
}
export function layeredPlating() {
  const g = new THREE.Group(); put(g, hullFrame(2.4, 1.8));
  put(g, B(2.3, 1.75, 0.05, P.dark(), 0, 1.0, -0.12));
  const rows = 6, pw = 0.46;
  for (let r = 0; r < rows; r++) {
    const y = 0.42 + r * 0.28, off = (r % 2) * pw / 2, z = 0.02 + (rows - r) * 0.0;
    for (let c = -4; c <= 4; c++) {
      let x0 = c * pw + off - pw / 2, x1 = x0 + pw;
      x0 = Math.max(x0, -1.15); x1 = Math.min(x1, 1.15); if (x1 - x0 < 0.08) continue;
      const x = (x0 + x1) / 2, w = x1 - x0 - 0.015;
      const m = rand() < 0.12 ? P.copper() : (r % 2 ? P.cream2() : P.cream());
      const pl = new THREE.Group(); pl.position.set(x, y, z + 0.05 * r * 0); pl.rotation.x = -0.22; put(g, pl);
      put(pl, B(w, 0.4, 0.035, m, 0, 0, 0.04));
      put(pl, B(w, 0.03, 0.04, P.brassPlain(), 0, -0.19, 0.06));
      for (const k of [-0.32, 0, 0.32]) if (Math.abs(k) < w / 2) put(pl, S(0.02, P.brassPlain(), k * w, 0.15, 0.06, 6, 4));
    }
  }
  put(g, B(2.5, 0.09, 0.2, P.brass(), 0, 2.02, 0.02));
  for (const x of [-1.22, 1.22]) put(g, B(0.09, 1.95, 0.2, P.brass(), x, 1.05, 0.02));
  for (const x of [-1.22, 1.22]) for (let i = 0; i < 8; i++) put(g, S(0.025, P.steel(), x, 0.2 + i * 0.25, 0.13, 6, 4));
  return g;
}
export function heavyPlating() {
  const g = new THREE.Group(); put(g, hullFrame(2.2, 1.8));
  for (let i = 0; i < 3; i++) {
    const x = -0.75 + i * 0.75;
    const s = put(g, prism([[-0.22, 0.12], [0.2, 0.12], [0.26, 0.25], [0.26, 1.78], [0.2, 1.9], [-0.22, 1.9]], 0.7, i === 1 ? P.gun() : P.dark(), 0.03));
    s.position.x = x;
    // weld seam + bolts
    for (let k = 0; k < 6; k++) { put(g, C(0.05, 0.05, 0.05, P.steel(), 6, x - 0.26, 0.35 + k * 0.29, 0.27)).rotation.x = PI / 2; put(g, C(0.05, 0.05, 0.05, P.steel(), 6, x + 0.26, 0.35 + k * 0.29, 0.27)).rotation.x = PI / 2; }
    put(g, B(0.4, 0.06, 0.02, P.black(), x, 1.5, 0.27));
  }
  // brass strap + hazard skirt + lifting eyes
  put(g, B(2.35, 0.24, 0.1, P.brass(), 0, 1.05, 0.31)).rotation.z = -0.08;
  for (let i = 0; i < 8; i++) put(g, CZ(0.045, 0.045, 0.06, P.steel(), 6, -1.05 + i * 0.3, 1.05 + (1.05 - i * 0.3) * 0.08 * 0.99, 0.37));
  put(g, B(2.3, 0.16, 0.06, P.hazard(), 0, 0.22, 0.28));
  for (const x of [-0.75, 0.75]) put(g, TOR(0.08, 0.022, P.steel(), x, 2.0, 0.05, 16));
  return g;
}
export function lightPlating() {
  const g = new THREE.Group();
  // open lattice frame (lightening holes) behind thin panels
  const fr = new THREE.Group(); put(g, fr);
  put(fr, B(2.5, 0.1, 0.3, P.dark(), 0, 0.05, -0.1));
  for (const x of [-1.2, -0.4, 0.4, 1.2]) {
    put(fr, B(0.08, 1.8, 0.08, P.brassPlain(), x, 0.95, -0.12));
    for (let k = 0; k < 5; k++) put(fr, TOR(0.06, 0.015, P.gun(), x, 0.3 + k * 0.33, -0.08, 12));
  }
  for (const y of [0.2, 1.0, 1.8]) put(fr, B(2.45, 0.06, 0.06, P.brassPlain(), 0, y, -0.12));
  // thin panels with stamped ribs, clips and stencils – one hinged open
  const cols = [-0.8, 0, 0.8];
  for (let i = 0; i < 3; i++) for (let j = 0; j < 2; j++) {
    const x = cols[i], y = 0.6 + j * 0.8;
    const open = i === 2 && j === 1;
    const pg = new THREE.Group(); pg.position.set(x - 0.38, y, 0); put(g, pg);
    if (open) pg.rotation.y = -1.0;
    const m = (i + j) % 2 ? P.cream2() : P.cream();
    put(pg, B(0.76, 0.76, 0.03, m, 0.38, 0, 0));
    for (let k = 0; k < 4; k++) put(pg, B(0.6, 0.03, 0.015, m, 0.38, -0.27 + k * 0.18, 0.02));
    put(pg, B(0.76, 0.03, 0.018, P.brassPlain(), 0.38, 0.37, 0.016)); put(pg, B(0.76, 0.03, 0.018, P.brassPlain(), 0.38, -0.37, 0.016));
    for (const cy of [-0.25, 0.25]) put(pg, B(0.05, 0.1, 0.04, P.dark(), 0.02, cy, 0.02));
    for (const cy of [-0.3, 0.3]) put(pg, B(0.06, 0.06, 0.04, P.steel(), 0.72, cy, 0.025));
    put(pg, B(0.16, 0.05, 0.012, P.glow(0xffb060, 0.0), 0.6, -0.31, 0.02)).material = P.hazard();
  }
  put(g, B(2.5, 0.05, 0.06, P.copper(), 0, 1.98, 0));
  // spare panel leaning, showing how thin it is
  const sp = put(g, B(0.7, 0.7, 0.025, P.cream(), 1.55, 0.4, 0.35)); sp.rotation.set(-0.15, -0.6, 0.05);
  return g;
}

// ======================= ENGINES =======================
function bell(rIn, rOut, len, m, seg = 40) {
  const pts = []; for (let i = 0; i <= 12; i++) { const t = i / 12; pts.push([rIn + (rOut - rIn) * Math.pow(t, 1.7), -t * len]); }
  const o = lathe(pts, m, seg); o.material = m; return o;
}
function plume(len, r, color) {
  const g = new THREE.Group();
  const c1 = me(new THREE.CylinderGeometry(r, r * 0.25, len, 24, 1, true), P.plume(color)); c1.position.y = -len / 2; put(g, c1);
  const c2 = me(new THREE.CylinderGeometry(r * 0.6, r * 0.1, len * 0.6, 24, 1, true), P.plume(color)); c2.position.y = -len * 0.3; put(g, c2);
  return noShadow(g);
}
// engines are built along -Y (exhaust down) then laid on their side by the presenter yaw/pitch
function engineMount(g, len) { }
export function ionDrive() {
  const g = new THREE.Group(); const E = new THREE.Group(); E.rotation.x = PI / 2; E.position.y = 0.9; put(g, E); // exhaust toward +Z
  // body
  put(E, C(0.62, 0.62, 1.2, P.cream(), 32, 0, 0.6, 0));
  for (let i = 0; i < 12; i++) { const a = i / 12 * PI * 2; put(E, rot(B(0.04, 1.2, 0.05, P.brassPlain(), Math.cos(a) * 0.63, 0.6, Math.sin(a) * 0.63), 0, -a, 0)); }
  put(E, C(0.66, 0.66, 0.08, P.brass(), 32, 0, 1.2, 0)); put(E, C(0.66, 0.66, 0.08, P.brass(), 32, 0, 0.02, 0));
  put(E, C(0.5, 0.6, 0.2, P.dark(), 32, 0, 1.33, 0));
  // xenon tanks ring
  for (let i = 0; i < 4; i++) { const a = i / 4 * PI * 2 + PI / 4; put(E, S(0.22, P.copper(), Math.cos(a) * 0.62, 1.0, Math.sin(a) * 0.62, 16, 12)); put(E, C(0.23, 0.23, 0.03, P.brassPlain(), 16, Math.cos(a) * 0.62, 1.0, Math.sin(a) * 0.62)); }
  // radiator fins
  for (const a of [0, PI]) { const f = put(E, B(0.7, 0.9, 0.03, P.gun(), Math.cos(a) * 0.95, 0.55, Math.sin(a) * 0.95)); f.rotation.y = -a; for (let k = 0; k < 6; k++) put(E, B(0.68, 0.02, 0.05, P.copper(), Math.cos(a) * 0.95, 0.18 + k * 0.15, Math.sin(a) * 0.95)).rotation.y = -a; }
  // nozzle: wide shallow ring with ion grid
  put(E, C(0.7, 0.62, 0.25, P.gun(), 40, 0, -0.12, 0, true));
  put(E, TORY(0.7, 0.05, P.brassPlain(), 0, -0.25, 0, 48));
  put(E, C(0.6, 0.6, 0.02, P.glow(0x5aa8d8, 1.2), 40, 0, -0.04, 0));
  const grid = put(E, me(new THREE.CircleGeometry(0.585, 40), gridMat(), 0, -0.07, 0)); grid.rotation.x = PI / 2;
  put(E, plume(1.8, 0.58, 0x3a78b0)).position.y = -0.25;
  boltRing(E, 0.66, 16, -0.25, P.brassPlain(), 0.025);
  return g;
}
function gridMat() {
  return mk('ionGrid', () => { const t = ctex('gridT', 128, 128, (g, w, h) => { g.fillStyle = '#000'; g.fillRect(0, 0, w, h); for (let y = 0; y < h; y += 10) for (let x = (y / 10 % 2) * 5; x < w; x += 10) { g.fillStyle = '#ffffff'; g.beginPath(); g.arc(x, y, 4.2, 0, 7); g.fill(); } }); return new THREE.MeshStandardMaterial({ color: 0x2a2826, emissive: 0x8fc8e8, emissiveMap: t, emissiveIntensity: 2.0, metalness: 0.7, roughness: 0.4, side: THREE.DoubleSide }); });
}
export function burner() {
  const g = new THREE.Group(); const E = new THREE.Group(); E.rotation.x = PI / 2; E.position.y = 0.9; put(g, E);
  // combustion chamber + injector dome
  put(E, C(0.3, 0.3, 0.55, P.copper(), 24, 0, 0.75, 0));
  put(E, me(new THREE.SphereGeometry(0.34, 24, 12, 0, PI * 2, 0, PI / 2), P.brass(), 0, 1.02, 0));
  put(E, C(0.36, 0.36, 0.05, P.brassPlain(), 24, 0, 1.02, 0)); boltRing(E, 0.34, 14, 1.05, P.steel(), 0.02);
  // turbopump + tanks + lines
  put(E, C(0.16, 0.16, 0.4, P.gun(), 16, 0.48, 0.95, 0)); put(E, C(0.19, 0.19, 0.06, P.brassPlain(), 16, 0.48, 1.12, 0));
  put(E, CX(0.1, 0.1, 0.3, P.dark(), 12, 0.42, 0.75, 0.0));
  put(E, B(0.25, 0.3, 0.25, P.cream(), -0.5, 1.0, 0.1));
  put(E, tube([[0.48, 0.75, 0], [0.4, 0.55, 0.15], [0.3, 0.6, 0.25]], 0.04, P.copper(), 16));
  put(E, tube([[-0.5, 0.85, 0.1], [-0.4, 0.6, 0.25], [-0.28, 0.6, 0.25]], 0.04, P.copper(), 16));
  put(E, tube([[0.48, 1.15, 0], [0.2, 1.35, 0.1], [0, 1.4, 0]], 0.035, P.steel(), 16));
  // gimbal actuators
  for (const s of [-1, 1]) { put(E, rot(C(0.035, 0.035, 0.6, P.steel(), 8, s * 0.42, 0.42, -0.2), 0, 0, s * 0.5)); put(E, rot(C(0.06, 0.06, 0.25, P.gun(), 8, s * 0.5, 0.58, -0.2), 0, 0, s * 0.5)); }
  // throat + bell with cooling tubes
  put(E, C(0.18, 0.3, 0.25, P.copper(), 24, 0, 0.38, 0));
  const bl = put(E, bell(0.18, 0.72, 1.3, mk('bellM', () => { const t = ctex('bellT', 128, 64, (g, w, h) => { noise(g, w, h, [170, 100, 60], 40, 0.06); for (let x = 0; x < w; x += 4) { g.fillStyle = 'rgba(40,18,6,0.6)'; g.fillRect(x, 0, 1, h); g.fillStyle = 'rgba(255,200,150,0.25)'; g.fillRect(x + 2, 0, 1, h); } for (let y = 0; y < h; y += 16) { g.fillStyle = 'rgba(30,20,10,0.5)'; g.fillRect(0, y, w, 2); } }); t.repeat.set(6, 1); return new THREE.MeshStandardMaterial({ map: t, bumpMap: t, bumpScale: 1, roughness: 0.4, metalness: 0.8, side: THREE.DoubleSide }); })));
  bl.position.y = 0.25;
  for (const y of [0.0, -0.45, -0.85]) { const rr_ = 0.18 + (0.72 - 0.18) * Math.pow((0.25 - y) / 1.3, 1.7); put(E, TORY(rr_ + 0.02, 0.025, P.brassPlain(), 0, y, 0, 40)); }
  // inner glow
  const inner = put(E, bell(0.16, 0.68, 1.2, mk('bellGlow', () => new THREE.MeshBasicMaterial({ color: 0xff8a30, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }))));
  inner.position.y = 0.22; noShadow(inner);
  put(E, C(0.15, 0.15, 0.02, P.glow(0xffa040, 1.5), 16, 0, 0.27, 0));
  put(E, plume(1.8, 0.66, 0xb05a18)).position.y = -1.0;
  return g;
}
export function gyroDrive() {
  const g = new THREE.Group(); const E = new THREE.Group(); E.rotation.x = PI / 2; E.position.y = 1.0; put(g, E);
  put(E, C(0.4, 0.45, 0.9, P.dark(), 28, 0, 0.45, 0));
  for (let i = 0; i < 10; i++) { const a = i / 10 * PI * 2; put(E, rot(B(0.04, 0.9, 0.05, P.copper(), Math.cos(a) * 0.43, 0.45, Math.sin(a) * 0.43), 0, -a, 0)); }
  put(E, C(0.48, 0.48, 0.06, P.brass(), 28, 0, 0.92, 0));
  put(E, me(new THREE.SphereGeometry(0.4, 24, 10, 0, PI * 2, 0, PI / 2), P.cream(), 0, 0.92, 0));
  put(E, C(0.42, 0.42, 0.12, P.brass(), 28, 0, 0.0, 0));
  const bl = put(E, bell(0.36, 0.55, 0.45, P.gun())); bl.material = mk('gunDS', () => { const m = P.gun().clone(); m.side = THREE.DoubleSide; return m; });
  const inner = put(E, bell(0.34, 0.52, 0.42, mk('bellGlowB', () => new THREE.MeshBasicMaterial({ color: 0x4a90c8, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })))); noShadow(inner);
  put(E, C(0.3, 0.3, 0.02, P.glow(0x6ab0e0, 1.3), 24, 0, -0.02, 0));
  put(E, plume(1.6, 0.5, 0x3a78b0)).position.y = -0.42;
  // two gyro rings on pivots around the engine
  for (const [R, tilt, ax] of [[0.95, 0.35, 'x'], [1.15, -0.5, 'z']]) {
    const rg = new THREE.Group(); rg.position.y = 0.4; put(E, rg);
    if (ax === 'x') rg.rotation.x = tilt; else rg.rotation.z = tilt;
    const ring = put(rg, me(new THREE.TorusGeometry(R, 0.06, 12, 64), P.brass())); ring.rotation.x = PI / 2; ring.scale.z = 1.8;
    for (let i = 0; i < 12; i++) { const a = i / 12 * PI * 2; put(rg, B(0.06, 0.04, 0.12, P.glow(BLUE, 1.0), Math.cos(a) * (R + 0.06), 0, Math.sin(a) * (R + 0.06))).rotation.y = -a; }
    for (const a of [0, PI]) { put(rg, CX(0.04, 0.04, R - 0.4, P.steel(), 8, Math.cos(a) * (R + 0.4) / 2, 0, 0)); put(rg, S(0.09, P.gun(), Math.cos(a) * R, 0, 0, 12, 8)); }
  }
  return g;
}
// NEW early: twin vector thrusters
export function twinThrusters() {
  const g = new THREE.Group();
  put(g, B(1.6, 0.18, 0.7, P.dark(), 0, 0.09, 0));
  put(g, B(1.5, 0.35, 0.55, P.cream(), 0, 0.35, -0.05));
  for (let i = 0; i < 3; i++) put(g, B(0.5, 0.05, 0.02, P.vent(), 0, 0.28 + i * 0.08, 0.23));
  put(g, C(0.16, 0.16, 0.5, P.copper(), 16, 0, 0.75, -0.1)).rotation.z = PI / 2;
  for (const s of [-1, 1]) {
    const pod = new THREE.Group(); pod.position.set(s * 0.55, 0.85, 0); pod.rotation.x = 0.15; put(g, pod);
    put(pod, CX(0.09, 0.09, 0.3, P.brassPlain(), 12, -s * 0.12, -0.05, 0));
    put(pod, CZ(0.22, 0.22, 0.5, P.cream(), 20, 0, 0, -0.1));
    put(pod, CZ(0.235, 0.235, 0.05, P.brass(), 20, 0, 0, 0.12)); put(pod, CZ(0.235, 0.235, 0.05, P.brass(), 20, 0, 0, -0.3));
    put(pod, CZ(0.17, 0.22, 0.15, P.gun(), 20, 0, 0, 0.22));
    const E = new THREE.Group(); E.rotation.x = -PI / 2; E.position.z = 0.28; put(pod, E);
    const bl = put(E, bell(0.12, 0.25, 0.35, mk('gunDS', () => { const m = P.gun().clone(); m.side = THREE.DoubleSide; return m; })));
    const inner = put(E, bell(0.11, 0.23, 0.33, mk('bellGlowW', () => new THREE.MeshBasicMaterial({ color: 0xff9040, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })))); noShadow(inner);
    put(E, C(0.1, 0.1, 0.02, P.glow(0xffa050, 1.4), 16, 0, -0.02, 0));
    put(E, plume(0.8, 0.2, 0x8a4a18)).position.y = -0.33;
    light(pod, s * 0.23, 0.12, -0.1, 0x7fe0a0, 0.02);
  }
  return g;
}
// NEW late: fusion torch
export function fusionTorch() {
  const g = new THREE.Group(); const E = new THREE.Group(); E.rotation.x = PI / 2; E.position.y = 1.05; put(g, E);
  // reactor sphere + shielding
  put(E, S(0.62, P.cream(), 0, 1.55, 0, 32, 20));
  for (let i = 0; i < 8; i++) { const r = put(E, TOR(0.63, 0.025, P.brassPlain(), 0, 1.55, 0, 40)); r.rotation.y = i / 8 * PI; }
  put(E, TORY(0.66, 0.06, P.brass(), 0, 1.55, 0, 48));
  for (let i = 0; i < 6; i++) { const a = i / 6 * PI * 2; put(E, CX(0.08, 0.08, 0.3, P.copper(), 10, Math.cos(a) * 0.75, 1.55, Math.sin(a) * 0.75)).rotation.set(0, -a, -PI / 2); }
  put(E, C(0.3, 0.45, 0.4, P.gun(), 24, 0, 0.95, 0));
  // spine + magnetic nozzle rings (open nozzle)
  for (let i = 0; i < 3; i++) { const a = i / 3 * PI * 2; put(E, B(0.07, 1.4, 0.07, P.dark(), Math.cos(a) * 0.62, 0.1, Math.sin(a) * 0.62)); }
  for (let i = 0; i < 5; i++) {
    const y = 0.65 - i * 0.28, R = 0.36 + i * 0.07;
    put(E, TORY(R, 0.07, P.coil(), 0, y, 0, 40));
    put(E, TORY(R, 0.075, P.glow(0x7ab8e8, 0.0), 0, y, 0, 40)).visible = false;
    put(E, TORY(R + 0.09, 0.015, P.glow(BLUE, 1.2), 0, y, 0, 40));
    for (let k = 0; k < 3; k++) { const a = k / 3 * PI * 2; put(E, B(0.18 + i * 0.07, 0.04, 0.04, P.steel(), Math.cos(a) * (R + 0.62) / 2, y, Math.sin(a) * (R + 0.62) / 2)).rotation.y = -a; }
  }
  put(E, C(0.05, 0.1, 1.4, P.glow(0x9ccbef, 0.9), 16, 0, 0.0, 0));
  put(E, plume(2.6, 0.5, 0x3a6aa8)).position.y = -0.6;
  put(E, plume(1.6, 0.18, 0x8ab0d8)).position.y = -0.55;
  // radiator panels
  for (const s of [-1, 1]) { const rp = put(E, B(0.04, 1.0, 0.9, P.gun(), s * 1.05, 1.55, 0)); for (let k = 0; k < 7; k++) put(E, B(0.06, 0.02, 0.88, P.copper(), s * 1.05, 1.1 + k * 0.15, 0)); put(E, B(0.4, 0.08, 0.08, P.steel(), s * 0.82, 1.55, 0)); }
  return g;
}

// ======================= SPECIALS =======================
export function targetingComputer() {
  const g = new THREE.Group();
  put(g, B(1.5, 0.12, 1.1, P.dark(), 0, 0.06, 0));
  put(g, B(1.3, 0.8, 0.9, P.cream(), 0, 0.52, 0));
  put(g, B(1.34, 0.06, 0.94, P.brass(), 0, 0.94, 0));
  // front: screen, LEDs, vents, keypad
  put(g, B(0.6, 0.4, 0.05, P.dark(), -0.25, 0.6, 0.46)); put(g, B(0.52, 0.32, 0.02, P.screen('#7fe0a0'), -0.25, 0.6, 0.49));
  for (let r = 0; r < 3; r++) for (let c = 0; c < 5; c++) light(g, 0.22 + c * 0.08, 0.75 - r * 0.07, 0.46, pick([0x7fe0a0, 0xffb060, 0xff7040, 0x8fc8e8]), 0.018, 1.8);
  for (let i = 0; i < 3; i++) put(g, B(0.4, 0.04, 0.02, P.vent(), 0.38, 0.38 - i * 0.06 + 0.06, 0.46));
  put(g, rot(B(0.7, 0.04, 0.2, P.gun(), -0.25, 0.3, 0.55), 0.3, 0, 0));
  for (let i = 0; i < 6; i++) put(g, B(0.07, 0.02, 0.05, P.brassPlain(), -0.5 + i * 0.1, 0.33, 0.57));
  for (const s of [-1, 1]) for (let i = 0; i < 4; i++) put(g, B(0.02, 0.5, 0.06, P.vent(), s * 0.66, 0.52, -0.3 + i * 0.18));
  // sensor head on a yoke
  put(g, C(0.3, 0.35, 0.12, P.gun(), 24, 0, 1.03, -0.05));
  const hd = new THREE.Group(); hd.position.set(0, 1.4, -0.05); hd.rotation.y = 0.25; put(g, hd);
  for (const s of [-1, 1]) put(hd, B(0.08, 0.45, 0.2, P.brass(), s * 0.45, -0.12, 0));
  put(hd, CX(0.32, 0.32, 0.75, P.cream(), 28, 0, 0, 0));
  put(hd, CX(0.34, 0.34, 0.05, P.brassPlain(), 28, 0.32, 0, 0)); put(hd, CX(0.34, 0.34, 0.05, P.brassPlain(), 28, -0.32, 0, 0));
  put(hd, CZ(0.24, 0.28, 0.2, P.dark(), 24, 0, 0, 0.3));
  put(hd, CZ(0.2, 0.2, 0.02, P.lens(0x3a8ab8), 24, 0, 0, 0.41));
  put(hd, TOR(0.21, 0.015, P.glow(0xff7040, 1.4), 0, 0, 0.415, 32));
  put(hd, CZ(0.06, 0.06, 0.02, P.glow(0xff9a70, 1.2), 12, 0, 0, 0.425));
  for (const s of [-1, 1]) { put(hd, CZ(0.07, 0.08, 0.3, P.gun(), 12, s * 0.55, 0.18, 0.15)); put(hd, CZ(0.05, 0.05, 0.02, P.lens(), 12, s * 0.55, 0.18, 0.31)); put(hd, B(0.2, 0.05, 0.05, P.steel(), s * 0.45, 0.18, 0.05)); }
  put(hd, C(0.008, 0.008, 0.5, P.steel(), 4, 0.15, 0.5, -0.1)); light(hd, 0.15, 0.76, -0.1, 0xff7040, 0.025);
  // cable bundle
  for (const k of [0, 1, 2]) put(g, tube([[0.3 + k * 0.05, 0.94, -0.3], [0.45 + k * 0.05, 1.2, -0.25], [0.35, 1.35, -0.12]], 0.022, k === 1 ? P.copper() : P.rubber(), 16));
  return g;
}
function drone(sc = 1) {
  const d = new THREE.Group(); d.scale.setScalar(sc);
  const body = put(d, S(0.22, P.cream(), 0, 0, 0, 20, 14)); body.scale.set(1.2, 0.7, 1.2);
  put(d, TORY(0.26, 0.03, P.brassPlain(), 0, 0, 0, 24));
  put(d, CZ(0.07, 0.07, 0.04, P.lens(0x3a8ab8), 12, 0, 0.02, 0.25));
  for (let i = 0; i < 4; i++) {
    const a = i / 4 * PI * 2 + PI / 4, x = Math.cos(a) * 0.42, z = Math.sin(a) * 0.42;
    put(d, rot(B(0.3, 0.03, 0.05, P.gun(), Math.cos(a) * 0.28, 0, Math.sin(a) * 0.28), 0, -a, 0));
    put(d, TORY(0.13, 0.025, P.dark(), x, 0.02, z, 20));
    for (let k = 0; k < 3; k++) put(d, rot(B(0.22, 0.008, 0.04, P.steel(), x, 0.03, z), 0, k * 1.05, 0));
    put(d, C(0.025, 0.025, 0.05, P.brassPlain(), 8, x, 0.03, z));
  }
  // arm with tool
  put(d, tube([[0, -0.12, 0.1], [0, -0.25, 0.25], [0, -0.22, 0.4]], 0.02, P.steel(), 12));
  put(d, CZ(0.03, 0.02, 0.1, P.copper(), 8, 0, -0.22, 0.45));
  light(d, 0.16, 0.06, 0.18, 0x7fe0a0, 0.018, 2);
  return d;
}
export function repairDrones() {
  const g = new THREE.Group();
  put(g, B(2.2, 0.16, 1.6, P.dark(), 0, 0.08, 0));
  put(g, B(2.1, 0.08, 1.5, P.gun(), 0, 0.2, 0));
  put(g, B(2.12, 0.05, 0.08, P.hazard(), 0, 0.22, 0.75));
  const pads = [[-0.6, -0.3], [0.1, -0.35], [-0.35, 0.4]];
  for (const [x, z] of pads) {
    put(g, C(0.34, 0.36, 0.06, P.cream(), 28, x, 0.27, z));
    put(g, C(0.28, 0.28, 0.01, P.hazard(), 28, x, 0.305, z));
    put(g, C(0.22, 0.22, 0.012, P.dark(), 28, x, 0.31, z));
    for (let i = 0; i < 6; i++) { const a = i / 6 * PI * 2; light(g, x + Math.cos(a) * 0.33, 0.31, z + Math.sin(a) * 0.33, BLUE, 0.016, 1.6); }
    put(g, C(0.05, 0.05, 0.25, P.steel(), 8, x + 0.3, 0.42, z - 0.25)); put(g, B(0.15, 0.04, 0.04, P.steel(), x + 0.24, 0.55, z - 0.25));
  }
  for (const [x, z] of pads.slice(0, 2)) { const d = put(g, drone(1)); d.position.set(x, 0.42, z); d.rotation.y = rr(-0.5, 0.5); }
  // tool rack + crates + charging cabinet
  put(g, B(0.4, 0.7, 0.3, P.copper(), 0.75, 0.58, -0.45));
  put(g, B(0.3, 0.2, 0.02, P.screen('#ffb060'), 0.75, 0.7, -0.29));
  for (let i = 0; i < 3; i++) light(g, 0.65 + i * 0.1, 0.42, -0.29, 0x7fe0a0, 0.018);
  for (let i = 0; i < 4; i++) put(g, B(0.03, 0.25, 0.03, P.steel(), 0.55 + i * 0.1, 1.05, -0.45));
  put(g, B(0.3, 0.2, 0.25, P.cream(), 0.75, 0.33, 0.35)); put(g, B(0.25, 0.18, 0.2, P.brass(), 0.7, 0.52, 0.35));
  put(g, tube([[0.6, 0.28, -0.3], [0.3, 0.26, -0.2], [0.1, 0.29, -0.35]], 0.02, P.rubber(), 12));
  // a drone flying out, welding a hull plate
  const fly = put(g, drone(1.05)); fly.position.set(0.35, 1.15, 0.45); fly.rotation.set(0.25, -0.5, 0.1);
  const pl = put(g, B(0.5, 0.35, 0.04, P.cream2(), 0.15, 0.85, 0.85)); pl.rotation.set(-0.2, -0.4, 0.1);
  put(g, S(0.04, P.glow(0xffd080, 2.0), 0.2, 0.9, 0.8, 10, 8));
  for (let i = 0; i < 7; i++) { const sp = put(g, B(0.008, 0.008, rr(0.05, 0.12), P.glow(0xffb060, 2), 0.2 + rr(-0.1, 0.1), 0.9 + rr(-0.15, 0.05), 0.8 + rr(0, 0.12))); sp.rotation.set(rr(-1, 1), rr(-1, 1), 0); }
  return g;
}
export function scanner() {
  const g = new THREE.Group();
  put(g, C(0.7, 0.8, 0.14, P.dark(), 32, 0, 0.07, 0)); boltRing(g, 0.74, 16, 0.15);
  put(g, C(0.5, 0.6, 0.35, P.cream(), 32, 0, 0.32, 0));
  put(g, TORY(0.52, 0.03, P.brassPlain(), 0, 0.5, 0, 40));
  for (let i = 0; i < 30; i++) { const a = i / 30 * PI * 2; put(g, rot(B(0.04, 0.05, 0.04, P.steel(), Math.cos(a) * 0.48, 0.52, Math.sin(a) * 0.48), 0, -a, 0)); }
  const yk = new THREE.Group(); yk.position.y = 0.55; yk.rotation.y = 0.35; put(g, yk);
  put(yk, C(0.3, 0.35, 0.2, P.gun(), 20, 0, 0.1, 0));
  for (const s of [-1, 1]) { put(yk, B(0.1, 0.75, 0.25, P.brass(), s * 0.42, 0.5, 0)); put(yk, CX(0.12, 0.12, 0.06, P.copper(), 16, s * 0.48, 0.8, 0)); }
  put(yk, B(0.84, 0.1, 0.25, P.gun(), 0, 0.2, 0));
  const dish = new THREE.Group(); dish.position.y = 0.85; dish.rotation.x = 0.55; put(yk, dish);
  put(dish, CX(0.08, 0.08, 0.92, P.steel(), 12, 0, 0, 0));
  put(dish, C(0.18, 0.25, 0.3, P.gun(), 16, 0, -0.15, 0)).rotation.x = 0;
  const dm = mk('dishM', () => { const t = ctex('dishT', 256, 256, plateDraw([214, 202, 176], 6, { chips: 0.6 })); return new THREE.MeshStandardMaterial({ map: t, bumpMap: t, bumpScale: 0.4, roughness: 0.6, metalness: 0.2, side: THREE.DoubleSide }); });
  const pts = []; for (let i = 0; i <= 14; i++) { const r = 1.15 * i / 14; pts.push([r, r * r * 0.32]); }
  put(dish, lathe(pts, dm, 48)).position.y = 0.05;
  put(dish, TORY(1.15, 0.035, P.brassPlain(), 0, 0.05 + 1.15 * 1.15 * 0.32, 0, 64));
  for (let i = 0; i < 12; i++) { const a = i / 12 * PI * 2; for (const k of [0.35, 0.7, 1.0]) { const r = 1.15 * k; put(dish, rot(B(0.02, 0.02, 0.18, P.brassPlain(), Math.cos(a) * r, r * r * 0.32 + 0.07, Math.sin(a) * r), 0, -a, 0)).visible = k > 0.5; } }
  for (const k of [0.45, 0.8]) { const r = 1.15 * k; put(dish, TORY(r, 0.012, P.brassPlain(), 0, r * r * 0.32 + 0.065, 0, 48)); }
  for (let i = 0; i < 3; i++) { const a = i / 3 * PI * 2 + 0.5; put(dish, tube([[Math.cos(a) * 1.05, 0.42, Math.sin(a) * 1.05], [0, 0.95, 0]], 0.015, P.steel(), 4)); }
  put(dish, C(0.07, 0.04, 0.2, P.copper(), 12, 0, 1.0, 0)); put(dish, C(0.05, 0.05, 0.02, P.glow(BLUE, 1.4), 12, 0, 0.9, 0));
  // little secondary bar antenna + lamps
  put(g, C(0.03, 0.03, 0.5, P.steel(), 6, -0.55, 0.6, -0.3)); put(g, B(0.5, 0.04, 0.06, P.gun(), -0.55, 0.85, -0.3));
  for (let i = 0; i < 5; i++) put(g, B(0.02, 0.12, 0.02, P.brassPlain(), -0.75 + i * 0.1, 0.92, -0.3));
  light(g, 0.4, 0.4, 0.4, 0x7fe0a0, 0.022); light(g, -0.4, 0.4, 0.4, 0xff7040, 0.022);
  return g;
}
export function jammer() {
  const g = new THREE.Group();
  put(g, B(1.2, 0.12, 1.0, P.dark(), 0, 0.06, 0));
  put(g, B(1.0, 0.55, 0.8, P.copper(), 0, 0.39, 0));
  for (let i = 0; i < 3; i++) put(g, B(0.7, 0.05, 0.02, P.vent(), 0, 0.3 + i * 0.1, 0.41));
  for (let i = 0; i < 3; i++) { put(g, CZ(0.06, 0.06, 0.02, P.cream(), 16, -0.3 + i * 0.3, 0.57, 0.41)); put(g, B(0.005, 0.05, 0.01, P.black(), -0.3 + i * 0.3, 0.59, 0.425)).rotation.z = rr(-1, 1); }
  put(g, B(0.3, 0.05, 0.02, P.glow(0xffb060, 1.0), 0.3, 0.2, 0.41));
  // lattice mast
  const mast = L.trussColumn(0.26, 2.0, P.brassPlain(), 0.25); mast.position.set(0, 0.66, 0); put(g, mast);
  // helix coil wound around mast
  const hp = []; for (let i = 0; i <= 120; i++) { const a = i / 120 * PI * 2 * 7; hp.push([Math.cos(a) * 0.28, 0.75 + i / 120 * 1.7, Math.sin(a) * 0.28]); }
  put(g, tube(hp, 0.018, P.copper(), 400));
  // stacked crossed dipole arrays
  for (const [y, len] of [[1.05, 1.5], [1.6, 1.15], [2.15, 0.8]]) {
    for (const ry of [0, PI / 2]) {
      const arr = new THREE.Group(); arr.position.y = 0.66 + y - 0.66 + 0.0; arr.rotation.y = ry + 0.35; put(g, arr);
      put(arr, B(len, 0.04, 0.04, P.gun(), 0, 0, 0));
      for (const s of [-1, 1]) { put(arr, S(0.05, P.brassPlain(), s * len / 2, 0, 0, 10, 8)); for (let k = 1; k < 4; k++) put(arr, B(0.015, 0.18, 0.015, P.steel(), s * len / 2 * k / 4, -0.09, 0)); }
    }
  }
  // top emitter + interference rings
  put(g, C(0.15, 0.1, 0.2, P.gun(), 16, 0, 2.76, 0));
  put(g, me(new THREE.ConeGeometry(0.09, 0.4, 12), P.cream(), 0, 3.05, 0));
  put(g, S(0.06, P.glow(0xffa050, 1.6), 0, 3.28, 0, 12, 10));
  for (let i = 0; i < 3; i++) noShadow(put(g, TORY(0.35 + i * 0.3, 0.012, P.add(0xc07030, 0.5 - i * 0.13), 0, 2.9 - i * 0.05, 0, 64)));
  for (let i = 0; i < 2; i++) noShadow(put(g, TORY(0.85 + i * 0.35, 0.01, P.add(0xc07030, 0.3 - i * 0.1), 0, 1.6, 0, 64)));
  put(g, tube([[0.45, 0.66, 0.2], [0.3, 0.9, 0.2], [0.14, 1.0, 0.1]], 0.025, P.rubber(), 12));
  return g;
}
export function crewQuarters() {
  const g = new THREE.Group();
  // cradle saddles
  for (const x of [-0.9, 0.9]) { put(g, B(0.25, 0.35, 1.3, P.dark(), x, 0.18, 0)); }
  put(g, B(2.4, 0.08, 1.4, P.gun(), 0, 0.04, 0));
  // pressure hull (horizontal cylinder) with ring frames
  const hullY = 0.95;
  put(g, CX(0.72, 0.72, 2.4, P.cream(), 40, 0, hullY, 0));
  for (const x of [-1.2, -0.6, 0, 0.6, 1.2]) put(g, CX(0.75, 0.75, 0.07, P.brass(), 40, x, hullY, 0));
  // end caps
  for (const s of [-1, 1]) { const cap = put(g, S(0.72, P.cream(), s * 1.2, hullY, 0, 32, 16)); cap.scale.x = 0.35; }
  // rows of warm portholes
  const pm = P.porthole();
  for (const row of [0.15, -0.3]) for (let i = 0; i < 8; i++) {
    const x = -1.05 + i * 0.3; if (Math.abs(x) < 0.05 && row < 0) continue;
    const a = row, y = hullY + Math.sin(a) * 0.72, z = Math.cos(a) * 0.72;
    const lit = rand() < 0.8;
    const w = put(g, CZ(0.075, 0.075, 0.03, lit ? pm : P.lens(0x101820), 16, x, y, z)); w.rotation.x = PI / 2 - a;
    const rim = put(g, TOR(0.085, 0.018, P.brassPlain(), x, y + Math.sin(a) * 0.012, z + Math.cos(a) * 0.012, 16)); rim.rotation.x = -a;
  }
  // airlock door at the front (middle) with hatch wheel and light
  const dz = 0.73;
  put(g, B(0.42, 0.62, 0.1, P.gun(), 0.0, hullY - 0.3, dz - 0.03));
  put(g, B(0.34, 0.54, 0.04, P.copper(), 0.0, hullY - 0.3, dz + 0.03));
  put(g, TOR(0.09, 0.015, P.brassPlain(), 0, hullY - 0.3, dz + 0.07, 16));
  for (let k = 0; k < 3; k++) put(g, rot(B(0.2, 0.015, 0.015, P.brassPlain(), 0, hullY - 0.3, dz + 0.07), 0, 0, k * 1.05));
  put(g, B(0.3, 0.03, 0.15, P.dark(), 0, hullY - 0.02, dz + 0.04));
  light(g, 0, hullY + 0.0, dz + 0.1, 0xffc070, 0.03, 2);
  for (let i = 0; i < 4; i++) put(g, B(0.3, 0.02, 0.03, P.steel(), 0, 0.12 + i * 0.1, dz + 0.12 + i * 0.0));
  put(g, B(0.025, 0.45, 0.025, P.steel(), -0.15, 0.3, dz + 0.12)); put(g, B(0.025, 0.45, 0.025, P.steel(), 0.15, 0.3, dz + 0.12));
  // nameplate
  put(g, B(0.4, 0.09, 0.01, mk('qplate', () => new THREE.MeshStandardMaterial({ map: ctex('qplateT', 128, 32, (c, w, h) => { c.fillStyle = '#2a2018'; c.fillRect(0, 0, w, h); c.fillStyle = '#e0b060'; c.font = 'bold 20px sans-serif'; c.fillText('QUARTERS', 10, 24); }), roughness: 0.5, metalness: 0.5 })), -0.55, hullY + 0.5, 0.52)).rotation.x = -0.75;
  // small Terrashell garden dome on top (life lives under glass)
  const top = hullY + 0.7;
  put(g, C(0.42, 0.48, 0.12, P.brass(), 32, 0.55, top, 0));
  put(g, C(0.4, 0.4, 0.04, L.M.dirt(), 32, 0.55, top + 0.07, 0));
  for (let i = 0; i < 4; i++) { const a = i * 1.6 + 0.3, r = 0.2; put(g, S(rr(0.07, 0.11), mk('leaf' + (i % 2), () => new THREE.MeshStandardMaterial({ color: i % 2 ? 0x4a7a32 : 0x6a8a3a, roughness: 0.9 })), 0.55 + Math.cos(a) * r, top + 0.15, Math.sin(a) * r, 10, 8)); }
  put(g, C(0.02, 0.025, 0.2, L.M.wood(), 6, 0.55, top + 0.18, 0)); put(g, S(0.12, mk('leaf0', () => 0), 0.55, top + 0.32, 0, 12, 10));
  put(g, S(0.025, P.glow(0xffc070, 2), 0.55, top + 0.42, 0.0, 8, 6));
  noShadow(put(g, me(new THREE.SphereGeometry(0.42, 32, 16, 0, PI * 2, 0, PI / 2), P.glass(0xbfe0ff, 0.16), 0.55, top + 0.06, 0)));
  for (let i = 0; i < 4; i++) { const r = put(g, me(new THREE.TorusGeometry(0.42, 0.01, 6, 32, PI), P.brassPlain(), 0.55, top + 0.06, 0)); r.rotation.y = i / 4 * PI; }
  // chimney/vent, antenna, water tank
  put(g, C(0.08, 0.08, 0.35, P.copper(), 12, -0.7, top + 0.1, -0.2)); put(g, C(0.11, 0.11, 0.04, P.dark(), 12, -0.7, top + 0.28, -0.2));
  put(g, C(0.01, 0.01, 0.7, P.steel(), 4, -0.3, top + 0.3, -0.3)); light(g, -0.3, top + 0.66, -0.3, 0xff7040, 0.025);
  put(g, CX(0.2, 0.2, 0.55, P.copper(), 16, -0.55, top - 0.02, 0.3));
  return g;
}
function miniFighter() {
  const f = new THREE.Group();
  put(f, prism([[-0.5, 0], [0.4, 0], [0.6, 0.06], [0.3, 0.16], [-0.45, 0.18]], 0.28, P.cream(), 0.02));
  put(f, S(0.08, P.lens(0x3a8ab8), 0, 0.17, 0.15, 12, 8)).scale.set(1, 0.6, 1.6);
  for (const s of [-1, 1]) { put(f, rot(B(0.5, 0.025, 0.28, P.brass(), s * 0.35, 0.07, -0.1), 0, s * 0.3, 0)); put(f, CZ(0.04, 0.04, 0.2, P.gun(), 8, s * 0.58, 0.07, 0.05)); }
  put(f, CZ(0.08, 0.1, 0.1, P.dark(), 12, 0, 0.09, -0.52));
  put(f, CZ(0.06, 0.06, 0.02, P.glow(BLUE, 1.2), 12, 0, 0.09, -0.58));
  return f;
}
export function fighterBay() {
  const g = new THREE.Group();
  const W = 1.8, H = 0.9, D = 2.0;
  put(g, B(W + 0.2, 0.12, D + 0.1, P.dark(), 0, 0.06, 0));
  // walls + roof (open front)
  for (const s of [-1, 1]) put(g, B(0.18, H, D, P.cream(), s * (W / 2), 0.12 + H / 2, 0));
  put(g, B(W + 0.18, 0.18, D, P.cream(), 0, 0.12 + H + 0.09, 0));
  put(g, B(W, H, 0.12, P.gun(), 0, 0.12 + H / 2, -D / 2 + 0.06));
  // dark lit interior deck
  put(g, B(W - 0.2, 0.04, D - 0.1, P.dark(), 0, 0.14, 0.05));
  const im = mk('bayInt', () => new THREE.MeshStandardMaterial({ color: 0x2a2420, roughness: 0.8 }));
  put(g, B(W - 0.18, H - 0.02, 0.02, im, 0, 0.12 + H / 2, -D / 2 + 0.13));
  for (let i = 0; i < 4; i++) put(g, B(0.25, 0.03, 0.08, P.glow(0xffd8a0, 1.2), -0.6 + i * 0.4, 0.12 + H - 0.03, -0.2));
  // runway lights + centre line
  for (let i = 0; i < 9; i++) { const z = -0.85 + i * 0.25; light(g, -0.55, 0.17, z, i % 2 ? 0xffb060 : BLUE, 0.02, 1.8); light(g, 0.55, 0.17, z, i % 2 ? 0xffb060 : BLUE, 0.02, 1.8); put(g, B(0.04, 0.005, 0.12, P.cream(), 0, 0.163, z)); }
  // launch lip with hazard + extended deck
  put(g, B(W + 0.2, 0.08, 0.5, P.gun(), 0, 0.1, D / 2 + 0.25));
  put(g, B(W - 0.2, 0.01, 0.12, P.hazard(), 0, 0.145, D / 2 + 0.05));
  // clamshell doors folded open above/below
  const dr = put(g, B(W + 0.1, 0.06, 0.55, P.brass(), 0, 0.12 + H + 0.35, D / 2 + 0.15)); dr.rotation.x = -0.9;
  for (let i = 0; i < 5; i++) put(g, B(0.04, 0.07, 0.52, P.gun(), -0.8 + i * 0.4, 0.12 + H + 0.36, D / 2 + 0.16)).rotation.x = -0.9;
  // fighters: one on catapult, one parked inside
  const f1 = put(g, miniFighter()); f1.rotation.y = 0; f1.position.set(0, 0.17, 0.75); f1.scale.setScalar(1.1);
  const f2 = put(g, miniFighter()); f2.position.set(0.3, 0.17, -0.5); f2.rotation.y = 0.3; f2.scale.setScalar(0.95);
  put(g, B(0.08, 0.02, 1.2, P.steel(), 0, 0.17, 0.6));
  // control room on the side with lit windows, crane on roof
  const cr = new THREE.Group(); cr.position.set(W / 2 + 0.3, 0.12, -0.3); put(g, cr);
  put(cr, B(0.45, 0.8, 0.9, P.copper(), 0, 0.4, 0));
  for (let i = 0; i < 3; i++) put(cr, B(0.02, 0.14, 0.2, P.porthole(), 0.23, 0.6, -0.28 + i * 0.28));
  put(cr, B(0.5, 0.05, 0.95, P.brass(), 0, 0.82, 0));
  put(g, B(0.08, 0.5, 0.08, P.gun(), -0.6, 1.45, -0.6)); put(g, rot(B(1.0, 0.07, 0.07, P.yellowish ? P.yellowish() : L.M.yellow(), -0.25, 1.68, -0.4), 0, -0.6, 0));
  put(g, C(0.006, 0.006, 0.4, P.steel(), 4, 0.15, 1.45, -0.15));
  for (const s of [-1, 1]) for (let i = 0; i < 5; i++) put(g, S(0.025, P.brassPlain(), s * (W / 2 + 0.095), 0.25 + i * 0.17, D / 2 - 0.05, 6, 4));
  put(g, B(0.5, 0.12, 0.01, P.hazard(), -0.55, 0.12 + H + 0.05, D / 2 + 0.005));
  return g;
}
export function relic() {
  const g = new THREE.Group();
  // player-made brass pedestal with restraint cables (no cage)
  put(g, C(0.75, 0.85, 0.14, P.dark(), 6, 0, 0.07, 0));
  put(g, C(0.6, 0.72, 0.3, P.brass(), 6, 0, 0.29, 0));
  boltRing(g, 0.66, 12, 0.45, P.steel(), 0.025);
  put(g, C(0.45, 0.55, 0.1, P.gun(), 6, 0, 0.49, 0));
  for (let i = 0; i < 6; i++) { const a = i / 6 * PI * 2 + PI / 6; put(g, rot(B(0.22, 0.12, 0.03, P.hazard(), Math.sin(a) * 0.66, 0.3, Math.cos(a) * 0.66), 0, a, 0)); }
  // the relic: carved monolith shard of ancient stone, hovering
  const R = new THREE.Group(); R.position.y = 1.55; R.rotation.set(0.15, 0.4, 0.12); put(g, R);
  const ob = put(R, me(new THREE.OctahedronGeometry(0.55, 0), P.rune())); ob.scale.set(0.7, 1.7, 0.7);
  // inset rings / bands (ancient)
  put(R, TORY(0.4, 0.025, P.stone(), 0, 0.0, 0, 6)).rotation.set(PI / 2, 0, PI / 6);
  // orbiting shards
  for (let i = 0; i < 7; i++) {
    const a = i / 7 * PI * 2, r = rr(0.75, 0.95);
    const sh = put(g, me(new THREE.TetrahedronGeometry(rr(0.07, 0.14), 0), i % 2 ? P.rune() : P.stone(), Math.cos(a) * r, 1.4 + rr(-0.5, 0.6), Math.sin(a) * r));
    sh.rotation.set(rand() * 3, rand() * 3, rand() * 3); sh.scale.y = 1.6;
  }
  // soft cold halo rings (not blown out)
  noShadow(put(g, TORY(0.65, 0.008, P.add(0x6aa0d8, 0.5), 0, 1.0, 0, 64)));
  noShadow(put(g, TORY(0.5, 0.006, P.add(0x6aa0d8, 0.35), 0, 2.2, 0, 64)));
  // emitter on the pedestal that holds it up
  put(g, C(0.2, 0.25, 0.08, P.copper(), 16, 0, 0.58, 0));
  put(g, C(0.13, 0.13, 0.02, P.glow(0x5a90c8, 0.7), 16, 0, 0.63, 0));
  noShadow(put(g, me(new THREE.CylinderGeometry(0.12, 0.25, 0.4, 24, 1, true), P.plume(0x2a4a70), 0, 0.84, 0))).rotation.x = PI;
  // tethers
  for (let i = 0; i < 3; i++) { const a = i / 3 * PI * 2; put(g, tube([[Math.cos(a) * 0.55, 0.5, Math.sin(a) * 0.55], [Math.cos(a) * 0.5, 0.85, Math.sin(a) * 0.5], [Math.cos(a) * 0.15, 0.98, Math.sin(a) * 0.15]], 0.012, P.steel(), 12)); }
  // tag
  put(g, B(0.25, 0.12, 0.01, mk('relicTag', () => new THREE.MeshStandardMaterial({ map: ctex('tagT', 64, 32, (c, w, h) => { c.fillStyle = '#d8c8a0'; c.fillRect(0, 0, w, h); c.fillStyle = '#402818'; c.font = 'bold 14px sans-serif'; c.fillText('FOUND', 8, 21); }), roughness: 0.8 })), 0.35, 0.3, 0.66)).rotation.y = 0.5;
  return g;
}

// ======================= catalogue + presenter =======================
export const PARTS = {
  phaser: { f: phaser, name: 'Phaser', yaw: -0.85, fill: 0.55 },
  h1: { f: pulseGuns, name: 'Pulse guns', yaw: -0.85, fill: 0.7 },
  h2: { f: heavyCannon, name: 'Heavy cannon', yaw: -0.85, fill: 0.8 },
  h3: { f: repeater, name: 'Repeater', yaw: -0.85, fill: 0.74 },
  h4: { f: lance, name: 'Lance', yaw: -0.85, fill: 0.82 },
  siege: { f: siegeBattery, name: 'Siege battery', yaw: -0.85, fill: 0.88 },
  rail: { f: railDriver, name: 'Rail driver', yaw: -0.85, fill: 0.88 },
  h5: { f: bubbleShield, name: 'Bubble shield', yaw: 0 },
  h6: { f: deepShield, name: 'Deep shield', yaw: 0.3 },
  h7: { f: quickShield, name: 'Quick shield', yaw: -0.3 },
  h8: { f: layeredPlating, name: 'Layered plating', yaw: -0.35 },
  h9: { f: heavyPlating, name: 'Heavy plating', yaw: -0.35 },
  h10: { f: lightPlating, name: 'Light plating', yaw: -0.35 },
  h11: { f: ionDrive, name: 'Ion drive', yaw: -1.9 },
  h12: { f: burner, name: 'Burner', yaw: -1.9 },
  h13: { f: gyroDrive, name: 'Gyro drive', yaw: -1.9 },
  twin: { f: twinThrusters, name: 'Twin thrusters', yaw: 1.0 },
  fusion: { f: fusionTorch, name: 'Fusion torch', yaw: -1.9 },
  h14: { f: targetingComputer, name: 'Targeting computer', yaw: -0.3 },
  h15: { f: repairDrones, name: 'Repair drones', yaw: -0.3 },
  h16: { f: scanner, name: 'Scanner', yaw: -0.2 },
  h17: { f: jammer, name: 'Jammer', yaw: 0 },
  h18: { f: crewQuarters, name: 'Crew quarters', yaw: -0.4 },
  h19: { f: fighterBay, name: 'Fighter bay', yaw: 0.35 },
  h20: { f: relic, name: 'Relic', yaw: 0 },
};

export function present(key) {
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1000), H = +(p.get('h') || 1000);
  const S_ = L.setup({ width: W, height: H, fov: 24, bg: 0x0b0b0f, exposure: 0.85, bloom: [0.35, 0.35, 0.9] });
  const { scene, camera } = S_;
  L.seed(4242 + key.length * 17);
  L.lights(scene, { key: 2.1, size: 5, amb: 0.22, fillI: 0.55 });
  const rim = new THREE.DirectionalLight(0xa8c8ff, 1.1); rim.position.set(-4, 5, -7); scene.add(rim);
  const front = new THREE.DirectionalLight(0xffe8d0, 0.35); front.position.set(3, 2, 8); scene.add(front);
  const def = PARTS[key];
  const obj = def.f(); obj.rotation.y = def.yaw || 0; scene.add(obj);
  obj.traverse(o => { if (o.isMesh) { const ns = o.userData.noShadow || o.material.transparent; o.castShadow = !ns; o.receiveShadow = !ns; } });
  obj.updateMatrixWorld(true);
  const box3 = new THREE.Box3();
  obj.traverse(o => { if (o.isMesh && !o.userData.noShadow && o.visible) box3.expandByObject(o); });
  const sph = box3.getBoundingSphere(new THREE.Sphere());
  const dir = new THREE.Vector3(0.42, 0.5, 1).normalize();
  const dist = sph.radius / Math.sin(THREE.MathUtils.degToRad(24 / 2)) * 0.98;
  const tgt = sph.center.clone(); let dd = dist;
  const corners = [];
  obj.traverse(o => { if (o.isMesh && o.visible && !o.userData.noFrame) { const pa = o.geometry.attributes.position; const st = Math.max(1, Math.floor(pa.count / 200)); for (let i = 0; i < pa.count; i += st) corners.push(new THREE.Vector3().fromBufferAttribute(pa, i).applyMatrix4(o.matrixWorld)); } });
  for (let it = 0; it < 4; it++) {
    camera.position.copy(tgt).addScaledVector(dir, dd); camera.lookAt(tgt); camera.updateMatrixWorld(true);
    let x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
    for (const c of corners) { const q = c.clone().project(camera); x0 = Math.min(x0, q.x); x1 = Math.max(x1, q.x); y0 = Math.min(y0, q.y); y1 = Math.max(y1, q.y); }
    const ext = Math.max((x1 - x0) / 2, (y1 - y0) / 2);
    const right = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 0), up = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 1);
    const hh = Math.tan(THREE.MathUtils.degToRad(12)) * dd;
    tgt.addScaledVector(right, (x0 + x1) / 2 * hh).addScaledVector(up, (y0 + y1) / 2 * hh);
    dd *= ext / (+(p.get('fill') || def.fill || 0.86));
  }
  camera.position.copy(tgt).addScaledVector(dir, dd); camera.lookAt(tgt);
  S_.render();
  L.done();
}
