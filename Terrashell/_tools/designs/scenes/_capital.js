// Shared helpers for the "capital" group (C1-C3 Wayfarer, C10-C13, D7/D8/D10).
// Convention: ship nose points -z, stern/engines +z, up +y.
import * as L from '../lib.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;
export { L, THREE, M, box, cyl, rr, rand, pick };

// ---------------- palettes ----------------
export const PAL = {
  player: {
    key: 'pl', hull: [172, 146, 108], hull2: [118, 84, 58], dark: [58, 54, 52],
    accent: 0xb8673c, trim: 0xc99a52, light: 0x8fc8e8, win: 0xffc477, glow: 0x8fc8e8, glowHot: 0xdff4ff,
    glass: 0xcfe6ff, stripe: '#2f6f8f', deck: [92, 86, 80],
  },
  dominion: {
    key: 'dm', hull: [50, 46, 48], hull2: [128, 26, 24], dark: [26, 24, 26],
    accent: 0x9c1c18, trim: 0x6a2018, light: 0xff3420, win: 0xff6a3a, glow: 0xff5a28, glowHot: 0xffc8a0,
    glass: 0xffc0b0, stripe: '#a01818', deck: [52, 48, 50],
  },
};

// ---------------- textures ----------------
function ctex(w, h, draw, srgb = true) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping;
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
function noisePx(g, w, h, base, amt, sc, oct = 4) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function smudge(g, n, col, r0, r1, w, h) {
  for (let i = 0; i < n; i++) {
    const x = rand() * w, y = rand() * h, r = rr(r0, r1);
    const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, col); gr.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = gr; g.fillRect(x - r, y - r, r * 2, r * 2);
  }
}
const TC = {};
// armour plating: staggered plates, panel seams, rivets, grime streaks, scorch, small stencils
export function plateTex(key, base, { stripe = null, light = false } = {}) {
  if (TC[key]) return TC[key];
  const t = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, base, 16, 0.012, 3);
    for (let y = 0; y < h; y += 64) {
      let x = -rr(0, 80);
      while (x < w) {
        const pw = pick([48, 64, 96, 128, 160]);
        const v = rand();
        g.fillStyle = v < 0.5 ? `rgba(0,0,0,${rr(0.02, 0.08)})` : `rgba(255,240,210,${rr(0.02, 0.06)})`;
        g.fillRect(x, y, pw, 64);
        g.fillStyle = 'rgba(0,0,0,0.55)'; g.fillRect(x, y, 2, 64); g.fillRect(x, y, pw, 2);
        g.fillStyle = 'rgba(255,240,220,0.16)'; g.fillRect(x + 2, y + 2, pw - 2, 1); g.fillRect(x + 2, y + 2, 1, 62);
        g.fillStyle = 'rgba(20,14,10,0.6)';
        for (let rx = x + 6; rx < x + pw - 3; rx += 10) { g.fillRect(rx, y + 5, 2, 2); g.fillRect(rx, y + 58, 2, 2); }
        g.fillStyle = 'rgba(255,235,200,0.22)';
        for (let rx = x + 6; rx < x + pw - 3; rx += 10) { g.fillRect(rx, y + 4, 1, 1); }
        if (rand() < 0.07) { // vent / hatch
          const hx = x + rr(8, pw - 36), hy = y + rr(12, 30);
          g.fillStyle = 'rgba(15,12,10,0.7)'; g.fillRect(hx, hy, 26, 18);
          g.fillStyle = 'rgba(255,230,200,0.15)'; for (let k = 0; k < 5; k++) g.fillRect(hx + 2, hy + 2 + k * 3.4, 22, 1);
        }
        x += pw;
      }
    }
    // grime streaks running back
    for (let i = 0; i < 70; i++) { g.fillStyle = `rgba(20,12,6,${rr(0.04, 0.14)})`; g.fillRect(rand() * w, rand() * h, rr(1, 4), rr(20, 120)); }
    smudge(g, 30, 'rgba(10,6,2,0.22)', 10, 50, w, h);
    smudge(g, 16, light ? 'rgba(120,60,20,0.25)' : 'rgba(255,220,180,0.08)', 8, 30, w, h);
    for (let i = 0; i < 90; i++) { g.strokeStyle = `rgba(255,240,220,${rr(0.08, 0.22)})`; g.lineWidth = 1; const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(-14, 14), y + rr(-4, 4)); g.stroke(); }
    if (stripe) { g.fillStyle = stripe; g.fillRect(0, 300, w, 22); g.fillStyle = 'rgba(0,0,0,0.5)'; g.fillRect(0, 300, w, 2); g.fillRect(0, 320, w, 2); }
    g.font = 'bold 18px sans-serif'; g.fillStyle = 'rgba(240,230,210,0.35)';
    for (let i = 0; i < 5; i++) g.fillText(pick(['07', 'A3', '12', 'K-4', '09', 'III', '21']), rr(10, w - 40), rr(20, h - 10));
  });
  TC[key] = t; return t;
}
export function deckTex(key, base) {
  if (TC[key]) return TC[key];
  const t = ctex(512, 512, (g, w, h) => {
    noisePx(g, w, h, base, 30, 0.03);
    g.strokeStyle = 'rgba(0,0,0,0.5)'; g.lineWidth = 2;
    for (let x = 0; x <= w; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke(); }
    for (let y = 0; y <= h; y += 128) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
    for (let i = 0; i < 60; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.05, 0.2)})`; g.fillRect(rand() * w, rand() * h, rr(2, 5), rr(30, 160)); }
    smudge(g, 30, 'rgba(0,0,0,0.25)', 10, 50, w, h);
    g.fillStyle = 'rgba(255,255,255,0.06)'; for (let i = 0; i < 800; i++) g.fillRect(rand() * w, rand() * h, 1, 1);
  });
  TC[key] = t; return t;
}
// windows: returns {map, emissiveMap}
export function winTex(cols, rows, base, litCol, lit = 0.75, key = '') {
  const k = `w${cols}x${rows}${base}${litCol}${lit}${key}`;
  if (TC[k]) return TC[k];
  const w = cols * 16, h = rows * 20;
  const c1 = document.createElement('canvas'), c2 = document.createElement('canvas'); c1.width = c2.width = w; c1.height = c2.height = h;
  const g = c1.getContext('2d'), e = c2.getContext('2d');
  noisePx(g, w, h, base, 24, 0.08);
  e.fillStyle = '#000'; e.fillRect(0, 0, w, h);
  const lc = new THREE.Color(litCol);
  for (let r = 0; r < rows; r++) for (let cc = 0; cc < cols; cc++) {
    const x = cc * 16 + 3, y = r * 20 + 4;
    g.fillStyle = 'rgb(14,10,8)'; g.fillRect(x - 1, y - 1, 12, 13);
    const on = rand() < lit;
    const k2 = rr(0.75, 1.0);
    const col = `rgb(${Math.floor(lc.r * 255 * k2)},${Math.floor(lc.g * 255 * k2)},${Math.floor(lc.b * 255 * k2)})`;
    g.fillStyle = on ? col : 'rgb(30,30,36)'; g.fillRect(x, y, 10, 11);
    if (on) { e.fillStyle = col; e.fillRect(x, y, 10, 11); }
    g.fillStyle = 'rgba(0,0,0,0.6)'; g.fillRect(x + 4.5, y, 1, 11); e.fillStyle = '#000'; e.fillRect(x + 4.5, y, 1, 11);
  }
  const t1 = new THREE.CanvasTexture(c1), t2 = new THREE.CanvasTexture(c2);
  t1.colorSpace = t2.colorSpace = THREE.SRGBColorSpace; t1.anisotropy = t2.anisotropy = 8;
  t1.wrapS = t2.wrapS = THREE.RepeatWrapping;
  TC[k] = { map: t1, emissiveMap: t2 }; return TC[k];
}
export function textTex(text, { w = 512, h = 96, bg = '#1a1612', fg = '#e8c890', font = 'bold 64px sans-serif' } = {}) {
  return ctex(w, h, (g) => {
    g.fillStyle = bg; g.fillRect(0, 0, w, h);
    g.strokeStyle = fg; g.lineWidth = 4; g.strokeRect(6, 6, w - 12, h - 12);
    g.font = font; g.fillStyle = fg; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, w / 2, h / 2 + 2);
  });
}

// ---------------- materials ----------------
const MC = {};
function mc(k, f) { return MC[k] || (MC[k] = f()); }
export function mats(pal) {
  const k = pal.key;
  return mc('set' + k, () => {
    const hullT = plateTex('hull' + k, pal.hull), hull2T = plateTex('hull2' + k, pal.hull2, { light: true }), darkT = plateTex('dark' + k, pal.dark);
    return {
      hull: new THREE.MeshStandardMaterial({ map: hullT, bumpMap: hullT, bumpScale: 0.5, roughness: 0.6, metalness: 0.45 }),
      hull2: new THREE.MeshStandardMaterial({ map: hull2T, bumpMap: hull2T, bumpScale: 1.2, roughness: 0.6, metalness: 0.45 }),
      dark: new THREE.MeshStandardMaterial({ map: darkT, bumpMap: darkT, bumpScale: 0.6, roughness: 0.6, metalness: 0.3 }),
      accent: new THREE.MeshStandardMaterial({ map: L.tex.metal([1, 1], [160, 150, 140]), color: pal.accent, roughness: 0.45, metalness: 0.6 }),
      trim: new THREE.MeshStandardMaterial({ map: L.tex.brass(), color: pal.trim, roughness: 0.35, metalness: 0.85 }),
      gun: new THREE.MeshStandardMaterial({ map: L.tex.metal([1, 1], [70, 68, 66]), color: pal.key === 'dm' ? 0x505050 : 0x9a9088, roughness: 0.4, metalness: 0.8 }),
      light: new THREE.MeshStandardMaterial({ color: pal.light, emissive: pal.light, emissiveIntensity: 3 }),
      win: new THREE.MeshStandardMaterial({ color: pal.win, emissive: pal.win, emissiveIntensity: 2.2 }),
      glow: new THREE.MeshStandardMaterial({ color: pal.glow, emissive: pal.glow, emissiveIntensity: 3.2 }),
      glowHot: new THREE.MeshStandardMaterial({ color: pal.glowHot, emissive: pal.glowHot, emissiveIntensity: 3 }),
      black: new THREE.MeshStandardMaterial({ color: 0x0c0b0b, roughness: 0.9 }),
      glass: new THREE.MeshStandardMaterial({ color: pal.glass, transparent: true, opacity: 0.13, roughness: 0.04, metalness: 0.2, depthWrite: false, envMapIntensity: 2.5 }),
      glassIn: new THREE.MeshStandardMaterial({ color: pal.glass, transparent: true, opacity: 0.07, roughness: 0.04, metalness: 0.2, depthWrite: false, side: THREE.BackSide }),
      bridgeGlass: new THREE.MeshStandardMaterial({ color: 0x223040, emissive: pal.win, emissiveIntensity: 0.6, roughness: 0.1, metalness: 0.6 }),
    };
  });
}
export function texMat(base, rx, ry) {
  // per-mesh copy of a material with its own repeat
  const m = base.clone(); for (const k of ['map', 'bumpMap']) if (m[k]) { m[k] = m[k].clone(); m[k].repeat.set(rx, ry); m[k].needsUpdate = true; }
  return m;
}

// ---------------- geometry ----------------
// Lofted octagonal hull. secs: [{z, w, ht, hb, y, bw, bt, bb}] (w = half width; ht/hb = height above/below y)
export function loftGeo(secs, tile = 6, caps = true) {
  secs = secs.slice().sort((a, b) => a.z - b.z);
  const ring = (s) => {
    const y = s.y || 0, bw = s.w * (s.bw ?? 0.28), bt = s.ht * (s.bt ?? 0.4), bb = s.hb * (s.bb ?? 0.4);
    return [[s.w - bw, y + s.ht], [s.w, y + s.ht - bt], [s.w, y - s.hb + bb], [s.w - bw, y - s.hb], [-s.w + bw, y - s.hb], [-s.w, y - s.hb + bb], [-s.w, y + s.ht - bt], [-s.w + bw, y + s.ht]];
  };
  const P = [], U = [];
  const rings = secs.map(ring);
  const per = rings.map(r => { const a = [0]; for (let k = 0; k < 8; k++) { const p = r[k], q = r[(k + 1) % 8]; a.push(a[k] + Math.hypot(q[0] - p[0], q[1] - p[1])); } return a; });
  for (let i = 0; i < secs.length - 1; i++) {
    const z0 = secs[i].z, z1 = secs[i + 1].z, r0 = rings[i], r1 = rings[i + 1];
    for (let k = 0; k < 8; k++) {
      const k2 = (k + 1) % 8;
      const a = [r0[k][0], r0[k][1], z0], b = [r0[k2][0], r0[k2][1], z0], c = [r1[k2][0], r1[k2][1], z1], d = [r1[k][0], r1[k][1], z1];
      const ua = [per[i][k] / tile, z0 / tile], ub = [per[i][k + 1] / tile, z0 / tile], uc = [per[i + 1][k + 1] / tile, z1 / tile], ud = [per[i + 1][k] / tile, z1 / tile];
      P.push(...a, ...c, ...b, ...a, ...d, ...c); U.push(...ua, ...uc, ...ub, ...ua, ...ud, ...uc);
    }
  }
  if (caps) for (const [i, sgn] of [[0, -1], [secs.length - 1, 1]]) {
    const r = rings[i], z = secs[i].z, cy = secs[i].y || 0;
    for (let k = 0; k < 8; k++) {
      const p = r[k], q = r[(k + 1) % 8];
      if (sgn > 0) P.push(0, cy, z, q[0], q[1], z, p[0], p[1], z); else P.push(0, cy, z, p[0], p[1], z, q[0], q[1], z);
      U.push(0.5, 0.5, q[0] / tile, q[1] / tile, p[0] / tile, p[1] / tile);
    }
  }
  // drop degenerate triangles (zero-area faces give NaN normals, which bloom spreads over the frame)
  const P2 = [], U2 = [];
  for (let i = 0; i < P.length; i += 9) {
    const ax = P[i + 3] - P[i], ay = P[i + 4] - P[i + 1], az = P[i + 5] - P[i + 2], bx = P[i + 6] - P[i], by = P[i + 7] - P[i + 1], bz = P[i + 8] - P[i + 2];
    const cx = ay * bz - az * by, cy = az * bx - ax * bz, cz = ax * by - ay * bx;
    if (cx * cx + cy * cy + cz * cz < 1e-10) continue;
    for (let k = 0; k < 9; k++) P2.push(P[i + k]); const j = i / 9 * 6; for (let k = 0; k < 6; k++) U2.push(U[j + k]);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(P2, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(U2, 2));
  g.computeVertexNormals();
  return g;
}
export function loft(secs, m, tile = 6) { const me = new THREE.Mesh(loftGeo(secs, tile), m); me.castShadow = me.receiveShadow = true; return me; }

// cylinder along z
export function zcyl(r0, r1, len, m, seg = 20, x = 0, y = 0, z = 0) { const c = cyl(r0, r1, len, m, seg, x, y, z); c.rotation.x = Math.PI / 2; return c; }

// flat window panel (faces +z unless rotated); w x h world, cols x rows windows
export function winPanel(w, h, cols, rows, pal, lit = 0.75, base = [40, 34, 30]) {
  const t = winTex(cols, rows, base, pal.win, lit, String(rand()).slice(2, 6));
  const m = new THREE.MeshStandardMaterial({ map: t.map, emissiveMap: t.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.6, roughness: 0.7, metalness: 0.2 });
  const me = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); return me;
}
// window strip along a hull side at x = side*X (side -1 = port), from z0 to z1
export function sideWindows(g, pal, X, y, z0, z1, rows = 1, h = 0.35, lit = 0.75) {
  for (const s of [-1, 1]) {
    const len = z1 - z0, cols = Math.max(2, Math.round(len / 0.45));
    const p = winPanel(len, h * rows, cols, rows, pal, lit); p.position.set(s * (X + 0.02), y, (z0 + z1) / 2); p.rotation.y = s * Math.PI / 2;
    g.add(p);
  }
}

// ---------------- parts ----------------
export function engine(r, len, pal, { bell = 1.3, fins = 8, plume = 1 } = {}) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(zcyl(r, r * 0.92, len, texMat(S.hull2, 1, 1), 28, 0, 0, -len / 2));
  for (const t of [0.12, 0.45, 0.8]) g.add(zcyl(r * 1.07, r * 1.07, len * 0.06, S.trim, 28, 0, 0, -len * t));
  for (let i = 0; i < fins; i++) {
    const a = i / fins * Math.PI * 2; const f = box(0.07 * r, r * 0.34, len * 0.42, S.dark, Math.cos(a) * r * 1.1, Math.sin(a) * r * 1.1, -len * 0.62);
    f.rotation.z = a - Math.PI / 2; g.add(f);
  }
  // fuel lines
  for (const a of [0.6, 2.5]) { const p = zcyl(r * 0.08, r * 0.08, len * 0.9, S.trim, 8, Math.cos(a) * r * 1.02, Math.sin(a) * r * 1.02, -len * 0.5); g.add(p); }
  // nozzle bell
  const prof = []; for (let i = 0; i <= 10; i++) { const t = i / 10; prof.push(new THREE.Vector2(r * (0.86 + (bell - 0.86) * t * t), t * r * 1.1)); }
  const bellM = new THREE.Mesh(new THREE.LatheGeometry(prof, 32), new THREE.MeshStandardMaterial({ map: L.tex.metal([2, 1], [60, 56, 54]), roughness: 0.45, metalness: 0.8, side: THREE.DoubleSide }));
  bellM.rotation.x = Math.PI / 2; g.add(bellM);
  g.add(new THREE.Mesh(new THREE.TorusGeometry(r * bell, r * 0.05, 8, 32), S.trim)).children.at(-1).position.z = r * 1.1;
  const inner = new THREE.Mesh(new THREE.CircleGeometry(r * 0.84, 32), S.glow); inner.position.z = 0.04; g.add(inner);
  const core = new THREE.Mesh(new THREE.CircleGeometry(r * 0.45, 24), S.glowHot); core.position.z = 0.06; g.add(core);
  const cone = new THREE.Mesh(new THREE.ConeGeometry(r * 0.3, r * 0.6, 16), S.dark); cone.rotation.x = Math.PI / 2; cone.position.z = r * 0.3; g.add(cone);
  if (plume) {
    const sm = new THREE.SpriteMaterial({ map: L.tex.glowRamp(), color: pal.glow, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, opacity: 0.5 });
    for (let i = 0; i < 5; i++) { const s = new THREE.Sprite(sm.clone()); s.material.opacity = 0.45 * (1 - i / 6) * plume; const sc = r * (2.6 - i * 0.25); s.scale.set(sc, sc, 1); s.position.z = r * (0.6 + i * 0.7); g.add(s); }
  }
  L.shadowAll(g); return g;
}

export function turret(pal, { size = 1, barrels = 3, len = 4, elev = 0.06, heavy = false } = {}) {
  const S = mats(pal); const g = new THREE.Group(); const s = size;
  g.add(cyl(1.25 * s, 1.45 * s, 0.35 * s, S.dark, 28, 0, 0.17 * s, 0));
  g.add(cyl(1.3 * s, 1.3 * s, 0.08 * s, S.trim, 28, 0, 0.37 * s, 0));
  const hw = heavy ? 1.25 : 1.05;
  g.add(loft([{ z: -1.25 * s, w: hw * 0.8 * s, ht: 0.55 * s, hb: 0, y: 0.4 * s, bw: 0.3, bt: 0.6, bb: 0 }, { z: -0.6 * s, w: hw * s, ht: 0.85 * s, hb: 0, y: 0.4 * s, bw: 0.25, bt: 0.35, bb: 0 }, { z: 1.2 * s, w: hw * s, ht: 0.9 * s, hb: 0, y: 0.4 * s, bw: 0.2, bt: 0.3, bb: 0 }, { z: 1.5 * s, w: hw * 0.85 * s, ht: 0.7 * s, hb: 0, y: 0.4 * s, bw: 0.3, bt: 0.4, bb: 0 }], texMat(S.hull, 0.4, 0.4), 4));
  // rangefinder arms
  g.add(box(hw * 2.6 * s, 0.18 * s, 0.25 * s, S.dark, 0, 1.0 * s, 0.6 * s));
  for (const x of [-1, 1]) { g.add(cyl(0.16 * s, 0.16 * s, 0.35 * s, S.dark, 10, x * hw * 1.3 * s, 1.0 * s, 0.6 * s)).children.at(-1).rotation.x = Math.PI / 2; g.add(box(0.05 * s, 0.12 * s, 0.02 * s, S.light, x * hw * 1.3 * s, 1.0 * s, 0.42 * s)); }
  g.add(cyl(0.22 * s, 0.25 * s, 0.18 * s, S.dark, 12, -0.4 * s, 1.36 * s, 0.4 * s));
  g.add(box(0.5 * s, 0.06 * s, 0.6 * s, S.dark, 0.35 * s, 1.31 * s, 0.7 * s));
  for (let i = 0; i < 4; i++) g.add(box(0.5 * s, 0.02 * s, 0.05 * s, S.black, 0.35 * s, 1.35 * s, (0.48 + i * 0.12) * s));
  // side ports / band
  for (const x of [-1, 1]) g.add(box(0.03 * s, 0.12 * s, 1.4 * s, S.light, x * (hw + 0.005) * s, 0.75 * s, 0.2 * s));
  // barrels
  const bg = new THREE.Group(); bg.position.set(0, 0.8 * s, -0.9 * s); bg.rotation.x = elev; g.add(bg);
  bg.add(box(hw * 1.5 * s, 0.7 * s, 0.5 * s, S.dark, 0, 0, 0));
  const sp = barrels === 1 ? [0] : barrels === 2 ? [-0.38, 0.38] : [-0.55, 0, 0.55];
  const br = (heavy ? 0.21 : 0.14) * s;
  for (const x of sp) {
    const X = x * s * (heavy ? 1.1 : 1);
    bg.add(zcyl(br * 1.6, br * 1.8, 0.5 * s, S.gun, 14, X, 0, -0.45 * s));
    bg.add(zcyl(br * 0.85, br * 1.15, len * s, S.gun, 14, X, 0, -len * s / 2 - 0.3 * s));
    for (const t of [0.25, 0.5]) bg.add(zcyl(br * 1.25, br * 1.25, 0.18 * s, S.trim, 14, X, 0, -0.3 * s - len * s * t));
    bg.add(box(br * 2.6, br * 2.0, 0.4 * s, S.dark, X, 0, -0.3 * s - len * s));
    bg.add(zcyl(br * 0.5, br * 0.5, 0.42 * s, S.black, 10, X, 0, -0.3 * s - len * s - 0.01));
  }
  L.shadowAll(g); return g;
}
// small point-defence mount
export function pdGun(pal, s = 0.5) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(cyl(0.5 * s, 0.6 * s, 0.25 * s, S.dark, 14, 0, 0.12 * s, 0));
  const head = new THREE.Mesh(new THREE.SphereGeometry(0.45 * s, 14, 10, 0, Math.PI * 2, 0, Math.PI / 2), S.hull); head.position.y = 0.25 * s; g.add(head);
  for (const x of [-0.15, 0.15]) g.add(zcyl(0.06 * s, 0.07 * s, 1.4 * s, S.gun, 8, x * s, 0.45 * s, -0.8 * s));
  g.add(box(0.12 * s, 0.08 * s, 0.03 * s, S.light, 0, 0.55 * s, -0.38 * s));
  L.shadowAll(g); return g;
}
export function antenna(pal, h, lightTip = true) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(cyl(0.035, 0.06, h, S.dark, 6, 0, h / 2, 0));
  for (let y = h * 0.4; y < h; y += h * 0.22) g.add(box(h * 0.18 * (1 - y / h + 0.3), 0.03, 0.03, S.dark, 0, y, 0));
  if (lightTip) g.add(new THREE.Mesh(new THREE.SphereGeometry(0.08, 8, 6), S.light)).children.at(-1).position.y = h;
  return g;
}
export function dish(pal, r = 0.8) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(cyl(0.08, 0.1, 0.6, S.dark, 8, 0, 0.3, 0));
  const d = new THREE.Mesh(new THREE.SphereGeometry(r, 20, 8, 0, Math.PI * 2, 0, 0.9), new THREE.MeshStandardMaterial({ color: 0xc8c0b0, roughness: 0.5, metalness: 0.4, side: THREE.DoubleSide }));
  d.rotation.x = Math.PI * 0.62; d.position.y = 0.75; g.add(d);
  g.add(cyl(0.02, 0.02, r * 0.9, S.dark, 4, 0, 0.75 + 0.1, -0.35 * r)).children.at(-1).rotation.x = 0.9;
  L.shadowAll(g); return g;
}
// scatter of greebles on a deck rectangle at height y
export function greebles(g, pal, x0, x1, z0, z1, y, n, s = 1) {
  const S = mats(pal);
  for (let i = 0; i < n; i++) {
    const x = rr(x0, x1), z = rr(z0, z1), t = rand();
    if (t < 0.35) { const w = rr(0.3, 1.0) * s, h = rr(0.12, 0.45) * s, d = rr(0.3, 1.2) * s; g.add(box(w, h, d, pick([S.dark, S.hull, S.hull2]), x, y + h / 2, z)); if (rand() < 0.5) g.add(box(w * 0.6, 0.03, d * 0.6, S.black, x, y + h + 0.015, z)); }
    else if (t < 0.55) { const r = rr(0.12, 0.3) * s, h = rr(0.2, 0.6) * s; g.add(cyl(r, r, h, pick([S.trim, S.dark, S.accent]), 10, x, y + h / 2, z)); g.add(cyl(r * 1.1, r * 1.1, 0.04, S.dark, 10, x, y + h, z)); }
    else if (t < 0.7) { // vent grille
      const w = rr(0.4, 0.9) * s, d = rr(0.3, 0.6) * s; g.add(box(w, 0.08, d, S.dark, x, y + 0.04, z));
      for (let k = 0; k < 4; k++) g.add(box(w * 0.9, 0.03, 0.03, S.black, x, y + 0.09, z - d * 0.35 + k * d * 0.23));
    }
    else if (t < 0.82) { // pipe run along z
      const l = rr(1, 3) * s; g.add(zcyl(0.06 * s, 0.06 * s, l, S.trim, 8, x, y + 0.08 * s, z)); g.add(zcyl(0.06 * s, 0.06 * s, l, S.accent, 8, x + 0.16 * s, y + 0.08 * s, z));
    }
    else if (t < 0.92) { g.add(box(0.5 * s, 0.25 * s, 0.4 * s, S.dark, x, y + 0.12 * s, z)); g.add(box(0.3 * s, 0.08 * s, 0.02, S.win, x, y + 0.15 * s, z + 0.21 * s)); }
    else { g.add(cyl(0.03, 0.03, 0.6 * s, S.dark, 4, x, y + 0.3 * s, z)); g.add(new THREE.Mesh(new THREE.SphereGeometry(0.05, 6, 4), S.light)).children.at(-1).position.set(x, y + 0.6 * s, z); }
  }
}
// running lights along a line
export function lightRow(g, pal, a, b, n, r = 0.06, matKey = 'light') {
  const S = mats(pal);
  for (let i = 0; i < n; i++) { const t = n === 1 ? 0.5 : i / (n - 1); const m = new THREE.Mesh(new THREE.SphereGeometry(r, 6, 4), S[matKey]); m.position.set(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t); g.add(m); }
}

// stacked command tower; base at y=0, front facing -z
export function tower(pal, { tiers = 3, w = 3, d = 3.5, h = 1.1, shrink = 0.8, mast = 3 } = {}) {
  const S = mats(pal); const g = new THREE.Group();
  let y = 0, W = w, D = d;
  for (let i = 0; i < tiers; i++) {
    g.add(loft([{ z: -D / 2, w: W / 2 * 0.85, ht: h, hb: 0, y, bw: 0.25, bt: 0.25, bb: 0 }, { z: -D / 2 + 0.5, w: W / 2, ht: h, hb: 0, y, bw: 0.15, bt: 0.2, bb: 0 }, { z: D / 2, w: W / 2, ht: h, hb: 0, y, bw: 0.15, bt: 0.2, bb: 0 }], texMat(i % 2 ? S.hull2 : S.hull, 0.5, 0.5), 4));
    // front windows across the tier
    const fp = winPanel(W * 0.72, h * 0.42, Math.round(W * 2.6), 1, pal, 0.9); fp.position.set(0, y + h * 0.55, -D / 2 - 0.02); fp.rotation.y = Math.PI; g.add(fp);
    const fp2 = winPanel(W * 0.72, h * 0.42, Math.round(W * 2.6), 1, pal, 0.9); fp2.position.set(0, y + h * 0.55, -D / 2 - 0.02); g.add(fp2);
    for (const s of [-1, 1]) { const sp = winPanel(D * 0.7, h * 0.36, Math.round(D * 2.4), 1, pal, 0.7); sp.position.set(s * (W / 2 + 0.02), y + h * 0.55, 0.2); sp.rotation.y = s * Math.PI / 2; g.add(sp); }
    g.add(box(W + 0.12, 0.08, D + 0.1, S.trim, 0, y + h, 0));
    if (i < tiers - 1) greebles(g, pal, -W / 2 + 0.3, W / 2 - 0.3, D * 0.1, D / 2 - 0.2, y + h, 3, 0.6);
    y += h; W *= shrink; D *= shrink;
  }
  // bridge glass band on top tier
  g.add(box(W * 1.05, h * 0.5, 0.6, S.bridgeGlass, 0, y + h * 0.25, -D * 0.5 + 0.1));
  g.add(box(W * 1.2, 0.12, D, S.dark, 0, y + h * 0.55, 0));
  // masts
  for (const [x, hh] of [[0, mast], [-W * 0.3, mast * 0.7], [W * 0.3, mast * 0.55]]) { const a = antenna(pal, hh); a.position.set(x, y + h * 0.6, D * 0.1); g.add(a); }
  const dd = dish(pal, 0.55); dd.position.set(W * 0.45, y + h * 0.6, D * 0.35); g.add(dd);
  L.shadowAll(g); return g;
}

// people in the right scale (ship units); returns group with n figures in a box
export function crew(n, x0, x1, z0, z1, y, scale = 0.35) {
  const g = new THREE.Group();
  for (let i = 0; i < n; i++) { const p = L.person({ hat: pick(['cap', 'hair', 'flat', 'hard']) }); p.scale.multiplyScalar(scale); p.position.set(rr(x0, x1), y, rr(z0, z1)); p.rotation.y = rand() * 6.28; g.add(p); }
  return g;
}

// ---------------- Terrashell ----------------
// Glass bubble with a little lit city on a brass collar. Base at y=0, radius R.
export function terrashell(pal, R, { kind = 'city', frame = 10, height = 1 } = {}) {
  const S = mats(pal); const g = new THREE.Group();
  const cH = R * 0.22;
  // collar with lit window band
  const fm = winTex(Math.round(R * 12), 2, pal.key === 'dm' ? [40, 34, 34] : [70, 56, 44], pal.win, 0.7, 'collar' + R);
  const collarM = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.5, roughness: 0.7 });
  g.add(new THREE.Mesh(new THREE.CylinderGeometry(R * 1.04, R * 0.82, cH, 48, 1, true), collarM)).children.at(-1).position.y = -cH / 2;
  g.add(cyl(R * 0.82, R * 0.5, R * 0.18, S.dark, 32, 0, -cH - R * 0.09, 0));
  g.add(new THREE.Mesh(new THREE.TorusGeometry(R * 1.04, R * 0.045, 8, 64), S.trim)).children.at(-1).rotation.x = Math.PI / 2;
  g.add(new THREE.Mesh(new THREE.TorusGeometry(R * 0.86, R * 0.03, 6, 48), S.trim)).children.at(-1).rotation.x = Math.PI / 2;
  g.children.at(-1).position.y = -cH * 0.92;
  // brackets around collar
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; const b = box(R * 0.06, cH * 1.05, R * 0.1, S.dark, Math.cos(a) * R * 0.95, -cH / 2, Math.sin(a) * R * 0.95); b.rotation.y = -a; g.add(b); }
  for (let i = 0; i < 12; i++) { const a = (i + 0.5) / 12 * Math.PI * 2; g.add(new THREE.Mesh(new THREE.SphereGeometry(R * 0.025, 6, 4), S.light)).children.at(-1).position.set(Math.cos(a) * R * 1.06, 0.02, Math.sin(a) * R * 1.06); }
  // ground disc
  const gm = kind === 'farm' ? M.dirt() : M.paving();
  g.add(cyl(R * 1.0, R * 1.0, 0.06, gm, 48, 0, 0.0, 0));
  // inner city scaled: city units -> R/10 per unit
  const city = new THREE.Group(); const k = R / 10; city.scale.setScalar(k); g.add(city);
  const wallCols = pal.key === 'dm' ? [[60, 40, 40], [80, 50, 46], [50, 44, 46]] : [[110, 80, 56], [140, 104, 70], [92, 70, 54], [120, 70, 50]];
  const tree = (x, z, s = 1) => {
    const t = new THREE.Group(); t.add(cyl(0.12, 0.16, 0.8, M.wood(), 6, 0, 0.4, 0));
    const lm = L.mat('leaf' + pal.key, { color: pal.key === 'dm' ? 0x5a3a28 : 0x4f7a34, roughness: 0.9 });
    const c = new THREE.Mesh(new THREE.IcosahedronGeometry(0.75, 0), lm); c.position.y = 1.2; c.scale.y = 1.2; t.add(c);
    t.position.set(x, 0, z); t.scale.setScalar(s); city.add(t);
  };
  if (kind === 'city' || kind === 'works') {
    // central tower
    const ct = L.building({ w: 2.6, h: 9 * height, d: 2.6, wall: wallCols[0], lit: 0.8, key: 'ct' + R + pal.key }); city.add(ct);
    city.add(cyl(0.1, 0.18, 3, S.dark, 6, 0, 9 * height + 1.6, 0));
    city.add(new THREE.Mesh(new THREE.SphereGeometry(0.22, 8, 6), S.light)).children.at(-1).position.y = 9 * height + 3.2;
    const placed = [];
    for (let ring = 0; ring < 2; ring++) {
      const rad = ring ? 6.9 : 4.2, n = ring ? 13 : 7;
      for (let i = 0; i < n; i++) {
        const a = i / n * Math.PI * 2 + ring * 0.3 + rr(-0.08, 0.08);
        const hgt = (ring ? rr(1.6, 3.6) : rr(3.2, 6.5)) * height;
        const bw = ring ? rr(1.4, 2.0) : rr(1.6, 2.2);
        const b = L.building({ w: bw, h: hgt, d: rr(1.4, 1.9), wall: pick(wallCols), lit: 0.75, roof: rand() < 0.4 ? 'pitched' : 'flat', key: 'tb' + R + ring + i + pal.key });
        b.position.set(Math.cos(a) * rad, 0, Math.sin(a) * rad); b.rotation.y = -a + Math.PI / 2; city.add(b);
      }
    }
    if (kind === 'works') { for (const [x, z] of [[2.5, -2], [-2.8, 1.5]]) { city.add(cyl(0.4, 0.55, 7, M.rust(), 10, x, 3.5, z)); city.add(L.smokePuffs(x, 7.2, z, 4, 0.6)); } }
    for (let i = 0; i < 8; i++) { const a = rr(0, 6.28); tree(Math.cos(a) * 8.4, Math.sin(a) * 8.4, rr(0.7, 1.0)); }
    for (let i = 0; i < 10; i++) { const a = i / 10 * 6.28; const lp = L.lampPost(1.4); lp.position.set(Math.cos(a) * 5.7, 0, Math.sin(a) * 5.7); city.add(lp); }
  } else if (kind === 'farm') {
    // terraced fields + greenhouses + trees + farm houses
    const fieldCols = [0x6a8a30, 0x8a9a3a, 0xa08a40, 0x4f7a34];
    for (let i = 0; i < 6; i++) {
      const a0 = i / 6 * Math.PI * 2;
      const fld = new THREE.Mesh(new THREE.RingGeometry(2.5, 8.6, 12, 1, a0 + 0.05, Math.PI / 3 - 0.1), L.mat('field' + i, { color: fieldCols[i % 4], roughness: 0.95 }));
      fld.rotation.x = -Math.PI / 2; fld.position.y = 0.06; city.add(fld);
      for (let r = 3; r < 8.5; r += 0.7) { const ln = new THREE.Mesh(new THREE.RingGeometry(r, r + 0.12, 12, 1, a0 + 0.05, Math.PI / 3 - 0.1), L.mat('furrow', { color: 0x2e2416, roughness: 1 })); ln.rotation.x = -Math.PI / 2; ln.position.y = 0.08; city.add(ln); }
    }
    for (let i = 0; i < 26; i++) { const a = rr(0, 6.28), r = rr(2.6, 8.6); tree(Math.cos(a) * r, Math.sin(a) * r, rr(0.6, 1.1)); }
    const silo = cyl(1.0, 1.0, 5, M.copper(), 16, 0, 2.5, 0); city.add(silo); city.add(new THREE.Mesh(new THREE.SphereGeometry(1.0, 16, 8, 0, 6.3, 0, 1.6), M.copper())).children.at(-1).position.y = 5;
    for (const a of [0.5, 2.6, 4.6]) { const b = L.building({ w: 1.8, h: 1.6, d: 1.4, wall: [140, 104, 70], lit: 0.8, roof: 'pitched', key: 'fh' + a + R }); b.position.set(Math.cos(a) * 2.2, 0, Math.sin(a) * 2.2); b.rotation.y = -a; city.add(b); }
    const ghM = L.mat('greenhouse', { color: 0xbfe8c0, emissive: 0x4a8a40, emissiveIntensity: 0.5, transparent: true, opacity: 0.6, roughness: 0.2 });
    for (const a of [1.5, 3.6, 5.6]) { const gh = new THREE.Mesh(new THREE.CylinderGeometry(0.8, 0.8, 3, 12, 1, false, 0, Math.PI), ghM); gh.rotation.z = Math.PI / 2; gh.rotation.y = -a; gh.position.set(Math.cos(a) * 5.5, 0, Math.sin(a) * 5.5); city.add(gh); }
  }
  city.add(crew(10, -8, 8, -8, 8, 0.05, 1));
  // glass dome + frame
  const dome = new THREE.Mesh(new THREE.SphereGeometry(R, 48, 24, 0, Math.PI * 2, 0, Math.PI / 2), S.glass); dome.scale.y = height; g.add(dome);
  const domeIn = new THREE.Mesh(new THREE.SphereGeometry(R * 0.995, 40, 20, 0, Math.PI * 2, 0, Math.PI / 2), S.glassIn); domeIn.scale.y = height; g.add(domeIn);
  const frameM = S.trim;
  for (let i = 0; i < frame; i++) { const t = new THREE.Mesh(new THREE.TorusGeometry(R, R * 0.012, 5, 48, Math.PI), frameM); t.rotation.y = i / frame * Math.PI; t.scale.y = height; g.add(t); }
  for (const f of [0.35, 0.7]) { const lat = new THREE.Mesh(new THREE.TorusGeometry(R * Math.cos(Math.asin(f)), R * 0.012, 5, 48), frameM); lat.rotation.x = Math.PI / 2; lat.position.y = R * f * height; g.add(lat); }
  g.add(cyl(R * 0.08, R * 0.12, R * 0.06, S.trim, 12, 0, R * height, 0));
  g.add(new THREE.Mesh(new THREE.SphereGeometry(R * 0.035, 8, 6), S.light)).children.at(-1).position.y = R * height + R * 0.06;
  // inner light so the city reads through the glass
  const pl = new THREE.PointLight(pal.win, R * 1.2, R * 2.2, 2); pl.position.y = R * 0.6; g.add(pl);
  g.traverse(o => { if (o.isMesh && o.material !== S.glass && o.material !== S.glassIn) { o.castShadow = true; o.receiveShadow = true; } });
  return g;
}

// ---------------- small craft ----------------
export function fighter(pal, { glow = true } = {}) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(loft([{ z: -1.0, w: 0.04, ht: 0.04, hb: 0.03 }, { z: -0.5, w: 0.16, ht: 0.14, hb: 0.1 }, { z: 0.4, w: 0.22, ht: 0.17, hb: 0.12 }, { z: 0.7, w: 0.2, ht: 0.15, hb: 0.11 }], S.hull, 1.5));
  const sh = new THREE.Shape(); sh.moveTo(0, -0.3); sh.lineTo(0.95, 0.45); sh.lineTo(0.95, 0.62); sh.lineTo(0, 0.6); sh.closePath();
  for (const s of [-1, 1]) {
    const wg = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.04, bevelEnabled: false }), S.hull2); wg.rotation.x = Math.PI / 2; wg.scale.x = s; wg.position.y = 0.0; g.add(wg);
    g.add(box(0.05, 0.03, 0.3, S.light, s * 0.95, 0.0, 0.5));
    g.add(zcyl(0.025, 0.025, 0.5, S.gun, 6, s * 0.55, -0.03, -0.05));
    g.add(zcyl(0.08, 0.08, 0.4, S.dark, 10, s * 0.24, 0.0, 0.55));
    if (glow) { const d = new THREE.Mesh(new THREE.CircleGeometry(0.065, 10), S.glow); d.position.set(s * 0.24, 0, 0.76); g.add(d); }
  }
  const fin = box(0.03, 0.3, 0.35, S.accent, 0, 0.25, 0.5); g.add(fin);
  const cp = new THREE.Mesh(new THREE.SphereGeometry(0.13, 12, 8), S.bridgeGlass); cp.scale.set(1, 0.7, 2); cp.position.set(0, 0.14, -0.25); g.add(cp);
  L.shadowAll(g); return g;
}
export function plume(pal, len, r) {
  const g = new THREE.Group();
  const sm = new THREE.SpriteMaterial({ map: L.tex.glowRamp(), color: pal.glow, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false });
  for (let i = 0; i < 8; i++) { const s = new THREE.Sprite(sm.clone()); s.material.opacity = 0.5 * (1 - i / 8); const sc = r * (1.4 - i * 0.1); s.scale.set(sc, sc, 1); s.position.z = i / 8 * len; g.add(s); }
  return g;
}

// ---------------- stage ----------------
export function stage({ exposure = 0.85, bloom = [0.42, 0.22, 0.88], size = 40, keyI = 2.4, fov = 30, seedN = 1 } = {}) {
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
  const S = L.setup({ width: W, height: H, fov, exposure, bloom, bg: 0x05060b });
  const { scene } = S;
  scene.add(new THREE.HemisphereLight(0xa8b8e0, 0x3a2a20, 0.4));
  const d = new THREE.DirectionalLight(0xffe2bc, keyI); d.position.set(-50, 60, 30); d.castShadow = true;
  d.shadow.mapSize.set(4096, 4096); const c = d.shadow.camera; c.left = c.bottom = -size; c.right = c.top = size; c.near = 1; c.far = 300;
  d.shadow.bias = -0.0004; d.shadow.normalBias = 0.04; scene.add(d);
  const rim = new THREE.DirectionalLight(0x7aa0ff, 0.9); rim.position.set(40, 20, -50); scene.add(rim);
  const fill = new THREE.DirectionalLight(0xffc89a, 0.7); fill.position.set(-40, -20, 30); scene.add(fill);
  // stars
  L.seed(9000 + seedN);
  const sp = []; const sc = [];
  for (let i = 0; i < 2200; i++) {
    const v = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize().multiplyScalar(600);
    sp.push(v.x, v.y, v.z); const b = rr(0.25, 1) ** 2; const tint = rand(); sc.push(b * (tint < 0.3 ? 1 : 0.85), b * 0.9, b * (tint < 0.3 ? 0.75 : 1));
  }
  const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(sp, 3)); sg.setAttribute('color', new THREE.Float32BufferAttribute(sc, 3));
  scene.add(new THREE.Points(sg, new THREE.PointsMaterial({ size: 1.6, sizeAttenuation: false, vertexColors: true })));
  return S;
}
export function finish(S) { S.render(); L.done(); }
export function shadowShip(g) { g.traverse(o => { if (o.isMesh) { const t = o.material && o.material.transparent; o.castShadow = !t; o.receiveShadow = !t; } }); return g; }
