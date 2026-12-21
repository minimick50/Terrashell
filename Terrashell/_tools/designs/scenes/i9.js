// I9 Tree: the great tree now grows inside a Terrashell, with layered leaf canopies, treehouses, lanterns and a garden.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 909, exposure: 0.85, key: 2.1, size: 16 });
const { scene, camera } = S;

const T = P.terrashell({ R: 13, cut: 0.2, ground: 'grass', base: 'metal', baseDepth: 0.8 });
scene.add(T.g);
const gr = T.groundR;

L.seed(77);
const tr = P.tree({ h: 7.4, trunkR: 0.65, levels: 3, spread: 1.25, leaves: 420, leafSize: 0.25, clumpR: 1.0, leafLimit: 26000, hue: [0.21, 0.3], sat: [0.45, 0.72], lum: [0.12, 0.28], autumn: 0.06, barkCol: 0x7a5a40 });
tr.scale.set(1.55, 0.86, 1.55); scene.add(tr);
// treehouses on the big limbs
const tips = tr.userData.tips;
function treehouse(x, y, z, ry, s = 1) {
  const g = new THREE.Group(); g.position.set(x, y, z); g.rotation.y = ry; g.scale.setScalar(s); scene.add(g);
  g.add(cyl(0.9, 0.9, 0.12, M.wood(), 16, 0, 0, 0));
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; g.add(box(0.04, 0.35, 0.04, M.wood(), Math.cos(a) * 0.85, 0.2, Math.sin(a) * 0.85)); }
  { const t = new THREE.Mesh(new THREE.TorusGeometry(0.85, 0.025, 5, 32), M.wood()); t.rotation.x = Math.PI / 2; t.position.y = 0.37; g.add(t); }
  const hut = L.building({ w: 0.9, h: 0.8, d: 0.8, wall: [130, 92, 58], lit: 0.9, roof: 'pitched', key: 'th' + x }); hut.position.set(0.1, 0.06, -0.1); g.add(hut);
  for (const a of [0.7, 2.4, 4.0]) { const b = L.beamBetween(new THREE.Vector3(Math.cos(a) * 0.7, -0.05, Math.sin(a) * 0.7), new THREE.Vector3(Math.cos(a) * 0.2, -1.0, Math.sin(a) * 0.2), 0.07, M.wood()); g.add(b); }
  const ln = P.lamp(0xffc070, 0.06); ln.position.set(0.8, -0.2, 0.3); g.add(ln);
  L.shadowAll(g);
  return g;
}
treehouse(0.9, 4.2, 0.4, 0.3, 1.1);
treehouse(-1.4, 6.4, -0.6, 2.0, 0.9);
// rope bridge + ladder
for (let i = 0; i < 12; i++) { const t = i / 11; const p = new THREE.Vector3(0.9, 4.2, 0.4).lerp(new THREE.Vector3(-1.4, 6.4, -0.6), t); p.y -= Math.sin(t * Math.PI) * 0.4; scene.add(box(0.4, 0.04, 0.12, M.wood(), p.x, p.y, p.z)); }
for (let i = 0; i < 9; i++) scene.add(box(0.45, 0.04, 0.05, M.wood(), 1.9, 0.3 + i * 0.45, 1.1));
for (const dx of [-0.22, 0.22]) scene.add(L.beamBetween(new THREE.Vector3(1.9 + dx, 0, 1.1), new THREE.Vector3(1.6 + dx, 4.15, 0.9), 0.025, M.wood()));
// hanging lanterns in the canopy
for (let i = 0; i < 18; i++) {
  const t = tips[Math.floor(rand() * tips.length)].clone().multiply(tr.scale); const y = t.y - rr(0.8, 1.6);
  scene.add(L.cyl(0.006, 0.006, t.y - y, M.black(), 3, t.x, (t.y + y) / 2, t.z));
  const l = P.lamp(pick([0xffc070, 0xffd890, 0xff9a50]), 0.07); l.position.set(t.x, y, t.z); scene.add(l);
}
// garden: paths, beds, benches, pond, people
const pathM = new THREE.MeshStandardMaterial({ map: L.tex.paving([1, 1]), color: 0xb8a890, roughness: 0.9 });
const ring = new THREE.Mesh(new THREE.RingGeometry(3.2, 3.9, 64), new THREE.MeshStandardMaterial({ map: L.tex.paving([12, 1]), color: 0xc0ae90, roughness: 0.9 })); ring.rotation.x = -Math.PI / 2; ring.position.y = 0.02; ring.receiveShadow = true; scene.add(ring);
for (const a of [0.4, 2.1, 3.7, 5.2]) { const p = box(0.7, 0.03, gr - 3.9, pathM, Math.cos(a) * (3.9 + (gr - 3.9) / 2), 0.02, Math.sin(a) * (3.9 + (gr - 3.9) / 2)); p.rotation.y = -a + Math.PI / 2; p.receiveShadow = true; scene.add(p); }
{ const pond = new THREE.Mesh(new THREE.CircleGeometry(1.4, 40), new THREE.MeshStandardMaterial({ color: 0x1a3a50, roughness: 0.05, metalness: 0.4, emissive: 0x0a2030, emissiveIntensity: 0.6 })); pond.rotation.x = -Math.PI / 2; pond.position.set(-5.5, 0.03, 3.4); scene.add(pond);
  for (let i = 0; i < 18; i++) { const a = i / 18 * Math.PI * 2; const st = P.rockMesh(0.2, { detail: 2, seed: i }); st.position.set(-5.5 + Math.cos(a) * 1.45, 0.05, 3.4 + Math.sin(a) * 1.45); scene.add(st); } }
const flowerCols = [0xd84a4a, 0xe8c040, 0xf0f0e0, 0xb060c0, 0xe07a30];
for (let b = 0; b < 7; b++) {
  const a = b / 7 * Math.PI * 2 + 0.25, r = 6.3;
  const bx = Math.cos(a) * r, bz = Math.sin(a) * r;
  const bed = cyl(0.9, 0.95, 0.2, M.wood(), 14, bx, 0.1, bz); scene.add(bed); scene.add(cyl(0.85, 0.85, 0.05, M.dirt(), 14, bx, 0.2, bz));
  const fc = pick(flowerCols);
  for (let i = 0; i < 26; i++) { const fa = rand() * 6.28, fr = Math.sqrt(rand()) * 0.75; const f = new THREE.Mesh(new THREE.IcosahedronGeometry(0.06, 0), L.M.cloth(fc)); f.position.set(bx + Math.cos(fa) * fr, 0.28 + rand() * 0.1, bz + Math.sin(fa) * fr); scene.add(f); }
}
for (const a of [1.2, 3.0, 4.4]) { const g = new THREE.Group(); g.position.set(Math.cos(a) * 4.4, 0, Math.sin(a) * 4.4); g.rotation.y = -a - Math.PI / 2; scene.add(g); g.add(box(1.1, 0.06, 0.35, M.wood(), 0, 0.4, 0)); g.add(box(1.1, 0.3, 0.05, M.wood(), 0, 0.6, -0.16)); for (const x of [-0.45, 0.45]) g.add(box(0.06, 0.4, 0.3, M.darkMetal(), x, 0.2, 0)); L.shadowAll(g); }
for (let i = 0; i < 10; i++) { const a = rr(0, 6.28), r = rr(3.3, 8.5); const pp = L.person({ hat: pick(['hair', 'cap', 'flat']) }); pp.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); pp.rotation.y = rand() * 6; scene.add(pp); }
// small cottages at the edge
for (const [a, w] of [[2.6, 2.2], [3.3, 1.8], [5.9, 2.0]]) { const b = L.building({ w, h: 1.6, d: 1.6, wall: pick([[180, 160, 130], [140, 100, 70], [170, 140, 100]]), lit: 0.8, roof: 'pitched', key: 'tc' + a }); b.position.set(Math.cos(a) * 8.6, 0, Math.sin(a) * 8.6); b.rotation.y = -a + Math.PI / 2; scene.add(b); }
for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; const lp = L.lampPost(1.3); lp.position.set(Math.cos(a) * 4.1, 0, Math.sin(a) * 4.1); scene.add(lp); }
scene.add(P.grassTufts(gr - 0.3, 6000, (x, z) => { const r = Math.hypot(x, z); return r > 1.2 && (r < 3.1 || r > 4.0) && Math.hypot(x + 5.5, z - 3.4) > 1.6; }));
L.pointGlow(scene, 0, 3, 2, 0xffb060, 4, 7);

camera.position.set(0, 19, 50);
camera.lookAt(0, 2.2, 0);
P.finish(S);
