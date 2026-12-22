// Warships group kit: palettes, panelled hull materials, lofted hulls, turrets, engines, greebles,
// ship builders (fighter, interceptor, corvette, frigate, destroyer, torpedo boat, tender, survey)
// and a space stage with auto-framing. Used by scenes c4..c18 and d1..d6.
import * as L from '../lib.js';
const { THREE, rr, rand, pick } = L;
export { L, THREE };

// ---------------- palettes ----------------
export const PAL = {
  fleet: {
    hull: [180, 162, 126], hull2: [150, 108, 66], dark: [62, 58, 54], trim: [206, 152, 70], pipe: [196, 116, 72],
    trimMetal: 0.8, trimRough: 0.48, glow: 0x8fc8e8, core: 0xeaf8ff, win: [255, 198, 118], glass: 0x1a2a38, glassE: 0x2a5a78,
    decal: '#3b2814', decal2: '#b07a2c', haz: ['#c8902a', '#2a2018'], beacon: 0x8fc8e8, emblem: 'fleet', truss: [196, 150, 64],
  },
  dom: {
    hull: [50, 45, 47], hull2: [104, 26, 24], dark: [26, 24, 26], trim: [184, 34, 28], pipe: [84, 70, 70],
    trimMetal: 0.45, trimRough: 0.42, glow: 0xff4a1c, core: 0xffc8a0, win: [255, 92, 44], glass: 0x280a08, glassE: 0x701810,
    decal: '#c4261c', decal2: '#e04a2a', haz: ['#a82018', '#141012'], beacon: 0xff3018, emblem: 'dom', truss: [120, 30, 26],
  },
};

// ---------------- textures ----------------
const TEX = {};
function ctex(key, w, h, draw, srgb = true) {
  if (TEX[key]) return TEX[key];
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping;
  if (srgb) t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8;
  TEX[key] = t; return t;
}
function noiseFill(g, w, h, base, amt, sc, oct = 4) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function blot(g, x, y, r, col) {
  const gr = g.createRadialGradient(x, y, 0, x, y, r); gr.addColorStop(0, col); gr.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = gr; g.fillRect(x - r, y - r, r * 2, r * 2);
}
// panelled plate texture: rows of plates with seams, rivets, hatches, vents, streaks, chips
function plates(key, base, { vary = 16, seam = 0.6, dirt = 1, dark = false } = {}) {
  return ctex('pl' + key, 512, 512, (g, w, h) => {
    noiseFill(g, w, h, base, dark ? 18 : 30, 0.02, 4);
    const lum = (base[0] + base[1] + base[2]) / 3;
    const hi = lum < 70 ? 0.07 : 0.16;
    let y = 0;
    while (y < h) {
      let rh = pick([48, 64, 64, 80, 96, 128]); if (y + rh > h - 24) rh = h - y;
      let x = -Math.floor(rr(0, 80));
      while (x < w) {
        const pw = pick([64, 96, 128, 128, 160, 224]);
        const d = rr(-vary, vary);
        g.fillStyle = d > 0 ? `rgba(255,238,215,${d / 120})` : `rgba(0,0,0,${-d / 90})`;
        g.fillRect(x, y, pw, rh);
        g.fillStyle = `rgba(0,0,0,${seam})`; g.fillRect(x, y, 2, rh);
        g.fillStyle = `rgba(255,250,235,${hi})`; g.fillRect(x + 2, y, 1, rh);
        g.fillStyle = `rgba(0,0,0,${seam * 0.6})`;
        for (let ry = y + 7; ry < y + rh - 4; ry += 11) { g.beginPath(); g.arc(x + 6, ry, 1.6, 0, 7); g.fill(); }
        const t = rand();
        if (t < 0.12) { // inset hatch
          const hw = Math.min(pw - 20, rr(24, 60)), hh = Math.min(rh - 18, rr(18, 40)), hx = x + rr(10, pw - hw - 8), hy = y + rr(8, rh - hh - 8);
          g.strokeStyle = `rgba(0,0,0,${seam})`; g.lineWidth = 2; g.strokeRect(hx, hy, hw, hh);
          g.strokeStyle = `rgba(255,250,235,${hi})`; g.lineWidth = 1; g.strokeRect(hx + 2, hy + 2, hw - 4, hh - 4);
          g.fillStyle = `rgba(0,0,0,${seam * 0.7})`; for (const [a, b] of [[3, 3], [hw - 5, 3], [3, hh - 5], [hw - 5, hh - 5]]) g.fillRect(hx + a, hy + b, 2, 2);
        } else if (t < 0.2) { // vent slats
          const vw = Math.min(pw - 16, rr(20, 44)), vx = x + rr(8, pw - vw - 6), vy = y + rr(6, Math.max(8, rh - 26));
          for (let k = 0; k < 5; k++) { g.fillStyle = `rgba(0,0,0,${seam})`; g.fillRect(vx, vy + k * 4, vw, 2); g.fillStyle = `rgba(255,250,235,${hi * 0.8})`; g.fillRect(vx, vy + k * 4 + 2, vw, 1); }
        } else if (t < 0.25) { // small stencil marks
          g.fillStyle = `rgba(0,0,0,${0.3})`;
          for (let k = 0; k < 4; k++) g.fillRect(x + 14 + k * 6, y + rh - 14, 4, 6);
        }
        x += pw;
      }
      g.fillStyle = `rgba(0,0,0,${seam})`; g.fillRect(0, y, w, 2);
      g.fillStyle = `rgba(255,250,235,${hi})`; g.fillRect(0, y + 2, w, 1);
      g.fillStyle = `rgba(0,0,0,${seam * 0.55})`;
      for (let rx = 4; rx < w; rx += 12) { g.beginPath(); g.arc(rx, y + 6, 1.5, 0, 7); g.fill(); }
      y += rh;
    }
    // streaks / grime / scorch / chips
    for (let i = 0; i < 40 * dirt; i++) {
      const x = rand() * w, y0 = rand() * h, len = rr(20, 90), sw = rr(2, 7);
      const gr = g.createLinearGradient(0, y0, 0, y0 + len); gr.addColorStop(0, `rgba(20,12,6,${rr(0.12, 0.3)})`); gr.addColorStop(1, 'rgba(0,0,0,0)');
      g.fillStyle = gr; g.fillRect(x, y0, sw, len);
    }
    for (let i = 0; i < 12 * dirt; i++) blot(g, rand() * w, rand() * h, rr(10, 36), `rgba(12,8,4,${rr(0.06, 0.16)})`);
    if (!dark) for (let i = 0; i < 10 * dirt; i++) blot(g, rand() * w, rand() * h, rr(6, 20), `rgba(120,60,20,${rr(0.1, 0.25)})`);
    for (let i = 0; i < 260 * dirt; i++) {
      g.fillStyle = rand() < 0.5 ? `rgba(255,245,225,${rr(0.06, 0.22) * (dark ? 0.6 : 1)})` : `rgba(10,6,2,${rr(0.15, 0.4)})`;
      g.fillRect(rand() * w, rand() * h, rr(1, 3.5), rr(1, 2.5));
    }
  });
}
function hazardTex(P) {
  return ctex('haz' + P.haz[0], 128, 32, (g, w, h) => {
    g.fillStyle = P.haz[0]; g.fillRect(0, 0, w, h); g.fillStyle = P.haz[1];
    for (let x = -32; x < w + 32; x += 24) { g.beginPath(); g.moveTo(x, h); g.lineTo(x + 12, h); g.lineTo(x + 28, 0); g.lineTo(x + 16, 0); g.fill(); }
    for (let i = 0; i < 80; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.1, 0.3)})`; g.fillRect(rand() * w, rand() * h, rr(1, 3), rr(1, 2)); }
  });
}
// a strip of 8 windows: colour + emissive maps (same random lit pattern)
function windowMaps(P, key) {
  const k = 'win' + key + P.win;
  if (TEX[k]) return TEX[k];
  const w = 256, h = 32;
  const c1 = document.createElement('canvas'), c2 = document.createElement('canvas'); c1.width = c2.width = w; c1.height = c2.height = h;
  const g = c1.getContext('2d'), e = c2.getContext('2d');
  g.fillStyle = '#16110e'; g.fillRect(0, 0, w, h); e.fillStyle = '#000'; e.fillRect(0, 0, w, h);
  for (let i = 0; i < 8; i++) {
    const x = i * 32 + 5, lit = rand() < 0.8, k2 = rr(0.75, 1.05);
    const col = `rgb(${Math.floor(P.win[0] * k2)},${Math.floor(P.win[1] * k2)},${Math.floor(P.win[2] * k2)})`;
    g.fillStyle = '#3a3028'; g.fillRect(x - 2, 4, 26, 24);
    g.fillStyle = lit ? col : '#221c1c'; g.fillRect(x, 6, 22, 20);
    if (lit) { e.fillStyle = col; e.fillRect(x, 6, 22, 20); }
    g.fillStyle = '#16110e'; g.fillRect(x + 10, 6, 2, 20); e.fillStyle = '#000'; e.fillRect(x + 10, 6, 2, 20);
  }
  const t1 = new THREE.CanvasTexture(c1), t2 = new THREE.CanvasTexture(c2);
  for (const t of [t1, t2]) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; }
  TEX[k] = { map: t1, emissiveMap: t2 }; return TEX[k];
}
function decalTex(key, draw, w = 256, h = 128) {
  return ctex('dc' + key, w, h, (g, W, H) => { g.clearRect(0, 0, W, H); draw(g, W, H); });
}

// ---------------- UV helpers ----------------
function uvBox(geo, w, h, d, T) {
  const uv = geo.attributes.uv; const dims = [[d, h], [d, h], [w, d], [w, d], [w, h], [w, h]];
  const ou = rand(), ov = rand();
  for (let f = 0; f < 6; f++) for (let i = 0; i < 4; i++) { const k = f * 4 + i; uv.setXY(k, ou + uv.getX(k) * dims[f][0] / T, ov + uv.getY(k) * dims[f][1] / T); }
}
function uvCyl(geo, r, h, T) {
  const uv = geo.attributes.uv; const ou = rand(), ov = rand();
  for (let k = 0; k < uv.count; k++) uv.setXY(k, ou + uv.getX(k) * Math.PI * 2 * r / T, ov + uv.getY(k) * h / T);
}

// ---------------- kit ----------------
export function kit(pn, T = 2) {
  const P = PAL[pn];
  const K = { P, pn, T };
  const pm = (key, base, o = {}) => {
    const t = plates(pn + key, base, o);
    return new THREE.MeshStandardMaterial({ map: t, bumpMap: t, bumpScale: o.bump ?? 0.6, roughness: o.rough ?? 0.62, metalness: o.metal ?? 0.3, color: o.color ?? 0xffffff, side: THREE.DoubleSide });
  };
  K.hull = pm('hull', P.hull, pn === 'dom' ? { vary: 7 } : {});
  K.hull2 = pm('hull2', P.hull2, { metal: 0.4, rough: 0.55, vary: pn === 'dom' ? 6 : 16 });
  K.dark = pm('dark', P.dark, { metal: 0.35, rough: 0.62, dark: true, vary: pn === 'dom' ? 5 : 16 });
  K.trim = pm('trim', P.trim, { metal: P.trimMetal, rough: P.trimRough, vary: 8, seam: 0.4, dirt: 0.5 });
  K.pipe = new THREE.MeshStandardMaterial({ map: plates(pn + 'pipe', P.pipe, { vary: 6, seam: 0.2, dirt: 0.6 }), roughness: 0.4, metalness: 0.75 });
  K.black = new THREE.MeshStandardMaterial({ color: 0x0c0a0a, roughness: 0.7, metalness: 0.3 });
  K.glass = new THREE.MeshStandardMaterial({ color: P.glass, emissive: P.glassE, emissiveIntensity: 0.4, roughness: 0.06, metalness: 0.9 });
  K.glow = new THREE.MeshStandardMaterial({ color: P.glow, emissive: P.glow, emissiveIntensity: 3.0 });
  K.glowSoft = new THREE.MeshStandardMaterial({ color: P.glow, emissive: P.glow, emissiveIntensity: 1.4 });
  K.core = new THREE.MeshStandardMaterial({ color: P.core, emissive: P.core, emissiveIntensity: 2.6 });
  K.lamp = new THREE.MeshStandardMaterial({ color: new THREE.Color(`rgb(${P.win.join(',')})`), emissive: new THREE.Color(`rgb(${P.win.join(',')})`), emissiveIntensity: 2.4 });
  K.beacon = new THREE.MeshStandardMaterial({ color: P.beacon, emissive: P.beacon, emissiveIntensity: 3 });
  K.navR = new THREE.MeshStandardMaterial({ color: 0xff3020, emissive: 0xff3020, emissiveIntensity: 3 });
  K.navG = new THREE.MeshStandardMaterial({ color: 0x40ff80, emissive: 0x40ff80, emissiveIntensity: 2.5 });
  K.hazard = new THREE.MeshStandardMaterial({ map: hazardTex(P), roughness: 0.6, metalness: 0.2 });
  const truss = new THREE.Color(`rgb(${P.truss.join(',')})`);
  K.truss = new THREE.MeshStandardMaterial({ map: plates(pn + 'trs', P.truss, { vary: 6, seam: 0.15, dirt: 0.8 }), roughness: 0.45, metalness: 0.6 });
  K.winMat = (key = 'a') => {
    const wm = windowMaps(P, key);
    return new THREE.MeshStandardMaterial({ map: wm.map, emissiveMap: wm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.6, roughness: 0.5 });
  };
  K.winA = K.winMat('a'); K.winB = K.winMat('b');

  // ---- primitives ----
  K.box = (w, h, d, m, x = 0, y = 0, z = 0) => {
    const g = new THREE.BoxGeometry(w, h, d); if (m.map) uvBox(g, w, h, d, K.T);
    const me = new THREE.Mesh(g, m); me.position.set(x, y, z); return me;
  };
  K.cyl = (rt, rb, h, m, seg = 20, x = 0, y = 0, z = 0, axis = 'y', open = false) => {
    const g = new THREE.CylinderGeometry(rt, rb, h, seg, 1, open); if (m.map) uvCyl(g, Math.max(rt, rb), h, K.T);
    const me = new THREE.Mesh(g, m); me.position.set(x, y, z);
    if (axis === 'x') me.rotation.z = -Math.PI / 2; else if (axis === 'z') me.rotation.x = Math.PI / 2;
    return me;
  };
  K.sph = (r, m, x = 0, y = 0, z = 0, ws = 16, hs = 12) => { const me = new THREE.Mesh(new THREE.SphereGeometry(r, ws, hs), m); me.position.set(x, y, z); return me; };
  K.beam = (a, b, r, m) => {
    const A = new THREE.Vector3(...a), B = new THREE.Vector3(...b);
    const dir = new THREE.Vector3().subVectors(B, A); const len = dir.length();
    const me = new THREE.Mesh(new THREE.BoxGeometry(r, len, r), m);
    me.position.copy(A).add(B).multiplyScalar(0.5);
    me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize()); return me;
  };
  K.rod = (a, b, r, m, seg = 8) => {
    const A = new THREE.Vector3(...a), B = new THREE.Vector3(...b);
    const dir = new THREE.Vector3().subVectors(B, A); const len = dir.length();
    const me = new THREE.Mesh(new THREE.CylinderGeometry(r, r, len, seg), m);
    me.position.copy(A).add(B).multiplyScalar(0.5);
    me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize()); return me;
  };

  // lofted hull along x. sections: {x, w, h, y=0, cT=0.35, cB=0.35}
  K.loft = (secs, m) => {
    const pos = [], uv = [], idx = [];
    const ringN = 9, fwd = secs[secs.length - 1].x > secs[0].x;   // which way the outside faces depends on which end comes first
    for (const s of secs) {
      const hw = s.w / 2, hh = s.h / 2, y0 = s.y || 0, mn = Math.min(hw, hh);
      const ct = mn * (s.cT ?? 0.35), cb = mn * (s.cB ?? 0.35);
      const pts = [[hw - ct, hh], [hw, hh - ct], [hw, -hh + cb], [hw - cb, -hh], [-hw + cb, -hh], [-hw, -hh + cb], [-hw, hh - ct], [-hw + ct, hh], [hw - ct, hh]];
      let per = 0;
      pts.forEach((p, i) => {
        if (i > 0) per += Math.hypot(p[0] - pts[i - 1][0], p[1] - pts[i - 1][1]);
        pos.push(s.x, y0 + p[1], p[0]); uv.push(per / K.T, s.x / K.T);
      });
    }
    for (let r = 0; r < secs.length - 1; r++) for (let i = 0; i < ringN - 1; i++) {
      const a = r * ringN + i, b = a + 1, c = a + ringN, d = c + 1;
      if (fwd) idx.push(a, b, c, b, d, c); else idx.push(a, c, b, b, c, d);
    }
    // caps
    for (const r of [0, secs.length - 1]) {
      const s = secs[r]; const ci = pos.length / 3; pos.push(s.x, s.y || 0, 0); uv.push(0, 0);
      for (let i = 0; i < ringN - 1; i++) { const q = r * ringN + i; if ((r > 0) === fwd) idx.push(ci, q, q + 1); else idx.push(ci, q + 1, q); }
    }
    let g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
    g.setIndex(idx); g = g.toNonIndexed(); g.computeVertexNormals();
    const me = new THREE.Mesh(g, m); me.userData.secs = secs; return me;
  };
  // sample a loft profile at x
  K.at = (secs, x) => {
    let i = 0; while (i < secs.length - 2 && x > secs[i + 1].x) i++;
    const a = secs[i], b = secs[i + 1]; const t = Math.max(0, Math.min(1, (x - a.x) / (b.x - a.x)));
    const w = a.w + (b.w - a.w) * t, h = a.h + (b.h - a.h) * t, y = (a.y || 0) + ((b.y || 0) - (a.y || 0)) * t;
    const cT = (a.cT ?? 0.35) + ((b.cT ?? 0.35) - (a.cT ?? 0.35)) * t, cB = (a.cB ?? 0.35) + ((b.cB ?? 0.35) - (a.cB ?? 0.35)) * t;
    const mn = Math.min(w, h) / 2;
    return { w, h, y, top: y + h / 2, bot: y - h / 2, side: w / 2, topHW: w / 2 - mn * cT, sideTop: y + h / 2 - mn * cT, sideBot: y - h / 2 + mn * cB };
  };
  // extruded flat plate (wing/fin) from outline in (x,z) plane, thickness t, centred on y
  K.plate = (pts, t, m) => {
    const sh = new THREE.Shape(); sh.moveTo(pts[0][0], pts[0][1]); for (const p of pts.slice(1)) sh.lineTo(p[0], p[1]); sh.closePath();
    const g = new THREE.ExtrudeGeometry(sh, { depth: t, bevelEnabled: true, bevelThickness: t * 0.25, bevelSize: t * 0.25, bevelSegments: 1 });
    g.translate(0, 0, -t / 2); g.rotateX(Math.PI / 2); // shape y -> -z ... fix below
    // after rotateX(+90): shape (x, y, z) -> (x, -z, y). We want shape y -> world z.
    const uv = g.attributes.uv; for (let k = 0; k < uv.count; k++) uv.setXY(k, uv.getX(k) / K.T, uv.getY(k) / K.T);
    return new THREE.Mesh(g, m);
  };
  // vertical fin: outline in (x,y) plane, thickness along z
  K.fin = (pts, t, m) => {
    const sh = new THREE.Shape(); sh.moveTo(pts[0][0], pts[0][1]); for (const p of pts.slice(1)) sh.lineTo(p[0], p[1]); sh.closePath();
    const g = new THREE.ExtrudeGeometry(sh, { depth: t, bevelEnabled: true, bevelThickness: t * 0.25, bevelSize: t * 0.2, bevelSegments: 1 });
    g.translate(0, 0, -t / 2);
    const uv = g.attributes.uv; for (let k = 0; k < uv.count; k++) uv.setXY(k, uv.getX(k) / K.T, uv.getY(k) / K.T);
    return new THREE.Mesh(g, m);
  };

  // ---- parts ----
  // window strip on a +z/-z facing side (face normal along z), length along x
  K.windows = (len, hgt, x, y, z, sideSign = 1, spacing = null) => {
    spacing = spacing || hgt * 1.3;
    const g = new THREE.BoxGeometry(len, hgt, 0.04);
    const uv = g.attributes.uv; const rep = len / (spacing * 8), ou = Math.floor(rand() * 8) / 8;
    for (let k = 0; k < uv.count; k++) uv.setXY(k, ou + uv.getX(k) * rep, uv.getY(k));
    const me = new THREE.Mesh(g, rand() < 0.5 ? K.winA : K.winB); me.position.set(x, y, z + sideSign * 0.02); return me;
  };
  // window strip on a face whose normal is along x (stern/bow faces), length along z
  K.windowsX = (len, hgt, x, y, z, sideSign = 1) => { const me = K.windows(len, hgt, 0, y, 0, 0); me.rotation.y = Math.PI / 2; me.position.set(x + sideSign * 0.02, y, z); return me; };
  K.light = (m, r, x, y, z) => K.sph(r, m, x, y, z, 8, 6);
  K.glowSprite = (color, size, x, y, z, op = 0.6) => {
    const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: L.tex.glowRamp(), color, transparent: true, opacity: op, blending: THREE.AdditiveBlending, depthWrite: false }));
    s.position.set(x, y, z); s.scale.set(size, size, 1); s.userData.noFit = true; return s;
  };
  K.decal = (key, draw, w, h, x, y, z, rotY = 0, cw = 256, ch = 128) => {
    const t = decalTex(pn + key, draw, cw, ch);
    const me = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshStandardMaterial({ map: t, transparent: true, roughness: 0.6, metalness: 0.2, polygonOffset: true, polygonOffsetFactor: -2, depthWrite: false }));
    me.position.set(x, y, z); me.rotation.y = rotY; return me;
  };
  K.number = (txt, w, h, x, y, z, rotY = 0, col = null) => { if (pn === 'dom') txt = txt.replace(/^[A-Z]*-?/, 'X-'); return K.decal('n' + txt + (col || ''), (g, W, H) => {
    g.font = `bold ${H * 0.8}px "DejaVu Sans", sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle';
    g.fillStyle = col || P.decal; g.fillText(txt, W / 2, H / 2 + 4);
    g.globalCompositeOperation = 'destination-out'; for (let i = 0; i < 120; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.2, 0.8)})`; g.fillRect(rand() * W, rand() * H, rr(1, 4), rr(1, 3)); }
  }, w, h, x, y, z, rotY); };
  K.emblem = (s, x, y, z, rotY = 0) => K.decal('emb', (g, W, H) => {
    const cx = W / 2, cy = H / 2, R = H * 0.44;
    if (P.emblem === 'fleet') {
      g.fillStyle = P.decal2; for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; g.save(); g.translate(cx, cy); g.rotate(a); g.fillRect(-R * 0.12, -R * 1.02, R * 0.24, R * 0.3); g.restore(); }
      g.beginPath(); g.arc(cx, cy, R * 0.8, 0, 7); g.fill();
      g.fillStyle = P.decal; g.beginPath(); g.arc(cx, cy, R * 0.62, 0, 7); g.fill();
      g.fillStyle = '#8fc8e8'; g.beginPath(); g.arc(cx, cy - R * 0.05, R * 0.42, Math.PI, 0); g.fill(); g.fillRect(cx - R * 0.5, cy - R * 0.06, R, R * 0.14);
    } else {
      g.fillStyle = P.decal; g.beginPath(); g.moveTo(cx, cy - R); g.lineTo(cx + R * 0.95, cy + R * 0.75); g.lineTo(cx - R * 0.95, cy + R * 0.75); g.closePath(); g.fill();
      g.fillStyle = '#120c0c'; g.beginPath(); g.moveTo(cx, cy - R * 0.45); g.lineTo(cx + R * 0.45, cy + R * 0.5); g.lineTo(cx, cy + R * 0.25); g.lineTo(cx - R * 0.45, cy + R * 0.5); g.closePath(); g.fill();
    }
    g.globalCompositeOperation = 'destination-out'; for (let i = 0; i < 90; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.2, 0.7)})`; g.fillRect(rand() * W, rand() * H, rr(1, 4), rr(1, 3)); }
  }, s, s, x, y, z, rotY, 128, 128);
  K.stripe = (w, h, x, y, z, rotY = 0) => { const me = K.box(w, h, 0.03, K.hazard, x, y, z); me.rotation.y = rotY; return me; };

  // gun turret. barrels point -x before yaw. yaw>0 swings toward +z.
  K.turret = ({ r = 0.6, barrels = 2, blen = 2, br = null, yaw = 0, pitch = 0.05, accent = true } = {}) => {
    const g = new THREE.Group(); br = br || r * 0.11;
    g.add(K.cyl(r * 1.0, r * 1.12, r * 0.28, K.dark, 24, 0, r * 0.14, 0));
    if (accent) g.add(K.cyl(r * 1.08, r * 1.08, r * 0.1, K.trim, 24, 0, r * 0.31, 0));
    const hh = r * 0.62;
    const hs = [{ x: -r * 1.05, w: r * 1.2, h: hh * 0.7, y: -hh * 0.15, cT: 0.5 }, { x: -r * 0.55, w: r * 1.75, h: hh, cT: 0.45 }, { x: r * 0.8, w: r * 1.8, h: hh, cT: 0.3 }, { x: r * 1.15, w: r * 1.5, h: hh * 0.85, cT: 0.3 }];
    const hous = K.loft(hs, K.hull); hous.position.y = r * 0.36 + hh / 2; g.add(hous);
    // roof details
    g.add(K.box(r * 0.45, r * 0.12, r * 0.45, K.dark, r * 0.35, r * 0.36 + hh + 0.04 * r, r * 0.35));
    g.add(K.box(r * 0.22, r * 0.22, r * 0.18, K.dark, r * 0.1, r * 0.36 + hh + r * 0.1, -r * 0.5));
    g.add(K.box(r * 0.08, r * 0.08, r * 0.02, K.lamp, -r * 0.01, r * 0.36 + hh + r * 0.12, -r * 0.6));
    g.add(K.box(r * 1.5, r * 0.05, r * 1.62, K.trim, r * 0.2, r * 0.36 + hh * 0.98, 0));
    // vents on back
    for (let i = 0; i < 3; i++) g.add(K.box(0.03 * r, hh * 0.12, r * 1.1, K.black, r * 1.17, r * 0.36 + hh * (0.3 + i * 0.2), 0));
    // mantlet + barrels
    const gun = new THREE.Group(); gun.position.set(-r * 0.95, r * 0.36 + hh * 0.45, 0); gun.rotation.z = -pitch; g.add(gun);
    gun.add(K.box(r * 0.3, hh * 0.65, r * (0.25 + barrels * 0.38), K.dark, 0, 0, 0));
    for (let i = 0; i < barrels; i++) {
      const z = (i - (barrels - 1) / 2) * r * 0.42;
      gun.add(K.cyl(br * 1.5, br * 1.5, blen * 0.35, K.dark, 12, -blen * 0.175, 0, z, 'x'));
      gun.add(K.cyl(br, br, blen, K.pipe.map ? K.dark : K.dark, 12, -blen / 2, 0, z, 'x'));
      gun.add(K.cyl(br * 1.25, br * 1.25, blen * 0.06, K.trim, 12, -blen * 0.55, 0, z, 'x'));
      gun.add(K.cyl(br * 1.65, br * 1.65, br * 3.2, K.dark, 12, -blen + br * 1.6, 0, z, 'x'));
      gun.add(K.cyl(br * 0.6, br * 0.6, 0.02, K.black, 10, -blen - 0.005, 0, z, 'x'));
    }
    g.rotation.y = yaw;
    return g;
  };
  // point-defence gatling
  K.pdGun = (s = 0.3, yaw = 0) => {
    const g = new THREE.Group();
    g.add(K.cyl(s * 0.6, s * 0.7, s * 0.3, K.dark, 14, 0, s * 0.15, 0));
    g.add(K.sph(s * 0.55, K.hull, 0, s * 0.45, 0, 14, 10));
    g.add(K.cyl(s * 0.57, s * 0.57, s * 0.08, K.trim, 14, 0, s * 0.45, 0));
    for (let i = 0; i < 4; i++) { const a = i / 4 * Math.PI * 2; g.add(K.cyl(s * 0.06, s * 0.06, s * 1.4, K.dark, 6, -s * 0.9, s * 0.5 + Math.cos(a) * s * 0.12, Math.sin(a) * s * 0.12, 'x')); }
    g.add(K.cyl(s * 0.2, s * 0.2, s * 0.1, K.trim, 10, -s * 1.5, s * 0.5, 0, 'x'));
    g.rotation.y = yaw; return g;
  };
  // engine: nozzle exit at x=0 facing +x, housing extends to -len
  K.engine = ({ r = 1, len = 3, bands = 3, housing = true, glowSize = 3.2, plume = true } = {}) => {
    const g = new THREE.Group();
    if (housing) {
      g.add(K.cyl(r * 1.02, r * 0.95, len, K.hull2, 28, -len / 2 - r * 0.35, 0, 0, 'x'));
      for (let i = 0; i < bands; i++) g.add(K.cyl(r * 1.08, r * 1.08, r * 0.14, K.trim, 28, -r * 0.6 - i * (len - r * 0.4) / Math.max(1, bands), 0, 0, 'x'));
      // pipes along housing
      for (const a of [0.6, 2.4, 4.2]) g.add(K.cyl(r * 0.07, r * 0.07, len * 0.8, K.pipe, 6, -len * 0.55, Math.cos(a) * r * 1.07, Math.sin(a) * r * 1.07, 'x'));
      g.add(K.cyl(r * 0.9, r * 0.6, r * 0.5, K.dark, 24, -len - r * 0.35 - r * 0.2, 0, 0, 'x'));
    }
    // nozzle bell
    const prof = [];
    for (let i = 0; i <= 8; i++) { const t = i / 8; prof.push(new THREE.Vector2(r * (0.72 + 0.26 * t * t), t * r * 0.75)); }
    const bell = new THREE.Mesh(new THREE.LatheGeometry(prof, 28), new THREE.MeshStandardMaterial({ map: K.dark.map, color: 0x9a9a9a, roughness: 0.45, metalness: 0.8, side: THREE.DoubleSide }));
    bell.rotation.z = -Math.PI / 2; bell.position.x = -r * 0.4; g.add(bell);
    const lip = new THREE.Mesh(new THREE.TorusGeometry(r * 0.99, r * 0.06, 8, 32), K.trim); lip.rotation.y = Math.PI / 2; lip.position.x = r * 0.35; g.add(lip);
    // inner glow: disc + core + ring
    const disc = new THREE.Mesh(new THREE.CircleGeometry(r * 0.74, 28), K.glow); disc.rotation.y = Math.PI / 2; disc.position.x = -r * 0.32; g.add(disc);
    const core = new THREE.Mesh(new THREE.CircleGeometry(r * 0.38, 20), K.core); core.rotation.y = Math.PI / 2; core.position.x = -r * 0.3; g.add(core);
    const ring = new THREE.Mesh(new THREE.TorusGeometry(r * 0.76, r * 0.04, 6, 32), K.glowSoft); ring.rotation.y = Math.PI / 2; ring.position.x = -r * 0.1; g.add(ring);
    // actuators
    for (let i = 0; i < 4; i++) { const a = i / 4 * Math.PI * 2 + 0.78; g.add(K.cyl(r * 0.05, r * 0.05, r * 0.7, K.pipe, 6, -r * 0.1, Math.cos(a) * r * 0.97, Math.sin(a) * r * 0.97, 'x')); }
    if (plume) {
      g.add(K.glowSprite(P.glow, r * glowSize, r * 0.9, 0, 0, 0.55));
      g.add(K.glowSprite(P.core, r * 1.4, r * 0.4, 0, 0, 0.5));
    }
    return g;
  };
  // missile / torpedo along -x (nose at -len/2)
  K.missile = (len, r, bodyM = null, tipM = null) => {
    const g = new THREE.Group();
    g.add(K.cyl(r, r, len * 0.72, bodyM || K.hull, 14, 0, 0, 0, 'x'));
    const nose = K.cyl(0.0, r, len * 0.2, tipM || K.trim, 14, -len * 0.46, 0, 0, 'x'); nose.rotation.z = Math.PI / 2; g.add(nose);
    g.add(K.cyl(r * 1.03, r * 1.03, len * 0.05, K.hazard, 14, -len * 0.25, 0, 0, 'x'));
    g.add(K.cyl(r * 0.8, r * 0.6, len * 0.08, K.dark, 12, len * 0.4, 0, 0, 'x'));
    for (let i = 0; i < 4; i++) { const f = K.box(len * 0.16, r * 1.6, r * 0.12, K.dark, len * 0.3, 0, 0); f.rotation.x = i * Math.PI / 2 + Math.PI / 4; f.geometry.translate(0, r * 0.9, 0); g.add(f); }
    return g;
  };
  K.antenna = (h, x, y, z, light = true) => {
    const g = new THREE.Group(); g.position.set(x, y, z);
    g.add(K.cyl(h * 0.025, h * 0.04, h, K.dark, 6, 0, h / 2, 0));
    g.add(K.box(h * 0.3, h * 0.02, h * 0.02, K.dark, 0, h * 0.7, 0));
    if (light) g.add(K.light(K.navR, h * 0.05, 0, h, 0));
    return g;
  };
  K.dish = (r, x, y, z, tilt = 0.6, yaw = 0.6) => {
    const g = new THREE.Group(); g.position.set(x, y, z);
    g.add(K.cyl(r * 0.08, r * 0.12, r * 0.6, K.dark, 8, 0, r * 0.3, 0));
    const hd = new THREE.Group(); hd.position.y = r * 0.65; hd.rotation.set(0, yaw, tilt); g.add(hd);
    const d = new THREE.Mesh(new THREE.SphereGeometry(r, 24, 8, 0, Math.PI * 2, 0, 0.75), new THREE.MeshStandardMaterial({ map: K.hull.map, roughness: 0.5, metalness: 0.4, side: THREE.DoubleSide }));
    d.rotation.x = Math.PI; d.position.y = r * 0.95; hd.add(d);
    hd.add(K.cyl(r * 0.69, r * 0.69, r * 0.05, K.trim, 24, 0, r * 0.28, 0, 'y', true));
    hd.add(K.cyl(r * 0.03, r * 0.03, r * 0.7, K.dark, 6, 0, r * 0.55, 0));
    hd.add(K.light(K.beacon, r * 0.06, 0, r * 0.92, 0));
    return g;
  };
  K.crate = (s, x, y, z, m = null) => {
    const g = new THREE.Group(); g.position.set(x, y, z);
    g.add(K.box(s, s * 0.8, s * 0.9, m || pick([K.hull2, K.dark, K.hull]), 0, s * 0.4, 0));
    for (const dx of [-s * 0.42, s * 0.42]) g.add(K.box(s * 0.08, s * 0.82, s * 0.92, K.trim, dx, s * 0.4, 0));
    return g;
  };
  K.vent = (w, d, x, y, z) => {
    const g = new THREE.Group(); g.position.set(x, y, z);
    g.add(K.box(w, 0.06 * w, d, K.dark, 0, 0.03 * w, 0));
    const n = Math.max(3, Math.round(d / (w * 0.15)));
    for (let i = 0; i < n; i++) g.add(K.box(w * 0.86, 0.05 * w, d / n * 0.45, K.black, 0, 0.07 * w, -d / 2 + (i + 0.5) * d / n));
    return g;
  };
  // random roof greebles over a rectangle on a deck at height y
  K.greeble = (grp, x0, x1, z0, z1, y, n, s = 0.4) => {
    for (let i = 0; i < n; i++) {
      const x = rr(x0, x1), z = rr(z0, z1), t = rand();
      if (t < 0.35) { const w = rr(0.3, 1) * s, h = rr(0.15, 0.45) * s, d = rr(0.3, 1) * s; grp.add(K.box(w, h, d, pick([K.dark, K.hull2, K.hull]), x, y + h / 2, z)); }
      else if (t < 0.55) { const r = rr(0.12, 0.3) * s, h = rr(0.2, 0.6) * s; grp.add(K.cyl(r, r, h, pick([K.pipe, K.dark]), 10, x, y + h / 2, z)); }
      else if (t < 0.7) grp.add(K.vent(rr(0.5, 0.9) * s, rr(0.5, 1.2) * s, x, y, z));
      else if (t < 0.8) { grp.add(K.box(0.3 * s, 0.1 * s, 0.3 * s, K.dark, x, y + 0.05 * s, z)); grp.add(K.light(rand() < 0.5 ? K.lamp : K.beacon, 0.07 * s, x, y + 0.14 * s, z)); }
      else if (t < 0.9) { const h = rr(0.2, 0.4) * s; grp.add(K.cyl(0.18 * s, 0.18 * s, h, K.hull, 12, x, y + h / 2, z)); grp.add(K.cyl(0.2 * s, 0.2 * s, 0.05 * s, K.trim, 12, x, y + h, z)); }
      else { const l = rr(1, 2.5) * s; grp.add(K.cyl(0.05 * s, 0.05 * s, l, K.pipe, 6, x, y + 0.08 * s, z, 'x')); }
    }
  };
  // side greebles on a +z/-z side plane: boxes & pipes protruding
  K.sideGreeble = (grp, secs, x0, x1, sgn, n, s = 0.4) => {
    for (let i = 0; i < n; i++) {
      const x = rr(x0, x1), a = K.at(secs, x); const y = rr(a.sideBot + 0.1, a.sideTop - 0.1);
      const t = rand();
      if (t < 0.5) { const w = rr(0.3, 1.2) * s, h = rr(0.2, 0.5) * s, d = rr(0.08, 0.22) * s; grp.add(K.box(w, h, d, pick([K.dark, K.hull2, K.hull]), x, y, sgn * (a.side + d / 2))); }
      else if (t < 0.7) { const h = rr(0.2, 0.4) * s; grp.add(K.box(h, h, 0.03, K.black, x, y, sgn * (a.side + 0.015))); grp.add(K.box(h * 1.2, 0.04 * s, 0.05, K.trim, x, y + h * 0.6, sgn * (a.side + 0.025))); }
      else { grp.add(K.light(rand() < 0.6 ? K.lamp : K.beacon, 0.05 * s, x, y, sgn * a.side)); }
    }
  };
  // hull pipe run along x at side
  K.pipeRun = (grp, secs, x0, x1, yRel, sgn, r) => {
    const n = 12; let prev = null;
    for (let i = 0; i <= n; i++) {
      const x = x0 + (x1 - x0) * i / n, a = K.at(secs, x);
      const p = [x, a.sideBot + (a.sideTop - a.sideBot) * yRel, sgn * (a.side + r * 1.2)];
      if (prev) grp.add(K.rod(prev, p, r, K.pipe));
      if (i % 3 === 0) grp.add(K.box(r * 2.5, r * 3, r * 2, K.dark, p[0], p[1], p[2] - sgn * r * 0.5));
      prev = p;
    }
  };
  // stepped bridge tower, base at y=0, centred, length along x
  K.bridge = ({ len = 3, wid = 2, levels = 3, lh = 0.6, step = 0.35, mast = 2.5 } = {}) => {
    const g = new THREE.Group(); let y = 0, L_ = len, W_ = wid;
    for (let i = 0; i < levels; i++) {
      const tier = K.loft([{ x: -L_ / 2, w: W_ * 0.85, h: lh, cT: 0.3 }, { x: -L_ / 2 + lh * 0.6, w: W_, h: lh, cT: 0.3 }, { x: L_ / 2, w: W_, h: lh, cT: 0.3 }], i % 2 ? K.hull2 : K.hull);
      tier.position.y = y + lh / 2; g.add(tier);
      for (const s of [-1, 1]) g.add(K.windows(L_ * 0.8, lh * 0.32, 0.1, y + lh * 0.55, s * W_ / 2, s));
      g.add(K.windowsX(W_ * 0.7, lh * 0.32, L_ / 2, y + lh * 0.55, 0, 1));
      g.add(K.box(L_ + 0.06, lh * 0.08, W_ + 0.06, K.trim, 0.0, y + lh, 0));
      y += lh; L_ -= step * 2; W_ -= step;
    }
    // bridge glass band on the top level front
    g.add(K.box(0.05, lh * 0.35, W_ * 0.9, K.glass, -L_ / 2 - step - 0.02, y - lh * 0.45, 0));
    g.userData.top = y;
    g.add(K.cyl(0.08, 0.12, mast, K.dark, 8, L_ * 0.1, y + mast / 2, 0));
    g.add(K.box(0.05, 0.05, W_ * 0.9, K.dark, L_ * 0.1, y + mast * 0.6, 0));
    g.add(K.box(0.05, 0.05, W_ * 0.6, K.dark, L_ * 0.1, y + mast * 0.8, 0));
    g.add(K.light(K.navR, 0.08, L_ * 0.1, y + mast, 0));
    g.add(K.light(K.beacon, 0.06, L_ * 0.1, y + mast * 0.6, W_ * 0.45));
    g.add(K.light(K.beacon, 0.06, L_ * 0.1, y + mast * 0.6, -W_ * 0.45));
    g.add(K.antenna(mast * 0.7, -L_ * 0.25, y, W_ * 0.25));
    g.add(K.dish(0.45, L_ * 0.35, y, -W_ * 0.2, 0.7, 0.9));
    return g;
  };
  return K;
}

// ---------------- ships ----------------
// all ships: nose toward -x, engines at +x, y up.
export function fighter(K, { wingmate = false } = {}) {
  const g = new THREE.Group();
  const secs = [
    { x: -4.4, w: 0.16, h: 0.14, y: -0.05 }, { x: -3.5, w: 0.75, h: 0.55, y: 0 }, { x: -2.3, w: 1.15, h: 0.85, y: 0.05 },
    { x: -0.9, w: 1.45, h: 1.0, y: 0.06 }, { x: 1.4, w: 1.6, h: 0.98, y: 0.04 }, { x: 3.1, w: 1.55, h: 0.88 }, { x: 3.5, w: 1.3, h: 0.7 },
  ];
  g.add(K.loft(secs, K.hull));
  // nose cone + chin guns
  g.add(K.box(1.1, 0.05, 0.6, K.trim, -3.3, 0.3, 0));
  for (const s of [-1, 1]) {
    g.add(K.cyl(0.05, 0.05, 1.5, K.dark, 8, -4.0, -0.28, s * 0.22, 'x'));
    g.add(K.cyl(0.08, 0.08, 0.25, K.trim, 8, -4.5, -0.28, s * 0.22, 'x'));
    g.add(K.box(0.9, 0.18, 0.22, K.dark, -3.0, -0.26, s * 0.22));
  }
  // canopy
  const can = K.sph(1, K.glass, -1.6, 0.48, 0, 24, 16); can.scale.set(1.15, 0.42, 0.38); g.add(can);
  for (const x of [-2.15, -1.6, -1.05]) { const k = Math.sqrt(1 - ((x + 1.6) / 1.15) ** 2); const hp = new THREE.Mesh(new THREE.TorusGeometry(1, 0.06, 6, 20, Math.PI), K.trim); hp.scale.set(0.38 * k, 0.42 * k, 1); hp.rotation.y = Math.PI / 2; hp.position.set(x, 0.48, 0); g.add(hp); }
  { const sp = new THREE.Mesh(new THREE.TorusGeometry(1, 0.035, 6, 24, Math.PI), K.trim); sp.scale.set(1.15, 0.43, 1); sp.position.set(-1.6, 0.48, 0); g.add(sp); }
  g.add(K.box(0.7, 0.24, 0.7, K.hull2, -0.1, 0.62, 0)); g.add(K.vent(0.5, 0.5, -0.1, 0.74, 0));
  // spine
  g.add(K.box(3.2, 0.16, 0.5, K.hull2, 1.7, 0.58, 0));
  K.greeble(g, 0.4, 3.0, -0.4, 0.4, 0.58, 10, 0.35);
  g.add(K.antenna(0.7, 2.6, 0.62, 0.15));
  // intakes
  for (const s of [-1, 1]) {
    const it = K.loft([{ x: -1.0, w: 0.5, h: 0.55, cT: 0.2 }, { x: 0.6, w: 0.45, h: 0.5, cT: 0.2 }, { x: 1.3, w: 0.3, h: 0.35, cT: 0.2 }], K.hull2);
    it.position.set(0, 0.0, s * 0.92); g.add(it);
    g.add(K.box(0.05, 0.42, 0.38, K.black, -1.02, 0, s * 0.92));
    g.add(K.stripe(0.6, 0.1, -0.6, 0.3, s * 1.17, 0));
  }
  // wings
  for (const s of [-1, 1]) {
    const w = K.plate([[-0.8, 0], [2.7, 0], [2.7, 3.2], [1.6, 3.6], [0.9, 3.6]], 0.14, K.hull);
    w.scale.z = s; w.position.set(0, -0.12, s * 0.75); w.rotation.x = s * 0.08; g.add(w);
    // leading edge trim + panel insert + roundel
    g.add(K.beam([-0.8, -0.02, s * 0.75], [0.9, -0.02 - 0.27, s * 4.3], 0.12, K.trim));
    const wy = (z) => -0.12 + 0.07 - (z - 0.75) * 0.08;
    g.add(K.box(1.0, 0.03, 1.3, K.hull2, 1.7, wy(2.3) + 0.01, s * 2.3));
    g.add(K.box(2.2, 0.12, 0.2, K.dark, 0.5, wy(1.0) + 0.05, s * 1.05));
    for (let k = 0; k < 4; k++) g.add(K.box(0.3, 0.02, 0.16, K.black, -0.2 + k * 0.45, wy(1.0) + 0.12, s * 1.05));
    { const m = K.missile(1.5, 0.11, K.hull2); m.position.set(0.9, wy(3.1) + 0.2, s * 3.1); g.add(m); g.add(K.box(1.0, 0.12, 0.05, K.dark, 1.0, wy(3.1) + 0.06, s * 3.1)); }
    // wingtip cannon
    const tz = s * 4.15, ty = -0.4;
    g.add(K.cyl(0.16, 0.16, 2.2, K.dark, 12, 1.6, ty, tz, 'x'));
    g.add(K.cyl(0.19, 0.19, 0.3, K.trim, 12, 0.6, ty, tz, 'x'));
    g.add(K.cyl(0.07, 0.07, 2.4, K.dark, 10, -0.6, ty, tz, 'x'));
    g.add(K.cyl(0.11, 0.11, 0.35, K.dark, 10, -1.85, ty, tz, 'x'));
    g.add(K.cyl(0.115, 0.115, 0.08, K.trim, 10, -1.2, ty, tz, 'x'));
    g.add(K.light(s > 0 ? K.navG : K.navR, 0.07, 2.75, ty, tz + s * 0.12));
    // missiles under wing
    for (const [mz, mx] of [[1.6, 1.0], [2.6, 1.3]]) {
      g.add(K.box(0.6, 0.18, 0.06, K.dark, mx, -0.3, s * mz));
      const m = K.missile(1.6, 0.11); m.position.set(mx - 0.1, -0.5, s * mz); g.add(m);
    }
  }
  // engines + tail fins
  for (const s of [-1, 1]) {
    const e = K.engine({ r: 0.48, len: 2.4, bands: 2, glowSize: 3.6 }); e.position.set(3.95, 0.0, s * 0.52); g.add(e);
    const f = K.fin([[0, 0], [1.6, 0], [1.75, 1.3], [1.3, 1.35]], 0.1, K.hull); f.position.set(1.8, 0.45, s * 0.62); f.rotation.x = -s * 0.32; g.add(f);
    g.add(K.box(0.5, 0.06, 0.12, K.trim, 3.3, 1.65, s * 1.05));
  }
  // decals
  g.add(K.number('07', 0.5, 0.3, 2.6, 1.15, 1.05, 0));
  g.add(K.emblem(0.7, 1.9, 0.02, 2.6)); g.children.at(-1).rotation.x = -Math.PI / 2;
  g.add(K.stripe(0.08, 0.6, -2.4, 0.15, 0.6, 0));
  K.sideGreeble(g, secs, -2.5, 2.8, 1, 14, 0.4);
  return g;
}

export function interceptor(K) {
  const g = new THREE.Group();
  const secs = [
    { x: -6.2, w: 0.1, h: 0.1, y: 0 }, { x: -4.6, w: 0.5, h: 0.45, y: 0.02 }, { x: -2.6, w: 0.95, h: 0.82, y: 0.08 },
    { x: -0.5, w: 1.3, h: 1.05, y: 0.1 }, { x: 2.4, w: 1.7, h: 1.3, y: 0.1 }, { x: 4.2, w: 1.7, h: 1.3, y: 0.1 }, { x: 4.5, w: 1.5, h: 1.1, y: 0.1 },
  ];
  g.add(K.loft(secs, K.hull));
  g.add(K.box(2.2, 0.04, 0.42, K.trim, -4.5, 0.25, 0)); g.children.at(-1).rotation.z = 0.08;
  // probe + sensor
  g.add(K.cyl(0.03, 0.03, 1.2, K.dark, 6, -6.7, 0, 0, 'x'));
  g.add(K.light(K.beacon, 0.05, -7.3, 0, 0));
  // canopy
  const can = K.loft([{ x: -3.3, w: 0.15, h: 0.1, cT: 0.6 }, { x: -2.6, w: 0.6, h: 0.42, cT: 0.6 }, { x: -1.6, w: 0.68, h: 0.48, cT: 0.6 }, { x: -0.9, w: 0.4, h: 0.2, cT: 0.6 }], K.glass);
  can.position.y = 0.55; g.add(can);
  for (const x of [-2.6, -2.1, -1.6]) g.add(K.box(0.05, 0.05, 0.72, K.trim, x, 0.78, 0));
  g.add(K.box(2.4, 0.05, 0.05, K.trim, -2.05, 0.8, 0));
  // dorsal spine
  const sp = K.loft([{ x: -1.0, w: 0.3, h: 0.2, cT: 0.5 }, { x: 0.2, w: 0.7, h: 0.4, cT: 0.5 }, { x: 4.2, w: 0.8, h: 0.45, cT: 0.5 }], K.hull2);
  sp.position.y = 0.82; g.add(sp);
  K.greeble(g, 0.5, 3.8, -0.3, 0.3, 1.05, 10, 0.35);
  // delta wings
  for (const s of [-1, 1]) {
    const w = K.plate([[-1.2, 0], [4.0, 0], [4.0, 3.4], [3.0, 3.6]], 0.13, K.hull);
    w.scale.z = s; w.position.set(0, -0.05, s * 0.8); g.add(w);
    g.add(K.beam([-1.2, 0.02, s * 0.8], [3.0, 0.02, s * 4.4], 0.11, K.trim));
    g.add(K.box(1.6, 0.03, 0.8, K.hull2, 2.9, 0.06, s * 2.2));
    g.add(K.stripe(1.2, 0.06, 3.0, 0.08, s * 3.4)); g.children.at(-1).rotation.x = -Math.PI / 2;
    // wingtip fin
    const f = K.fin([[0, 0], [1.2, 0], [1.25, 0.7], [0.9, 0.75]], 0.08, K.hull2); f.position.set(2.9, 0.05, s * 4.3); g.add(f);
    g.add(K.light(s > 0 ? K.navG : K.navR, 0.07, 4.0, 0.08, s * 4.45));
    // canard
    const c = K.plate([[-0.3, 0], [0.5, 0], [0.5, 0.6], [0.2, 0.7]], 0.07, K.hull2); c.scale.z = s; c.position.set(-3.0, 0.15, s * 0.42); g.add(c);
    // coil railgun under wing root
    const rz = s * 1.55, ry = -0.38;
    g.add(K.box(2.6, 0.3, 0.42, K.dark, 1.6, ry, rz));
    for (const dy of [-0.08, 0.08]) g.add(K.box(4.6, 0.07, 0.08, K.dark, -1.4, ry + dy, rz));
    for (let i = 0; i < 7; i++) g.add(K.box(0.12, 0.34, 0.3, i % 2 ? K.trim : K.hull2, -3.3 + i * 0.55, ry, rz));
    g.add(K.box(0.15, 0.32, 0.3, K.glowSoft, -3.7, ry, rz));
    // side booster engine
    const e = K.engine({ r: 0.36, len: 1.8, bands: 2, glowSize: 3.4 }); e.position.set(4.4, -0.05, s * 1.5); g.add(e);
    // drop tank
    const t = K.missile(1.9, 0.2, K.hull2, K.hull); t.position.set(1.4, -0.48, s * 2.7); g.add(t);
    g.add(K.box(0.6, 0.25, 0.05, K.dark, 1.4, -0.24, s * 2.7));
  }
  // main engine
  const e = K.engine({ r: 0.74, len: 2.6, bands: 3, glowSize: 3.6 }); e.position.set(5.0, 0.1, 0); g.add(e);
  // tail fin
  const f = K.fin([[0, 0], [2.0, 0], [2.3, 1.4], [1.8, 1.45]], 0.1, K.hull); f.position.set(2.0, 1.0, 0); g.add(f);
  g.add(K.box(0.6, 0.06, 0.14, K.trim, 3.95, 2.42, 0));
  g.add(K.light(K.navR, 0.06, 4.3, 2.43, 0));
  g.add(K.number('21', 0.6, 0.35, 3.1, 1.7, 0.07));
  g.add(K.emblem(0.55, -0.6, 0.35, 0.68));
  g.add(K.stripe(0.08, 0.5, -3.6, 0.1, 0.31));
  K.sideGreeble(g, secs, -3.5, 3.8, 1, 16, 0.4);
  return g;
}

// common hull dressing: windows rows, pipes, greebles, decals on +z side and a few on -z
function dress(K, g, secs, x0, x1, { rows = 2, num = '', pipes = true, gs = 0.6, nG = 30 } = {}) {
  for (const s of [-1, 1]) {
    for (let r = 0; r < rows; r++) {
      let x = x0;
      while (x < x1 - 0.6) {
        const l = Math.min(x1 - x, rr(1.2, 3.2)); const xm = x + l / 2, a = K.at(secs, xm);
        const y = a.sideBot + (a.sideTop - a.sideBot) * (0.55 + r * 0.25 - (rows > 2 ? 0.2 : 0));
        if (rand() < 0.8) g.add(K.windows(l * 0.85, 0.16 * gs * 2, xm, y, s * a.side, s));
        x += l + rr(0.3, 1.0);
      }
    }
    if (pipes) K.pipeRun(g, secs, x0 + 0.5, x1 - 0.5, 0.15, s, 0.05 * gs * 2);
    K.sideGreeble(g, secs, x0, x1, s, nG, gs);
  }
}

export function corvette(K) {
  const g = new THREE.Group();
  // chunky wedge: low blunt nose rising to a fat body
  const secs = [
    { x: -8.2, w: 2.2, h: 0.7, y: -0.35, cT: 0.3 }, { x: -6.2, w: 3.9, h: 1.7, y: -0.05, cT: 0.3 }, { x: -3.5, w: 4.8, h: 2.5, y: 0.2 },
    { x: 3.5, w: 5.0, h: 2.8, y: 0.3 }, { x: 7.0, w: 4.8, h: 2.7, y: 0.3 }, { x: 7.6, w: 4.2, h: 2.3, y: 0.3 },
  ];
  g.add(K.loft(secs, K.hull));
  // armour belt (darker, lower half) + trim line
  const belt = K.loft(secs.map(s => ({ x: s.x, w: s.w + 0.14, h: s.h * 0.42, y: (s.y || 0) - s.h * 0.3, cT: 0.1, cB: 0.5 })), K.hull2); g.add(belt);
  for (const s of [-1, 1]) g.add(K.loft([{ x: -6.2, w: 0.08, h: 0.08 }, { x: 7.4, w: 0.08, h: 0.08 }], K.trim)).children.at(-1).position.set(0, 0.06, s * 2.48);
  // bow plate + ram
  g.add(K.box(2.2, 0.12, 2.6, K.trim, -6.9, 0.38, 0)); g.children.at(-1).rotation.z = -0.32;
  // sponson nacelles
  for (const s of [-1, 1]) {
    const ns = [{ x: -1.5, w: 0.6, h: 0.6 }, { x: 0.5, w: 1.5, h: 1.5 }, { x: 6.8, w: 1.6, h: 1.6 }];
    const n = K.loft(ns, K.hull2); n.position.set(0, -0.1, s * 3.35); g.add(n);
    g.add(K.box(3.5, 0.3, 1.0, K.dark, 3.5, -0.1, s * 2.7));
    const e = K.engine({ r: 0.72, len: 2.2, bands: 2, housing: true }); e.position.set(7.9, -0.1, s * 3.35); g.add(e);
    g.add(K.pdGun(0.5, s * 1.2)); g.children.at(-1).position.set(2.5, 0.68, s * 3.35);
    g.add(K.windows(3.5, 0.18, 4.0, -0.05, s * 4.13, s));
    g.add(K.light(s > 0 ? K.navG : K.navR, 0.1, -1.6, -0.1, s * 3.35));
  }
  // centre engine block
  const e = K.engine({ r: 1.0, len: 2.6, bands: 3 }); e.position.set(8.6, 0.45, 0); g.add(e);
  const e2 = K.engine({ r: 0.55, len: 1.6, bands: 1, glowSize: 3 }); e2.position.set(8.3, 1.45, 1.2); g.add(e2);
  const e3 = K.engine({ r: 0.55, len: 1.6, bands: 1, glowSize: 3 }); e3.position.set(8.3, 1.45, -1.2); g.add(e3);
  // deck
  const top = K.at(secs, 0).top;
  g.add(K.box(9.5, 0.12, 2.9, K.dark, 1.5, top + 0.02, 0));
  // main twin turret forward on a barbette
  g.add(K.cyl(1.05, 1.2, 0.45, K.hull2, 24, -4.2, K.at(secs, -4.2).top + 0.1, 0));
  const t1 = K.turret({ r: 0.95, barrels: 2, blen: 3.3, yaw: 0.55 }); t1.position.set(-4.2, K.at(secs, -4.2).top + 0.3, 0); g.add(t1);
  // aft single turret
  const t2 = K.turret({ r: 0.7, barrels: 2, blen: 2.2, yaw: 1.2 }); t2.position.set(5.3, top + 0.05, 0); g.add(t2);
  // missile box
  for (let i = 0; i < 2; i++) for (let j = 0; j < 3; j++) {
    g.add(K.box(0.6, 0.14, 0.6, K.dark, -1.9 + j * 0.7, top + 0.1, -0.4 + i * 0.75));
    g.add(K.box(0.42, 0.03, 0.42, j === 1 && i === 0 ? K.hazard : K.trim, -1.9 + j * 0.7, top + 0.18, -0.4 + i * 0.75));
  }
  // compact bridge
  const br = K.bridge({ len: 3.0, wid: 2.4, levels: 2, lh: 0.6, step: 0.3, mast: 2.0 }); br.position.set(1.8, top + 0.05, 0); g.add(br);
  K.greeble(g, -3.0, 4.5, -2.0, 2.0, top + 0.05, 26, 0.6);
  dress(K, g, secs, -5.8, 7.2, { rows: 2, gs: 0.55, nG: 30 });
  g.add(K.number('C-12', 1.6, 0.8, -3.0, K.at(secs, -3).y + 0.35, K.at(secs, -3).side + 0.03, 0));
  g.add(K.emblem(1.1, 5.5, 0.6, K.at(secs, 5.5).side + 0.03));
  g.add(K.stripe(2.0, 0.18, 0.2, K.at(secs, 0.2).sideTop - 0.12, K.at(secs, 0.2).side + 0.04));
  return g;
}

export function frigate(K) {
  const g = new THREE.Group();
  // long: broad flared bow module, slim waist, tall aft engineering block
  const secs = [
    { x: -11.5, w: 1.2, h: 0.8, y: -0.25, cT: 0.2 }, { x: -9.6, w: 3.6, h: 1.6, y: 0, cT: 0.2 }, { x: -5.6, w: 4.2, h: 2.0, y: 0.1, cT: 0.25 },
    { x: -4.4, w: 2.8, h: 2.0, y: 0.1 }, { x: 2.8, w: 2.8, h: 2.0, y: 0.1 }, { x: 4.4, w: 4.6, h: 3.3, y: 0.5, cT: 0.25 },
    { x: 10.2, w: 4.6, h: 3.3, y: 0.5, cT: 0.25 }, { x: 11.0, w: 4.0, h: 2.9, y: 0.5, cT: 0.25 },
  ];
  g.add(K.loft(secs, K.hull));
  // chine flares on bow
  for (const s of [-1, 1]) {
    const c = K.plate([[-11.4, 0], [-5.4, 0], [-5.4, 0.6], [-9.6, 0.5]], 0.12, K.trim); c.scale.z = s; c.position.set(0, -0.3, s * 1.9); g.add(c);
    const c2 = K.plate([[4.6, 0], [10.6, 0], [10.6, 0.5], [5.4, 0.5]], 0.12, K.trim); c2.scale.z = s; c2.position.set(0, -0.2, s * 2.3); g.add(c2);
  }
  // waist spine truss + pipes
  for (const s of [-1, 1]) {
    for (let i = 0; i < 4; i++) g.add(K.box(0.3, 1.4, 0.3, K.dark, -3.6 + i * 2.0, 0.1, s * 1.5));
    g.add(K.cyl(0.14, 0.14, 7.2, K.pipe, 10, -0.8, 0.55, s * 1.62, 'x'));
    g.add(K.cyl(0.1, 0.1, 7.2, K.pipe, 10, -0.8, -0.25, s * 1.6, 'x'));
    // docking port / cargo hatch
    g.add(K.box(1.4, 1.0, 0.1, K.dark, 0.6, 0.1, s * 1.42)); g.add(K.box(1.5, 0.08, 0.14, K.hazard, 0.6, 0.65, s * 1.44));
    // radiator fins on aft block
    for (let i = 0; i < 5; i++) g.add(K.box(0.08, 0.9, 1.1, K.dark, 6.2 + i * 0.35, 1.4, s * 2.8));
    g.add(K.box(1.9, 0.12, 1.2, K.trim, 6.9, 1.9, s * 2.8));
  }
  const bowTop = K.at(secs, -8).top, waistTop = K.at(secs, 0).top, aftTop = K.at(secs, 7).top;
  // VLS missile cells on waist
  g.add(K.box(6.2, 0.3, 2.2, K.hull2, -0.8, waistTop + 0.12, 0));
  for (let i = 0; i < 6; i++) for (let j = 0; j < 2; j++) {
    g.add(K.box(0.7, 0.06, 0.7, (i + j) % 3 === 0 ? K.hazard : K.dark, -3.3 + i * 1.0, waistTop + 0.3, -0.45 + j * 0.9));
    g.add(K.box(0.5, 0.03, 0.06, K.trim, -3.3 + i * 1.0, waistTop + 0.34, -0.45 + j * 0.9));
  }
  // forward guns: superfiring pair
  const t1 = K.turret({ r: 0.75, barrels: 3, blen: 2.6, yaw: 0.45 }); t1.position.set(-9.0, bowTop, 0); g.add(t1);
  g.add(K.cyl(0.9, 1.1, 0.7, K.hull2, 24, -6.6, bowTop + 0.35, 0));
  const t2 = K.turret({ r: 0.85, barrels: 2, blen: 3.0, yaw: 0.65 }); t2.position.set(-6.6, bowTop + 0.7, 0); g.add(t2);
  // aft turret + bridge
  const br = K.bridge({ len: 3.6, wid: 3.2, levels: 3, lh: 0.62, step: 0.3, mast: 2.6 }); br.position.set(6.0, aftTop, 0); g.add(br);
  const t3 = K.turret({ r: 0.8, barrels: 2, blen: 2.6, yaw: 1.25 }); t3.position.set(9.4, aftTop, 0); g.add(t3);
  g.add(K.pdGun(0.45, 1.0)); g.children.at(-1).position.set(4.8, aftTop, 1.8);
  g.add(K.pdGun(0.45, -1.0)); g.children.at(-1).position.set(4.8, aftTop, -1.8);
  g.add(K.pdGun(0.4, 1.2)); g.children.at(-1).position.set(-4.8, bowTop + 0.05, 1.6);
  K.greeble(g, -10.6, -5.0, -1.5, 1.5, bowTop, 14, 0.5);
  K.greeble(g, 7.6, 10.6, -1.8, 1.8, aftTop, 16, 0.6);
  // engines: two large + one upper
  for (const s of [-1, 1]) { const e = K.engine({ r: 0.95, len: 2.4, bands: 3 }); e.position.set(11.8, 0.0, s * 1.2); g.add(e); }
  const e = K.engine({ r: 0.7, len: 2.0, bands: 2 }); e.position.set(11.6, 1.45, 0); g.add(e);
  dress(K, g, secs, -10.5, -5.8, { rows: 1, gs: 0.5, nG: 10, pipes: false });
  dress(K, g, secs, 4.6, 10.6, { rows: 3, gs: 0.6, nG: 18 });
  g.add(K.number('F-31', 2.0, 0.9, -7.7, K.at(secs, -7.7).y - 0.1, K.at(secs, -7.7).side + 0.04, 0));
  g.add(K.emblem(1.2, 8.8, 0.3, K.at(secs, 8.8).side + 0.04));
  return g;
}

export function destroyer(K) {
  const g = new THREE.Group();
  // long low dagger with a ram bow and broad gun sponsons along both flanks
  const secs = [
    { x: -15.5, w: 0.3, h: 0.4, y: -0.2, cT: 0.2 }, { x: -12, w: 2.4, h: 1.4, y: 0, cT: 0.25 }, { x: -6, w: 3.4, h: 1.9, y: 0.1 },
    { x: 6, w: 3.8, h: 2.3, y: 0.2 }, { x: 13.2, w: 3.6, h: 2.3, y: 0.2 }, { x: 14, w: 3.2, h: 1.9, y: 0.2 },
  ];
  g.add(K.loft(secs, K.hull));
  // dorsal raised deck
  const dk = K.loft([{ x: -9, w: 0.8, h: 0.4, cT: 0.5 }, { x: -6, w: 2.2, h: 0.5, cT: 0.5 }, { x: 12.5, w: 2.4, h: 0.5, cT: 0.5 }], K.hull2);
  dk.position.y = K.at(secs, 0).top + 0.15; g.add(dk);
  // ventral keel fin
  const kf = K.fin([[-12, 0], [10, 0], [8, -1.0], [-6, -1.1]], 0.3, K.hull2); kf.position.y = K.at(secs, 0).bot + 0.15; g.add(kf);
  const topY = K.at(secs, 0).top + 0.4;
  // sponsons with rows of small turrets
  for (const s of [-1, 1]) {
    const ss = [{ x: -9.0, w: 0.2, h: 0.3, cT: 0.3 }, { x: -6.5, w: 1.5, h: 0.95, cT: 0.3 }, { x: 10.5, w: 1.6, h: 1.0, cT: 0.3 }, { x: 11.3, w: 1.0, h: 0.6, cT: 0.3 }];
    const sp = K.loft(ss, K.hull2); sp.position.set(0, 0.15, s * 2.45); g.add(sp);
    g.add(K.box(16.5, 0.08, 0.1, K.trim, 2.0, 0.66, s * 3.22));
    for (let i = 0; i < 6; i++) {
      const x = -5.6 + i * 2.75;
      g.add(K.cyl(0.55, 0.62, 0.25, K.dark, 18, x, 0.72, s * 2.45));
      const t = K.turret({ r: 0.48, barrels: 2, blen: 1.65, br: 0.07, yaw: s * (0.9 + (i % 2) * 0.35) }); t.position.set(x, 0.84, s * 2.45); g.add(t);
    }
    g.add(K.windows(14, 0.16, 2.0, 0.15, s * 3.25, s));
    for (let i = 0; i < 6; i++) g.add(K.box(0.5, 0.3, 0.08, K.dark, -4.2 + i * 2.75, -0.1, s * 3.24));
    const e = K.engine({ r: 0.45, len: 1.2, bands: 1, glowSize: 3 }); e.position.set(11.9, 0.15, s * 2.45); g.add(e);
    g.add(K.light(s > 0 ? K.navG : K.navR, 0.1, -8.9, 0.15, s * 2.45));
  }
  // centreline main guns
  const t1 = K.turret({ r: 0.85, barrels: 2, blen: 2.8, yaw: 0.35 }); t1.position.set(-10.2, K.at(secs, -10.2).top, 0); g.add(t1);
  g.add(K.cyl(0.85, 1.0, 0.55, K.hull2, 22, -7.7, K.at(secs, -7.7).top + 0.25, 0));
  const t2 = K.turret({ r: 0.9, barrels: 2, blen: 3.0, yaw: 0.5 }); t2.position.set(-7.7, K.at(secs, -7.7).top + 0.5, 0); g.add(t2);
  const t3 = K.turret({ r: 0.85, barrels: 2, blen: 2.6, yaw: 1.3 }); t3.position.set(11.0, topY, 0); g.add(t3);
  // tall bridge
  const br = K.bridge({ len: 3.6, wid: 2.4, levels: 4, lh: 0.6, step: 0.25, mast: 3.0 }); br.position.set(6.0, topY, 0); g.add(br);
  // PD guns along deck
  for (const [x, z] of [[-2.5, 0.8], [1.5, -0.8], [3.8, 0.9], [8.8, -0.9]]) { g.add(K.pdGun(0.4, 1.0)); g.children.at(-1).position.set(x, topY, z); }
  K.greeble(g, -5.5, 4.0, -0.9, 0.9, topY, 30, 0.5);
  K.greeble(g, 8.0, 10.0, -1.0, 1.0, topY, 8, 0.5);
  // engines 2x2
  for (const s of [-1, 1]) for (const yy of [-0.35, 0.85]) { const e = K.engine({ r: 0.62, len: 2.2, bands: 2 }); e.position.set(14.6, yy, s * 0.82); g.add(e); }
  dress(K, g, secs, -11, 13, { rows: 1, gs: 0.5, nG: 30 });
  g.add(K.number('D-47', 1.8, 0.75, -11.0, K.at(secs, -11).y + 0.1, K.at(secs, -11).side + 0.04, 0));
  g.add(K.emblem(1.0, 12.6, 0.5, K.at(secs, 12.6).side + 0.04));
  for (const x of [-12.6, -12.2]) g.add(K.stripe(0.18, 0.8, x, 0, K.at(secs, x).side + 0.04));
  return g;
}

export function torpedoBoat(K) {
  const g = new THREE.Group();
  const secs = [
    { x: -7.8, w: 0.5, h: 0.45, y: -0.1, cT: 0.3 }, { x: -5.5, w: 2.0, h: 1.25, y: 0 }, { x: 3.0, w: 2.5, h: 1.55, y: 0.1 }, { x: 6.8, w: 2.5, h: 1.55, y: 0.1 }, { x: 7.3, w: 2.1, h: 1.2, y: 0.1 },
  ];
  g.add(K.loft(secs, K.hull));
  const top = K.at(secs, 0).top;
  g.add(K.box(11, 0.1, 1.0, K.hull2, 0.5, top + 0.02, 0));
  // outrigger torpedo racks: frame + cradles + exposed torpedoes
  for (const s of [-1, 1]) {
    const zc = s * 2.75;
    for (const zz of [zc - 0.55, zc + 0.55]) for (const yy of [-0.3, 0.55]) g.add(K.box(10.6, 0.12, 0.12, K.dark, 0.2, yy, zz));
    for (let i = 0; i < 5; i++) {
      const x = -4.6 + i * 2.25;
      g.add(K.box(0.18, 1.0, 1.3, K.dark, x, 0.12, zc));
      g.add(K.box(0.2, 0.12, 1.4, K.trim, x, 0.62, zc));
      g.add(K.beam([x, 0.3, s * 1.1], [x, 0.3, zc - s * 0.6], 0.14, K.dark));
      g.add(K.beam([x, -0.4, s * 1.0], [x + 0.6, 0.3, zc - s * 0.55], 0.08, K.dark));
    }
    // two torpedoes per rack, side by side, plus empty saddle
    for (const [dz, dx] of [[-0.3, 0], [0.3, 0.5]]) {
      const t = K.missile(8.2, 0.32, K.hull2, K.trim); t.position.set(-0.1 + dx, 0.95, zc + dz); g.add(t);
      g.add(K.cyl(0.34, 0.34, 0.06, K.trim, 14, -1.5 + dx, 0.95, zc + dz, 'x'));
    }
    g.add(K.box(1.2, 0.08, 1.3, K.hazard, 4.6, 0.68, zc));
    // rack engine
    const e = K.engine({ r: 0.42, len: 1.2, bands: 1, glowSize: 3 }); e.position.set(6.2, -0.1, zc); g.add(e);
    g.add(K.light(s > 0 ? K.navG : K.navR, 0.09, -5.4, 0.62, zc + s * 0.55));
  }
  // trainable quad torpedo launchers on deck (swung out to fire broadside)
  for (const [x, yaw] of [[-3.6, 1.55], [-0.6, 1.4]]) {
    const L4 = new THREE.Group(); L4.position.set(x, top + 0.1, 0); L4.rotation.y = yaw; g.add(L4);
    L4.add(K.cyl(0.8, 0.9, 0.2, K.dark, 18, 0, 0.1, 0));
    L4.add(K.cyl(0.86, 0.86, 0.06, K.trim, 18, 0, 0.22, 0));
    for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
      const z = (i - 0.5) * 0.52, y = 0.5 + j * 0.5;
      L4.add(K.cyl(0.24, 0.24, 2.6, K.hull2, 16, 0.2, y, z, 'x'));
      L4.add(K.cyl(0.28, 0.28, 0.14, K.trim, 16, -1.1, y, z, 'x'));
      L4.add(K.cyl(0.18, 0.18, 0.02, K.black, 12, -1.18, y, z, 'x'));
      if (i === 0 && j === 1) { const w = K.cyl(0, 0.17, 0.3, K.trim, 12, -1.15, y, z, 'x'); w.rotation.z = Math.PI / 2; L4.add(w); }
      L4.add(K.cyl(0.26, 0.26, 0.08, K.dark, 16, 0.9, y, z, 'x'));
    }
    L4.add(K.box(1.2, 0.5, 0.25, K.dark, 0.6, 0.75, 0.6));
    L4.add(K.light(K.lamp, 0.06, 0.0, 0.8, 0.74));
  }
  // reload crane + a torpedo being lowered
  g.add(K.cyl(0.12, 0.15, 1.6, K.dark, 8, 1.9, top + 0.8, 0.0));
  g.add(K.beam([1.9, top + 1.6, 0], [1.9, top + 1.8, 1.8], 0.12, K.truss));
  g.add(K.cyl(0.02, 0.02, 0.6, K.dark, 4, 1.9, top + 1.45, 1.8));
  // bridge
  const br = K.bridge({ len: 2.6, wid: 1.9, levels: 2, lh: 0.55, step: 0.25, mast: 1.8 }); br.position.set(4.4, top + 0.05, 0); g.add(br);
  K.greeble(g, 2.4, 6.6, -0.8, 0.8, top + 0.05, 10, 0.45);
  // engines
  for (const s of [-1, 1]) { const e = K.engine({ r: 0.62, len: 2.0, bands: 2 }); e.position.set(7.9, 0.1, s * 0.62); g.add(e); }
  dress(K, g, secs, -5.2, 6.8, { rows: 1, gs: 0.45, nG: 16 });
  g.add(K.number('T-9', 1.3, 0.6, -4.0, K.at(secs, -4).y - 0.05, K.at(secs, -4).side + 0.04, 0));
  g.add(K.emblem(0.8, 5.6, 0.05, K.at(secs, 5.6).side + 0.04));
  return g;
}

export function tender(K) {
  const g = new THREE.Group();
  // forward workshop hull
  const fw = [{ x: -13, w: 2.2, h: 1.6, y: 0.2, cT: 0.3 }, { x: -11.5, w: 4.2, h: 3.2, y: 0.4 }, { x: -6, w: 4.6, h: 3.6, y: 0.5 }, { x: -5.2, w: 4.0, h: 3.0, y: 0.5 }];
  g.add(K.loft(fw, K.hull));
  dress(K, g, fw, -11.8, -5.6, { rows: 3, gs: 0.6, nG: 16 });
  g.add(K.windowsX(3.4, 0.22, -13, 0.6, 0, -1));
  // aft engineering hull
  const aw = [{ x: 5.5, w: 4.0, h: 3.0, y: 0.5 }, { x: 6.3, w: 4.6, h: 3.6, y: 0.5 }, { x: 11.6, w: 4.6, h: 3.6, y: 0.5 }, { x: 12.2, w: 4.0, h: 3.1, y: 0.5 }];
  g.add(K.loft(aw, K.hull));
  dress(K, g, aw, 6.4, 11.4, { rows: 2, gs: 0.6, nG: 16 });
  const Y = L.M.yellow();
  // solid keel tying the two hulls together, coolant tank slung under it
  const kl = [{ x: -5.8, w: 2.2, h: 1.9, y: -1.0, cT: 0.3 }, { x: 5.9, w: 2.2, h: 1.9, y: -1.0, cT: 0.3 }];
  g.add(K.loft(kl, K.hull2));
  K.sideGreeble(g, kl, -5.4, 5.6, 1, 14, 0.5);
  g.add(K.cyl(1.05, 1.05, 8.6, K.hull, 28, 0.2, -2.75, 0, 'x'));
  for (let i = 0; i < 6; i++) g.add(K.cyl(1.12, 1.12, 0.2, K.trim, 28, -3.8 + i * 1.6, -2.75, 0, 'x'));
  for (let i = 0; i < 5; i++) g.add(K.box(1.0, 0.22, 0.05, K.glowSoft, -3.0 + i * 1.6, -2.75, 1.07));
  for (const x of [-3.2, 3.6]) g.add(K.box(0.4, 0.6, 1.0, K.dark, x, -1.9, 0));
  for (const s of [-1, 1]) {
    // pipes along the keel
    for (const [py, pr] of [[-0.45, 0.1], [-0.8, 0.13], [-1.45, 0.09]]) g.add(K.cyl(pr, pr, 12.6, K.pipe, 10, 0.2, py, s * (1.12 + pr), 'x'));
    for (let i = 0; i < 7; i++) g.add(K.box(0.18, 1.3, 0.12, K.dark, -5.0 + i * 1.75, -0.95, s * 1.38));
    // walkway with railings
    g.add(K.box(11.4, 0.07, 0.8, K.dark, 0.2, -0.05, s * 1.6));
    for (let i = 0; i < 24; i++) g.add(K.box(0.03, 0.02, 0.76, K.black, -5.3 + i * 0.48, -0.005, s * 1.6));
    for (let i = 0; i <= 12; i++) g.add(K.box(0.04, 0.55, 0.04, Y, -5.4 + i * 0.95, 0.25, s * 1.98));
    g.add(K.box(11.5, 0.05, 0.05, Y, 0.2, 0.52, s * 1.98)); g.add(K.box(11.5, 0.04, 0.04, Y, 0.2, 0.3, s * 1.98));
    for (let i = 0; i < 5; i++) g.add(K.light(K.lamp, 0.05, -4.4 + i * 2.3, 0.0, s * 1.24));
  }
  // yellow lattice cradle on top of the keel
  for (const s of [-1, 1]) { const tb = L.trussBeam(10.6, 0.5, Y); tb.position.set(-5.1, 1.0, s * 1.55); g.add(tb); }
  for (const x of [-4.4, -0.1, 4.3]) for (const s of [-1, 1]) {
    const c = L.trussColumn(0.4, 1.1, Y); c.position.set(x, -0.05, s * 1.55); g.add(c);
  }
  // work deck on the cradle
  const dy = 1.56;
  g.add(K.box(10.6, 0.12, 3.5, K.dark, 0.2, dy, 0));
  for (const s of [-1, 1]) g.add(K.box(10.6, 0.06, 0.2, K.hazard, 0.2, dy + 0.08, s * 1.65));
  for (let i = 0; i < 20; i++) g.add(K.box(0.03, 0.02, 3.3, K.black, -4.8 + i * 0.52, dy + 0.065, 0));
  // the fighter under repair, on saddles
  const KF = kit(K.pn, 1.2); const f = fighter(KF); const fs = 0.92;
  f.scale.setScalar(fs); f.position.set(0.0, dy + 0.06 + 0.62 * fs, 0); f.rotation.y = 0.12; g.add(f);
  for (const x of [-1.6, 1.8]) g.add(K.box(0.5, 0.45, 1.6, K.hull2, x, dy + 0.28, 0));
  // removed wing panel on the deck + tool cart
  { const pnl = K.box(1.3, 0.05, 0.9, KF.hull, -3.8, dy + 0.2, -0.9); pnl.rotation.z = 0.25; g.add(pnl); }
  g.add(K.box(0.6, 0.4, 0.4, K.hull2, 3.9, dy + 0.26, -1.1)); g.add(K.box(0.6, 0.05, 0.4, K.trim, 3.9, dy + 0.48, -1.1));
  // work lights on posts + warm light over the fighter
  for (const [x, z] of [[-4.6, 1.5], [4.6, 1.5], [-4.6, -1.5], [4.6, -1.5]]) {
    g.add(K.cyl(0.05, 0.06, 2.2, K.dark, 6, x, dy + 1.1, z));
    const hd = K.box(0.35, 0.22, 0.3, K.dark, x - Math.sign(x) * 0.15, dy + 2.2, z); g.add(hd);
    g.add(K.box(0.04, 0.16, 0.24, K.lamp, x - Math.sign(x) * 0.34, dy + 2.18, z));
    g.add(K.glowSprite(0xffd090, 1.2, x - Math.sign(x) * 0.4, dy + 2.18, z, 0.7));
  }
  { const pl = new THREE.PointLight(0xffc888, 12, 10, 2); pl.position.set(0.5, dy + 4.0, 1.5); g.add(pl); }
  { const pl = new THREE.PointLight(0xffb070, 7, 7, 2); pl.position.set(-2.5, dy + 2.6, 2.5); g.add(pl); }
  // repair arms with weld sparks on the fighter
  const fy = dy + 0.06 + 0.62 * fs;
  for (const [bx, bz, t] of [[-1.8, 1.7, [-1.2, fy + 0.55, 0.45]], [2.6, 1.7, [3.0, fy + 0.35, 0.75]], [1.0, -1.7, [1.5, fy + 0.05, -2.2]], [0.6, 1.7, [1.3, fy - 0.05, 2.4]]]) {
    const b = [bx, dy + 0.1, bz], m = [(bx + t[0]) / 2, Math.max(fy + 1.4, t[1] + 0.9), (bz + t[2]) / 2];
    g.add(K.cyl(0.22, 0.26, 0.2, K.dark, 12, b[0], b[1] + 0.06, b[2]));
    g.add(K.rod(b, m, 0.1, Y)); g.add(K.sph(0.14, K.dark, ...m, 10, 8));
    g.add(K.rod(m, t, 0.07, Y));
    g.add(K.light(K.core, 0.07, ...t));
    g.add(K.glowSprite(0xfff2d0, 1.3, t[0], t[1], t[2], 0.95));
    g.add(K.glowSprite(0xffa040, 0.7, t[0], t[1], t[2], 0.8));
    for (let i = 0; i < 14; i++) { const a = rr(0, 6.28), r = rr(0.1, 0.6); g.add(K.light(K.lamp, rr(0.015, 0.03), t[0] + Math.cos(a) * r, t[1] - rr(0, 0.5), t[2] + Math.sin(a) * r)); }
  }
  // yellow lattice cranes on hull bases
  const fTop0 = K.at(fw, -6.6).top, aTop0 = K.at(aw, 7.0).top;
  for (const [x, y, dir, z] of [[-6.6, fTop0, 1, 1.0], [7.0, aTop0, -1, -1.0]]) {
    const c = new THREE.Group(); c.position.set(x, y, z); g.add(c);
    c.add(K.cyl(0.6, 0.7, 0.3, K.dark, 16, 0, 0.15, 0));
    c.add(K.cyl(0.66, 0.66, 0.08, K.trim, 16, 0, 0.32, 0));
    const col = L.trussColumn(0.55, 2.0, Y); col.position.y = 0.3; c.add(col);
    c.add(K.box(0.9, 0.55, 0.8, K.hull2, -dir * 0.1, 2.55, 0)); c.add(K.box(0.04, 0.3, 0.5, K.lamp, dir * 0.36, 2.6, 0));
    const jib = L.trussBeam(4.6, 0.42, Y); jib.position.set(0, 2.75, 0); jib.rotation.z = dir > 0 ? 0.14 : Math.PI - 0.14; jib.rotation.x = dir > 0 ? 0 : Math.PI; c.add(jib);
    const cw = K.box(0.8, 0.5, 0.6, K.dark, -dir * 0.9, 2.9, 0); c.add(cw);
    const tipX = dir * 4.4, tipY = 2.75 + Math.sin(0.14) * 4.4 + 0.2;
    c.add(K.light(K.navR, 0.07, tipX, tipY + 0.3, 0));
    const hookY = (dy + 2.0) - y;
    c.add(K.cyl(0.02, 0.02, tipY - hookY, K.dark, 4, dir * 4.0, (tipY + hookY) / 2, 0));
    c.add(K.box(0.25, 0.3, 0.2, Y, dir * 4.0, hookY, 0));
  }
  // hooked load on the aft crane: replacement engine
  { const e = KF.engine({ r: 0.38, len: 1.4, bands: 1, plume: false }); e.position.set(7.0 - 4.0 + 0.8, dy + 1.35, -1.0); g.add(e); }
  // spare-part crates on aft deck + forward deck
  const aTop = K.at(aw, 8).top, fTop = K.at(fw, -9).top;
  for (let i = 0; i < 6; i++) g.add(K.crate(0.8, 7.0 + (i % 3) * 0.95, aTop, -1.2 + Math.floor(i / 3) * 1.0));
  g.add(K.crate(0.8, 8.0, aTop + 0.64, -0.7));
  for (let i = 0; i < 4; i++) g.add(K.crate(0.7, -11.0 + i * 0.85, fTop, 1.1));
  // workshop gantry crane on forward deck

  K.greeble(g, -12, -6.5, -1.6, 0.4, fTop, 14, 0.55);
  // bridge aft
  const br = K.bridge({ len: 2.8, wid: 3.0, levels: 2, lh: 0.65, step: 0.3, mast: 2.4 }); br.position.set(10.2, aTop, 0); g.add(br);
  // fuel hose boom
  // engines
  for (const s of [-1, 1]) { const e = K.engine({ r: 1.05, len: 2.2, bands: 2 }); e.position.set(13.1, 0.5, s * 1.25); g.add(e); }
  // repair drones
  for (const [x, y, z] of [[-3.0, 5.2, 2.4], [5.0, 4.6, 2.6]]) {
    g.add(K.sph(0.28, K.hull, x, y, z, 12, 10)); g.add(K.cyl(0.32, 0.32, 0.06, K.trim, 14, x, y, z));
    g.add(K.light(K.beacon, 0.08, x, y - 0.25, z));
  }
  g.add(K.number('TN-4', 1.8, 0.8, -9.2, 0.0, K.at(fw, -9.2).side + 0.04, 0));
  g.add(K.emblem(1.3, 9.0, 0.0, K.at(aw, 9).side + 0.04));
  // repair-cross markings
  g.add(K.decal('cross', (c, W, H) => { c.fillStyle = K.P.decal2; c.fillRect(W * 0.38, H * 0.1, W * 0.24, H * 0.8); c.fillRect(W * 0.1, H * 0.38, W * 0.8, H * 0.24); }, 1.0, 1.0, -7.6, 0.6, K.at(fw, -7.6).side + 0.04, 0, 128, 128));
  return g;
}

export function survey(K) {
  const g = new THREE.Group();
  const secs = [
    { x: -6.2, w: 0.6, h: 0.6, y: 0.1, cT: 0.5, cB: 0.5 }, { x: -5, w: 1.6, h: 1.4, y: 0.1, cT: 0.5, cB: 0.5 }, { x: 3.5, w: 1.9, h: 1.7, y: 0.1, cT: 0.4, cB: 0.4 }, { x: 5.6, w: 1.9, h: 1.7, y: 0.1, cT: 0.4, cB: 0.4 }, { x: 6.0, w: 1.6, h: 1.4, y: 0.1 },
  ];
  g.add(K.loft(secs, K.hull));
  // sensor nose dome
  const dome = K.sph(0.55, K.glass, -6.2, 0.1, 0, 18, 14); dome.scale.set(1.2, 1, 1); g.add(dome);
  g.add(K.cyl(0.62, 0.62, 0.12, K.trim, 18, -6.0, 0.1, 0, 'x'));
  g.add(K.light(K.beacon, 0.1, -6.75, 0.1, 0));
  // brass bands
  for (const x of [-3.5, 0, 3.0]) { const a = K.at(secs, x); g.add(K.loft([{ x: x - 0.12, w: a.w + 0.1, h: a.h + 0.1, y: a.y, cT: 0.45, cB: 0.45 }, { x: x + 0.12, w: a.w + 0.1, h: a.h + 0.1, y: a.y, cT: 0.45, cB: 0.45 }], K.trim)); }
  const top = K.at(secs, 0).top;
  // big dish on a mast
  g.add(K.cyl(0.18, 0.25, 1.4, K.dark, 10, -0.6, top + 0.7, 0));
  g.add(K.dish(1.6, -0.6, top + 1.0, 0, 0.8, 0.7));
  // small dish + antenna cluster
  g.add(K.dish(0.7, 2.6, top, -0.4, 0.5, 2.2));
  g.add(K.antenna(1.4, 3.6, top, 0.4)); g.add(K.antenna(1.0, -2.6, top, -0.3));
  // sensor boom truss out to the side with probe pod
  const tb = L.trussBeam(5.0, 0.35, K.truss); tb.rotation.y = -Math.PI / 2 + 0.25; tb.position.set(1.2, 0.0, 0.8); g.add(tb);
  const tip = [1.2 + Math.sin(0.25) * 5.0, 0.2, 0.8 + Math.cos(0.25) * 5.0];
  g.add(K.sph(0.35, K.hull2, ...tip, 14, 10)); g.add(K.light(K.beacon, 0.12, tip[0] - 0.35, tip[1], tip[2]));
  g.add(K.cyl(0.02, 0.02, 1.2, K.dark, 4, tip[0], tip[1] + 0.6, tip[2]));
  // fold-out sensor panels
  for (const s of [-1]) {
    const p = K.box(2.4, 0.05, 1.4, K.hull2, 1.8, 0.2, s * 1.9); p.rotation.x = s * 0.15; g.add(p);
    for (let i = 0; i < 4; i++) g.add(K.box(0.05, 0.06, 1.4, K.trim, 0.8 + i * 0.66, 0.24, s * 1.9));
    g.add(K.box(0.6, 0.12, 0.3, K.dark, 1.8, 0.1, s * 1.05));
  }
  // camera / scanner pods under the hull
  for (const x of [-3.8, -1.5]) { g.add(K.sph(0.28, K.dark, x, K.at(secs, x).bot - 0.05, 0, 12, 8)); g.add(K.light(K.beacon, 0.08, x - 0.22, K.at(secs, x).bot - 0.1, 0)); }
  K.greeble(g, -4.5, 5.2, -0.5, 0.5, top, 14, 0.4);
  // engine
  const e = K.engine({ r: 0.72, len: 2.0, bands: 2 }); e.position.set(6.6, 0.1, 0); g.add(e);
  for (const s of [-1, 1]) { const e2 = K.engine({ r: 0.32, len: 1.2, bands: 1, glowSize: 3 }); e2.position.set(5.8, -0.4, s * 1.25); g.add(e2); g.add(K.box(1.2, 0.18, 0.5, K.dark, 5.0, -0.4, s * 1.0)); }
  dress(K, g, secs, -4.6, 5.4, { rows: 1, gs: 0.45, nG: 12, pipes: true });
  g.add(K.number('SV-2', 1.2, 0.5, -3.0, K.at(secs, -3).y - 0.15, K.at(secs, -3).side + 0.04, 0));
  g.add(K.emblem(0.75, 4.4, 0.05, K.at(secs, 4.4).side + 0.04));
  return g;
}

const BUILD = { fighter, interceptor, corvette, frigate, destroyer, torpedoBoat, tender, survey };

// ---------------- stage ----------------
export function shipScene(name, pn, { T = 2, dir = [0.85, 0.62, 1.0], margin = 0.94, extra = null, seed = 7, exposure = 0.72 } = {}) {
  L.seed(seed);
  const p = new URLSearchParams(location.search);
  const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
  const S = L.setup({ width: W, height: H, fov: 28, exposure, bloom: [0.45, 0.4, 0.9], bg: 0x06060a });
  const { scene, camera } = S;
  scene.environmentIntensity = 0.35;
  const K = kit(pn, T);
  const ship = BUILD[name](K);
  scene.add(ship);
  if (extra) extra(scene, K, ship);
  L.shadowAll(ship);
  ship.traverse(o => { if (o.isMesh && (o.material.transparent || o.material.emissiveIntensity > 1)) o.castShadow = false; });
  // bounds
  const box = new THREE.Box3();
  ship.traverse(o => { if (o.isMesh && !o.userData.noFit) { o.geometry.computeBoundingBox(); box.union(o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld)); } });
  scene.updateMatrixWorld(true);
  box.makeEmpty(); ship.traverse(o => { if (o.isMesh) { o.geometry.computeBoundingBox(); box.union(o.geometry.boundingBox.clone().applyMatrix4(o.matrixWorld)); } });
  const ctr = box.getCenter(new THREE.Vector3()), R = box.getSize(new THREE.Vector3()).length() / 2;
  // lights
  scene.add(new THREE.HemisphereLight(0xa8b4d0, 0x2a1e16, 0.7));
  const key = new THREE.DirectionalLight(pn === 'dom' ? 0xffe0d0 : 0xffe4c4, 1.45);
  key.position.copy(ctr).add(new THREE.Vector3(-0.35, 1, 0.75).multiplyScalar(R * 3)); key.target.position.copy(ctr);
  key.castShadow = true; key.shadow.mapSize.set(4096, 4096);
  const sc = key.shadow.camera; sc.left = sc.bottom = -R * 1.1; sc.right = sc.top = R * 1.1; sc.near = 0.1; sc.far = R * 6;
  key.shadow.bias = -0.0003; key.shadow.normalBias = 0.02;
  scene.add(key, key.target);
  const rim = new THREE.DirectionalLight(0x8aa0d8, 1.1); rim.position.copy(ctr).add(new THREE.Vector3(-1, 0.4, -0.9).multiplyScalar(R * 3)); scene.add(rim);
  const fill = new THREE.DirectionalLight(0xffc89a, 0.55); fill.position.copy(ctr).add(new THREE.Vector3(1, 0.2, 0.4).multiplyScalar(R * 3)); scene.add(fill);
  // stars
  {
    const n = 1800, pos = [], col = [];
    for (let i = 0; i < n; i++) {
      const v = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize().multiplyScalar(R * 40);
      pos.push(v.x, v.y, v.z); const b = rr(0.15, 0.6) * (rand() < 0.05 ? 1.6 : 1); const c = pick([[1, 0.9, 0.8], [0.8, 0.88, 1], [1, 1, 1]]);
      col.push(c[0] * b, c[1] * b, c[2] * b);
    }
    const gg = new THREE.BufferGeometry(); gg.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); gg.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    const st = new THREE.Points(gg, new THREE.PointsMaterial({ size: 1.6, sizeAttenuation: false, vertexColors: true, depthWrite: false }));
    scene.add(st);
  }
  // framing: fit projected vertices
  camera.far = R * 100; camera.near = R * 0.02; camera.updateProjectionMatrix();
  const pts = [];
  ship.traverse(o => { if (o.isMesh && !o.userData.noFit) { const pa = o.geometry.attributes.position; const step = Math.max(1, Math.floor(pa.count / 60)); for (let i = 0; i < pa.count; i += step) pts.push(new THREE.Vector3().fromBufferAttribute(pa, i).applyMatrix4(o.matrixWorld)); } });
  const D = new THREE.Vector3(...dir).normalize();
  let tgt = ctr.clone(), dist = R / Math.tan(THREE.MathUtils.degToRad(14)) * 1.0;
  for (let it = 0; it < 8; it++) {
    camera.position.copy(tgt).addScaledVector(D, dist); camera.lookAt(tgt); camera.updateMatrixWorld();
    let x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
    for (const q of pts) { const v = q.clone().project(camera); x0 = Math.min(x0, v.x); x1 = Math.max(x1, v.x); y0 = Math.min(y0, v.y); y1 = Math.max(y1, v.y); }
    const cx = (x0 + x1) / 2, cy = (y0 + y1) / 2;
    const right = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 0), up = new THREE.Vector3().setFromMatrixColumn(camera.matrixWorld, 1);
    const hh = dist * Math.tan(THREE.MathUtils.degToRad(14)), hw = hh * camera.aspect;
    tgt.addScaledVector(right, cx * hw).addScaledVector(up, cy * hh);
    const ext = Math.max((x1 - x0) / 2 / margin, (y1 - y0) / 2 / margin);
    dist *= 0.35 + 0.65 * ext;
  }
  camera.position.copy(tgt).addScaledVector(D, dist); camera.lookAt(tgt);
  // engine light spill
  ship.traverse(o => { if (o.isSprite && o.material.color.getHex() === K.P.glow && o.scale.x > 1.5) { const wp = o.getWorldPosition(new THREE.Vector3()); L.pointGlow(scene, wp.x + o.scale.x * 0.3, wp.y, wp.z, K.P.glow, 3, o.scale.x * 2); } });
  S.render();
  L.done();
}
