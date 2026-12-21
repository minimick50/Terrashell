// C15 Mining ship: small prospector, medium harvester, large mining barge (forward = +z)
import { L, THREE, M, rr, rand, pick, studio, stars, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, thruster, rock, sparks, dust, glow, glassM, windowsM, BLUE, shadow } from './_industry.js';

L.seed(1515);
const St = studio({ exposure: 0.82, key: 2.2, size: 40 });
const { scene, camera } = St;
stars(scene);

const ore = () => L.mat('oreLump', { map: L.tex.rock([1, 1]), color: 0xb08a60, roughness: 0.9 });
function oreFill(p, x, y, z, w, d, n, s = 0.22) {
  for (let i = 0; i < n; i++) {
    const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.6, 1) * s), rand() < 0.15 ? glow(0xffa848, 1.2) : ore());
    r.position.set(x + rr(-w / 2, w / 2), y + rr(0, s), z + rr(-d / 2, d / 2)); r.rotation.set(rand() * 3, rand() * 3, 0); p.add(r);
  }
}
function drillBit(p, r, len, x, y, z) {
  const g = new THREE.Group(); g.position.set(x, y, z); p.add(g);
  const cone = new THREE.Mesh(new THREE.ConeGeometry(r, len, 16), L.mat('drillSteel', { map: L.tex.metal([1, 2], [120, 115, 110]), metalness: 0.85, roughness: 0.3 }));
  cone.rotation.x = Math.PI / 2; g.add(cone);
  // spiral flutes
  for (let i = 0; i < 14; i++) {
    const t = i / 14, a = t * Math.PI * 5, rr_ = r * (1 - t) * 1.02;
    const f = B(g, r * 0.25, 0.05, len * 0.12, M.brass(), Math.cos(a) * rr_, Math.sin(a) * rr_, -len / 2 + t * len);
    f.rotation.z = a;
  }
  CZ(g, r * 1.1, len * 0.12, M.darkMetal(), 0, 0, -len / 2 - len * 0.06);
  return g;
}
function arm(p, a, b, r, m) { tube(p, a, b, r, m); S(p, r * 1.4, M.darkMetal(), ...a, 1, 1, 1, 12); S(p, r * 1.4, M.darkMetal(), ...b, 1, 1, 1, 12); }
function piston(p, a, b, r) {
  const mid = a.map((v, i) => (v + b[i]) / 2);
  tube(p, a, mid, r * 1.4, M.darkMetal()); tube(p, mid, b, r, L.mat('chrome', { color: 0xd8d8d8, metalness: 1, roughness: 0.2 }));
}
function windowsRow(p, w, h, n, x, y, z, ry = 0) {
  const m = windowsM(n, 1, { key: 'mw' + n + rand().toFixed(2), lit: 0.9 });
  const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); pl.position.set(x, y, z); pl.rotation.y = ry; p.add(pl); return pl;
}

// ---------------- SMALL: prospector ----------------
function small() {
  const g = new THREE.Group();
  const hull = P.cream(0.6);
  rbox(g, 1.7, 1.1, 3.6, 0.35, hull, 0, 0, 0);
  // nose taper
  const nose = C(g, 0.45, 0.75, 1.0, hull, 8, 0, -0.05, 2.25); nose.rotation.x = Math.PI / 2; nose.scale.x = 1.4;
  // cockpit canopy
  const can = S(g, 0.55, glassM(), 0, 0.5, 1.1, 1, 0.55, 1.3, 20);
  B(g, 0.06, 0.32, 1.3, M.brass(), 0, 0.62, 1.1);
  for (const z of [0.6, 1.1, 1.6]) { const rb = new THREE.Mesh(new THREE.TorusGeometry(0.5, 0.025, 6, 20, Math.PI), M.brass()); rb.position.set(0, 0.5, z); rb.scale.set(1, 0.55, 1); g.add(rb); }
  lamp(g, 0, 0.42, 1.65, 0xffd8a0, 0.06, 2);
  // ochre side armour with stripes
  for (const s of [-1, 1]) {
    rbox(g, 0.25, 0.8, 2.6, 0.08, P.ochre(0.5), s * 0.95, -0.05, -0.2);
    rivets(g, [s * 1.09, 0.3, -1.4], [s * 1.09, 0.3, 1.0], 10, 0.025);
    rivets(g, [s * 1.09, -0.4, -1.4], [s * 1.09, -0.4, 1.0], 10, 0.025);
    windowsRow(g, 0.8, 0.22, 3, s * 1.1, 0.05, 0.3, s * Math.PI / 2);
    lamp(g, s * 1.05, 0.0, 1.35, s < 0 ? 0xff4030 : 0x40ff80, 0.06, 3);
  }
  // drill boom
  B(g, 0.35, 0.35, 0.9, P.dark(), 0, -0.3, 2.6);
  piston(g, [0.25, -0.1, 1.9], [0.2, -0.3, 3.0], 0.05); piston(g, [-0.25, -0.1, 1.9], [-0.2, -0.3, 3.0], 0.05);
  drillBit(g, 0.32, 1.1, 0, -0.3, 3.6);
  // ore pod slung underneath
  const pod = CZ(g, 0.48, 2.0, P.ochre(0.5), 0, -0.85, -0.3, 20);
  for (const z of [-1.0, -0.3, 0.4]) CZ(g, 0.52, 0.1, M.darkMetal(), 0, -0.85, z, 20);
  B(g, 0.2, 0.5, 1.6, M.darkMetal(), 0, -0.55, -0.3);
  windowsRow(g, 0.3, 0.6, 1, 0.49, -0.85, -0.3, Math.PI / 2).material = glow(0xffa848, 1.0);
  // top greebles + antenna + scanner dish
  greebles(g, 0, 0.55, -0.9, 1.1, 1.4, 14, undefined, 0.9);
  C(g, 0.015, 0.015, 0.9, M.darkMetal(), 4, 0.4, 1.0, -1.1); lamp(g, 0.4, 1.45, -1.1, 0xff5030, 0.05);
  const dish = new THREE.Mesh(new THREE.SphereGeometry(0.3, 16, 8, 0, 7, 0, 1.1), M.brass()); dish.position.set(-0.45, 0.75, -0.8); dish.rotation.x = -0.9; dish.material.side = THREE.DoubleSide; g.add(dish);
  // engines
  for (const s of [-1, 1]) { thruster(g, 0.32, 1.1, { x: s * 0.55, y: 0.05, z: -2.1 }); }
  B(g, 2.2, 0.08, 0.5, M.darkMetal(), 0, -0.5, -1.6);
  for (const s of [-1, 1]) { const fin = B(g, 0.06, 0.6, 0.7, P.ochre(0.4), s * 1.1, -0.65, -1.5); fin.rotation.z = s * 0.4; }
  return g;
}

// ---------------- MEDIUM: harvester ----------------
function medium() {
  const g = new THREE.Group();
  // main keel
  rbox(g, 2.6, 1.4, 7.0, 0.4, P.cream(0.9), 0, 0, 0);
  rbox(g, 2.9, 0.5, 6.4, 0.2, P.ochre(0.8), 0, -0.75, -0.2);
  // hazard bands at front
  B(g, 2.62, 0.2, 0.2, M.hazard(), 0, 0.3, 3.4);
  // bridge forward-top
  rbox(g, 1.8, 0.9, 1.6, 0.3, P.cream(0.6), 0, 1.1, 2.3);
  windowsRow(g, 1.4, 0.32, 5, 0, 1.2, 3.12, 0).material = glow(0xffd090, 1.4);
  B(g, 1.5, 0.08, 0.15, M.brass(), 0, 1.42, 3.12);
  for (const s of [-1, 1]) windowsRow(g, 1.2, 0.26, 4, s * 0.91, 1.15, 2.3, s * Math.PI / 2);
  C(g, 0.02, 0.02, 1.2, M.darkMetal(), 4, 0.6, 2.0, 1.9); lamp(g, 0.6, 2.6, 1.9, 0xff5030, 0.06);
  // open ore hopper in the middle, full of ore
  const hop = new THREE.Group(); hop.position.set(0, 0.7, -0.4); g.add(hop);
  for (const [w, d, x, z] of [[2.4, 0.15, 0, 1.4], [2.4, 0.15, 0, -1.4], [0.15, 2.95, 1.2, 0], [0.15, 2.95, -1.2, 0]]) B(hop, w, 0.9, d, P.rustRed(0.5), x, 0.45, z);
  for (const x of [-1.2, -0.4, 0.4, 1.2]) { B(hop, 0.12, 0.95, 0.2, M.darkMetal(), x, 0.47, 1.45); B(hop, 0.12, 0.95, 0.2, M.darkMetal(), x, 0.47, -1.45); }
  oreFill(hop, 0, 0.6, 0, 2.1, 2.5, 46, 0.25);
  // conveyor from the arms up into the hopper
  const cv = tube(g, [0, 0.2, 3.7], [0, 1.55, 1.1], 0.05, M.darkMetal());
  { const a = new THREE.Vector3(0, 0.25, 3.6), b = new THREE.Vector3(0, 1.6, 1.1); const bl = L.beamBetween(a, b, 0.6, P.dark()); bl.scale.set(1, 1, 0.15); g.add(bl);
    for (let t = 0.1; t < 0.9; t += 0.16) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(0.13), ore()); r.position.lerpVectors(a, b, t).add(v(0, 0.15, 0)); g.add(r); } }
  // two articulated mining arms with grinder heads
  for (const s of [-1, 1]) {
    const sh = [s * 1.35, -0.1, 2.6], el = [s * 1.9, -0.5, 4.2], wr = [s * 1.2, -0.7, 5.4];
    C(g, 0.38, 0.38, 0.5, P.dark(), 16, s * 1.45, -0.1, 2.6).rotation.z = Math.PI / 2;
    arm(g, sh, el, 0.17, P.ochre(0.3)); arm(g, el, wr, 0.13, P.ochre(0.3));
    piston(g, [s * 1.3, 0.35, 2.4], [s * 1.75, -0.2, 3.9], 0.05);
    piston(g, [s * 1.95, -0.2, 4.0], [s * 1.4, -0.45, 5.1], 0.04);
    // grinder drum
    const gd = CX(g, 0.42, 0.7, M.darkMetal(), s * 1.05, -0.75, 5.75, 16);
    for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; const t = B(g, 0.7, 0.1, 0.1, M.brass(), s * 1.05, -0.75 + Math.sin(a) * 0.45, 5.75 + Math.cos(a) * 0.45); t.rotation.x = -a; }
    hose(g, [s * 1.3, 0.3, 2.2], [s * 1.7, -0.2, 4.4], [s * 1.2, -0.4, 5.5]);
  }
  // side detail: radiator fins, windows, ladders, lights
  for (const s of [-1, 1]) {
    for (let i = 0; i < 7; i++) B(g, 0.5, 0.75, 0.05, M.copper(), s * 1.5, 0.15, -2.2 + i * 0.14);
    windowsRow(g, 2.2, 0.25, 7, s * 1.31, 0.15, 0.4, s * Math.PI / 2);
    rivets(g, [s * 1.32, -0.25, -3.0], [s * 1.32, -0.25, 3.0], 24, 0.025);
    lamp(g, s * 1.45, -0.4, 3.2, s < 0 ? 0xff4030 : 0x40ff80, 0.07, 3);
    C(g, 0.45, 0.45, 1.6, P.copperP(0.3), 16, s * 1.25, 0.55, -2.6).rotation.x = Math.PI / 2; // side fuel tank
    for (const z of [-3.2, -2.6, -2.0]) CZ(g, 0.48, 0.06, M.darkMetal(), s * 1.25, 0.55, z);
  }
  greebles(g, 0, 0.7, 1.4, 1.8, 0.8, 10);
  greebles(g, 0, 0.7, -2.6, 1.6, 1.4, 14);
  // engines
  for (const [x, y] of [[-0.8, 0.1], [0.8, 0.1], [0, -0.6]]) thruster(g, 0.42, 1.3, { x, y, z: -3.9 });
  B(g, 2.4, 0.15, 0.4, M.brass(), 0, 0.65, -3.5);
  return g;
}
function hose(p, a, b, c) {
  const curve = new THREE.CatmullRomCurve3([v(...a), v(...b), v(...c)]);
  const m = new THREE.Mesh(new THREE.TubeGeometry(curve, 20, 0.045, 8), L.mat('hose', { color: 0x1e1c1a, roughness: 0.8 })); p.add(m);
}
function v(x, y, z) { return new THREE.Vector3(x, y, z); }

// ---------------- LARGE: mining barge ----------------
function large() {
  const g = new THREE.Group();
  // truss spine
  const sp = L.trussBeam(13, 1.4, P.steel(0.3)); sp.position.set(0, -0.7, -6.8); sp.rotation.y = -Math.PI / 2; g.add(sp);
  // spine keel plating under
  rbox(g, 1.6, 0.4, 13.4, 0.15, P.dark(1.2), 0, -0.9, -0.2);
  // front cutter head: rotating bucket wheel
  const head = new THREE.Group(); head.position.set(0, 0, 7.2); g.add(head);
  rbox(head, 3.4, 2.2, 1.6, 0.3, P.ochre(0.8), 0, 0, -0.6);
  B(head, 3.42, 0.22, 1.62, M.hazard(), 0, 0.9, -0.6);
  const wheel = new THREE.Group(); wheel.position.set(0, -0.2, 0.9); head.add(wheel);
  CX(wheel, 1.6, 0.4, P.ochre(0.5), 0, 0, 0, 32); CX(wheel, 1.75, 0.15, M.brass(), 0.25, 0, 0, 32); CX(wheel, 1.75, 0.15, M.brass(), -0.25, 0, 0, 32); CX(wheel, 0.5, 1.1, M.brass(), 0, 0, 0, 16);
  for (let i = 0; i < 10; i++) {
    const a = i / 10 * Math.PI * 2; const bk = new THREE.Group(); bk.position.set(0, Math.sin(a) * 1.7, Math.cos(a) * 1.7); bk.rotation.x = -a; wheel.add(bk);
    B(bk, 0.9, 0.5, 0.45, P.rustRed(0.3), 0, 0, 0);
    for (let k = -1; k <= 1; k++) { const t = new THREE.Mesh(new THREE.ConeGeometry(0.07, 0.3, 6), M.metal()); t.position.set(k * 0.3, 0.1, 0.3); t.rotation.x = Math.PI / 2; bk.add(t); }
    B(wheel, 0.15, 0.1, 1.6, M.darkMetal(), 0, Math.sin(a) * 0.8, Math.cos(a) * 0.8).rotation.x = -a + Math.PI / 2;
  }
  for (const s of [-1, 1]) { B(head, 0.3, 0.3, 2.0, P.dark(), s * 0.75, -0.2, 0.3); piston(head, [s * 1.2, 0.8, -1.0], [s * 0.75, 0.1, 0.8], 0.07); }
  // ore holds: three open bins along the spine
  for (let i = 0; i < 3; i++) {
    const hz = 3.4 - i * 3.0; const h = new THREE.Group(); h.position.set(0, 0.3, hz); g.add(h);
    rbox(h, 3.4, 1.4, 2.6, 0.12, i === 1 ? P.rustRed(0.6) : P.cream(0.6), 0, 0, 0);
    B(h, 3.0, 0.1, 2.2, L.M.black(), 0, 0.65, 0);
    oreFill(h, 0, 0.6, 0, 2.8, 2.0, 44, 0.28);
    for (const s of [-1, 1]) { rivets(h, [s * 1.72, 0.55, -1.2], [s * 1.72, 0.55, 1.2], 12, 0.03); rivets(h, [s * 1.72, -0.55, -1.2], [s * 1.72, -0.55, 1.2], 12, 0.03); windowsRow(h, 1.6, 0.22, 6, s * 1.71, 0.0, 0, s * Math.PI / 2); }
    B(h, 3.45, 0.18, 0.2, M.brass(), 0, 0.72, 1.32); B(h, 3.45, 0.18, 0.2, M.brass(), 0, 0.72, -1.32);
  }
  // gantry crane over the holds
  const gz = 1.9;
  for (const s of [-1, 1]) { const col = L.trussColumn(0.35, 2.3, M.yellow()); col.position.set(s * 1.9, 0.3, gz); g.add(col); }
  B(g, 4.1, 0.3, 0.4, M.yellow(), 0, 2.7, gz); B(g, 0.6, 0.45, 0.6, P.dark(), 0.5, 2.4, gz); tube(g, [0.5, 2.2, gz], [0.5, 1.4, gz], 0.02, M.darkMetal());
  B(g, 0.4, 0.3, 0.4, M.yellow(), 0.5, 1.3, gz); lamp(g, -1.9, 2.9, gz, 0xff5030, 0.07);
  // ore chute + conveyor running back to the refinery
  { const a = v(0, 1.3, 6.4), b = v(0, 1.3, -4.2); const bl = L.beamBetween(a, b, 0.5, P.dark()); bl.scale.set(1, 1, 0.2); g.add(bl);
    for (let t = 0.05; t < 0.95; t += 0.06) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(0.11), ore()); r.position.lerpVectors(a, b, t).add(v(0, 0.12, 0)); g.add(r); }
    for (let z = 5.5; z > -4; z -= 1.5) { B(g, 0.08, 0.6, 0.08, M.darkMetal(), 0.3, 1.0, z); B(g, 0.08, 0.6, 0.08, M.darkMetal(), -0.3, 1.0, z); } }
  // refinery block + bridge tower at the rear
  const rf = new THREE.Group(); rf.position.set(0, 0.2, -5.4); g.add(rf);
  rbox(rf, 3.8, 2.2, 3.0, 0.3, P.cream(0.9), 0, 0, 0);
  B(rf, 3.82, 0.25, 3.02, M.hazard(), 0, -0.8, 0);
  for (const s of [-1, 1]) { windowsRow(rf, 2.4, 0.3, 8, s * 1.91, 0.45, 0, s * Math.PI / 2); windowsRow(rf, 2.4, 0.3, 8, s * 1.91, -0.1, 0, s * Math.PI / 2); }
  for (const x of [-1.1, 0, 1.1]) { C(rf, 0.28, 0.32, 1.6, P.copperP(0.3), 14, x, 1.9, -0.8); C(rf, 0.34, 0.34, 0.12, M.darkMetal(), 14, x, 2.7, -0.8); }
  L.smokePuffs && rf.add(L.smokePuffs(0, 2.9, -0.8, 4, 0.35));
  // bridge
  rbox(rf, 2.0, 1.2, 1.6, 0.25, P.cream(0.6), 0, 1.75, 0.6);
  windowsRow(rf, 1.7, 0.35, 6, 0, 1.85, 1.41, 0).material = glow(0xffd090, 1.4);
  B(rf, 2.1, 0.1, 1.7, M.brass(), 0, 2.4, 0.6);
  greebles(rf, 0, 2.45, 0.6, 1.6, 1.2, 10);
  C(rf, 0.02, 0.02, 1.8, M.darkMetal(), 4, -0.7, 3.3, 0.4); lamp(rf, -0.7, 4.2, 0.4, 0xff5030, 0.07);
  const dish = new THREE.Mesh(new THREE.SphereGeometry(0.5, 16, 8, 0, 7, 0, 1.1), L.mat('dishB', { map: L.tex.brass(), metalness: 0.85, roughness: 0.35, side: THREE.DoubleSide })); dish.position.set(0.8, 2.9, 0.2); dish.rotation.x = -0.8; rf.add(dish);
  for (const s of [-1, 1]) { for (let i = 0; i < 9; i++) B(rf, 0.6, 1.4, 0.05, M.copper(), s * 2.2, 0.1, -1.2 + i * 0.3); }
  // tractor emitters on the sides holding loose rocks
  for (const s of [-1, 1]) {
    C(g, 0.3, 0.45, 0.5, P.dark(), 12, s * 1.95, -0.6, 4.6).rotation.z = s * Math.PI / 2;
    const beam = new THREE.Mesh(new THREE.CylinderGeometry(0.35, 1.0, 2.6, 16, 1, true), new THREE.MeshBasicMaterial({ color: BLUE, transparent: true, opacity: 0.13, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide }));
    beam.rotation.z = -s * Math.PI / 2; beam.position.set(s * 3.4, -0.6, 4.6); g.add(beam);
    rock(g, 0.55, { x: s * 4.9, y: -0.6, z: 4.6, ore: 3, seedOff: s * 3 });
    lamp(g, s * 2.2, -0.6, 4.6, BLUE, 0.15, 3);
  }
  // engines: four big in a cluster + manoeuvre pods
  for (const [x, y] of [[-1.0, 0.6], [1.0, 0.6], [-1.0, -0.6], [1.0, -0.6]]) thruster(g, 0.55, 1.6, { x, y: y + 0.2, z: -7.6 });
  for (const s of [-1, 1]) { lamp(g, s * 2.0, 1.2, -6.8, s < 0 ? 0xff4030 : 0x40ff80, 0.09, 3); }
  return g;
}

// ---------------- staging: one ship per render (?ship=s|m|l), composed into a grid ----------------
const which = new URLSearchParams(location.search).get('ship') || 'l';
const RY = 0.62;
const cfg = {
  s: { make: small, rockR: 0.9, dist: 4.85, cut: 4.05, ore: 5, s: 0.8, cam: [0.6, 5.2, 12.5], look: [1.2, -0.2, 1.0] },
  m: { make: medium, rockR: 1.7, dist: 7.9, cut: 6.4, ore: 8, s: 1.1, cam: [1.0, 8.0, 19.5], look: [1.8, -0.3, 1.6] },
  l: { make: large, rockR: 2.6, dist: 11.7, cut: 8.9, ore: 12, s: 1.5, cam: [-1, 11, 26], look: [2.6, -0.8, 1.2] },
}[which];
const ship = cfg.make(); ship.rotation.y = RY; scene.add(shadow(ship));
const fx = Math.sin(RY), fz = Math.cos(RY);
rock(scene, cfg.rockR, { x: fx * cfg.dist, y: -0.3, z: fz * cfg.dist, ore: cfg.ore, seedOff: 3, detail: 4 });
sparks(scene, fx * cfg.cut, -0.4, fz * cfg.cut, 16 + 8 * cfg.s, cfg.s);
dust(scene, fx * cfg.cut, -0.4, fz * cfg.cut, 3 + 2 * cfg.s, 0.6 * cfg.s);
const K = which === 'l' ? 0.8 : 0.88; camera.position.set(...cfg.cam.map((c, i) => cfg.look[i] + (c - cfg.look[i]) * K));
camera.lookAt(...cfg.look);
St.render();
L.done();
