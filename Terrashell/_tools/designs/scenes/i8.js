// I8 The 6.15: the owner's favourite train, rebuilt as the upgraded train with much more detail,
// running on a floating goods line (truss viaduct) past its little station with the clock stopped at 6.15.
import { L, THREE, M, rr, rand, pick, studio, stars, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, glow, glassM, windowsM, containerM, BLUE, shadow, ctex } from './_industry.js';

L.seed(615);
const St = studio({ exposure: 0.85, key: 2.1, size: 30 });
const { scene, camera } = St;
stars(scene);
const railM = L.mat('rail8', { color: 0xb8b0a4, metalness: 0.9, roughness: 0.35 });
const red = P.brick(0.4), redD = paintRed();
function paintRed() { return P.rustRed(0.4); }
function winBand(p, w, h, n, x, y, z, ry, key) { const m = windowsM(n, 1, { key: key + n, lit: 0.95, wall: [34, 28, 24], inten: 1.4 }); const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); pl.position.set(x, y, z); pl.rotation.y = ry; p.add(pl); return pl; }
function spokedWheel(p, r, x, y, z) {
  const g = new THREE.Group(); g.position.set(x, y, z); p.add(g);
  CX(g, r, 0.12, red, 0, 0, 0, 24); CX(g, r * 1.05, 0.08, M.darkMetal(), -Math.sign(x) * 0.03, 0, 0, 24);
  CX(g, r * 0.25, 0.16, M.brass(), 0, 0, 0, 12);
  for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2; const sp = B(g, 0.14, r * 1.6, 0.04, M.darkMetal(), Math.sign(x) * 0.02, 0, 0); sp.rotation.x = a; }
  return g;
}
function bogie(p, z, w = 1.3) {
  B(p, w, 0.16, 1.2, M.darkMetal(), 0, 0.42, z);
  for (const dz of [-0.38, 0.38]) for (const s of [-1, 1]) { CX(p, 0.24, 0.1, M.black(), s * (w / 2 - 0.05), 0.3, z + dz, 16); CX(p, 0.1, 0.12, M.brass(), s * (w / 2 - 0.05), 0.3, z + dz, 8); }
  for (const s of [-1, 1]) { B(p, 0.06, 0.12, 1.0, M.copper(), s * (w / 2 + 0.03), 0.45, z); for (const dz of [-0.2, 0.2]) C(p, 0.05, 0.05, 0.2, M.metal(), 6, s * (w / 2 - 0.15), 0.6, z + dz); }
}

// ---------- locomotive ----------
function loco() {
  const g = new THREE.Group();
  // frame + buffer beam
  B(g, 1.6, 0.3, 5.6, M.darkMetal(), 0, 0.75, 0.2);
  B(g, 1.9, 0.4, 0.2, red, 0, 0.75, 3.0);
  for (const s of [-1, 1]) { CZ(g, 0.08, 0.3, M.metal(), s * 0.6, 0.78, 3.2, 8); CZ(g, 0.16, 0.05, M.brass(), s * 0.6, 0.78, 3.36, 12); }
  // cowcatcher
  for (let i = -3; i <= 3; i++) { const bar = B(g, 0.08, 0.06, 0.9, M.darkMetal(), i * 0.24, 0.42, 3.35); bar.rotation.x = -0.6; bar.rotation.y = -i * 0.12; }
  B(g, 1.9, 0.08, 0.1, M.brass(), 0, 0.62, 3.1);
  // boiler with bands and rivets
  const boiler = CZ(g, 0.82, 3.6, P.dark(0.6), 0, 1.75, 0.9, 32);
  for (const z of [-0.6, 0.3, 1.2, 2.1]) CZ(g, 0.86, 0.1, M.brass(), 0, 1.75, z, 32);
  CZ(g, 0.86, 0.3, red, 0, 1.75, 2.75, 32);
  CZ(g, 0.7, 0.12, M.darkMetal(), 0, 1.75, 2.95, 32);
  // smokebox door + headlamp + number plate
  CZ(g, 0.62, 0.06, M.darkMetal(), 0, 1.75, 3.02, 32); CZ(g, 0.12, 0.12, M.brass(), 0, 1.75, 3.08, 12);
  const hl = new THREE.Group(); hl.position.set(0, 2.75, 2.85); g.add(hl); B(hl, 0.42, 0.42, 0.42, M.brass(), 0, 0, 0); CZ(hl, 0.15, 0.06, glow(0xfff0d0, 4), 0, 0, 0.22, 16);
  const plate = ctex('plate615', 128, 48, (q, w, h) => { q.fillStyle = '#7a1a14'; q.fillRect(0, 0, w, h); q.strokeStyle = '#d8b060'; q.lineWidth = 4; q.strokeRect(3, 3, w - 6, h - 6); q.fillStyle = '#f0d890'; q.font = 'bold 30px serif'; q.textAlign = 'center'; q.fillText('6.15', w / 2, 35); });
  const pl = new THREE.Mesh(new THREE.PlaneGeometry(0.6, 0.22), new THREE.MeshStandardMaterial({ map: plate, roughness: 0.5, metalness: 0.4 })); pl.position.set(0, 1.25, 3.06); g.add(pl);
  // chimney, steam dome, sand dome, whistle, safety valves
  C(g, 0.22, 0.18, 0.9, P.dark(0.3), 16, 0, 2.95, 2.3); C(g, 0.3, 0.24, 0.16, M.brass(), 16, 0, 3.42, 2.3); C(g, 0.18, 0.18, 0.05, L.M.black(), 16, 0, 3.5, 2.3);
  S(g, 0.32, M.brass(), 0, 2.55, 1.1, 1, 1, 1.2, 16); C(g, 0.3, 0.36, 0.25, M.brass(), 16, 0, 2.5, 1.1);
  S(g, 0.26, red, 0, 2.5, 0.0, 1, 1, 1, 16); C(g, 0.25, 0.3, 0.2, red, 16, 0, 2.45, 0.0);
  C(g, 0.04, 0.04, 0.35, M.brass(), 6, 0.2, 2.75, -0.7); C(g, 0.04, 0.04, 0.3, M.brass(), 6, -0.2, 2.72, -0.7);
  // handrails + pipes along boiler
  for (const s of [-1, 1]) { tube(g, [s * 0.9, 2.1, -0.9], [s * 0.9, 2.1, 2.7], 0.025, M.brass()); pipe(g, [[s * 0.7, 1.15, 2.6], [s * 0.85, 1.3, 1.6], [s * 0.85, 1.3, -0.6]], 0.05, M.copper()); }
  // running boards
  for (const s of [-1, 1]) { B(g, 0.45, 0.06, 4.0, P.dark(0.3), s * 0.98, 1.08, 0.9); B(g, 0.06, 0.12, 4.0, M.brass(), s * 1.2, 1.12, 0.9); }
  // cylinders + driving wheels + rods
  for (const s of [-1, 1]) {
    CZ(g, 0.3, 0.9, red, s * 0.95, 0.85, 2.3, 16); CZ(g, 0.32, 0.06, M.brass(), s * 0.95, 0.85, 2.75, 16); CZ(g, 0.32, 0.06, M.brass(), s * 0.95, 0.85, 1.85, 16);
    for (const z of [1.2, 0.0, -1.2]) spokedWheel(g, 0.55, s * 0.82, 0.55, z);
    spokedWheel(g, 0.3, s * 0.78, 0.3, 2.4);
    B(g, 0.06, 0.1, 2.6, M.metal(), s * 0.93, 0.45, 0); // coupling rod
    tube(g, [s * 0.95, 0.85, 1.8], [s * 0.95, 0.55, 0.15], 0.04, M.metal());
    // splashers over wheels
    for (const z of [1.2, 0.0, -1.2]) { const sp = new THREE.Mesh(new THREE.CylinderGeometry(0.6, 0.6, 0.14, 20, 1, false, 0, Math.PI), red); sp.rotation.z = Math.PI / 2; sp.rotation.x = 0; sp.position.set(s * 0.82, 0.62, z); sp.rotation.y = 0; g.add(sp); sp.rotation.set(Math.PI / 2, 0, Math.PI / 2); }
  }
  // cab
  const cab = new THREE.Group(); cab.position.set(0, 0, -2.0); g.add(cab);
  B(cab, 1.9, 1.9, 1.5, red, 0, 1.9, 0);
  rbox(cab, 2.2, 0.2, 1.9, 0.08, P.dark(0.3), 0, 2.95, -0.05);
  for (const s of [-1, 1]) { B(cab, 0.02, 0.6, 0.55, glow(0xffc070, 1.2), s * 0.96, 2.25, 0.2); B(cab, 0.03, 0.7, 0.65, M.brass(), s * 0.955, 2.25, 0.2); B(cab, 0.02, 0.9, 0.4, M.wood(), s * 0.96, 1.45, -0.45); rivets(cab, [s * 0.96, 1.05, -0.7], [s * 0.96, 1.05, 0.7], 8, 0.025); B(cab, 0.03, 0.08, 1.5, M.brass(), s * 0.96, 1.7, 0); }
  for (const s of [-1, 1]) { B(cab, 0.45, 0.4, 0.03, glow(0xffc070, 1.2), s * 0.45, 2.35, 0.76); B(cab, 0.5, 0.45, 0.03, M.brass(), s * 0.45, 2.35, 0.755); }
  lamp(cab, 0.8, 3.1, -0.6, 0xff5030, 0.06);
  // steam / smoke
  { const sm = L.smokePuffs(0, 3.55, 0, 7, 0.4); sm.rotation.y = Math.PI / 2; sm.position.z = 2.3; g.add(sm); }
  return g;
}
function tender() {
  const g = new THREE.Group();
  B(g, 1.6, 0.25, 2.6, M.darkMetal(), 0, 0.7, 0);
  rbox(g, 1.85, 1.1, 2.6, 0.12, red, 0, 1.4, 0);
  B(g, 1.9, 0.08, 2.65, M.brass(), 0, 1.95, 0);
  for (const s of [-1, 1]) { rivets(g, [s * 0.93, 1.1, -1.2], [s * 0.93, 1.1, 1.2], 12, 0.025); B(g, 0.02, 0.35, 1.2, P.dark(0.2), s * 0.93, 1.45, 0); }
  for (let i = 0; i < 26; i++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.1, 0.2)), L.mat('coal8', { color: 0x1c1a1a, roughness: 0.5, metalness: 0.3 })); r.position.set(rr(-0.7, 0.7), 2.0 + rr(0, 0.15), rr(-1.1, 1.1)); g.add(r); }
  bogie(g, 0.75, 1.4); bogie(g, -0.75, 1.4);
  return g;
}
function carriage(col, idx) {
  const g = new THREE.Group(); const body = col;
  B(g, 1.7, 0.2, 4.2, M.darkMetal(), 0, 0.62, 0);
  rbox(g, 1.85, 1.55, 4.0, 0.15, body, 0, 1.5, 0);
  // clerestory roof
  rbox(g, 2.0, 0.18, 4.2, 0.08, P.steel(0.4), 0, 2.33, 0);
  rbox(g, 1.0, 0.3, 3.6, 0.08, P.steel(0.3), 0, 2.55, 0);
  winBand(g, 3.4, 0.16, 10, 0.51, 2.55, 0, Math.PI / 2, 'cl' + idx).material = glow(0xffc070, 0.8);
  for (let k = 0; k < 4; k++) { C(g, 0.06, 0.08, 0.18, M.brass(), 8, 0, 2.78, -1.5 + k); }
  for (const s of [-1, 1]) {
    winBand(g, 3.2, 0.52, 7, s * 0.93, 1.72, 0, s * Math.PI / 2, 'cw' + idx + s);
    B(g, 0.03, 0.06, 3.9, M.brass(), s * 0.94, 2.03, 0); B(g, 0.03, 0.06, 3.9, M.brass(), s * 0.94, 1.42, 0);
    B(g, 0.02, 1.2, 0.5, P.dark(0.2), s * 0.94, 1.35, 1.7); B(g, 0.02, 1.2, 0.5, P.dark(0.2), s * 0.94, 1.35, -1.7);
    rivets(g, [s * 0.94, 0.85, -1.9], [s * 0.94, 0.85, 1.9], 16, 0.022);
    // painted number & lining
    B(g, 0.02, 0.04, 2.4, L.mat('lineGold', { color: 0xd8b060, metalness: 0.6, roughness: 0.4 }), s * 0.94, 1.1, 0);
  }
  for (const e of [-1, 1]) { B(g, 1.3, 1.5, 0.06, L.M.black(), 0, 1.45, e * 2.08); lamp(g, 0.75, 1.0, e * 2.05, e > 0 ? 0xffc070 : 0xff3020, 0.05); }
  bogie(g, 1.3, 1.4); bogie(g, -1.3, 1.4);
  return g;
}
function goodsWagon(idx) {
  const g = new THREE.Group();
  B(g, 1.8, 0.25, 4.2, P.dark(0.4), 0, 0.7, 0);
  for (const s of [-1, 1]) for (let k = -1; k <= 1; k++) B(g, 0.08, 0.5, 0.08, M.brass(), s * 0.88, 1.05, k * 1.8);
  B(g, 1.25, 1.25, 3.6, containerM([0x3f6e6a, 0xc89838, 0x8e3a22][idx % 3], 'g' + idx), 0, 1.45, 0);
  for (const e of [-1, 1]) B(g, 1.3, 1.3, 0.08, M.darkMetal(), 0, 1.45, e * 1.8);
  bogie(g, 1.3, 1.4); bogie(g, -1.3, 1.4);
  return g;
}

// ---------- floating line: truss viaduct ----------
const LEN = 52, Z0 = -34;
{
  const t = L.trussBeam(LEN, 1.6, P.steel(0.3)); t.rotation.y = -Math.PI / 2; t.position.set(0, -1.8, Z0); scene.add(t);
  // deck, sleepers, rails, walkway rails, lamps
  B(scene, 3.0, 0.15, LEN, P.dark(6), 0, -0.1, Z0 + LEN / 2);
  for (let z = Z0; z < Z0 + LEN; z += 0.55) B(scene, 2.0, 0.08, 0.24, L.M.wood(), 0, 0.02, z);
  for (const s of [-1, 1]) {
    B(scene, 0.08, 0.1, LEN, railM, s * 0.66, 0.11, Z0 + LEN / 2);
    B(scene, 0.05, 0.05, LEN, M.brass(), s * 1.45, 0.75, Z0 + LEN / 2);
    for (let z = Z0; z < Z0 + LEN; z += 2) B(scene, 0.05, 0.75, 0.05, M.darkMetal(), s * 1.45, 0.38, z);
    for (let z = Z0 + 1; z < Z0 + LEN; z += 6) { lamp(scene, s * 1.5, -0.2, z, 0xffc070, 0.07, 3); }
  }
  // floating pylons with blue lift glow under the line
  for (let z = Z0 + 6; z < Z0 + LEN; z += 12) {
    const g = new THREE.Group(); g.position.set(0, -2.0, z); scene.add(g);
    rbox(g, 2.6, 1.0, 2.0, 0.3, P.ochre(0.5), 0, -0.4, 0);
    for (const s of [-1, 1]) for (const zz of [-0.6, 0.6]) { const n = C(g, 0.25, 0.35, 0.4, M.darkMetal(), 12, s * 0.8, -1.05, zz); CX; C(g, 0.22, 0.22, 0.03, glow(BLUE, 3), 12, s * 0.8, -1.26, zz); }
    const beam = new THREE.Mesh(new THREE.ConeGeometry(1.2, 3, 16, 1, true), new THREE.MeshBasicMaterial({ color: BLUE, transparent: true, opacity: 0.035, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide })); beam.position.y = -2.7; g.add(beam);
    lamp(g, 1.35, -0.2, 1.0, 0xff5030, 0.06);
  }
}
// station platform with hut and stopped clock at 6.15
{
  const st = new THREE.Group(); st.position.set(2.6, 0, -6); st.rotation.y = Math.PI; scene.add(st);
  B(st, 2.2, 0.3, 9, L.M.wood(), 0, 0.1, 0);
  B(st, 2.3, 0.6, 9.1, P.dark(1), 0, -0.3, 0);
  B(st, 0.1, 0.05, 9, M.hazard(), 1.05, 0.27, 0);
  const hut = L.building({ w: 1.6, h: 1.7, d: 2.2, roof: 'pitched', wall: [120, 84, 56], key: 'hut615' }); hut.position.set(-0.2, 0.25, -1.5); st.add(hut);
  // clock on a post
  C(st, 0.05, 0.06, 2.2, M.darkMetal(), 8, 0.6, 1.35, 1.8);
  const face = ctex('clock615', 128, 128, (q, w, h) => { q.fillStyle = '#f2e6c8'; q.beginPath(); q.arc(64, 64, 60, 0, 7); q.fill(); q.strokeStyle = '#2a1a10'; q.lineWidth = 5; q.stroke(); q.lineWidth = 3; for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; q.beginPath(); q.moveTo(64 + Math.sin(a) * 48, 64 - Math.cos(a) * 48); q.lineTo(64 + Math.sin(a) * 56, 64 - Math.cos(a) * 56); q.stroke(); }
    q.lineWidth = 7; q.beginPath(); q.moveTo(64, 64); q.lineTo(64 + Math.sin(6.25 / 12 * Math.PI * 2) * 30, 64 - Math.cos(6.25 / 12 * Math.PI * 2) * 30); q.stroke();
    q.lineWidth = 4; q.beginPath(); q.moveTo(64, 64); q.lineTo(64 + Math.sin(0.25 * Math.PI * 2) * 46, 64 - Math.cos(0.25 * Math.PI * 2) * 46); q.stroke(); });
  for (const s of [-1, 1]) { const cf = new THREE.Mesh(new THREE.CircleGeometry(0.32, 24), new THREE.MeshStandardMaterial({ map: face, emissive: 0xffe0a0, emissiveMap: face, emissiveIntensity: 0.35 })); cf.position.set(0.6 + s * 0.06, 2.55, 1.8); cf.rotation.y = s * Math.PI / 2; st.add(cf); }
  CX(st, 0.35, 0.1, M.brass(), 0.6, 2.55, 1.8, 24);
  for (const z of [-3.8, 0.5, 3.8]) { const l = L.lampPost(1.8); l.position.set(-0.8, 0.25, z); st.add(l); }
  for (const z of [2.8, 3.4]) { B(st, 0.9, 0.08, 0.35, L.M.wood(), -0.5, 0.65, z); }
  // crates waiting for the goods line
  for (let i = 0; i < 4; i++) B(st, 0.5, 0.5, 0.5, L.M.wood(), rr(-0.6, 0.4), 0.5, rr(-4.2, -3.0));
  L.shadowAll(st);
}

// ---------- the train ----------
const train = new THREE.Group(); scene.add(train);
let z = 9;
const lc = loco(); lc.position.z = z; train.add(lc); z -= 4.6;
const td = tender(); td.position.z = z; train.add(td); z -= 3.6;
const cols = [P.cream(0.5), P.navy(0.5), red, P.olive(0.5)];
for (let i = 0; i < 3; i++) { const c = carriage(cols[i], i); c.position.z = z; train.add(c); z -= 4.45; }
for (let i = 0; i < 3; i++) { const w = goodsWagon(i); w.position.z = z; train.add(w); z -= 4.45; }
shadow(train);
train.traverse(o => { if (o.isSprite) o.castShadow = false; });
train.position.y = 0.06;

scene.rotation.y = 0.3;
camera.position.set(-5, 10.5, 32);
camera.lookAt(0.8, -0.5, -1.0);
St.render();
L.done();
