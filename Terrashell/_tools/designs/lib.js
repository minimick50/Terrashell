import * as THREE from 'three';
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';
import { OutputPass } from 'three/addons/postprocessing/OutputPass.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

export { THREE };

// ---------- seeded random ----------
let _seed = 12345;
export function seed(s) { _seed = s >>> 0; }
export function rand() {
  _seed = (_seed + 0x6D2B79F5) >>> 0;
  let t = _seed;
  t = Math.imul(t ^ (t >>> 15), t | 1);
  t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}
export const rr = (a, b) => a + (b - a) * rand();
export const pick = (arr) => arr[Math.floor(rand() * arr.length)];

// ---------- value noise ----------
function hash2(x, y) {
  let h = x * 374761393 + y * 668265263;
  h = (h ^ (h >>> 13)) * 1274126177;
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}
function vnoise(x, y) {
  const xi = Math.floor(x), yi = Math.floor(y);
  const xf = x - xi, yf = y - yi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
  const a = hash2(xi, yi), b = hash2(xi + 1, yi), c = hash2(xi, yi + 1), d = hash2(xi + 1, yi + 1);
  return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
}
export function fbm(x, y, oct = 5) {
  let s = 0, a = 0.5, f = 1;
  for (let i = 0; i < oct; i++) { s += a * vnoise(x * f, y * f); f *= 2; a *= 0.5; }
  return s;
}
export function noise3(x, y, z) {
  return (fbm(x + z * 1.7, y - z * 0.9, 4) + fbm(y + 3.1, z + 7.7, 4)) * 0.5;
}

// ---------- canvas textures ----------
const texCache = {};
function canvasTex(key, w, h, draw, repeat = [1, 1], srgb = true) {
  const k = key + repeat.join(',');
  if (texCache[k]) return texCache[k];
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  const g = c.getContext('2d');
  draw(g, w, h);
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.repeat.set(repeat[0], repeat[1]);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  t.anisotropy = 8;
  texCache[k] = t;
  return t;
}
function noiseFill(g, w, h, base, amt, scale = 0.05, oct = 5) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = fbm(x * scale, y * scale, oct) - 0.5;
    const i = (y * w + x) * 4;
    img.data[i] = Math.max(0, Math.min(255, base[0] + n * amt));
    img.data[i + 1] = Math.max(0, Math.min(255, base[1] + n * amt));
    img.data[i + 2] = Math.max(0, Math.min(255, base[2] + n * amt));
    img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
function grime(g, w, h, n, col, rmin, rmax) {
  for (let i = 0; i < n; i++) {
    const x = rand() * w, y = rand() * h, r = rr(rmin, rmax);
    const gr = g.createRadialGradient(x, y, 0, x, y, r);
    gr.addColorStop(0, col); gr.addColorStop(1, 'rgba(0,0,0,0)');
    g.fillStyle = gr; g.fillRect(x - r, y - r, r * 2, r * 2);
  }
}

export const tex = {
  rock: (rep = [2, 2]) => canvasTex('rock', 512, 512, (g, w, h) => {
    noiseFill(g, w, h, [112, 98, 88], 110, 0.018, 6);
    // broad strata bands with colour shifts
    for (let y = 0; y < h;) {
      const bh = rr(18, 60);
      g.fillStyle = `rgba(${pick(['70,50,36', '140,110,86', '96,86,80', '120,80,56'])},${rr(0.12, 0.3)})`;
      g.fillRect(0, y, w, bh);
      g.fillStyle = 'rgba(25,18,12,0.45)'; g.fillRect(0, y, w, rr(1, 3));
      y += bh;
    }
    // blocky fractures: short vertical joints + chipped highlights
    for (let i = 0; i < 160; i++) {
      const x = rand() * w, y = rand() * h, l = rr(8, 30);
      g.fillStyle = 'rgba(20,14,10,0.5)'; g.fillRect(x, y, rr(1, 2.5), l);
      g.fillStyle = 'rgba(220,190,160,0.18)'; g.fillRect(x + 2, y, rr(2, 6), l * 0.6);
    }
    grime(g, w, h, 40, 'rgba(0,0,0,0.2)', 10, 50);
    grime(g, w, h, 25, 'rgba(255,210,150,0.1)', 10, 40);
  }, rep),
  metal: (rep = [1, 1], tint = [70, 66, 62]) => canvasTex('metal' + tint, 256, 256, (g, w, h) => {
    noiseFill(g, w, h, tint, 40, 0.04, 4);
    g.strokeStyle = 'rgba(0,0,0,0.45)'; g.lineWidth = 2;
    for (let x = 0; x <= w; x += 64) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke(); }
    for (let y = 0; y <= h; y += 64) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
    g.fillStyle = 'rgba(210,200,180,0.35)';
    for (let x = 6; x < w; x += 64) for (let y = 6; y < h; y += 64) {
      for (const [dx, dy] of [[0, 0], [52, 0], [0, 52], [52, 52]]) { g.beginPath(); g.arc(x + dx, y + dy, 2, 0, 7); g.fill(); }
    }
    grime(g, w, h, 25, 'rgba(90,40,10,0.25)', 6, 26);
    grime(g, w, h, 15, 'rgba(0,0,0,0.3)', 10, 30);
  }, rep),
  rust: (rep = [1, 1]) => canvasTex('rust', 256, 256, (g, w, h) => {
    noiseFill(g, w, h, [128, 70, 38], 90, 0.05, 5);
    grime(g, w, h, 40, 'rgba(40,20,10,0.35)', 4, 20);
    grime(g, w, h, 20, 'rgba(200,120,60,0.25)', 4, 16);
  }, rep),
  brass: (rep = [1, 1]) => canvasTex('brass', 256, 256, (g, w, h) => {
    noiseFill(g, w, h, [190, 140, 70], 50, 0.03, 4);
    grime(g, w, h, 20, 'rgba(60,40,10,0.3)', 6, 24);
  }, rep),
  wood: (rep = [1, 1]) => canvasTex('wood', 256, 256, (g, w, h) => {
    noiseFill(g, w, h, [120, 82, 50], 50, 0.02, 3);
    for (let y = 0; y < h; y += 32) {
      g.fillStyle = 'rgba(30,18,8,0.6)'; g.fillRect(0, y, w, 2);
      for (let x = rand() * 60; x < w; x += rr(60, 140)) g.fillRect(x, y, 2, 32);
    }
    for (let i = 0; i < 300; i++) { g.fillStyle = `rgba(40,24,10,${rr(0.05, 0.2)})`; g.fillRect(rand() * w, rand() * h, rr(10, 60), 1); }
  }, rep),
  road: (rep = [1, 1]) => canvasTex('road', 512, 64, (g, w, h) => {
    noiseFill(g, w, h, [52, 50, 50], 30, 0.15, 3);
    g.fillStyle = 'rgba(230,200,120,0.9)';
    for (let x = 0; x < w; x += 64) g.fillRect(x + 10, h / 2 - 2, 32, 4);
    g.fillStyle = 'rgba(200,190,170,0.6)'; g.fillRect(0, 3, w, 2); g.fillRect(0, h - 5, w, 2);
    grime(g, w, h, 20, 'rgba(0,0,0,0.25)', 4, 14);
  }, rep),
  paving: (rep = [4, 4]) => canvasTex('paving', 256, 256, (g, w, h) => {
    noiseFill(g, w, h, [128, 108, 88], 40, 0.06, 4);
    g.strokeStyle = 'rgba(40,30,20,0.55)'; g.lineWidth = 2;
    for (let y = 0; y <= h; y += 32) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke(); }
    for (let y = 0; y < h; y += 32) for (let x = (y / 32) % 2 * 24; x <= w; x += 48) { g.beginPath(); g.moveTo(x, y); g.lineTo(x, y + 32); g.stroke(); }
    grime(g, w, h, 25, 'rgba(30,20,10,0.25)', 6, 30);
  }, rep),
  dirt: (rep = [3, 3]) => canvasTex('dirt', 256, 256, (g, w, h) => {
    noiseFill(g, w, h, [96, 72, 52], 70, 0.04, 6);
    for (let i = 0; i < 400; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '40,28,18' : '160,130,100'},${rr(0.2, 0.5)})`; g.fillRect(rand() * w, rand() * h, rr(1, 3), rr(1, 3)); }
  }, rep),
  windows: (cols, rows, wall = [86, 64, 46], litChance = 0.7, key = '') => canvasTex(`win${cols}x${rows}${wall}${litChance}${key}`, cols * 32, rows * 40, (g, w, h) => {
    noiseFill(g, w, h, wall, 40, 0.05, 4);
    for (let y = 0; y < h; y += 8) { g.fillStyle = 'rgba(0,0,0,0.08)'; g.fillRect(0, y, w, 1); }
    for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
      const x = c * 32 + 7, y = r * 40 + 9;
      g.fillStyle = 'rgba(20,12,6,1)'; g.fillRect(x - 2, y - 2, 22, 26);
      const lit = rand() < litChance;
      g.fillStyle = lit ? `rgb(255,${Math.floor(rr(170, 215))},${Math.floor(rr(90, 130))})` : 'rgb(28,26,30)';
      g.fillRect(x, y, 18, 22);
      g.fillStyle = 'rgba(30,18,8,0.9)'; g.fillRect(x + 8, y, 2, 22); g.fillRect(x, y + 10, 18, 2);
      g.fillStyle = 'rgba(150,120,90,0.8)'; g.fillRect(x - 3, y + 24, 24, 3);
    }
    grime(g, w, h, 10, 'rgba(0,0,0,0.25)', 6, 20);
  }),
  windowsEmissive: (cols, rows, litChance = 0.7, key = '') => canvasTex(`wine${cols}x${rows}${litChance}${key}`, cols * 32, rows * 40, (g, w, h) => {
    g.fillStyle = '#000'; g.fillRect(0, 0, w, h);
    // must match windows() random sequence: regenerate with same pattern
  }),
  glowRamp: () => canvasTex('glowramp', 64, 64, (g, w, h) => {
    const gr = g.createRadialGradient(32, 32, 0, 32, 32, 32);
    gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(0.4, 'rgba(255,255,255,0.35)'); gr.addColorStop(1, 'rgba(255,255,255,0)');
    g.fillStyle = gr; g.fillRect(0, 0, w, h);
  }),
  smoke: () => canvasTex('smoke', 128, 128, (g, w, h) => {
    const img = g.createImageData(w, h);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - 64) / 64, dy = (y - 64) / 64; const d = Math.sqrt(dx * dx + dy * dy);
      const n = fbm(x * 0.06, y * 0.06, 4);
      const a = Math.max(0, 1 - d) * (0.6 + n * 0.8);
      const i = (y * w + x) * 4; img.data[i] = img.data[i + 1] = img.data[i + 2] = 200; img.data[i + 3] = Math.min(255, a * 200);
    }
    g.putImageData(img, 0, 0);
  }),
};

// Building facade: color map + matching emissive map in one pass
export function facadeMaps(cols, rows, wall = [86, 64, 46], litChance = 0.7, key = '') {
  const k = `fac${cols}x${rows}${wall}${litChance}${key}`;
  if (texCache[k]) return texCache[k];
  const w = cols * 32, h = rows * 40;
  const c1 = document.createElement('canvas'); c1.width = w; c1.height = h;
  const c2 = document.createElement('canvas'); c2.width = w; c2.height = h;
  const g = c1.getContext('2d'), e = c2.getContext('2d');
  noiseFill(g, w, h, wall, 40, 0.05, 4);
  e.fillStyle = '#000'; e.fillRect(0, 0, w, h);
  for (let y = 0; y < h; y += 8) { g.fillStyle = 'rgba(0,0,0,0.08)'; g.fillRect(0, y, w, 1); }
  for (let r = 0; r < rows; r++) for (let cc = 0; cc < cols; cc++) {
    const x = cc * 32 + 7, y = r * 40 + 9;
    g.fillStyle = 'rgb(20,12,6)'; g.fillRect(x - 2, y - 2, 22, 26);
    const lit = rand() < litChance;
    const col = `rgb(255,${Math.floor(rr(165, 210))},${Math.floor(rr(85, 125))})`;
    g.fillStyle = lit ? col : 'rgb(28,26,30)'; g.fillRect(x, y, 18, 22);
    if (lit) { e.fillStyle = col; e.fillRect(x, y, 18, 22); }
    g.fillStyle = 'rgba(30,18,8,0.9)'; g.fillRect(x + 8, y, 2, 22); g.fillRect(x, y + 10, 18, 2);
    e.fillStyle = '#000'; e.fillRect(x + 8, y, 2, 22); e.fillRect(x, y + 10, 18, 2);
    g.fillStyle = 'rgba(150,120,90,0.8)'; g.fillRect(x - 3, y + 24, 24, 3);
  }
  grime(g, w, h, 10, 'rgba(0,0,0,0.25)', 6, 20);
  const t1 = new THREE.CanvasTexture(c1), t2 = new THREE.CanvasTexture(c2);
  t1.colorSpace = t2.colorSpace = THREE.SRGBColorSpace; t1.anisotropy = t2.anisotropy = 8;
  texCache[k] = { map: t1, emissiveMap: t2 };
  return texCache[k];
}

// ---------- materials ----------
const matCache = {};
export function mat(key, opts) {
  if (!matCache[key]) matCache[key] = new THREE.MeshStandardMaterial(opts);
  return matCache[key];
}
export const M = {
  rock: () => mat('rock', { map: tex.rock(), bumpMap: tex.rock(), bumpScale: 2.5, roughness: 0.95, color: 0xffffff }),
  rockDark: () => mat('rockDark', { map: tex.rock([3, 3]), bumpMap: tex.rock([3, 3]), bumpScale: 2.5, roughness: 0.95, color: 0x8a7a70 }),
  metal: () => mat('metal', { map: tex.metal(), bumpMap: tex.metal(), bumpScale: 0.6, roughness: 0.6, metalness: 0.5 }),
  darkMetal: () => mat('darkMetal', { map: tex.metal([1, 1], [46, 44, 44]), roughness: 0.55, metalness: 0.6 }),
  rust: () => mat('rust', { map: tex.rust(), bumpMap: tex.rust(), bumpScale: 0.8, roughness: 0.85, metalness: 0.3 }),
  brass: () => mat('brass', { map: tex.brass(), roughness: 0.35, metalness: 0.85 }),
  copper: () => mat('copper', { map: tex.brass(), color: 0xd08a60, roughness: 0.4, metalness: 0.8 }),
  wood: () => mat('wood', { map: tex.wood(), roughness: 0.85 }),
  road: () => mat('road', { map: tex.road([24, 1]), roughness: 0.9 }),
  paving: () => mat('paving', { map: tex.paving([10, 10]), bumpMap: tex.paving([10, 10]), bumpScale: 0.5, roughness: 0.9 }),
  dirt: () => mat('dirt', { map: tex.dirt([6, 6]), bumpMap: tex.dirt([6, 6]), bumpScale: 1.5, roughness: 1 }),
  yellow: () => mat('yellow', { map: tex.metal([1, 1], [200, 150, 40]), roughness: 0.55, metalness: 0.3 }),
  hazard: () => mat('hazard', { map: canvasTex('hazard', 128, 32, (g, w, h) => { g.fillStyle = '#d8a020'; g.fillRect(0, 0, w, h); g.fillStyle = '#222'; for (let x = -32; x < w; x += 24) { g.beginPath(); g.moveTo(x, h); g.lineTo(x + 12, h); g.lineTo(x + 28, 0); g.lineTo(x + 16, 0); g.fill(); } }), roughness: 0.6 }),
  lampGlow: (c = 0xffc070) => mat('lamp' + c, { color: c, emissive: c, emissiveIntensity: 3 }),
  black: () => mat('black', { color: 0x141210, roughness: 0.8 }),
  cloth: (c) => mat('cloth' + c, { color: c, roughness: 0.9 }),
  skin: (c) => mat('skin' + c, { color: c, roughness: 0.7 }),
};

// ---------- scene setup ----------
export function setup({ width = 1600, height = 1200, fov = 30, bg = 0x07070a, exposure = 1.0, bloom = [0.55, 0.5, 0.82] } = {}) {
  const renderer = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  renderer.setPixelRatio(1);
  renderer.setSize(width, height);
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = exposure;
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  document.body.appendChild(renderer.domElement);
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(bg);
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
  scene.environmentIntensity = 0.25;
  const camera = new THREE.PerspectiveCamera(fov, width / height, 0.1, 2000);
  const composer = new EffectComposer(renderer);
  composer.addPass(new RenderPass(scene, camera));
  const bp = new UnrealBloomPass(new THREE.Vector2(width, height), bloom[0], bloom[1], bloom[2]);
  composer.addPass(bp);
  composer.addPass(new OutputPass());
  window.__S = { scene, camera };
  if (window.__exportMode) return { renderer, scene, camera, composer, render: () => {} };
  return { renderer, scene, camera, composer, render: () => composer.render() };
}

export function lights(scene, { key = 2.2, warm = 0xffd9a8, fill = 0x6688cc, fillI = 0.35, amb = 0.12, size = 60 } = {}) {
  const amb_ = new THREE.HemisphereLight(0xa0b0d0, 0x302018, amb);
  scene.add(amb_);
  const d = new THREE.DirectionalLight(warm, key);
  d.position.set(-40, 70, 45);
  d.castShadow = true;
  d.shadow.mapSize.set(4096, 4096);
  d.shadow.camera.left = d.shadow.camera.bottom = -size;
  d.shadow.camera.right = d.shadow.camera.top = size;
  d.shadow.camera.near = 1; d.shadow.camera.far = 250;
  d.shadow.bias = -0.0004; d.shadow.normalBias = 0.03;
  scene.add(d);
  const f = new THREE.DirectionalLight(fill, fillI);
  f.position.set(50, 25, -40);
  scene.add(f);
  return d;
}

export function shadowAll(obj) {
  obj.traverse(o => { if (o.isMesh) { o.castShadow = true; o.receiveShadow = true; } });
  return obj;
}

// ---------- primitives ----------
export function box(w, h, d, m, x = 0, y = 0, z = 0) {
  const g = new THREE.BoxGeometry(w, h, d);
  const me = new THREE.Mesh(g, m); me.position.set(x, y, z); return me;
}
export function cyl(rt, rb, h, m, seg = 24, x = 0, y = 0, z = 0, open = false) {
  const me = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg, 1, open), m); me.position.set(x, y, z); return me;
}
export function beamBetween(a, b, r, m) {
  const dir = new THREE.Vector3().subVectors(b, a); const len = dir.length();
  const me = new THREE.Mesh(new THREE.BoxGeometry(r, len, r), m);
  me.position.copy(a).add(b).multiplyScalar(0.5);
  me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize());
  return me;
}

// lattice truss column (square section) from y=0 to h
export function trussColumn(w, h, m, step = null) {
  const g = new THREE.Group(); step = step || w * 1.2;
  const r = w * 0.09;
  const cs = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) => [a * w / 2, b * w / 2]);
  for (const [x, z] of cs) g.add(box(r, h, r, m, x, h / 2, z));
  for (let y = 0; y < h - 0.01; y += step) {
    const y2 = Math.min(h, y + step);
    for (let i = 0; i < 4; i++) {
      const [x1, z1] = cs[i], [x2, z2] = cs[(i + 1) % 4];
      g.add(beamBetween(new THREE.Vector3(x1, y, z1), new THREE.Vector3(x2, y2, z2), r * 0.6, m));
      g.add(beamBetween(new THREE.Vector3(x1, y2, z1), new THREE.Vector3(x2, y2, z2), r * 0.7, m));
    }
  }
  return g;
}
// horizontal truss along x from 0 to len (triangular-ish box)
export function trussBeam(len, w, m) {
  const g = new THREE.Group(); const r = w * 0.1; const step = w * 1.3;
  for (const [y, z] of [[0, -w / 2], [0, w / 2], [w, -w / 2], [w, w / 2]]) g.add(box(len, r, r, m, len / 2, y, z));
  for (let x = 0; x < len - 0.01; x += step) {
    const x2 = Math.min(len, x + step);
    for (const z of [-w / 2, w / 2]) g.add(beamBetween(new THREE.Vector3(x, 0, z), new THREE.Vector3(x2, w, z), r * 0.6, m));
    for (const y of [0, w]) g.add(beamBetween(new THREE.Vector3(x, y, -w / 2), new THREE.Vector3(x2, y, w / 2), r * 0.5, m));
    g.add(box(r * 0.6, w, r * 0.6, m, x, w / 2, -w / 2)); g.add(box(r * 0.6, w, r * 0.6, m, x, w / 2, w / 2));
  }
  return g;
}

// tower crane
export function towerCrane({ h = 14, jib = 12, counter = 4, rot = 0, hook = 6 } = {}) {
  const g = new THREE.Group();
  const y = M.yellow(), dm = M.darkMetal();
  g.add(box(2.2, 0.6, 2.2, M.darkMetal(), 0, 0.3, 0));
  const col = trussColumn(0.9, h, y); col.position.y = 0.6; g.add(col);
  const top = new THREE.Group(); top.position.y = h + 0.6; top.rotation.y = rot; g.add(top);
  top.add(box(1.3, 0.3, 1.3, dm, 0, 0.15, 0));
  const cab = box(0.9, 0.8, 0.9, y, 0.5, 0.75, 0.75); top.add(cab);
  const cw = box(0.5, 0.35, 0.55, M.lampGlow(0xffd090), 0.95, 0.85, 0.75); top.add(cw);
  const j = trussBeam(jib, 0.7, y); j.position.set(0, 0.6, 0); top.add(j);
  const c = trussBeam(counter, 0.7, y); c.rotation.y = Math.PI; c.position.set(0, 0.6, 0); top.add(c);
  top.add(box(1.6, 1.0, 1.1, M.metal(), -counter + 0.8, 0.4, 0));
  const peak = trussColumn(0.6, 2.4, y); peak.position.y = 0.3; top.add(peak);
  top.add(beamBetween(new THREE.Vector3(0, 2.7, 0), new THREE.Vector3(jib * 0.85, 1.3, 0), 0.06, dm));
  top.add(beamBetween(new THREE.Vector3(0, 2.7, 0), new THREE.Vector3(-counter + 0.5, 1.3, 0), 0.06, dm));
  // trolley + hook line
  const tx = jib * 0.6;
  top.add(box(0.7, 0.3, 0.8, dm, tx, 0.45, 0));
  top.add(cyl(0.03, 0.03, hook, dm, 6, tx, 0.45 - hook / 2, 0));
  top.add(box(0.3, 0.4, 0.3, y, tx, 0.45 - hook, 0));
  // warning lights
  top.add(cyl(0.12, 0.12, 0.12, M.lampGlow(0xff4020), 8, jib, 1.4, 0));
  top.add(cyl(0.12, 0.12, 0.12, M.lampGlow(0xff4020), 8, 0, 3.0, 0));
  return shadowAll(g);
}

// a building with window facade
export function building({ w = 3, h = 4, d = 3, wall = [86, 64, 46], lit = 0.7, roof = 'flat', key = '' } = {}) {
  const g = new THREE.Group();
  const colsW = Math.max(1, Math.round(w / 0.9)), colsD = Math.max(1, Math.round(d / 0.9)), rows = Math.max(1, Math.round(h / 1.1));
  const fw = facadeMaps(colsW, rows, wall, lit, key + 'w' + rand().toFixed(3));
  const fd = facadeMaps(colsD, rows, wall, lit, key + 'd' + rand().toFixed(3));
  const plain = mat('wall' + wall, { color: new THREE.Color(`rgb(${wall.join(',')})`), roughness: 0.9 });
  const mW = new THREE.MeshStandardMaterial({ map: fw.map, emissiveMap: fw.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.3, roughness: 0.85 });
  const mD = new THREE.MeshStandardMaterial({ map: fd.map, emissiveMap: fd.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.3, roughness: 0.85 });
  const b = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), [mD, mD, plain, plain, mW, mW]);
  b.position.y = h / 2; g.add(b);
  // cornice + roof details
  g.add(box(w + 0.2, 0.18, d + 0.2, M.darkMetal(), 0, h + 0.09, 0));
  g.add(box(w + 0.12, 0.25, d + 0.12, M.darkMetal(), 0, 0.125, 0));
  if (roof === 'pitched') {
    const rh = Math.min(1.4, d * 0.45);
    const sh = new THREE.Shape(); sh.moveTo(-d / 2 - 0.15, 0); sh.lineTo(d / 2 + 0.15, 0); sh.lineTo(0, rh); sh.closePath();
    const rg = new THREE.ExtrudeGeometry(sh, { depth: w + 0.3, bevelEnabled: false });
    rg.translate(0, 0, -(w + 0.3) / 2); rg.rotateY(Math.PI / 2);
    const roofM = mat('roofTile', { map: canvasTex('tiles', 128, 128, (g, W_, H_) => { noiseFill(g, W_, H_, [120, 62, 40], 50, 0.08, 3); g.fillStyle = 'rgba(30,14,8,0.6)'; for (let y = 0; y < H_; y += 12) g.fillRect(0, y, W_, 2); for (let y = 0; y < H_; y += 12) for (let x = (y / 12 % 2) * 8; x < W_; x += 16) g.fillRect(x, y, 2, 12); }, [2, 2]), roughness: 0.8 });
    const r = new THREE.Mesh(rg, roofM); r.position.y = h + 0.18; g.add(r);
    g.add(box(0.4, 0.9, 0.4, M.rust(), w / 4, h + rh * 0.6, 0));
  } else {
    for (let i = 0; i < 3; i++) {
      const t = rand();
      if (t < 0.35) g.add(cyl(0.35, 0.35, 0.8, M.rust(), 12, rr(-w / 3, w / 3), h + 0.55, rr(-d / 3, d / 3)));
      else if (t < 0.65) g.add(box(rr(0.5, 1), rr(0.3, 0.6), rr(0.5, 1), M.metal(), rr(-w / 3, w / 3), h + 0.35, rr(-d / 3, d / 3)));
      else g.add(cyl(0.12, 0.15, rr(1, 2.2), M.copper(), 8, rr(-w / 3, w / 3), h + 0.8, rr(-d / 3, d / 3)));
    }
    // aerial
    if (rand() < 0.5) { g.add(cyl(0.03, 0.03, 1.6, M.darkMetal(), 4, w / 2 - 0.3, h + 1, d / 2 - 0.3)); g.add(cyl(0.07, 0.07, 0.08, M.lampGlow(0xff5030), 6, w / 2 - 0.3, h + 1.8, d / 2 - 0.3)); }
  }
  // door
  const door = box(0.6, 0.9, 0.05, M.wood(), rr(-w / 4, w / 4), 0.45, d / 2 + 0.03); g.add(door);
  g.add(box(0.18, 0.12, 0.08, M.lampGlow(), door.position.x, 1.0, d / 2 + 0.06));
  return shadowAll(g);
}

// person (miniature figure with some shape)
const SKINS = [0xe0b090, 0xc08a60, 0x8a5a3a, 0x5a3a24, 0xf0c8a8];
const CLOTH = [0x7a3a26, 0x3a4a5a, 0x5a5a3a, 0x8a6a3a, 0x4a3a30, 0x2e3a2e, 0x6a2a2a, 0x9a8060];
export function person({ hat = null, hi = false } = {}) {
  const g = new THREE.Group();
  const cl = M.cloth(pick(CLOTH)), tr = M.cloth(pick([0x2a2a30, 0x3a3028, 0x404858])), sk = M.skin(pick(SKINS));
  const s = rr(0.9, 1.08);
  g.add(cyl(0.07, 0.06, 0.42, tr, 6, -0.075, 0.21, 0)); g.add(cyl(0.07, 0.06, 0.42, tr, 6, 0.075, 0.21, 0));
  g.add(box(0.16, 0.08, 0.2, M.black(), -0.075, 0.04, 0.03)); g.add(box(0.16, 0.08, 0.2, M.black(), 0.075, 0.04, 0.03));
  const torso = cyl(0.17, 0.14, 0.46, cl, 8, 0, 0.66, 0); torso.scale.z = 0.72; g.add(torso);
  if (hi) { const v = cyl(0.175, 0.145, 0.3, M.hazard(), 8, 0, 0.72, 0); v.scale.z = 0.74; g.add(v); }
  g.add(box(0.3, 0.05, 0.2, M.black(), 0, 0.46, 0));
  const armA = cyl(0.05, 0.045, 0.42, cl, 6, -0.21, 0.66, 0); armA.rotation.z = 0.12; g.add(armA);
  const armB = cyl(0.05, 0.045, 0.42, cl, 6, 0.21, 0.66, 0.02); armB.rotation.z = -0.12; armB.rotation.x = rr(-0.5, 0.3); g.add(armB);
  g.add(cyl(0.05, 0.05, 0.06, sk, 6, 0, 0.92, 0));
  const head = new THREE.Mesh(new THREE.SphereGeometry(0.1, 12, 10), sk); head.scale.set(0.9, 1.08, 0.95); head.position.y = 1.04; g.add(head);
  const h = hat || pick(['hard', 'cap', 'hair', 'hair', 'flat']);
  if (h === 'hard') { const hm = new THREE.Mesh(new THREE.SphereGeometry(0.115, 12, 6, 0, 7, 0, 1.6), M.yellow()); hm.position.y = 1.08; g.add(hm); g.add(cyl(0.14, 0.14, 0.015, M.yellow(), 12, 0, 1.08, 0)); }
  else if (h === 'cap') { const hm = new THREE.Mesh(new THREE.SphereGeometry(0.108, 10, 6, 0, 7, 0, 1.5), M.cloth(0x2a2a30)); hm.position.y = 1.07; g.add(hm); g.add(box(0.12, 0.015, 0.08, M.cloth(0x2a2a30), 0, 1.08, 0.1)); }
  else if (h === 'flat') { g.add(cyl(0.11, 0.12, 0.05, M.cloth(0x4a3a2a), 10, 0, 1.12, 0)); }
  else { const hm = new THREE.Mesh(new THREE.SphereGeometry(0.105, 10, 6, 0, 7, 0, 1.4), M.cloth(pick([0x2a1a10, 0x5a3a1a, 0x9a6a3a, 0x1a1a1a, 0x888078]))); hm.position.y = 1.06; hm.rotation.x = -0.25; g.add(hm); }
  g.scale.setScalar(s * 0.85);
  g.name = 'spot_folk'; return shadowAll(g);
}

// work mech (digger/lifter style)
export function mech({ tool = 'claw', tint = 0x3a3836 } = {}) {
  const g = new THREE.Group();
  const body = mat('mechbody' + tint, { map: tex.metal([1, 1], [64, 60, 56]), color: tint, roughness: 0.55, metalness: 0.5 });
  const cop = M.copper();
  for (const x of [-0.28, 0.28]) {
    g.add(box(0.28, 0.12, 0.42, M.darkMetal(), x, 0.06, 0.06));
    g.add(cyl(0.09, 0.11, 0.55, body, 8, x, 0.4, 0));
    g.add(box(0.2, 0.26, 0.22, cop, x, 0.72, 0));
  }
  g.add(box(0.8, 0.2, 0.5, M.darkMetal(), 0, 0.9, 0));
  const torso = box(0.86, 0.66, 0.66, body, 0, 1.32, 0); g.add(torso);
  g.add(box(0.5, 0.26, 0.05, M.lampGlow(0xffc880), 0, 1.42, 0.34));
  g.add(box(0.58, 0.34, 0.04, M.darkMetal(), 0, 1.42, 0.33));
  g.add(box(0.7, 0.12, 0.7, cop, 0, 1.7, 0));
  g.add(cyl(0.02, 0.02, 0.5, M.darkMetal(), 4, 0.3, 1.95, -0.2));
  g.add(cyl(0.05, 0.05, 0.05, M.lampGlow(0xff9040), 6, 0.3, 2.2, -0.2));
  for (const s of [-1, 1]) {
    const sh = new THREE.Mesh(new THREE.SphereGeometry(0.2, 10, 8), body); sh.position.set(s * 0.55, 1.5, 0); g.add(sh);
    const arm = cyl(0.08, 0.08, 0.55, body, 8, s * 0.62, 1.18, 0.12); arm.rotation.x = -0.5; g.add(arm);
    if (tool === 'claw' || s < 0) { g.add(box(0.18, 0.12, 0.22, cop, s * 0.62, 0.95, 0.32)); g.add(box(0.04, 0.18, 0.04, M.darkMetal(), s * 0.62 - 0.06, 0.85, 0.4)); g.add(box(0.04, 0.18, 0.04, M.darkMetal(), s * 0.62 + 0.06, 0.85, 0.4)); }
    else if (tool === 'drill') { const d = cyl(0.0, 0.12, 0.45, M.metal(), 8, s * 0.62, 0.95, 0.5); d.rotation.x = Math.PI / 2 + 0.3; g.add(d); }
  }
  g.name = 'spot_mech'; return shadowAll(g);
}

// small truck
export function truck({ cargo = 'ore', tint = 0x8a5a30 } = {}) {
  const g = new THREE.Group();
  const paint = mat('truck' + tint, { map: tex.metal([1, 1], [150, 120, 90]), color: tint, roughness: 0.6, metalness: 0.3 });
  g.add(box(0.9, 0.18, 2.1, M.darkMetal(), 0, 0.3, 0));
  for (const z of [-0.7, 0.05, 0.7]) for (const x of [-0.45, 0.45]) {
    const w = cyl(0.2, 0.2, 0.16, M.black(), 12, x, 0.2, z); w.rotation.z = Math.PI / 2; g.add(w);
    const hub = cyl(0.08, 0.08, 0.17, M.brass(), 8, x, 0.2, z); hub.rotation.z = Math.PI / 2; g.add(hub);
  }
  g.add(box(0.86, 0.6, 0.6, paint, 0, 0.68, 0.72));
  g.add(box(0.7, 0.22, 0.05, mat('glass', { color: 0x223040, roughness: 0.1, metalness: 0.6 }), 0, 0.8, 1.03));
  g.add(box(0.12, 0.08, 0.04, M.lampGlow(0xfff0d0), -0.3, 0.5, 1.03)); g.add(box(0.12, 0.08, 0.04, M.lampGlow(0xfff0d0), 0.3, 0.5, 1.03));
  if (cargo === 'ore') {
    const bed = box(0.9, 0.42, 1.3, paint, 0, 0.6, -0.3); g.add(bed);
    for (let i = 0; i < 8; i++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.12, 0.2)), M.rock()); r.position.set(rr(-0.3, 0.3), 0.85 + rr(0, 0.1), rr(-0.8, 0.2)); g.add(r); }
  } else if (cargo === 'tank') {
    const t = cyl(0.38, 0.38, 1.25, M.metal(), 16, 0, 0.75, -0.3); t.rotation.x = Math.PI / 2; g.add(t);
  }
  g.name = 'spot_truck'; return shadowAll(g);
}

export function lampPost(h = 1.6) {
  const g = new THREE.Group();
  g.add(cyl(0.04, 0.06, h, M.darkMetal(), 6, 0, h / 2, 0));
  g.add(box(0.3, 0.04, 0.04, M.darkMetal(), 0.12, h, 0));
  g.add(cyl(0.09, 0.05, 0.14, M.lampGlow(0xffc070), 8, 0.25, h - 0.08, 0));
  return shadowAll(g);
}

// ring road on a disc
export function ringRoad(r, width, y = 0) {
  const geo = new THREE.RingGeometry(r - width / 2, r + width / 2, 160, 1);
  // remap UVs: u along circumference
  const pos = geo.attributes.position, uv = geo.attributes.uv;
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i), yv = pos.getY(i);
    const a = Math.atan2(yv, x); const rad = Math.sqrt(x * x + yv * yv);
    uv.setXY(i, (a / (Math.PI * 2) + 0.5), (rad - (r - width / 2)) / width);
  }
  const m = new THREE.MeshStandardMaterial({ map: tex.road([Math.round(r * 2), 1]).clone(), roughness: 0.9 });
  m.map.repeat.set(Math.round(r * 1.2), 1); m.map.needsUpdate = true;
  const me = new THREE.Mesh(geo, m); me.rotation.x = -Math.PI / 2; me.position.y = y; me.receiveShadow = true;
  me.name = 'spot_road'; me.userData.r = r; me.userData.w = width; return me;
}

// base disc: layered platform with lit underside ring
export function cityDisc(R, { top = 'paving', thick = 2.2 } = {}) {
  const g = new THREE.Group();
  const topM = top === 'paving' ? M.paving() : M.dirt();
  const t = cyl(R, R, 0.4, [M.darkMetal(), topM, topM][0], 96, 0, -0.2, 0);
  t.material = [M.metal(), topM, M.darkMetal()];
  g.add(t);
  g.add(cyl(R + 0.25, R + 0.25, 0.3, M.brass(), 96, 0, -0.35, 0));
  const fm = facadeMaps(Math.round(R * 9), 2, [60, 48, 40], 0.6, 'rim');
  fm.map.wrapS = fm.emissiveMap.wrapS = THREE.RepeatWrapping;
  const rimMat = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.8, roughness: 0.8 });
  { const rim = new THREE.Mesh(new THREE.CylinderGeometry(R + 0.05, R - 0.4, thick, 96, 1, true), rimMat); rim.position.y = -0.5 - thick / 2; g.add(rim); }
  g.add(cyl(R - 0.4, R - 1.6, 1.2, M.darkMetal(), 64, 0, -0.5 - thick - 0.6, 0));
  g.add(cyl(R - 1.6, 1.2, 2.0, M.metal(), 48, 0, -0.5 - thick - 2.2, 0));
  g.add(cyl(0.9, 0.2, 1.2, M.lampGlow(0x90b8ff), 16, 0, -0.5 - thick - 3.6, 0));
  return shadowAll(g);
}

export function smokePuffs(x, y, z, n = 6, scale = 1) {
  const g = new THREE.Group();
  const m = new THREE.SpriteMaterial({ map: tex.smoke(), color: 0x9a9088, transparent: true, opacity: 0.55, depthWrite: false });
  for (let i = 0; i < n; i++) {
    const s = new THREE.Sprite(m); const k = i / n;
    s.position.set(x + k * 1.6 * scale + rr(-0.2, 0.2), y + k * 4 * scale, z + rr(-0.3, 0.3));
    const sz = (0.8 + k * 2.2) * scale; s.scale.set(sz, sz, 1); s.material = m.clone(); s.material.opacity = 0.5 * (1 - k * 0.6);
    g.add(s);
  }
  return g;
}

export function pointGlow(scene, x, y, z, color = 0xffb060, intensity = 6, dist = 8) {
  const l = new THREE.PointLight(color, intensity, dist, 2); l.position.set(x, y, z); scene.add(l); return l;
}

export function done() { if (window.__onDone) { window.__onDone(); return; } window.__done = true; }
