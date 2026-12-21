// C19 Freighter: spine bar with cargo clamped on it, in small / medium / large (forward = +z). ?ship=s|m|l
import { L, THREE, M, rr, rand, pick, studio, stars, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, thruster, glow, glassM, windowsM, containerM, BLUE, shadow } from './_industry.js';

L.seed(1919);
const St = studio({ exposure: 0.85, key: 2.2, size: 30 });
const { scene, camera } = St;
stars(scene);
const which = new URLSearchParams(location.search).get('ship') || 'm';
function winRow(p, w, h, n, x, y, z, ry = 0) { const m = windowsM(n, 1, { key: 'f19' + n + rand().toFixed(2), lit: 0.9 }); const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); pl.position.set(x, y, z); pl.rotation.y = ry; p.add(pl); return pl; }
const CCOL = [0x8e3a22, 0x3f6e6a, 0xc89838, 0x34465c, 0x5e6232, 0xb06a40, 0x6a2a2a, 0xa8a090];

function spine(p, z0, z1, w = 0.7) {
  const len = z1 - z0; const t = L.trussBeam(len, w, P.steel(0.2)); t.rotation.y = -Math.PI / 2; t.position.set(0, -w / 2, z0); p.add(t);
  // power conduit + light strip along the spine
  CZ(p, 0.06, len, M.copper(), 0.0, w / 2 + 0.05, (z0 + z1) / 2, 8);
  for (let z = z0 + 0.6; z < z1; z += 1.4) lamp(p, 0, w / 2 + 0.12, z, 0xffc070, 0.035, 2.5);
}
function container(p, x, y, z, l = 2.3, col = pick(CCOL)) {
  B(p, 1.15, 1.15, l, containerM(col, 'k' + Math.floor(rand() * 4)), x, y, z);
  // end frames + door bars
  for (const e of [-1, 1]) { B(p, 1.2, 1.2, 0.08, M.darkMetal(), x, y, z + e * l / 2); }
  for (const dx of [-0.25, 0.25]) B(p, 0.04, 1.05, 0.04, M.metal(), x + dx, y, z + l / 2 + 0.06);
}
function clampRing(p, z, r = 1.3) {
  // square clamp frame holding the four cargo stacks to the spine
  for (const [w, h, x, y] of [[2 * r, 0.08, 0, r], [2 * r, 0.08, 0, -r], [0.08, 2 * r, r, 0], [0.08, 2 * r, -r, 0]]) B(p, w, h, 0.12, P.ochre(0.3), x, y, z);
  for (const [x, y] of [[r, r], [-r, r], [r, -r], [-r, -r]]) { S(p, 0.12, M.brass(), x, y, z, 1, 1, 1, 8); }
  B(p, 0.2, 2 * r, 0.1, M.darkMetal(), 0, 0, z); B(p, 2 * r, 0.2, 0.1, M.darkMetal(), 0, 0, z);
  lamp(p, r + 0.1, r + 0.1, z, 0xff5030, 0.05);
}
function cargoSeg(p, z, kind, l = 2.0) {
  const Q = [[0.68, 0.68], [-0.68, 0.68], [0.68, -0.68], [-0.68, -0.68]];
  if (kind === 'box') for (const [x, y] of Q) { if (rand() < 0.1) continue; container(p, x, y, z, l - 0.15); }
  else if (kind === 'tank') for (const [x, y] of Q) {
    CZ(p, 0.58, l - 0.4, P.steel(0.4), x, y, z, 20);
    for (const e of [-1, 1]) { const cap = S(p, 0.58, P.steel(0.3), x, y, z + e * (l - 0.4) / 2, 1, 1, 0.45, 16); }
    for (const dz of [-0.5, 0.5]) CZ(p, 0.61, 0.08, M.brass(), x, y, z + dz, 20);
    B(p, 0.1, 0.4, 0.1, glow(0x80d0ff, 1.5), x + Math.sign(x) * 0.58, y, z);
  } else if (kind === 'bulk') for (const [x, y] of Q) {
    const h = C(p, 0.6, 0.45, l - 0.3, P.rustRed(0.4), 6, x, y, z); h.rotation.x = Math.PI / 2;
    for (const dz of [-0.6, 0, 0.6]) { const r = C(p, 0.63, 0.63, 0.08, M.darkMetal(), 6, x, y, z + dz); r.rotation.x = Math.PI / 2; }
  } else if (kind === 'crate') for (const [x, y] of Q) {
    for (let k = 0; k < 2; k++) B(p, 1.1, 1.1, (l - 0.3) / 2 - 0.05, L.M.wood(), x, y, z - (l - 0.3) / 4 + k * (l - 0.3) / 2);
    B(p, 1.14, 0.05, l - 0.3, L.M.black(), x, y, z); B(p, 0.05, 1.14, l - 0.3, L.M.black(), x, y, z);
  }
  clampRing(p, z - l / 2 + 0.05); clampRing(p, z + l / 2 - 0.05);
}
function cab(p, z, s = 1, big = false) {
  const g = new THREE.Group(); g.position.z = z; g.scale.setScalar(s); p.add(g);
  rbox(g, 2.6, 2.0, 2.2, 0.45, P.cream(0.6), 0, 0, 0);
  B(g, 2.62, 0.22, 2.0, M.hazard(), 0, -0.55, 0);
  // wedge nose
  const n = C(g, 0.5, 0.85, 1.0, P.cream(0.5), 8, 0, -0.4, 1.5); n.rotation.x = Math.PI / 2; n.rotation.y = Math.PI / 8; n.scale.set(1.15, 1, 0.8);
  C(g, 0.52, 0.52, 0.12, M.brass(), 8, 0, -0.4, 2.0).rotation.x = Math.PI / 2;
  // bridge glass band
  const gl = B(g, 2.0, 0.42, 0.1, glow(0xffd090, 1.3), 0, 0.45, 1.12);
  for (const x of [-0.6, -0.2, 0.2, 0.6]) B(g, 0.05, 0.46, 0.12, M.darkMetal(), x, 0.45, 1.14);
  B(g, 2.2, 0.08, 0.3, M.brass(), 0, 0.72, 1.1);
  for (const sd of [-1, 1]) { winRow(g, 1.4, 0.24, 5, sd * 1.31, 0.1, 0, sd * Math.PI / 2); lamp(g, sd * 1.35, -0.4, 1.0, sd < 0 ? 0xff4030 : 0x40ff80, 0.07); rivets(g, [sd * 1.31, -0.8, -0.9], [sd * 1.31, -0.8, 0.9], 9, 0.025); }
  greebles(g, 0, 1.0, -0.3, 1.8, 1.2, 12);
  C(g, 0.015, 0.015, 1.0, M.darkMetal(), 4, 0.6, 1.5, -0.5); lamp(g, 0.6, 2.0, -0.5, 0xff5030, 0.05);
  if (big) {
    rbox(g, 1.6, 0.9, 1.2, 0.25, P.cream(0.4), 0, 1.4, -0.3);
    winRow(g, 1.3, 0.3, 5, 0, 1.45, 0.31, 0).material = glow(0xffd090, 1.3);
    const dish = new THREE.Mesh(new THREE.SphereGeometry(0.35, 16, 8, 0, 7, 0, 1.1), L.mat('dish19', { map: L.tex.brass(), metalness: 0.85, roughness: 0.35, side: THREE.DoubleSide })); dish.position.set(-0.5, 2.1, -0.5); dish.rotation.x = -0.8; g.add(dish);
  }
  return g;
}
function engineBlock(p, z, n, s = 1) {
  const g = new THREE.Group(); g.position.z = z; g.scale.setScalar(s); p.add(g);
  rbox(g, 2.8, 2.2, 1.8, 0.35, P.ochre(0.6), 0, 0, 0);
  B(g, 2.82, 0.2, 1.82, M.hazard(), 0, 0.85, 0);
  for (const sd of [-1, 1]) { for (let k = 0; k < 6; k++) B(g, 0.6, 1.4, 0.04, M.copper(), sd * 1.75, 0, -0.6 + k * 0.24); winRow(g, 1.0, 0.22, 3, sd * 1.41, 0.3, 0, sd * Math.PI / 2); }
  const pos = n === 1 ? [[0, 0]] : n === 2 ? [[-0.7, 0], [0.7, 0]] : n === 3 ? [[-0.75, 0.4], [0.75, 0.4], [0, -0.5]] : [[-0.7, 0.5], [0.7, 0.5], [-0.7, -0.5], [0.7, -0.5]];
  for (const [x, y] of pos) thruster(g, n >= 3 ? 0.42 : 0.5, 1.2, { x, y, z: -1.4 });
  greebles(g, 0, 1.1, 0, 2.2, 1.2, 10);
  return g;
}
function freighter(kind) {
  const g = new THREE.Group();
  if (kind === 's') {
    spine(g, -3.0, 2.6); cargoSeg(g, 1.15, 'box'); cargoSeg(g, -1.35, 'crate');
    cab(g, 3.6, 0.8); engineBlock(g, -3.6, 2, 0.8);
  } else if (kind === 'm') {
    spine(g, -5.6, 5.2); cargoSeg(g, 3.8, 'box'); cargoSeg(g, 1.3, 'tank'); cargoSeg(g, -1.2, 'box'); cargoSeg(g, -3.7, 'crate');
    cab(g, 6.3, 1.0, true); engineBlock(g, -6.4, 3, 1.0);
  } else {
    spine(g, -8.9, 8.2, 0.9);
    const kinds = ['box', 'tank', 'box', 'bulk', 'box', 'tank', 'crate'];
    for (let i = 0; i < kinds.length; i++) cargoSeg(g, 6.9 - i * 2.5, kinds[i]);
    cab(g, 9.5, 1.25, true); engineBlock(g, -9.9, 4, 1.35);
    // radiator wings + side tugs on the spine
    for (const sd of [-1, 1]) {
      const w = B(g, 3.0, 0.06, 2.6, L.mat('rad19', { map: L.tex.metal([3, 3], [120, 70, 40]), metalness: 0.6, roughness: 0.4 }), sd * 3.4, 0, -6.7);
      tube(g, [sd * 1.7, 0, -6.7], [sd * 2.0, 0, -6.7], 0.1, M.darkMetal());
      for (let k = 0; k < 6; k++) B(g, 2.9, 0.08, 0.04, M.brass(), sd * 3.4, 0.03, -7.8 + k * 0.45);
      lamp(g, sd * 4.9, 0.1, -6.7, sd < 0 ? 0xff4030 : 0x40ff80, 0.08);
    }
  }
  return g;
}
const f = freighter(which); f.rotation.y = 0.62; scene.add(shadow(f));
const cams = { s: [[-1, 6.5, 14.5], [0.5, -0.2, 0.2], 1], m: [[-2, 9.5, 21], [0.8, -0.2, 0.2], 1], l: [[-2.6, 10.5, 24], [1.0, -0.4, 0.2], 1] }[which];
camera.position.set(...cams[0]); camera.lookAt(...cams[1]);
St.render();
L.done();
