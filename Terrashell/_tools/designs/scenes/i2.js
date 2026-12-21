// I2 Stone hand: seat of the Ossuary Choir, a necromancer faction. The hand cups their Terrashell town; crypts, ossuary spires and a pier sit on the rock below.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 202, exposure: 0.85, key: 1.9, size: 22, fill: 0x88aacc, fillI: 0.5 });
const { scene, camera } = S;
const stone = P.detailMat({ color: 0x9a907c, roughness: 0.9 }, { tex: P.detail.rock(), scale: 0.45, bump: 2.0, mixAmt: 0.55 }), carved = P.necroStone(), verd = P.verdigris();

// --- rock island ---
const RI = 9.5;
const rock = P.rockMesh(RI, { detail: 6, seed: 22, rough: 0.12, freq: 2.6, ridge: 0.3, flatTop: 0, bottomDepth: 0.85, taper: 0.7, colorFn: P.strataColors([[0.42, 0.4, 0.38], [0.3, 0.29, 0.29], [0.5, 0.48, 0.44], [0.26, 0.25, 0.27], [0.38, 0.35, 0.32]], 3, 8) });
scene.add(rock);
{ const top = new THREE.Mesh(new THREE.CircleGeometry(RI * 0.9, 64), new THREE.MeshStandardMaterial({ map: L.tex.paving([14, 14]), color: 0x8a847a, roughness: 0.95 })); top.rotation.x = -Math.PI / 2; top.position.y = 0.01; top.receiveShadow = true; scene.add(top); }

// --- the hand ---
const H = new THREE.Group(); scene.add(H);
const PY = 6.0; // palm height
// wrist / forearm out of the rock
{
  const pts = []; for (let i = 0; i <= 12; i++) { const t = i / 12; pts.push(new THREE.Vector2(2.9 - t * 0.5 + Math.sin(t * 9) * 0.05 - (t > 0.85 ? (t - 0.85) * 4 : 0), -0.5 + t * (PY - 0.1))); }
  const fa = new THREE.Mesh(new THREE.LatheGeometry(pts, 40), stone); H.add(fa);
  for (const [y, r] of [[1.6, 2.82], [2.3, 2.74]]) { const b = cyl(r, r, 0.45, P.glyphMat(), 40, 0, y, 0, true); H.add(b); const t = new THREE.Mesh(new THREE.TorusGeometry(r, 0.08, 6, 48), verd); t.rotation.x = Math.PI / 2; t.position.y = y + 0.25; H.add(t); }
  // tendons
  for (let i = 0; i < 5; i++) { const a = Math.PI * (0.3 + i * 0.1) ; H.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * 2.55, 2.8, Math.sin(a) * 2.55), new THREE.Vector3(Math.cos(a) * 2.45, PY - 0.6, Math.sin(a) * 2.45), 0.25, stone)); }
}
for (let i = 0; i < 14; i++) { const a = rand() * 6.28; const rb = P.rockMesh(rr(0.3, 0.8), { detail: 2, seed: i + 40, colorFn: P.rockColors([0.5, 0.48, 0.44], [0.6, 0.57, 0.5], [0.3, 0.3, 0.3], i) }); rb.position.set(Math.cos(a) * rr(2.8, 3.8), 0.1, Math.sin(a) * rr(2.8, 3.8)); scene.add(rb); }
// palm
{
  const palm = new THREE.Mesh(new THREE.SphereGeometry(1, 40, 24), stone); palm.scale.set(3.7, 1.5, 3.5); palm.position.y = PY; H.add(palm);
  const heel = new THREE.Mesh(new THREE.SphereGeometry(1, 24, 16), stone); heel.scale.set(1.8, 1.1, 1.4); heel.position.set(1.6, PY - 0.2, 2.2); H.add(heel);
  const heel2 = heel.clone(); heel2.position.set(-1.8, PY - 0.2, 2.0); H.add(heel2);
}
// fingers: splay out round the bubble and curl over it
function finger(ang, len, rad) {
  const g = new THREE.Group(); H.add(g);
  const pts = [[3.2, PY + 0.3], [4.9, PY + 1.4 * len], [5.3, PY + 3.2 * len], [4.6, PY + 4.8 * len], [3.3, PY + 5.7 * len]];
  const V = pts.map(([r, y]) => new THREE.Vector3(Math.cos(ang) * r, y, Math.sin(ang) * r));
  for (let i = 0; i < V.length - 1; i++) {
    const r0 = rad * (1 - i * 0.11), r1 = rad * (1 - (i + 1) * 0.11);
    const d = new THREE.Vector3().subVectors(V[i + 1], V[i]); const L_ = d.length();
    const c = new THREE.Mesh(new THREE.CylinderGeometry(r1 * 0.88, r0 * 0.88, L_, 18), stone);
    c.position.copy(V[i]).add(V[i + 1]).multiplyScalar(0.5); c.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d.normalize()); g.add(c);
    const k = new THREE.Mesh(new THREE.SphereGeometry(r1 * 1.02, 18, 12), stone); k.position.copy(V[i + 1]); g.add(k);
    if (i === 1 || i === 2) { const band = new THREE.Mesh(new THREE.CylinderGeometry(r0 * 0.92, r0 * 0.92, 0.28, 18, 1, true), P.glyphMat()); band.position.copy(c.position); band.quaternion.copy(c.quaternion); g.add(band); }
  }
  const k0 = new THREE.Mesh(new THREE.SphereGeometry(rad * 1.08, 18, 12), stone); k0.position.copy(V[0]); g.add(k0);
  const tip = V.at(-1); const nail = new THREE.Mesh(new THREE.SphereGeometry(rad * 0.62, 12, 8, 0, 6.28, 0, 1.2), verd); nail.position.copy(tip); nail.lookAt(tip.x * 2, tip.y + 1.5, tip.z * 2); g.add(nail);
  return g;
}
const fa0 = -Math.PI / 2; // back is -z
finger(fa0 - 1.05, 0.9, 0.78); finger(fa0 - 0.36, 1.05, 0.86); finger(fa0 + 0.34, 1.02, 0.84); finger(fa0 + 1.0, 0.85, 0.74);
// thumb from the front-left
{
  const g = new THREE.Group(); H.add(g);
  const ang = Math.PI * 0.78;
  const V = [[3.0, PY - 0.2], [4.9, PY + 0.9], [5.3, PY + 2.6], [4.4, PY + 3.7]].map(([r, y], i) => new THREE.Vector3(Math.cos(ang + i * 0.1) * r, y, Math.sin(ang + i * 0.1) * r));
  for (let i = 0; i < V.length - 1; i++) {
    const rad = 1.05 - i * 0.12; const d = new THREE.Vector3().subVectors(V[i + 1], V[i]);
    const c = new THREE.Mesh(new THREE.CylinderGeometry(rad * 0.9, rad, d.length(), 18), stone); c.position.copy(V[i]).add(V[i + 1]).multiplyScalar(0.5); c.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d.normalize()); g.add(c);
    const k = new THREE.Mesh(new THREE.SphereGeometry(rad * 0.92, 18, 12), stone); k.position.copy(V[i + 1]); g.add(k);
    if (i === 1) { const band = new THREE.Mesh(new THREE.CylinderGeometry(rad * 0.95, rad * 0.95, 0.3, 18, 1, true), P.glyphMat()); band.position.copy(c.position); band.quaternion.copy(c.quaternion); g.add(band); }
  }
  const tip = V.at(-1); const nail = new THREE.Mesh(new THREE.SphereGeometry(0.45, 12, 8, 0, 6.28, 0, 1.2), verd); nail.position.copy(tip); nail.lookAt(tip.x * 2, tip.y + 1.5, tip.z * 2); g.add(nail);
}
L.shadowAll(H);

// --- the Terrashell town in the palm ---
const T = P.terrashell({ R: 4.5, cut: 0.3, ground: 'bone', base: 'metal', baseDepth: 0.5, glass: { tint: 0xa8e8c0, rim: 0xd8ffe8 } });
T.g.position.y = PY + 1.95; scene.add(T.g);
const town = new THREE.Group(); T.g.add(town);
{
  L.seed(21);
  const gr = T.groundR, RR = T.R, cc = T.c;
  const domeH = (r) => Math.sqrt(Math.max(0, RR * RR - r * r)) - cc;
  const pm = new THREE.MeshStandardMaterial({ map: L.tex.paving([1, 5]), color: 0x8a8478, roughness: 0.9 });
  const lanes = [0.4, 0.4 + Math.PI / 2, 0.4 + Math.PI, 0.4 + Math.PI * 1.5];
  for (const a of lanes) { const ln = box(gr - 0.9, 0.03, 0.42, pm, Math.cos(a) * (gr / 2 + 0.35), 0.016, Math.sin(a) * (gr / 2 + 0.35)); ln.rotation.y = -a; ln.receiveShadow = true; town.add(ln); }
  { const rg = new THREE.Mesh(new THREE.RingGeometry(1.0, 1.35, 48), pm); rg.rotation.x = -Math.PI / 2; rg.position.y = 0.017; town.add(rg); }
  const tw = P.ossuaryTower(Math.min(1.6, (domeH(0.4) - 0.6) / 1.56), 0.32); town.add(tw);
  const nearLane = (a) => lanes.some(l => { let d = Math.abs(((a - l) % 6.283 + 9.42) % 6.283 - 3.1416); return d < 0.32; });
  const gs = P.necroStoneRaw();
  let n = 0;
  const put = (a, r, kind) => {
    const sz = kind === 'h' ? rr(0.62, 0.8) : rr(0.5, 0.62);
    const w = sz, d = sz * rr(0.8, 1.0);
    let obj, top;
    if (kind === 'h') { const h = Math.min(rr(0.55, 0.85), domeH(r + sz * 0.6) - Math.min(Math.max(w, d) * 0.9, d * 0.8) - 0.25); if (h < 0.35) return; obj = P.necroHouse({ w, h, d, lit: 0.8 }); }
    else {
      obj = new THREE.Group(); const h = 0.42; obj.add(box(w, h, d, gs, 0, h / 2, 0)); obj.add(box(w + 0.1, 0.07, d + 0.1, P.slate(), 0, h + 0.035, 0));
      const pd = new THREE.Mesh(new THREE.ConeGeometry(w * 0.55, 0.22, 4), P.verdigris()); pd.rotation.y = Math.PI / 4; pd.position.y = h + 0.18; obj.add(pd);
      obj.add(box(0.16, 0.24, 0.02, L.M.lampGlow(P.NECRO.green), 0, 0.12, d / 2 + 0.01)); L.shadowAll(obj);
    }
    obj.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); obj.rotation.y = -a - Math.PI / 2; town.add(obj); n++;
  };
  for (let i = 0; i < 6; i++) { const a = 0.4 + Math.PI / 4 + i / 6 * 6.283; if (!nearLane(a)) put(a, 1.85, i % 3 === 2 ? 'c' : 'h'); else put(a + 0.35, 1.85, 'h'); }
  for (let i = 0; i < 12; i++) { const a = 0.4 + 0.26 + i / 12 * 6.283; if (nearLane(a)) continue; put(a, 2.95, i % 4 === 1 ? 'c' : 'h'); }
  for (let i = 0; i < 8; i++) { const a = 0.4 + 0.55 + i / 8 * 6.283; if (nearLane(a)) continue; put(a, 3.75, 'c'); }
  for (const a of lanes) for (const r of [1.6, 2.6, 3.5]) { const x = Math.cos(a) * r - Math.sin(a) * 0.3, z = Math.sin(a) * r + Math.cos(a) * 0.3; town.add(cyl(0.02, 0.03, 0.7, M.darkMetal(), 6, x, 0.35, z)); const l = P.lamp(P.NECRO.green, 0.06); l.position.set(x, 0.73, z); town.add(l); }
  for (let i = 0; i < 9; i++) { const a = lanes[i % 4] + rr(-0.05, 0.05), r = rr(1.5, 3.4); const p = P.robed(pick([0x2a2430, 0x3a2a2a, 0x1e2a26, 0x4a4038])); p.scale.setScalar(0.42); p.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); p.rotation.y = rand() * 6; town.add(p); }
}
{ const g = P.glowSprite(P.NECRO.green, 3.5, 0.25); g.position.set(0, PY + 4, 0); scene.add(g); }
L.pointGlow(scene, 0, PY + 4.5, 0, P.NECRO.green, 5, 9);

// --- faction buildings on the rock ---
const ring = [];
function place(obj, a, r, face = true) { obj.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); if (face) obj.rotation.y = -a + Math.PI / 2; scene.add(obj); }
place(P.ossuaryTower(6, 0.85), Math.PI * 0.12, 7.2);
place(P.ossuaryTower(4.6, 0.7), Math.PI * 0.88, 7.3);
// mausoleum crypts (tombs, nobody lives here)
for (const [a, r, w] of [[0.62, 6.0, 2.0], [2.5, 6.0, 1.9], [1.25, 7.4, 1.6], [1.9, 7.4, 1.6], [-0.15, 7.6, 1.5], [3.3, 7.3, 1.5]]) {
  const m = P.necroHouse({ w, h: w * 0.9, d: w * 0.9, lit: 0.35 }); place(m, a, r);
}
// bone gate arches over the stair path
for (const z of [3.2, 4.6, 6.0]) scene.add(P.boneArch(new THREE.Vector3(-1.1, 0, z), new THREE.Vector3(1.1, 0, z), 2.2 - z * 0.1, 0.14, 10, carved));
for (let i = 0; i < 10; i++) { const st = box(2.0, 0.12, 0.5, carved, 0, 0.06, 2.8 + i * 0.55); st.receiveShadow = true; scene.add(st); }
for (const x of [-1.3, 1.3]) for (const z of [3.0, 5.2, 7.4]) { scene.add(cyl(0.12, 0.16, 1.2, carved, 8, x, 0.6, z)); const l = P.lamp(P.NECRO.green, 0.1); l.position.set(x, 1.32, z); scene.add(l); }
// catacomb doorways cut into the rock face, glowing
for (const a of [0.9, 1.6, 2.3]) {
  const r = RI * 0.92, y = -1.6; const g = new THREE.Group(); g.position.set(Math.cos(a) * r, y, Math.sin(a) * r); g.rotation.y = -a + Math.PI / 2; scene.add(g);
  g.add(box(1.4, 1.8, 0.6, carved, 0, 0, 0)); g.add(box(0.8, 1.2, 0.62, P.glyphMat(), 0, -0.2, 0.01));
  g.add(box(0.7, 1.1, 0.64, L.M.lampGlow(0x50d080), 0, -0.25, 0.02));
  g.add(new THREE.Mesh(new THREE.ConeGeometry(0.9, 0.7, 4), carved)).children.at(-1).position.y = 1.2;
  L.shadowAll(g);
}
// pier with a necro barge
{
  const a = -0.25; const g = new THREE.Group(); g.position.set(Math.cos(a) * (RI - 0.4), -0.2, Math.sin(a) * (RI - 0.4)); g.rotation.y = -a; scene.add(g);
  g.add(box(4.0, 0.25, 1.0, carved, 2.0, 0, 0)); for (const x of [1, 2.5, 3.8]) g.add(cyl(0.12, 0.12, 0.9, verd, 8, x, 0.45, 0.45));
  const barge = new THREE.Group(); barge.position.set(3.0, -0.7, 1.4); g.add(barge);
  const hull = new THREE.Mesh(new THREE.CapsuleGeometry(0.45, 2.4, 6, 12), M.black()); hull.rotation.z = Math.PI / 2; hull.scale.set(1, 1, 0.7); barge.add(hull);
  for (let i = 0; i < 5; i++) barge.add(P.boneArch(new THREE.Vector3(-1.2 + i * 0.6, 0.1, -0.4), new THREE.Vector3(-1.2 + i * 0.6, 0.1, 0.4), 0.6, 0.05, 6, stone));
  barge.add(P.lamp(P.NECRO.green, 0.12)); barge.children.at(-1).position.set(1.6, 0.3, 0);
  barge.add(cyl(0.18, 0.28, 0.4, M.darkMetal(), 10, -1.75, 0, 0)); barge.children.at(-1).rotation.z = Math.PI / 2;
  L.shadowAll(g);
}
L.pointGlow(scene, 0, 1.5, 5, P.NECRO.green, 4, 7);

camera.position.set(-4, 17, 42);
camera.lookAt(0, 3.0, 0);
P.finish(S);
