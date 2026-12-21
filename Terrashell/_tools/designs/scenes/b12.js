// B12 Mining World — redesign
// Terraced open quarry with steel shoring frames, safety rails, scaffolds,
// three cranes, conveyor to an ore plant, a shored mine entrance and a working town.
import * as L from '../lib.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

L.seed(1212);
const p = new URLSearchParams(location.search);
const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
const S = L.setup({ width: W, height: H, fov: 30, exposure: 0.85, bloom: [0.5, 0.45, 0.85] });
const { scene, camera } = S;
L.lights(scene, { key: 2.0, size: 34, amb: 0.14, fillI: 0.45 });

const R = 24;                    // disc radius
scene.add(L.cityDisc(R, { top: 'dirt' }));

// ---------------- the quarry mountain ----------------
const MC = new THREE.Vector2(-2, -6.5);  // mound centre
const MR = 12, MH = 10.5, STEP = 2.1;
const LEVELS = Math.floor(MH / STEP);
const warp = (a) => 1 + 0.07 * (L.fbm(Math.cos(a) * 2 + 5, Math.sin(a) * 2 + 5, 3) - 0.5) * 2 + 0.04 * Math.sin(a * 5);
const sstep = (t) => t <= 0 ? 0 : t >= 1 ? 1 : t * t * (3 - 2 * t);
function mound(x, z) {
  const dx = x - MC.x, dz = z - MC.y; const a = Math.atan2(dz, dx);
  const r = Math.hypot(dx, dz) * warp(a);
  const f = MH * (1 - Math.pow(Math.min(1, r / MR), 1.7));
  if (f <= 0) return 0;
  const q = f / STEP, k = Math.floor(q), fr = q - k;
  let h = STEP * (k + sstep((fr - 0.8) / 0.2));
  h += ((L.fbm(x * 0.9, z * 0.9, 3) - 0.5) * 0.35 + (L.fbm(x * 3.1 + 7, z * 3.1, 3) - 0.5) * 0.3 * (1 - Math.abs(fr - 0.5) * 2 < 0.4 ? 0.4 : 1)) * Math.min(1, f);   // rough faces
  return Math.max(0, Math.min(h, LEVELS * STEP + 0.4));
}
// radius (world) where level k's face sits, along angle a
function edgeR(k, a) { const f = k * STEP; return MR * Math.pow(1 - f / MH, 1 / 1.7) / warp(a); }

{
  const N = 360, SZ = 30;
  const geo = new THREE.PlaneGeometry(SZ, SZ, N, N); geo.rotateX(-Math.PI / 2);
  const pos = geo.attributes.position, uv = geo.attributes.uv;
  const col = new Float32Array(pos.count * 3);
  for (let i = 0; i < pos.count; i++) {
    const x = pos.getX(i) + MC.x, z = pos.getZ(i) + MC.y;
    pos.setX(i, x); pos.setZ(i, z);
    const h = mound(x, z); pos.setY(i, h + 0.02);
    const a = Math.atan2(z - MC.y, x - MC.x), r = Math.hypot(x - MC.x, z - MC.y);
    uv.setXY(i, a * r * 0.09 + x * 0.04, h * 0.09 + L.fbm(x*0.3,z*0.3,2)*0.15);
  }
  geo.computeVertexNormals();
  const nrm = geo.attributes.normal;
  for (let i = 0; i < pos.count; i++) {
    const up = nrm.getY(i); const n = L.fbm(pos.getX(i) * 0.5, pos.getZ(i) * 0.5, 3);
    // bench tops: compacted gravel (lighter, warmer); faces: raw rock strata
    const t = sstep((up - 0.6) / 0.3);
    const v = (0.42 + t * 0.2) + (n - 0.5) * 0.4; col[i * 3] = v * (0.95 + t * 0.15); col[i * 3 + 1] = v * (0.9 + t * 0.0); col[i * 3 + 2] = v * (0.88 - t * 0.2);
  }
  geo.setAttribute('color', new THREE.BufferAttribute(col, 3));
  // trim to the mound footprint so it sits on the disc
  const idx = geo.index.array; const keep = [];
  for (let i = 0; i < idx.length; i += 3) {
    let any = false;
    for (let j = 0; j < 3; j++) if (pos.getY(idx[i + j]) > 0.05) any = true;
    if (any) keep.push(idx[i], idx[i + 1], idx[i + 2]);
  }
  geo.setIndex(keep);
  const rockTex = L.tex.rock([1, 1]);
  const m = new THREE.MeshStandardMaterial({ map: rockTex, bumpMap: rockTex, bumpScale: 6, vertexColors: true, roughness: 0.95 });
  const mesh = new THREE.Mesh(geo, m); mesh.castShadow = mesh.receiveShadow = true; scene.add(mesh);
}

// ---------------- shoring frames, rails, glowing ore ----------------
const steel = L.mat('steelFrame', { map: L.tex.metal([1, 1], [96, 70, 50]), roughness: 0.5, metalness: 0.65, color: 0xb07850 });
const beamM = L.mat('beamY', { map: L.tex.metal([1, 1], [190, 140, 50]), roughness: 0.5, metalness: 0.4 });
const railM = L.mat('rail', { color: 0xd8b040, roughness: 0.5, metalness: 0.3 });
const oreM = L.mat('ore', { color: 0xffa040, emissive: 0xff8a20, emissiveIntensity: 3.2, roughness: 0.4 });
const oreBlue = L.mat('oreB', { color: 0x80c8ff, emissive: 0x60b0ff, emissiveIntensity: 3, roughness: 0.3 });
const frames = new THREE.Group(); scene.add(frames);
const camDir = new THREE.Vector2(0, 1);
for (let k = 1; k <= LEVELS; k++) {
  const ytop = k * STEP, ybot = (k - 1) * STEP;
  const r0 = edgeR(k, 0); const n = Math.max(6, Math.round((2 * Math.PI * r0) / 2.4));
  for (let i = 0; i < n; i++) {
    const a = (i / n) * Math.PI * 2 + k * 0.3;
    const facing = Math.cos(a - Math.PI / 2);  // >0 = toward camera (+z)
    const r = edgeR(k, a);
    const x = MC.x + Math.cos(a) * (r + 0.25), z = MC.y + Math.sin(a) * (r + 0.25);
    const g = new THREE.Group(); g.position.set(x, ybot, z); g.rotation.y = -a + Math.PI / 2; frames.add(g);
    // steel shoring bay: two posts, top + mid beam, diagonal brace, back plates
    const h = STEP + 0.05;
    g.add(box(0.16, h, 0.16, steel, -0.9, h / 2, 0)); g.add(box(0.16, h, 0.16, steel, 0.9, h / 2, 0));
    g.add(box(2.0, 0.18, 0.18, beamM, 0, h - 0.09, 0)); g.add(box(1.8, 0.1, 0.1, steel, 0, h * 0.5, 0));
    g.add(L.beamBetween(new THREE.Vector3(-0.9, 0.1, 0), new THREE.Vector3(0.9, h * 0.5, 0), 0.08, steel));
    g.add(box(0.36, 0.1, 0.36, L.M.darkMetal(), -0.9, 0.05, 0)); g.add(box(0.36, 0.1, 0.36, L.M.darkMetal(), 0.9, 0.05, 0));
    if (rand() < 0.55) g.add(box(1.7, h * 0.45, 0.05, L.M.rust(), 0, h * 0.25, -0.12)); // mesh/plate behind
    // safety rail on the bench above
    const rg = new THREE.Group(); rg.position.set(0, h, -0.35); g.add(rg);
    rg.add(box(0.05, 0.55, 0.05, railM, -0.9, 0.27, 0)); rg.add(box(0.05, 0.55, 0.05, railM, 0.9, 0.27, 0));
    rg.add(box(2.0, 0.05, 0.05, railM, 0, 0.55, 0)); rg.add(box(2.0, 0.04, 0.04, railM, 0, 0.3, 0));
    // ore veins between frames
    if (rand() < 0.45) {
      const vm = rand() < 0.75 ? oreM : oreBlue;
      for (let j = 0; j < 4; j++) {
        const c = new THREE.Mesh(new THREE.OctahedronGeometry(rr(0.08, 0.2)), vm);
        c.position.set(1.2 + rr(-0.15, 0.15), rr(0.3, h - 0.3), -0.2 + rr(-0.1, 0.05)); c.rotation.set(rand() * 3, rand() * 3, 0); c.scale.y = 1.6; g.add(c);
      }
    }
    // floodlight every few bays, facing out
    if (i % 5 === 2 && facing > -0.2) {
      g.add(cyl(0.04, 0.05, 1.6, L.M.darkMetal(), 6, 0.4, h + 0.8, -0.6));
      const lamp = box(0.32, 0.2, 0.12, L.M.lampGlow(0xffe0a0), 0.4, h + 1.6, -0.5); lamp.rotation.x = 0.5; g.add(lamp);
    }
  }
}
L.shadowAll(frames);

// talus: broken rock piled at the foot of each face
{
  const g = new THREE.Group(); scene.add(g);
  const geoR = new THREE.DodecahedronGeometry(1, 0);
  for (let k = 1; k <= LEVELS; k++) for (let i = 0; i < 70; i++) {
    const a = rand() * Math.PI * 2; const r = L.edgeRStub ?? 0;
    const rad = edgeR(k, a) + rr(0.1, 0.7);
    const rk = new THREE.Mesh(geoR, M.rock()); const sc = rr(0.12, 0.32);
    rk.scale.set(sc * rr(0.8, 1.4), sc * rr(0.6, 1), sc * rr(0.8, 1.3)); rk.rotation.set(rand() * 3, rand() * 3, rand() * 3);
    rk.position.set(MC.x + Math.cos(a) * rad, (k - 1) * STEP + sc * 0.4, MC.y + Math.sin(a) * rad); g.add(rk);
  }
  L.shadowAll(g);
}
// bench-top workers, carts and rubble
for (let k = 0; k < LEVELS; k++) {
  for (let i = 0; i < 4; i++) {
    const a = rr(Math.PI * 0.15, Math.PI * 0.85);
    const rOut = edgeR(k, a), rIn = edgeR(k + 1, a);
    if (rOut - rIn < 1.2) continue;
    const r = rIn + 0.6 + rand() * (rOut - rIn - 1.2);
    const x = MC.x + Math.cos(a) * r, z = MC.y + Math.sin(a) * r, y = k * STEP;
    const t = rand();
    let o;
    if (t < 0.45) o = L.person({ hat: 'hard', hi: true });
    else if (t < 0.7) { o = L.mech({ tool: pick(['drill', 'claw']) }); o.scale.setScalar(0.7); }
    else { o = new THREE.Group(); for (let j = 0; j < 5; j++) { const rk = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.15, 0.35)), M.rock()); rk.position.set(rr(-0.4, 0.4), 0.15, rr(-0.4, 0.4)); o.add(rk); } L.shadowAll(o); }
    o.position.set(x, y, z); o.rotation.y = -a + Math.PI / 2 + rr(-0.6, 0.6); scene.add(o);
  }
}

// ---------------- scaffold stair tower up the front face ----------------
function scaffold(x, z, h, rotY = 0) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = rotY;
  const sm = beamM; const w = 1.4, d = 1.4;
  for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) g.add(box(0.08, h, 0.08, sm, a * w / 2, h / 2, b * d / 2));
  for (let y = 0; y <= h; y += 1.15) {
    g.add(box(w, 0.06, d, L.M.wood(), 0, y, 0));
    g.add(box(w, 0.05, 0.05, sm, 0, y + 0.55, d / 2)); g.add(box(0.05, 0.05, d, sm, w / 2, y + 0.55, 0));
    if (y + 1.15 <= h) g.add(L.beamBetween(new THREE.Vector3(-w / 2, y, d / 2), new THREE.Vector3(w / 2, y + 1.15, d / 2), 0.05, sm));
  }
  return L.shadowAll(g);
}
{
  const a = Math.PI * 0.42;
  for (let k = 1; k <= 3; k++) {
    const r = edgeR(k, a) + 1.0;
    scene.add(scaffold(MC.x + Math.cos(a) * r, MC.y + Math.sin(a) * r, k * STEP + 0.1, -a + Math.PI / 2));
  }
}

// ---------------- mine entrance with steel headframe ----------------
{
  const a = Math.PI * 0.62; const r = edgeR(1, a) + 0.4;
  const g = new THREE.Group(); g.position.set(MC.x + Math.cos(a) * r, 0, MC.y + Math.sin(a) * r); g.rotation.y = -a + Math.PI / 2; scene.add(g);
  g.add(box(3.2, 2.6, 1.0, L.mat('void', { color: 0x050403 }), 0, 1.3, -0.6));
  g.add(box(2.6, 2.0, 0.2, L.mat('tunnelGlow', { color: 0x301808, emissive: 0xff8030, emissiveIntensity: 0.9 }), 0, 1.0, -0.9));
  for (const x of [-1.5, 1.5]) g.add(box(0.35, 2.9, 0.35, L.M.wood(), x, 1.45, 0));
  g.add(box(3.6, 0.4, 0.45, L.M.wood(), 0, 2.95, 0));
  g.add(box(3.9, 0.35, 0.6, steel, 0, 3.3, 0));
  g.add(box(2.2, 0.5, 0.08, L.M.hazard(), 0, 2.95, 0.25));
  g.add(box(0.2, 0.14, 0.1, L.M.lampGlow(), -1.2, 2.5, 0.25)); g.add(box(0.2, 0.14, 0.1, L.M.lampGlow(), 1.2, 2.5, 0.25));
  // headframe tower above entrance
  const hf = L.trussColumn(1.2, 5, steel); hf.position.set(0, 3.4, -0.6); g.add(hf);
  const wheel = new THREE.Mesh(new THREE.TorusGeometry(0.7, 0.09, 8, 24), L.M.brass()); wheel.position.set(0, 8.8, -0.6); g.add(wheel);
  for (let i = 0; i < 4; i++) { const sp = box(1.4, 0.06, 0.06, L.M.darkMetal(), 0, 8.8, -0.6); sp.rotation.z = i * Math.PI / 4; g.add(sp); }
  // rail track out of the tunnel with ore carts
  for (let i = 0; i < 9; i++) g.add(box(1.3, 0.08, 0.22, L.M.wood(), 0, 0.04, 0.6 + i * 0.5));
  for (const x of [-0.45, 0.45]) g.add(box(0.07, 0.08, 4.6, L.M.metal(), x, 0.12, 2.6));
  for (const zc of [1.3, 3.0]) {
    const cart = new THREE.Group(); cart.position.set(0, 0.16, zc); g.add(cart);
    cart.add(box(1.0, 0.55, 1.2, L.M.rust(), 0, 0.45, 0));
    for (const [wx, wz] of [[-0.45, -0.4], [0.45, -0.4], [-0.45, 0.4], [0.45, 0.4]]) { const w = cyl(0.14, 0.14, 0.08, L.M.darkMetal(), 10, wx, 0.12, wz); w.rotation.z = Math.PI / 2; cart.add(w); }
    for (let j = 0; j < 6; j++) { const rk = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.13, 0.2)), j < 2 ? oreM : M.rock()); rk.position.set(rr(-0.3, 0.3), 0.8, rr(-0.4, 0.4)); cart.add(rk); }
  }
  L.shadowAll(g);
  L.pointGlow(scene, g.position.x, 1.5, g.position.z + 1.5, 0xff9040, 12, 7);
}

// ---------------- ore processing plant + conveyor ----------------
{
  const px = 12, pz = 7.5;
  const plant = new THREE.Group(); plant.position.set(px, 0, pz); scene.add(plant);
  const b = L.building({ w: 4.6, h: 5.2, d: 4.0, wall: [104, 70, 46], lit: 0.75, key: 'plant' }); plant.add(b);
  // hopper on legs
  const hop = new THREE.Group(); hop.position.set(-1.0, 5.2, 0); plant.add(hop);
  hop.add(cyl(1.7, 0.5, 1.8, L.M.rust(), 16, 0, 1.6, 0));
  hop.add(cyl(1.75, 1.75, 0.25, L.M.brass(), 16, 0, 2.55, 0));
  for (let i = 0; i < 4; i++) { const a = i * Math.PI / 2 + 0.78; hop.add(box(0.14, 1.6, 0.14, steel, Math.cos(a) * 1.0, 0.8, Math.sin(a) * 1.0)); }
  const pile = new THREE.Mesh(new THREE.ConeGeometry(1.4, 0.6, 14), L.mat('orePile', { map: L.tex.rock([1, 1]), color: 0xb08060, roughness: 1 })); pile.position.y = 2.75; hop.add(pile);
  // silos
  for (const [sx, sz] of [[2.9, -1.0], [2.9, 1.3]]) {
    plant.add(cyl(0.95, 0.95, 4.6, L.M.rust(), 18, sx, 2.3, sz));
    plant.add(cyl(1.0, 1.0, 0.18, L.M.brass(), 18, sx, 4.65, sz));
    { const cn = new THREE.Mesh(new THREE.ConeGeometry(1.0, 0.6, 18), L.M.copper()); cn.position.set(sx, 5.0, sz); plant.add(cn); }
    for (let y = 0.8; y < 4.5; y += 1.1) plant.add(cyl(0.99, 0.99, 0.07, L.M.darkMetal(), 18, sx, y, sz));
  }
  // chimney + smoke
  plant.add(cyl(0.35, 0.45, 4, L.M.copper(), 12, 1.6, 7.0, -1.4));
  plant.add(cyl(0.42, 0.42, 0.2, L.M.darkMetal(), 12, 1.6, 9.0, -1.4));
  L.shadowAll(plant);
  scene.add(L.smokePuffs(px + 1.6, 9.4, pz - 1.4, 7, 0.9));
  // conveyor from bench 2 down to hopper
  const a = Math.PI * 0.12; const rr2 = edgeR(2, a) - 0.4;
  const from = new THREE.Vector3(MC.x + Math.cos(a) * rr2, 2 * STEP + 0.6, MC.y + Math.sin(a) * rr2);
  const to = new THREE.Vector3(px - 1.0, 5.2 + 2.6, pz);
  const conv = new THREE.Group(); scene.add(conv);
  const dir = new THREE.Vector3().subVectors(to, from); const len = dir.length();
  const belt = L.beamBetween(from, to, 0.7, L.M.darkMetal()); belt.scale.set(1, 1, 0.25); conv.add(belt);
  const mid = new THREE.Vector3();
  for (let t = 0.04; t < 0.98; t += 0.07) {
    mid.lerpVectors(from, to, t);
    const rk = new THREE.Mesh(new THREE.DodecahedronGeometry(0.13), t % 0.21 < 0.07 ? oreM : M.rock()); rk.position.copy(mid).add(new THREE.Vector3(0, 0.15, 0)); conv.add(rk);
  }
  for (let t = 0.15; t < 0.95; t += 0.2) {
    mid.lerpVectors(from, to, t);
    const tc = L.trussColumn(0.5, mid.y, beamM); tc.position.set(mid.x, 0, mid.z); conv.add(tc);
  }
  // side rails along the belt
  const side = new THREE.Vector3().crossVectors(dir, new THREE.Vector3(0, 1, 0)).normalize().multiplyScalar(0.4);
  conv.add(L.beamBetween(from.clone().add(side).setY(from.y + 0.3), to.clone().add(side).setY(to.y + 0.3), 0.06, railM));
  conv.add(L.beamBetween(from.clone().sub(side).setY(from.y + 0.3), to.clone().sub(side).setY(to.y + 0.3), 0.06, railM));
  L.shadowAll(conv);
}

// ---------------- cranes ----------------
{
  const top = LEVELS * STEP;
  const c1 = L.towerCrane({ h: 7, jib: 11, counter: 4, rot: -0.5, hook: 5 }); c1.position.set(MC.x + 1, top - 0.2, MC.y + 1); scene.add(c1);
  const c2 = L.towerCrane({ h: 12, jib: 10, counter: 3.5, rot: 2.6, hook: 7 }); c2.position.set(-14.5, 0, 2.5); scene.add(c2);
  const c3 = L.towerCrane({ h: 9, jib: 8, counter: 3, rot: 0.9, hook: 4 }); c3.position.set(13.5, 0, -4.5); scene.add(c3);
  // a lifted pallet of cut stone hanging from crane 2
}

// ---------------- town: workers' housing, offices, depot ----------------
const lots = [
  [-11, 9, { w: 3.6, h: 3.6, d: 3.0, wall: [110, 76, 52], roof: 'pitched' }],
  [-7, 12.5, { w: 3.0, h: 4.4, d: 3.0, wall: [92, 66, 50] }],
  [-12.5, 13.8, { w: 2.6, h: 2.8, d: 2.6, wall: [120, 90, 60], roof: 'pitched' }],
  [-15.5, 7.5, { w: 2.8, h: 5.6, d: 2.8, wall: [86, 60, 46] }],
  [-16, -3, { w: 3.2, h: 3.2, d: 3.0, wall: [104, 72, 50], roof: 'pitched' }],
  [-3, 15.5, { w: 3.2, h: 3.0, d: 2.6, wall: [110, 80, 56], roof: 'pitched' }],
  [15.5, 3.5, { w: 2.6, h: 3.4, d: 2.6, wall: [96, 70, 52] }],
  [4, 15.2, { w: 3.6, h: 2.6, d: 2.8, wall: [92, 72, 58] }],
];
for (const [x, z, o] of lots) { const b = L.building(o); b.position.set(x, 0, z); b.rotation.y = Math.atan2(x, z) + Math.PI + rr(-0.1, 0.1); scene.add(b); }

// ring road + lamps + traffic
scene.add(L.ringRoad(20.6, 2.0, 0.03));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; const l = L.lampPost(1.5); l.position.set(Math.cos(a) * 22, 0, Math.sin(a) * 22); l.rotation.y = -a + Math.PI; scene.add(l); }
for (const [a, cargo, tint] of [[1.2, 'ore', 0x9a5a28], [2.1, 'tank', 0x5a6a70], [0.35, 'ore', 0x8a6a30], [-0.5, 'ore', 0x7a4a2a], [2.9, 'tank', 0x704030]]) {
  const t = L.truck({ cargo, tint }); t.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); t.rotation.y = -a; t.scale.setScalar(1.25); scene.add(t);
}

// yard: crates, barrels, mechs and people around the front
const yard = new THREE.Group(); scene.add(yard);
for (let i = 0; i < 16; i++) {
  const x = rr(-12, 6), z = rr(7, 17); if (Math.hypot(x, z) > 18.5) continue;
  if (rand() < 0.5) yard.add(box(0.6, 0.6, 0.6, M.wood(), x, 0.3, z)).children.at(-1).rotation.y = rand() * 3;
  else yard.add(cyl(0.25, 0.25, 0.7, pick([M.rust(), M.copper()]), 10, x, 0.35, z));
}
L.shadowAll(yard);
for (let i = 0; i < 26; i++) {
  const a = rr(0.2, Math.PI - 0.2), r = rr(9, 18.5);
  const x = Math.cos(a) * r, z = Math.sin(a) * r;
  if (Math.hypot(x - MC.x, z - MC.y) < MR) continue;
  const o = L.person({ hi: rand() < 0.4 }); o.position.set(x, 0, z); o.rotation.y = rand() * 6; scene.add(o);
}
for (const [x, z, tool, ry] of [[-4.5, 10, 'claw', 0.4], [3.5, 9.5, 'drill', -0.6], [-9.5, 3.5, 'claw', 1.2], [7, 12.5, 'claw', -0.2]]) {
  const m = L.mech({ tool }); m.position.set(x, 0, z); m.rotation.y = ry; m.scale.setScalar(1.15); scene.add(m);
}

// warm pools of light around the yard
L.pointGlow(scene, -9, 2.5, 11, 0xffb060, 10, 9);
L.pointGlow(scene, 6, 3, 9, 0xffb060, 10, 9);

// ---------------- camera ----------------
camera.position.set(3, 33, 50);
camera.lookAt(0, 2.5, -2.5);
S.render();
L.done();
