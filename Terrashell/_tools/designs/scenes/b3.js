// B3 Agri World 2 — redesign
// Stepped farm terraces around a stone windmill with real sails; each terrace ring holds
// several crops; irrigation channels; farmhouses, barns, silos and greenhouses at the edge;
// tractors, a harvester, trucks and lots of farm workers.
import * as L from '../lib.js';
import * as W from './_worlds.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

L.seed(303);
const p = new URLSearchParams(location.search);
const Wd = +(p.get('w') || 1600), Ht = +(p.get('h') || 1300);
const S = L.setup({ width: Wd, height: Ht, fov: 30, exposure: 0.82, bloom: [0.45, 0.45, 0.88] });
const { scene, camera } = S;
L.lights(scene, { key: 2.1, size: 34, amb: 0.16, fillI: 0.45 });

const R = 24;
const disc = L.cityDisc(R, { top: 'dirt' });
const grassM = L.mat('b3grass', { map: W.T.grass([10, 10]), roughness: 0.95 });
disc.children[0].material = [M.metal(), grassM, M.darkMetal()];
scene.add(disc);
scene.add(L.ringRoad(20.6, 2.0, 0.03));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; const l = L.lampPost(1.5); l.position.set(Math.cos(a) * 22, 0, Math.sin(a) * 22); l.rotation.y = -a + Math.PI; scene.add(l); }

// ---------------- terraces ----------------
const TR = [15.2, 11.8, 8.5, 5.3];   // outer radius of each tier
const TH = 1.35;                      // height per tier
const crops = new W.Crops();
const terr = new THREE.Group(); scene.add(terr);
const FRONT = Math.PI / 2;            // stairs face the camera (+z)
const waterM = L.mat('b3water', { map: W.T.water([6, 1]), color: 0xaad8ff, emissive: 0x1a5a90, emissiveIntensity: 0.35, roughness: 0.1, metalness: 0.1 });
const copingM = L.mat('coping', { map: L.tex.metal([8, 1], [120, 100, 80]), roughness: 0.6, metalness: 0.4 });
const pathM = L.mat('b3path', { map: W.T.gravel([20, 1]), roughness: 0.95 });
for (let k = 0; k < TR.length; k++) {
  const r = TR[k], y0 = k * TH, y1 = (k + 1) * TH;
  const wall = new THREE.Mesh(new THREE.CylinderGeometry(r, r, TH, 96, 1, true), W.WM.stone(Math.round(r * 2.4), 1.4)); wall.position.y = y0 + TH / 2; terr.add(wall);
  const cap = new THREE.Mesh(new THREE.CircleGeometry(r, 96), grassM); cap.rotation.x = -Math.PI / 2; cap.position.y = y1; terr.add(cap);
  // brass/steel coping band + wall lamps
  terr.add(cyl(r + 0.08, r + 0.08, 0.16, copingM, 96, 0, y1 - 0.08, 0, true));
  terr.add(cyl(r + 0.06, r + 0.06, 0.1, M.darkMetal(), 96, 0, y0 + 0.08, 0, true));
  const nl = Math.round(r * 1.4);
  for (let i = 0; i < nl; i++) { const a = i / nl * Math.PI * 2 + k * 0.2; if (Math.abs(a % (Math.PI * 2) - FRONT) < 0.12) continue; const lp = box(0.14, 0.12, 0.08, M.lampGlow(0xffc070), Math.cos(a) * (r + 0.05), y0 + TH * 0.62, Math.sin(a) * (r + 0.05)); lp.rotation.y = -a + Math.PI / 2; terr.add(lp); }
  // water channel just inside the edge + gravel path inside that
  const rOutF = r - 1.15;
  const ch = new THREE.Mesh(new THREE.RingGeometry(r - 0.95, r - 0.25, 128), waterM); ch.rotation.x = -Math.PI / 2; ch.position.y = y1 + 0.02; terr.add(ch);
  for (const rr_ of [r - 0.97, r - 0.23]) { const t = new THREE.Mesh(new THREE.TorusGeometry(rr_, 0.05, 4, 128), W.WM.stone(20, 0.1)); t.rotation.x = -Math.PI / 2; t.position.y = y1 + 0.04; terr.add(t); }
  if (k < TR.length - 1) {
    const rIn = TR[k + 1] + 0.55;
    const pth = new THREE.Mesh(new THREE.RingGeometry(TR[k + 1], rIn, 128), pathM); pth.rotation.x = -Math.PI / 2; pth.position.y = y1 + 0.012; terr.add(pth);
    // crop sectors around the ring (several crops per ring)
    const sets = [
      ['wheat', 'cabbage', 'pumpkin', 'corn', 'lavender', 'tomato', 'sunflower', 'carrot', 'redcab', 'berry'],
      ['corn', 'redcab', 'tomato', 'wheat', 'pumpkin', 'carrot', 'lavender', 'cabbage'],
      ['sunflower', 'cabbage', 'pumpkin', 'lavender', 'berry', 'wheat'],
    ][k];
    const n = sets.length; const gapA = 0.16;
    for (let i = 0; i < n; i++) {
      const a0 = FRONT + 0.22 + i * (Math.PI * 2 - 0.44) / n, a1 = a0 + (Math.PI * 2 - 0.44) / n - gapA;
      const type = sets[i];
      W.fieldSector(terr, crops, type, rIn, rOutF, a0, a1, y1, { rowGap: type === 'corn' || type === 'sunflower' ? 0.5 : 0.42, spacing: type === 'wheat' ? 0.22 : type === 'carrot' ? 0.26 : 0.38 });
      // little sign post + irrigation sprinkler at each field
      const am = (a0 + a1) / 2, sr = (rIn + rOutF) / 2;
      const sg = new THREE.Group(); sg.position.set(Math.cos(a0 + 0.03) * (rOutF + 0.15), y1, Math.sin(a0 + 0.03) * (rOutF + 0.15)); sg.rotation.y = -a0; terr.add(sg);
      sg.add(box(0.05, 0.7, 0.05, W.WM.timber(), 0, 0.35, 0)); sg.add(box(0.36, 0.24, 0.04, M.wood(), 0, 0.68, 0.03));
      const spr = new THREE.Group(); spr.position.set(Math.cos(am) * sr, y1, Math.sin(am) * sr); terr.add(spr);
      spr.add(cyl(0.03, 0.03, 0.9, M.copper(), 6, 0, 0.45, 0)); spr.add(cyl(0.08, 0.08, 0.06, M.brass(), 8, 0, 0.9, 0));
    }
    // irrigation pipe from channel down the wall
  }
}
crops.build(terr);
L.shadowAll(terr);
// crops shouldn't be shadow-heavy: keep cast but fine

// stairs between tiers at the front and a tractor ramp on the right
function stairs(k, a) {
  const r = TR[k], y0 = k * TH;
  const g = new THREE.Group(); g.position.set(Math.cos(a) * r, y0, Math.sin(a) * r); g.rotation.y = -a + Math.PI / 2; terr.add(g);
  const n = 6, run = 1.5;
  for (let i = 0; i < n; i++) { const st = box(1.3, (i + 1) * TH / n, run / n, W.WM.stone(0.5, 0.3), 0, (i + 1) * TH / n / 2, run - i * run / n - run / n / 2); g.add(st); g.add(box(1.3, 0.05, run / n, M.wood(), 0, (i + 1) * TH / n + 0.02, run - i * run / n - run / n / 2)); }
  for (const s of [-1, 1]) { g.add(L.beamBetween(new THREE.Vector3(s * 0.68, 0.7, run), new THREE.Vector3(s * 0.68, TH + 0.7, 0), 0.05, copingM)); for (const t of [0, 0.5, 1]) g.add(box(0.05, 0.7, 0.05, copingM, s * 0.68, TH * (1 - t) + 0.35, run * t)); }
  g.add(cyl(0.08, 0.05, 0.12, M.lampGlow(0xffc070), 8, 0.68, TH + 0.85, 0));
  L.shadowAll(g);
}
for (let k = 0; k < TR.length; k++) stairs(k, FRONT + (k % 2 ? 0.05 : -0.05));
function ramp(k, a) {
  const r = TR[k], y0 = k * TH; const len = 4.2;
  const g = new THREE.Group(); g.position.set(Math.cos(a) * (r + 0.95), y0, Math.sin(a) * (r + 0.95)); g.rotation.y = -a; terr.add(g);
  const rp = box(1.8, 0.2, len, pathM, 0, TH / 2, 0); rp.rotation.x = Math.atan2(TH, len); g.add(rp);
  for (const s of [-1, 1]) { const sw = box(0.15, TH, len, W.WM.stone(1.5, 0.5), s * 0.95, TH / 2 - 0.2, 0); g.add(sw); }
  L.shadowAll(g);
}

// ---------------- windmill on the top ----------------
const topY = TR.length * TH;
{
  const wm = W.windmill({ h: 7.5, r0: 2.4, r1: 1.6, sailRot: 0.35 }); wm.position.set(0, topY, -0.6); wm.rotation.y = 0.12; scene.add(wm);
  // garden plots + well + benches on the top
  const tg = new THREE.Group(); scene.add(tg);
  for (let i = 0; i < 6; i++) { const a = FRONT + 0.6 + i * 0.85; if (i === 5) continue; const hb = W.hayBale(i % 2 === 0); hb.position.set(Math.cos(a) * 4.0, topY, Math.sin(a) * 4.0 - 0.4); hb.rotation.y = -a; tg.add(hb); }
  const well = new THREE.Group(); well.position.set(-2.9, topY, 2.2); tg.add(well);
  well.add(cyl(0.5, 0.55, 0.6, W.WM.stone(2, 0.4), 16, 0, 0.3, 0)); well.add(new THREE.Mesh(new THREE.CircleGeometry(0.42, 16), waterM)).children.at(-1).rotation.x = -Math.PI / 2; well.children.at(-1).position.y = 0.5;
  for (const s of [-1, 1]) well.add(box(0.08, 1.2, 0.08, W.WM.timber(), s * 0.5, 0.9, 0));
  const wr = W.pitchedRoof(1.3, 1.0, 0.45, W.WM.shingle('c'), 0.1); wr.rotation.y = Math.PI / 2; wr.position.y = 1.45; well.add(wr);
  well.add(cyl(0.05, 0.05, 1.0, W.WM.timber(), 6, 0, 1.25, 0)).children.at(-1).rotation.z = Math.PI / 2;
  well.add(cyl(0.12, 0.1, 0.18, M.wood(), 8, 0, 0.95, 0));
  L.shadowAll(tg);
  L.pointGlow(scene, 0, topY + 2, 3, 0xffb060, 8, 8);
}

// ---------------- edge farmsteads ----------------
const EDGE_R = 17.6;
const homes = [
  [-1.05, 'house', { w: 3.4, d: 2.4, roof: 'a' }],
  [-1.55, 'barn', { w: 2.8, d: 3.2 }],
  [-2.05, 'silo2'],
  [-2.55, 'house', { w: 2.8, d: 2.2, roof: 'c', upper: false }],
  [-3.0, 'green'],
  [3.05, 'barn', { w: 2.6, d: 3.0, tint: 'y' }],
  [2.6, 'house', { w: 3.0, d: 2.3, roof: 'b' }],
  [-0.5, 'silo2'],
  [0.02, 'house', { w: 2.8, d: 2.2, roof: 'c' }],
  [0.55, 'green'],
  [2.15, 'house', { w: 2.6, d: 2.1, roof: 'a', upper: false }],
];
for (const [a, kind, o] of homes) {
  const g = new THREE.Group(); const r = EDGE_R + (kind === 'silo2' ? 0.4 : 0);
  g.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); g.rotation.y = -a - Math.PI / 2; scene.add(g);
  // faces inward toward the terraces (local +z points to centre)
  if (kind === 'house') { g.add(W.farmhouse(o)); const f = W.fence(2.4); f.position.set(-1.2, 0, 2.6); g.add(f); }
  else if (kind === 'barn') g.add(W.barn(o));
  else if (kind === 'green') g.add(W.greenhouse({ w: 2.8, d: 1.7 }));
  else if (kind === 'silo2') { const s1 = W.silo({ r: 0.8, h: 4.2 }); s1.position.x = -0.9; g.add(s1); const s2 = W.silo({ r: 0.65, h: 3.2, tint: [130, 110, 90] }); s2.position.set(0.8, 0, 0.3); g.add(s2); g.add(L.beamBetween(new THREE.Vector3(-0.9, 4.6, 0), new THREE.Vector3(0.8, 3.6, 0.3), 0.15, M.rust())); }
}
// chimney smoke from a few houses
for (const a of [-1.05, 2.6, 0.02]) scene.add(L.smokePuffs(Math.cos(a) * EDGE_R + 0.4, 5.2, Math.sin(a) * EDGE_R, 5, 0.5));

// orchard trees + fences around the edge
function tree(x, z, s = 1, fruit = 0xd83020) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.scale.setScalar(s); scene.add(g);
  g.add(cyl(0.08, 0.13, 0.9, W.WM.timber(), 7, 0, 0.45, 0));
  for (let i = 0; i < 4; i++) { const b = new THREE.Mesh(new THREE.IcosahedronGeometry(rr(0.38, 0.5), 1), L.mat('leafT' + (i % 2), { color: i % 2 ? 0x4a7a30 : 0x5a8a38, roughness: 0.85, flatShading: true })); b.position.set(rr(-0.25, 0.25), 1.1 + rr(0, 0.35), rr(-0.25, 0.25)); g.add(b); }
  for (let i = 0; i < 6; i++) { const f = new THREE.Mesh(new THREE.SphereGeometry(0.05, 6, 4), L.mat('fruit' + fruit, { color: fruit, roughness: 0.5 })); const a = rand() * 6; f.position.set(Math.cos(a) * 0.5, 1.1 + rr(0, 0.4), Math.sin(a) * 0.5); g.add(f); }
  L.shadowAll(g);
}
for (let i = 0; i < 90; i++) {
  const a = rand() * Math.PI * 2; if (homes.some(h => Math.abs(h[0] - ((a + Math.PI) % (2 * Math.PI) - Math.PI)) < 0.14)) continue;
  if (Math.abs(a - FRONT) < 0.2) continue;
  const r = rr(16.2, 18.8); tree(Math.cos(a) * r, Math.sin(a) * r, rr(0.8, 1.15), pick([0xd83020, 0xe8a020, 0x8ac040]));
}

// ---------------- vehicles ----------------
function onRing(obj, k, a, off = 0, face = 1) {
  const r = (TR[k] - 1.15 + (k < TR.length - 1 ? TR[k + 1] + 0.55 : 0)) / 2 + off;
  obj.position.set(Math.cos(a) * r, (k + 1) * TH, Math.sin(a) * r); obj.rotation.y = -a + (face > 0 ? Math.PI : 0); scene.add(obj); return obj;
}
// tractor towing hay along the path on tier 0 (path between fields and next wall)
function rig(k, a, load, tint, r) {
  const y = (k + 1) * TH;
  const t = W.tractor({ tint }); t.position.set(Math.cos(a) * r, y, Math.sin(a) * r); t.rotation.y = -a + Math.PI; scene.add(t);
  const da = 1.6 / r; const tr = W.trailer({ load }); tr.position.set(Math.cos(a - da) * r, y, Math.sin(a - da) * r); tr.rotation.y = -(a - da / 2) + Math.PI; scene.add(tr);
}
rig(0, 1.05, 'hay', 0xb03a24, 12.25);
rig(1, 2.3, 'pumpkin', 0x3a6a8a, 9.0);
rig(0, 2.9, 'cabbage', 0xd89020, 12.25);
{ const t = W.tractor({ tint: 0x4a7a3a }); t.position.set(-6.2, 0, 15.4); t.rotation.y = 0.5; scene.add(t); }
// harvester in the first wheat field (tier 0)
{ const h = W.harvester({ tint: 0x3a6a3a }); const a = FRONT + 0.4, r = 13.6; h.position.set(Math.cos(a) * r, TH, Math.sin(a) * r); h.rotation.y = -a + 0.05; h.scale.setScalar(0.85); scene.add(h); }
// digger mechs (farm diggers)
for (const [x, z, ry] of [[9.5, 14.2, -0.7], [-14.5, 6.5, 1.8]]) { const m = L.mech({ tool: 'claw', tint: 0x6a5a30 }); m.position.set(x, 0, z); m.rotation.y = ry; m.scale.setScalar(1.05); scene.add(m); }
// trucks with produce on the road
for (const [a, kind, tint] of [[0.95, 'pumpkin', 0x8a5a30], [2.2, 'apple', 0x4a6a50], [-0.3, 'corn', 0x7a3a2a], [3.6, 'tomato', 0x5a5a6a], [4.6, 'cabbage', 0x8a6a30]]) {
  const g = new THREE.Group(); g.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); g.rotation.y = -a; g.scale.setScalar(1.25); scene.add(g);
  g.add(L.truck({ cargo: 'none', tint }));
  const c = W.produceCrate(kind); c.position.set(0, 0.45, -0.3); c.scale.set(0.95, 1, 0.9); g.add(c);
}

// ---------------- people working ----------------
function worker(x, y, z, ry, { hat = true, bask = false, hi = false } = {}) {
  const p = L.person({ hat: hat ? 'hair' : null, hi }); if (hat) W.strawHat(p); if (bask) W.basket(p);
  p.position.set(x, y, z); p.rotation.y = ry; p.scale.multiplyScalar(1.1); scene.add(p); return p;
}
// in the fields on every tier
for (let k = 0; k < TR.length - 1; k++) {
  const rIn = TR[k + 1] + 0.55, rOut = TR[k] - 1.15;
  const n = [16, 12, 8][k];
  for (let i = 0; i < n; i++) {
    const a = rand() * Math.PI * 2; const r = rr(rIn, rOut);
    worker(Math.cos(a) * r, (k + 1) * TH, Math.sin(a) * r, rand() * 6, { bask: rand() < 0.5 });
  }
  // carrying crates along the paths
  for (let i = 0; i < 4; i++) {
    const a = FRONT + rr(-1.4, 1.4), r = TR[k + 1] + 0.3;
    const pp = worker(Math.cos(a) * r, (k + 1) * TH, Math.sin(a) * r, -a, { hat: rand() < 0.5 });
    const c = W.produceCrate(pick(['pumpkin', 'tomato', 'carrot', 'apple'])); c.scale.setScalar(0.5); c.position.set(0, 0.62, 0.22); pp.add(c);
  }
}
// on the stairs and the top
for (let k = 0; k < 3; k++) { const a = FRONT; const r = TR[k] + 0.75; worker(Math.cos(a) * r + 0.3, k * TH + TH * 0.5, Math.sin(a) * r, Math.PI, { hat: false }); }
for (let i = 0; i < 6; i++) { const a = rand() * 6, r = rr(2.8, 4.5); worker(Math.cos(a) * r, topY, Math.sin(a) * r - 0.4, rand() * 6, { hat: rand() < 0.6 }); }
// yard folk at the edge and near the road
for (let i = 0; i < 26; i++) {
  const a = rand() * Math.PI * 2, r = rr(15.8, 19.2);
  worker(Math.cos(a) * r, 0, Math.sin(a) * r, rand() * 6, { hat: rand() < 0.5, bask: rand() < 0.3, hi: rand() < 0.15 });
}
// market stall at the front by the bottom stairs
{
  const g = new THREE.Group(); g.position.set(3.6, 0, 17.0); g.rotation.y = -0.2; scene.add(g);
  g.add(box(2.4, 0.8, 0.9, M.wood(), 0, 0.4, 0));
  for (const [x, z] of [[-1.15, -0.4], [1.15, -0.4], [-1.15, 0.4], [1.15, 0.4]]) g.add(box(0.07, 1.8, 0.07, W.WM.timber(), x, 0.9, z));
  const aw = new THREE.Mesh(new THREE.PlaneGeometry(2.6, 1.2), L.mat('awning', { map: W.ctex('awn', 128, 32, (c, w, h) => { for (let x = 0; x < w; x += 16) { c.fillStyle = (x / 16) % 2 ? '#e8dcc0' : '#b03a24'; c.fillRect(x, 0, 16, h); } }, [1, 1]), side: THREE.DoubleSide, roughness: 0.9 }));
  aw.rotation.x = -Math.PI / 2 + 0.35; aw.position.set(0, 1.85, 0.1); g.add(aw);
  for (const [x, kind] of [[-0.8, 'pumpkin'], [0, 'tomato'], [0.8, 'cabbage']]) { const c = W.produceCrate(kind); c.scale.setScalar(0.6); c.position.set(x, 0.8, 0); g.add(c); }
  g.add(box(0.3, 0.2, 0.1, M.lampGlow(0xffc070), 0, 1.55, 0.45));
  L.shadowAll(g);
  worker(3.0, 0, 16.0, Math.PI + 0.2); worker(4.4, 0, 18.4, 0.3, { bask: true });
}

L.pointGlow(scene, -8, 3, 12, 0xffb060, 9, 10);
L.pointGlow(scene, 8, 3, 12, 0xffb060, 9, 10);

camera.position.set(2, 36, 53);
camera.lookAt(0, 3.6, -1.5);
S.render();
L.done();
