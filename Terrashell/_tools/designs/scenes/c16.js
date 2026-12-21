// C16 Rock breaker: jaws crush a whole rock, rubble goes through crusher rollers, sorting modules, ore pods; big engines at the back (forward = +z)
import { L, THREE, M, rr, rand, pick, studio, stars, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, thruster, rock, sparks, dust, glow, glassM, windowsM, BLUE, shadow } from './_industry.js';

L.seed(1616);
const St = studio({ exposure: 0.82, key: 2.2, size: 30 });
const { scene, camera } = St;
stars(scene);
const v = (x, y, z) => new THREE.Vector3(x, y, z);
const ore = () => L.mat('oreLump16', { map: L.tex.rock([1, 1]), color: 0xb08a60, roughness: 0.9 });
function winRow(p, w, h, n, x, y, z, ry = 0) { const m = windowsM(n, 1, { key: 'r16' + n + rand().toFixed(2), lit: 0.9 }); const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); pl.position.set(x, y, z); pl.rotation.y = ry; p.add(pl); return pl; }
function piston(p, a, b, r) { const mid = a.map((q, i) => (q + b[i]) / 2); tube(p, a, mid, r * 1.4, M.darkMetal()); tube(p, mid, b, r, L.mat('chrome16', { color: 0xd8d8d8, metalness: 1, roughness: 0.2 })); }
const toothM = L.mat('tooth16', { map: L.tex.metal([1, 1], [150, 145, 135]), metalness: 0.9, roughness: 0.3 });

const g = new THREE.Group(); scene.add(g);

// ---- jaws ----
for (const s of [-1, 1]) {
  const jaw = new THREE.Group(); jaw.position.set(s * 1.5, 0, 7.6); jaw.rotation.y = -s * 0.28; g.add(jaw);
  // curved mandible from segments
  const segs = 6;
  for (let i = 0; i < segs; i++) {
    const a0 = i / segs, a1 = (i + 1) / segs;
    const p0 = [s * Math.sin(a0 * 2.0) * 0.9, 0, a0 * 4.0], p1 = [s * Math.sin(a1 * 2.0) * 0.9, 0, a1 * 4.0];
    const mx = (p0[0] + p1[0]) / 2, mz = (p0[2] + p1[2]) / 2, len = Math.hypot(p1[0] - p0[0], p1[2] - p0[2]);
    const seg = B(jaw, 0.42, 1.3 - i * 0.13, len + 0.08, P.ochre(0.3), mx, 0, mz); seg.rotation.y = Math.atan2(p1[0] - p0[0], p1[2] - p0[2]);
    B(jaw, 0.46, 0.12, len + 0.1, M.darkMetal(), mx, (1.3 - i * 0.13) / 2, mz).rotation.y = seg.rotation.y;
    // teeth on inner edge
    const tooth = new THREE.Mesh(new THREE.ConeGeometry(0.16, 0.6, 6), toothM);
    tooth.position.set((p0[0] + p1[0]) / 2 - s * 0.35, 0, (p0[2] + p1[2]) / 2); tooth.rotation.z = s * Math.PI / 2; jaw.add(tooth);
    const t2 = tooth.clone(); t2.position.y = 0.4; jaw.add(t2); const t3 = tooth.clone(); t3.position.y = -0.4; jaw.add(t3);
    rivets(jaw, [p0[0] + s * 0.28, 0.6 - i * 0.04, p0[2]], [p1[0] + s * 0.28, 0.6 - i * 0.04, p1[2]], 3, 0.03);
  }
  B(jaw, 0.4, 0.4, 0.4, M.hazard(), s * Math.sin(2.0) * 0.9, 0, 4.1);
  CX(jaw, 0.55, 0.9, P.dark(), 0, 0, 0, 20);
  CX(jaw, 0.62, 0.12, M.brass(), 0, 0, 0, 20);
  piston(g, [s * 1.9, 0.9, 5.3], [s * 2.2, 0.6, 8.6], 0.09);
  piston(g, [s * 1.9, -0.9, 5.3], [s * 2.2, -0.6, 8.6], 0.09);
}
// the rock being crushed, cracked with glowing seams and chunks breaking off
{
  const r = rock(g, 1.6, { x: 0, y: 0, z: 10.6, ore: 6, seedOff: 7, detail: 4 });
  r.scale.set(1.15, 0.95, 1.1);
  const crackM = glow(0xff9040, 2.4);
  for (let i = 0; i < 5; i++) { const c = B(g, 0.04, rr(1.2, 2.4), 0.05, crackM, rr(-0.8, 0.8), rr(-0.3, 0.3), rr(9.6, 11.4)); c.rotation.set(rr(-0.6, 0.6), rand() * 3, rr(-0.6, 0.6)); }
  for (let i = 0; i < 12; i++) { const ch = rock(g, rr(0.18, 0.45), { x: rr(-2.4, 2.4), y: rr(-2.4, -0.8), z: rr(7.4, 12.5), seedOff: i, detail: 1 }); }
  sparks(g, -1.6, 0.2, 9.6, 24, 1.4); sparks(g, 1.6, -0.2, 9.4, 24, 1.4);
  dust(g, 0, -0.4, 9.2, 8, 1.6, 0x8a7a6a, 0.35);
}
// ---- crusher head ----
{
  const h = new THREE.Group(); h.position.set(0, 0, 5.6); g.add(h);
  rbox(h, 4.0, 2.6, 2.6, 0.35, P.ochre(0.7), 0, 0, 0);
  B(h, 4.02, 0.25, 2.62, M.hazard(), 0, 1.05, 0);
  // mouth with rollers
  B(h, 2.4, 1.4, 0.2, L.M.black(), 0, 0, 1.32);
  for (const y of [0.35, -0.35]) { CX(h, 0.33, 2.2, M.darkMetal(), 0, y, 1.3, 16); for (let i = 0; i < 9; i++) { const t = new THREE.Mesh(new THREE.ConeGeometry(0.08, 0.22, 5), toothM); t.position.set(-0.95 + i * 0.24, y + (y > 0 ? -0.33 : 0.33), 1.45); t.rotation.x = y > 0 ? Math.PI : 0; h.add(t); } }
  for (let i = 0; i < 6; i++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.1, 0.2)), ore()); r.position.set(rr(-0.9, 0.9), rr(-0.1, 0.1), 1.45); h.add(r); }
  // brow lights + windows
  for (const x of [-1.6, -0.8, 0.8, 1.6]) { B(h, 0.3, 0.18, 0.12, M.darkMetal(), x, 1.25, 1.35); B(h, 0.24, 0.12, 0.04, glow(0xfff0d0, 3), x, 1.25, 1.42); }
  for (const s of [-1, 1]) { winRow(h, 1.6, 0.26, 5, s * 2.01, 0.4, 0, s * Math.PI / 2); rivets(h, [s * 2.02, -0.8, -1.1], [s * 2.02, -0.8, 1.1], 10, 0.03); }
  greebles(h, 0, 1.3, -0.4, 3.2, 1.4, 14);
}
// ---- processing modules along the body ----
const mods = [[P.rustRed(0.6), 2.6], [P.dark(0.6), 0.0], [P.brick(0.6), -2.6]];
for (let i = 0; i < 3; i++) {
  const [m, z] = mods[i]; const h = new THREE.Group(); h.position.set(0, 0, z); g.add(h);
  rbox(h, 3.2, 2.4, 2.4, 0.2, m, 0, 0, 0);
  B(h, 3.3, 0.18, 2.5, M.brass(), 0, -1.0, 0);
  // hopper funnel on top with ore
  const fun = C(h, 1.0, 0.6, 0.8, P.steel(0.3), 4, 0, 1.6, 0); fun.rotation.y = Math.PI / 4;
  for (let k = 0; k < 10; k++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.12, 0.22)), rand() < 0.2 ? glow(0xffa848, 1.2) : ore()); r.position.set(rr(-0.45, 0.45), 1.95 + rr(0, 0.15), rr(-0.45, 0.45)); h.add(r); }
  // side detail: windows, grilles, sorting ports, gauges
  for (const s of [-1, 1]) {
    winRow(h, 1.8, 0.24, 6, s * 1.61, 0.55, 0, s * Math.PI / 2);
    for (let k = 0; k < 5; k++) B(h, 0.05, 0.6, 0.08, M.darkMetal(), s * 1.63, -0.3, -0.8 + k * 0.4);
    CX(h, 0.28, 0.2, M.brass(), s * 1.68, -0.35, 0.95, 16); CX(h, 0.2, 0.22, glow(i === 1 ? 0x80d0ff : 0xffb050, 1.6), s * 1.7, -0.35, 0.95, 16);
    lamp(h, s * 1.65, 1.05, -1.1, 0xff5030, 0.06);
  }
  if (i < 2) { // linking ducts
    CZ(g, 0.35, 0.5, M.darkMetal(), 0.9, 0.8, z - 1.3, 12); CZ(g, 0.35, 0.5, M.darkMetal(), -0.9, 0.8, z - 1.3, 12);
  }
}
// external conveyor + chutes on the right side carrying crushed ore back to the pods
{
  const a = v(2.1, -0.6, 6.0), b = v(2.1, 0.2, -4.0); const bl = L.beamBetween(a, b, 0.5, P.dark()); bl.scale.set(1, 1, 0.15); g.add(bl);
  for (let t = 0.04; t < 0.98; t += 0.05) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(0.1), ore()); r.position.lerpVectors(a, b, t).add(v(0, 0.12, 0)); g.add(r); }
  for (let z = 5; z > -4; z -= 2) tube(g, [1.6, -0.5 + (6 - z) * 0.08, z], [2.1, -0.5 + (6 - z) * 0.08, z], 0.05, M.darkMetal());
  pipe(g, [[-1.7, 1.0, 4.4], [-1.7, 1.0, -3.8], [-1.2, 1.4, -4.4]], 0.12, M.copper());
  pipe(g, [[-1.75, -0.6, 4.4], [-1.75, -0.6, -3.8]], 0.09, M.darkMetal());
}
// ore pods slung underneath
for (const z of [2.0, -1.2]) { CZ(g, 0.7, 2.6, P.ochre(0.4), 0, -1.8, z, 20); for (const dz of [-1, 0, 1]) CZ(g, 0.74, 0.1, M.darkMetal(), 0, -1.8, z + dz, 20); B(g, 0.3, 0.6, 2, M.darkMetal(), 0, -1.3, z); }
// ---- command block + engines ----
{
  const h = new THREE.Group(); h.position.set(0, 0.2, -5.4); g.add(h);
  rbox(h, 3.6, 2.8, 2.6, 0.35, P.ochre(0.7), 0, 0, 0);
  B(h, 3.62, 0.25, 2.62, M.hazard(), 0, -1.1, 0);
  rbox(h, 2.2, 1.1, 1.6, 0.25, P.cream(0.5), 0, 1.9, 0.2);
  winRow(h, 1.9, 0.38, 6, 0, 1.95, 1.01, 0).material = glow(0xffd090, 1.4);
  for (const s of [-1, 1]) { winRow(h, 1.3, 0.3, 4, s * 1.11, 1.95, 0.2, s * Math.PI / 2); winRow(h, 2.0, 0.26, 7, s * 1.81, 0.3, 0, s * Math.PI / 2); }
  C(h, 0.02, 0.02, 1.6, M.darkMetal(), 4, 0.7, 3.1, -0.2); lamp(h, 0.7, 3.9, -0.2, 0xff5030, 0.07);
  const dish = new THREE.Mesh(new THREE.SphereGeometry(0.4, 16, 8, 0, 7, 0, 1.1), L.mat('dish16', { map: L.tex.brass(), metalness: 0.85, roughness: 0.35, side: THREE.DoubleSide })); dish.position.set(-0.7, 2.7, -0.3); dish.rotation.x = -0.8; h.add(dish);
  greebles(h, 0, 1.4, -0.8, 3.0, 0.8, 10);
}
for (const s of [-1, 1]) {
  // big engine nacelles
  const n = new THREE.Group(); n.position.set(s * 2.5, -0.2, -5.6); g.add(n);
  CZ(n, 0.95, 3.4, P.dark(0.5), 0, 0, 0, 28);
  for (const z of [-1.2, -0.4, 0.4, 1.2]) CZ(n, 1.0, 0.16, M.brass(), 0, 0, z, 28);
  const cap = new THREE.Mesh(new THREE.SphereGeometry(0.95, 20, 10, 0, 7, 0, Math.PI / 2), P.ochre(0.3)); cap.rotation.x = Math.PI / 2; cap.position.z = 1.7; n.add(cap);
  thruster(n, 0.8, 1.2, { z: -2.2 });
  B(g, 1.2, 0.4, 1.2, P.dark(), s * 1.9, -0.2, -5.6);
  lamp(n, s * 1.0, 0.6, 1.4, s < 0 ? 0xff4030 : 0x40ff80, 0.08);
}
thruster(g, 0.6, 1.2, { x: 0, y: 0.2, z: -7.3 });
shadow(g);
g.traverse(o => { if (o.isSprite) o.castShadow = false; });
g.rotation.y = 0.8;
camera.position.set(-5, 12, 30);
camera.lookAt(2.0, -0.8, 0.8);
St.render();
L.done();
