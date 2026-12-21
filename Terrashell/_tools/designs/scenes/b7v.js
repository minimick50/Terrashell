// B7 Reactor World — extra variant (same theme as B6/B7): a fusion ring reactor.
// Dark slate yard, a tokamak ring with glowing plasma windows, cooling towers, capacitor banks,
// transformer yard with insulator stacks and pylons carrying cables to the rim.
import * as L from '../lib.js';
import * as W from './_worlds.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

L.seed(707);
const p = new URLSearchParams(location.search);
const Wd = +(p.get('w') || 1600), Ht = +(p.get('h') || 1300);
const S = L.setup({ width: Wd, height: Ht, fov: 30, exposure: 0.8, bloom: [0.5, 0.45, 0.88] });
const { scene, camera } = S;
L.lights(scene, { key: 1.9, size: 34, amb: 0.15, fillI: 0.45 });

const R = 24;
scene.add(L.cityDisc(R, { top: 'paving' }));
scene.add(L.ringRoad(20.6, 2.0, 0.03));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; const l = L.lampPost(1.5); l.position.set(Math.cos(a) * 22, 0, Math.sin(a) * 22); l.rotation.y = -a + Math.PI; scene.add(l); }

const slate = L.mat('slate7', { map: W.T.rivetPlate([6, 6], [52, 56, 66], 'slate'), roughness: 0.6, metalness: 0.5 });
const plate = L.mat('plate7', { map: W.T.rivetPlate([4, 1], [70, 74, 84], 'p7'), roughness: 0.5, metalness: 0.6 });
const plasma = L.mat('plasma7', { color: 0xbfe8ff, emissive: 0x8fd0ff, emissiveIntensity: 2.6, roughness: 0.2 });
const plasmaDim = L.mat('plasma7d', { color: 0x6aaee0, emissive: 0x4a9ae0, emissiveIntensity: 1.2, roughness: 0.2 });

// raised slate platform
const PL = new THREE.Group(); scene.add(PL);
PL.add(cyl(13, 13.4, 0.8, [plate, slate, M.darkMetal()], 96, 0, 0.4, -1));
PL.add(cyl(13.45, 13.45, 0.16, M.brass(), 96, 0, 0.82, -1, true));
for (let i = 0; i < 40; i++) { const a = i / 40 * Math.PI * 2; PL.add(box(0.14, 0.1, 0.08, M.lampGlow(0x9fd4ff), Math.cos(a) * 13.42, 0.45, -1 + Math.sin(a) * 13.42)).children.at(-1).rotation.y = -a + Math.PI / 2; }

// ---------- the fusion ring (tokamak) ----------
const TK = new THREE.Group(); TK.position.set(0, 0.8, -2.5); scene.add(TK);
const RR = 6.2, rT = 1.5;
{
  const ring = new THREE.Mesh(new THREE.TorusGeometry(RR, rT, 24, 96), L.mat('tkShell', { map: W.T.rivetPlate([12, 2], [80, 82, 90], 'tk'), roughness: 0.45, metalness: 0.7 }));
  ring.rotation.x = Math.PI / 2; ring.position.y = 2.6; TK.add(ring);
  // field coils: brass D-rings wrapped around the torus
  const N = 18;
  for (let i = 0; i < N; i++) {
    const a = i / N * Math.PI * 2;
    const c = new THREE.Mesh(new THREE.TorusGeometry(rT + 0.25, 0.22, 10, 28), i % 3 === 0 ? M.copper() : M.brass());
    c.position.set(Math.cos(a) * RR, 2.6, Math.sin(a) * RR); c.rotation.y = -a; TK.add(c);
    // glowing inspection window between coils
    const wa = a + Math.PI / N;
    const win = box(0.5, 0.8, 0.1, plasma, Math.cos(wa) * (RR + rT * 0.98), 2.6, Math.sin(wa) * (RR + rT * 0.98)); win.rotation.y = -wa + Math.PI / 2; TK.add(win);
    const fr = box(0.66, 0.96, 0.08, M.darkMetal(), Math.cos(wa) * (RR + rT * 0.95), 2.6, Math.sin(wa) * (RR + rT * 0.95)); fr.rotation.y = -wa + Math.PI / 2; TK.add(fr);
    // support leg
    TK.add(box(0.5, 1.2, 0.8, plate, Math.cos(a) * RR, 0.6, Math.sin(a) * RR)).children.at(-1).rotation.y = -a;
  }
  // central solenoid column + top crown
  TK.add(cyl(1.6, 1.8, 5.6, plate, 32, 0, 2.8, 0));
  for (let y = 0.8; y < 5.4; y += 0.6) TK.add(cyl(1.68, 1.68, 0.22, M.copper(), 32, 0, y, 0));
  TK.add(cyl(2.2, 1.7, 0.5, M.darkMetal(), 32, 0, 5.8, 0));
  TK.add(cyl(0.9, 0.9, 1.4, plasmaDim, 24, 0, 6.6, 0));
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; TK.add(box(0.14, 1.6, 0.14, M.darkMetal(), Math.cos(a) * 1.0, 6.6, Math.sin(a) * 1.0)); }
  TK.add(cyl(1.3, 1.1, 0.3, M.brass(), 24, 0, 7.4, 0));
  TK.add(cyl(0.05, 0.05, 1.6, M.darkMetal(), 6, 0, 8.3, 0)); TK.add(cyl(0.1, 0.1, 0.12, M.lampGlow(0xff4020), 8, 0, 9.1, 0));
  // spokes from solenoid to ring
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + 0.2; TK.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * 1.7, 4.6, Math.sin(a) * 1.7), new THREE.Vector3(Math.cos(a) * (RR - 0.8), 3.6, Math.sin(a) * (RR - 0.8)), 0.25, M.darkMetal())); }
  // gantry walkway ring with railing above the torus
  const wr = RR + rT + 0.9;
  TK.add(cyl(wr + 0.6, wr + 0.6, 0.1, M.darkMetal(), 96, 0, 1.2, 0, true));
  for (let i = 0; i < 48; i++) { const a = i / 48 * Math.PI * 2; TK.add(box(0.05, 0.6, 0.05, M.yellow(), Math.cos(a) * (wr + 0.6), 0.9, Math.sin(a) * (wr + 0.6))); }
  { const t = new THREE.Mesh(new THREE.TorusGeometry(wr + 0.6, 0.04, 4, 96), M.yellow()); t.rotation.x = Math.PI / 2; t.position.y = 1.2; TK.add(t); }
  L.shadowAll(TK);
  L.pointGlow(scene, 0, 4, 5, 0x8fd0ff, 14, 12);
  L.pointGlow(scene, 0, 8, -2.5, 0x8fd0ff, 8, 8);
}

// ---------- cooling towers (back) ----------
function coolingTower(x, z, h = 7, r = 2.2) {
  const g = new THREE.Group(); g.position.set(x, 0.8, z); scene.add(g);
  const pts = []; for (let i = 0; i <= 12; i++) { const t = i / 12; pts.push(new THREE.Vector2(r * (0.72 + 0.4 * Math.pow(2 * t - 1.1, 2)), t * h)); }
  const tw = new THREE.Mesh(new THREE.LatheGeometry(pts, 40), L.mat('ctower', { map: W.T.stone([10, 6]), color: 0x9a948c, roughness: 0.9, side: THREE.DoubleSide })); g.add(tw);
  for (const y of [h * 0.25, h * 0.6]) g.add(new THREE.Mesh(new THREE.TorusGeometry(r * (0.72 + 0.4 * Math.pow(2 * (y / h) - 1.1, 2)) + 0.03, 0.06, 6, 40), M.darkMetal())).children.at(-1).rotation.x = Math.PI / 2, g.children.at(-1).position.y = y;
  for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2; g.add(box(0.2, 0.8, 0.2, M.darkMetal(), Math.cos(a) * r * 1.1, 0.4, Math.sin(a) * r * 1.1)); }
  g.add(cyl(r * 0.82, r * 0.82, 0.1, L.mat('ctGlow', { color: 0x203848, emissive: 0x4a90c0, emissiveIntensity: 0.6 }), 32, 0, h - 0.3, 0));
  L.shadowAll(g);
  scene.add(L.smokePuffs(x, h + 1.2, z, 7, 1.0));
}
coolingTower(-9.5, -10.5); coolingTower(9.5, -10.5, 6.2, 2.0);

// ---------- capacitor banks (front) ----------
function capBank(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0.8, z); g.rotation.y = ry; scene.add(g);
  g.add(box(3.2, 0.3, 1.4, M.darkMetal(), 0, 0.15, 0));
  for (let i = 0; i < 4; i++) {
    const cx = -1.2 + i * 0.8;
    g.add(cyl(0.3, 0.3, 1.5, plate, 16, cx, 1.05, 0));
    g.add(cyl(0.32, 0.32, 0.1, M.brass(), 16, cx, 1.8, 0)); g.add(cyl(0.32, 0.32, 0.1, M.brass(), 16, cx, 0.35, 0));
    g.add(box(0.1, 0.9, 0.05, i % 2 ? plasma : plasmaDim, cx, 1.05, 0.31));
    for (let k = 0; k < 3; k++) g.add(cyl(0.09, 0.12, 0.1, L.mat('insul', { color: 0xd8d0c0, roughness: 0.4 }), 10, cx, 1.92 + k * 0.11, 0));
  }
  g.add(L.beamBetween(new THREE.Vector3(-1.2, 2.3, 0), new THREE.Vector3(1.2, 2.3, 0), 0.05, M.copper()));
  g.add(box(0.7, 0.5, 0.1, M.darkMetal(), 1.9, 0.9, 0.5)); g.add(box(0.5, 0.3, 0.05, M.lampGlow(0xffd8a0), 1.9, 0.95, 0.56));
  return L.shadowAll(g);
}
capBank(-6.5, 8.0, 0.35); capBank(6.5, 8.0, -0.35); capBank(-10.5, 3.0, 1.1); capBank(10.5, 3.0, -1.1);

// ---------- transformer yard + pylons with cables to the rim ----------
function insulatorStack(g, x, y, z, n = 5) { for (let k = 0; k < n; k++) g.add(cyl(0.16, 0.2, 0.12, L.mat('insul', {}), 10, x, y + k * 0.15, z)); }
function transformer(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0.8, z); g.rotation.y = ry; scene.add(g);
  g.add(box(1.8, 1.4, 1.2, plate, 0, 0.7, 0));
  for (let i = 0; i < 7; i++) g.add(box(0.06, 1.1, 0.4, M.darkMetal(), -0.75 + i * 0.25, 0.7, 0.78));
  for (const sx of [-0.5, 0, 0.5]) insulatorStack(g, sx, 1.45, 0);
  g.add(box(0.3, 0.3, 0.06, M.hazard(), 0.6, 1.0, -0.62));
  return L.shadowAll(g);
}
transformer(-3.5, 9.6, 0.1); transformer(3.5, 9.6, -0.1);
function pylon(x, z, h = 6) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  const t = L.trussColumn(0.8, h, M.darkMetal(), 0.9); g.add(t);
  g.add(box(3.0, 0.14, 0.14, M.darkMetal(), 0, h, 0)); g.add(box(2.2, 0.12, 0.12, M.darkMetal(), 0, h - 1.0, 0));
  for (const sx of [-1.4, 1.4]) insulatorStack(g, sx, h - 0.6, 0, 4);
  g.add(cyl(0.08, 0.08, 0.1, M.lampGlow(0xff4020), 8, 0, h + 0.3, 0));
  return L.shadowAll(g);
}
const cableM = L.mat('cable7', { color: 0x1a1a1a, roughness: 0.6 });
function sag(a, b, n = 10, d = 0.8) { const pts = []; for (let i = 0; i <= n; i++) { const t = i / n; const v = new THREE.Vector3().lerpVectors(a, b, t); v.y -= Math.sin(t * Math.PI) * d; pts.push(v); } for (let i = 0; i < n; i++) scene.add(L.beamBetween(pts[i], pts[i + 1], 0.04, cableM)); }
for (const a of [0.35, 2.8, 3.9, 5.5]) {
  const x = Math.cos(a) * 17.5, z = Math.sin(a) * 17.5; const py = pylon(x, z, 6); py.rotation.y = -a + Math.PI / 2;
  for (const s of [-1.4, 1.4]) { const off = new THREE.Vector3(-Math.sin(a) * s, 0, Math.cos(a) * s); sag(new THREE.Vector3(x, 5.4, z).add(off), new THREE.Vector3(Math.cos(a) * 9.5, 3.0, -2.5 + Math.sin(a) * 9.5).add(off.multiplyScalar(0.3)), 10, 0.9); }
}

// ---------- coolant pipes from the ring to the towers ----------
const pipeM = M.copper();
for (const sx of [-1, 1]) {
  const pts = [[sx * 7.5, 2.2, -5.5], [sx * 8.5, 2.2, -8.0], [sx * 8.5, 2.2, -9.0]];
  for (let i = 0; i < pts.length - 1; i++) scene.add(L.shadowAll(L.beamBetween(new THREE.Vector3(...pts[i]), new THREE.Vector3(...pts[i + 1]), 0.35, pipeM)));
  for (const t of [0.3, 0.7]) scene.add(L.shadowAll(box(0.2, 1.4, 0.2, M.darkMetal(), sx * (7.5 + t), 1.5, -5.5 - 2.5 * t)));
}

// ---------- rim buildings: control block, offices, tanks ----------
for (const [a, o] of [[-0.6, { w: 3.4, h: 4.8, d: 3.0 }], [-2.5, { w: 3.0, h: 5.6, d: 2.8 }], [1.3, { w: 3.6, h: 3.2, d: 3.0 }], [1.85, { w: 2.8, h: 2.6, d: 2.6 }], [-1.55, { w: 3.2, h: 3.0, d: 2.6 }]]) {
  const b = L.building({ ...o, wall: [64, 62, 70], lit: 0.8, key: 'r7' + a }); b.position.set(Math.cos(a) * 17.6, 0, Math.sin(a) * 17.6); b.rotation.y = -a - Math.PI / 2; scene.add(b);
}
for (const [x, z] of [[14.5, -5.5], [-15.5, -1.5], [12.5, 11.5]]) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  g.add(cyl(1.0, 1.0, 2.6, L.mat('tank7', { map: L.tex.brass(), color: 0xb08850, roughness: 0.45, metalness: 0.6 }), 20, 0, 1.3, 0));
  const dm = new THREE.Mesh(new THREE.SphereGeometry(1.0, 20, 10, 0, 7, 0, 1.5), M.copper()); dm.position.y = 2.6; dm.scale.y = 0.5; g.add(dm);
  for (const y of [0.6, 1.4, 2.2]) g.add(cyl(1.03, 1.03, 0.07, M.darkMetal(), 20, 0, y, 0));
  g.add(box(0.2, 1.2, 0.08, plasmaDim, 0, 1.3, 1.0));
  L.shadowAll(g);
}

// ---------- workers + mechs ----------
for (let i = 0; i < 34; i++) {
  const a = rand() * Math.PI * 2, r = rr(9.6, 18.5);
  const x = Math.cos(a) * r, z = Math.sin(a) * r - (r < 13 ? 1 : 0);
  const pp = L.person({ hat: pick(['hard', 'hard', 'cap']), hi: rand() < 0.5 }); pp.position.set(x, r < 13.2 ? 0.8 : 0, z); pp.rotation.y = rand() * 6; pp.scale.multiplyScalar(1.1); scene.add(pp);
}
for (let i = 0; i < 6; i++) { const a = rand() * Math.PI * 2; const pp = L.person({ hat: 'hard', hi: true }); pp.position.set(Math.cos(a) * 8.9, 2.0, -2.5 + Math.sin(a) * 8.9); pp.rotation.y = -a; scene.add(pp); }
for (const [x, z, ry] of [[-2.0, 11.5, 0.2], [8.8, 6.0, -0.8], [-12.5, 8.5, 1.0]]) { const m = L.mech({ tool: 'claw', tint: 0x3a3c44 }); m.position.set(x, x > -10 ? 0.8 : 0, z); m.rotation.y = ry; m.scale.setScalar(1.15); scene.add(m); }
for (const [a, cargo, tint] of [[1.0, 'tank', 0x5a6a70], [2.4, 'tank', 0x704030], [-0.3, 'tank', 0x4a4a52]]) { const t = L.truck({ cargo, tint }); t.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); t.rotation.y = -a; t.scale.setScalar(1.25); scene.add(t); }
L.pointGlow(scene, -7, 3, 9, 0xffb060, 8, 8); L.pointGlow(scene, 7, 3, 9, 0xffb060, 8, 8);

camera.position.set(3, 33, 50);
camera.lookAt(0, 2.5, -2.5);
S.render();
L.done();
