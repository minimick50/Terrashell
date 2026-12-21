// I5 Moving market: a convoy that travels in one direction. Three market Terrashells on a brass keel, trader boats clamped on with docking arms and fuel hoses,
// a fuel depot and a ship-parts rack where the player docks to trade (random stock).
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 505, exposure: 0.85, key: 2.0, size: 34 });
const { scene, camera } = S;
const brass = M.brass(), dm = M.darkMetal(), cop = M.copper();
const hullM = P.detailMat({ color: 0x8a6a4a, roughness: 0.55, metalness: 0.5 }, { tex: P.detail.panels(), scale: 0.6, bump: 0.6, mixAmt: 0.45 });
const keelM = P.detailMat({ color: 0x5a4a3e, roughness: 0.6, metalness: 0.55 }, { tex: P.detail.panels(), scale: 0.5, bump: 0.6, mixAmt: 0.45 });

function signTex(text, bg = '#2a1a10', fg = '#ffd890') {
  return P.ctex(256, 64, (g, w, h) => { g.fillStyle = bg; g.fillRect(0, 0, w, h); g.strokeStyle = '#c89040'; g.lineWidth = 4; g.strokeRect(3, 3, w - 6, h - 6); g.fillStyle = fg; g.font = 'bold 40px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, w / 2, h / 2 + 2); });
}
function sign(text, w = 2, h = 0.5, fg = '#ffd890') { return new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshStandardMaterial({ map: signTex(text, '#2a1a10', fg), emissiveMap: signTex(text, '#000', fg), emissive: 0xffffff, emissiveIntensity: 1.2, roughness: 0.6, side: THREE.DoubleSide })); }
const awningTex = (c1, c2) => P.ctex(64, 64, (g, w, h) => { for (let x = 0; x < w; x += 16) { g.fillStyle = (x / 16) % 2 ? c1 : c2; g.fillRect(x, 0, 16, h); } });

// --- keel ---
const KL = 40; // along x
const keel = new THREE.Group(); scene.add(keel);
keel.add(box(KL, 1.4, 3.2, keelM, 0, -1.6, 0));
keel.add(box(KL - 2, 0.6, 4.2, dm, 0, -2.4, 0));
for (const z of [-1.7, 1.7]) { const t = L.trussBeam(KL, 0.6, brass); t.position.set(-KL / 2, -1.2, z); keel.add(t); }
for (let x = -KL / 2 + 1; x < KL / 2; x += 2) { keel.add(L.box(0.25, 0.25, 0.1, L.M.lampGlow(0xffc070), x, -1.6, 1.62)); }
// prow + rear engines (travels toward +x)
{
  const prow = new THREE.Mesh(new THREE.ConeGeometry(1.9, 5, 4), hullM); prow.rotation.z = -Math.PI / 2; prow.rotation.x = Math.PI / 4; prow.scale.set(1, 1, 0.9); prow.position.set(KL / 2 + 2.4, -1.8, 0); keel.add(prow);
  const s = sign('GRAND BAZAAR', 4.6, 0.9); s.position.set(KL / 2 - 1.5, 0.4, 1.7); keel.add(s);
  keel.add(box(0.15, 1.4, 0.15, brass, KL / 2 - 3.6, -0.2, 1.7)); keel.add(box(0.15, 1.4, 0.15, brass, KL / 2 + 0.6, -0.2, 1.7));
  keel.add(cyl(0.05, 0.05, 2.4, dm, 6, KL / 2 + 3.5, -0.4, 0)); keel.add(P.lamp(0xff5030, 0.14)); keel.children.at(-1).position.set(KL / 2 + 3.5, 0.9, 0);
  const eng = new THREE.Group(); eng.position.set(-KL / 2 - 1.5, -1.8, 0); keel.add(eng);
  eng.add(box(3, 3.2, 5.4, hullM, 0, 0, 0));
  for (const [y, z] of [[0.7, -1.5], [0.7, 1.5], [-0.8, -1.5], [-0.8, 1.5]]) {
    const n = cyl(0.75, 0.55, 1.5, cop, 20, -2.1, y, z); n.rotation.z = Math.PI / 2; eng.add(n);
    const gl = cyl(0.55, 0.55, 0.1, L.M.lampGlow(0xffb060), 20, -2.86, y, z); gl.rotation.z = Math.PI / 2; eng.add(gl);
    const sp = P.glowSprite(0xff9a40, 3, 0.7); sp.position.set(-3.3, y, z); eng.add(sp);
  }
  for (let i = 0; i < 5; i++) eng.add(box(0.1, 2.8, 0.2, dm, -0.6 + i * 0.4, 0, 2.75));
}
L.shadowAll(keel); keel.traverse(o => { if (o.isSprite) o.castShadow = false; });

// --- three market Terrashells on the keel ---
const stallCols = [['#b03a2a', '#e8d8b0'], ['#2a5a8a', '#e8d8b0'], ['#c88a20', '#3a2a1a'], ['#3a6a3a', '#e8d8b0']];
function stall(parent, x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; parent.add(g);
  g.add(box(1.3, 0.6, 0.7, M.wood(), 0, 0.3, 0));
  for (const sx of [-0.6, 0.6]) g.add(box(0.06, 1.3, 0.06, M.wood(), sx, 0.65, 0.35));
  const [a, b] = pick(stallCols); const aw = new THREE.Mesh(new THREE.PlaneGeometry(1.5, 0.9), new THREE.MeshStandardMaterial({ map: awningTex(a, b), side: THREE.DoubleSide, roughness: 0.8 }));
  aw.position.set(0, 1.25, 0.15); aw.rotation.x = -1.0; g.add(aw);
  for (let i = 0; i < 5; i++) g.add(box(0.18, 0.14, 0.18, M.cloth(pick([0xc8a050, 0x8a3a2a, 0x5a7a3a, 0xd0c0a0, 0x6a8aa0])), -0.45 + i * 0.22, 0.67, 0.05));
  g.add(P.lamp(0xffc070, 0.05)); g.children.at(-1).position.set(0, 1.1, 0.4);
  const p = L.person({ hat: pick(['cap', 'flat', 'hair']) }); p.position.set(0, 0, -0.55); g.add(p);
  L.shadowAll(g);
}
const domes = [];
for (const [i, x] of [[0, -11], [1, 0], [2, 11]]) {
  const T = P.terrashell({ R: 5.2, cut: 0.32, ground: 'paving', base: 'none', portholes: true });
  T.g.position.set(x, 0, 0); scene.add(T.g); domes.push(T);
  const gr = T.groundR;
  for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2 + i; stall(T.g, Math.cos(a) * gr * 0.68, Math.sin(a) * gr * 0.68, -a - Math.PI / 2); }
  // centre: fire pit / lantern mast / fountain varies
  T.g.add(cyl(0.6, 0.7, 0.3, P.necroStoneRaw(), 12, 0, 0.15, 0));
  if (i === 1) { T.g.add(L.box(0.15, 2.6, 0.15, brass, 0, 1.3, 0)); for (let k = 0; k < 8; k++) { const a = k / 8 * 6.28; const e = new THREE.Vector3(Math.cos(a) * gr * 0.7, 1.6, Math.sin(a) * gr * 0.7); T.g.add(L.beamBetween(new THREE.Vector3(0, 2.6, 0), e, 0.015, M.black())); for (let j = 1; j < 5; j++) { const l = P.lamp(pick([0xffc070, 0xff8050, 0xfff0b0]), 0.045); l.position.lerpVectors(new THREE.Vector3(0, 2.6, 0), e, j / 5); l.position.y -= Math.sin(j / 5 * Math.PI) * 0.25; T.g.add(l); } } }
  else { const f = P.lamp(0xff9040, 0.22); f.position.y = 0.45; T.g.add(f); const s = P.glowSprite(0xff9040, 1.6, 0.6); s.position.y = 0.6; T.g.add(s); }
  for (let k = 0; k < 8; k++) { const a = rand() * 6.28, r = rr(0.9, gr * 0.5); const p = L.person({ hat: pick(['cap', 'flat', 'hair', 'hair']) }); p.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); p.rotation.y = rand() * 6; T.g.add(p); }
  const s = sign(['MARKET', 'BAZAAR', 'EXCHANGE'][i], 2.2, 0.5); s.position.set(0, -T.bandH - 0.7, T.groundR * 0.86); T.g.add(s);
  L.pointGlow(scene, x, 1.5, 0, 0xffb060, 4, 7);
}
// glass walkway tubes between domes
for (const x of [-5.5, 5.5]) {
  const tube = P.glassShell(new THREE.CylinderGeometry(0.9, 0.9, 1.6, 24, 1, true).rotateZ(Math.PI / 2), {}); tube.position.set(x, 0.7, 0); scene.add(tube);
  for (const dx of [-0.75, 0.75]) { const r = new THREE.Mesh(new THREE.TorusGeometry(0.95, 0.1, 8, 24), brass); r.rotation.y = Math.PI / 2; r.position.set(x + dx, 0.7, 0); scene.add(r); }
  scene.add(L.box(1.6, 0.1, 1.4, M.wood(), x, 0.0, 0));
}

// --- trader boats clamped on with docking arms + hoses ---
function boat(len = 4.5, col = 0x8a5a30, cargo = 'crates') {
  const g = new THREE.Group();
  const paint = P.detailMat({ color: col, roughness: 0.55, metalness: 0.4 }, { tex: P.detail.panels(), scale: 0.8, bump: 0.6, mixAmt: 0.4 });
  const hull = new THREE.Mesh(new THREE.CapsuleGeometry(0.75, len - 1.5, 8, 16), paint); hull.rotation.z = Math.PI / 2; hull.scale.set(1, 1, 0.8); g.add(hull);
  g.add(box(len * 0.75, 0.12, 1.25, M.wood(), 0, 0.55, 0));
  const fm = L.facadeMaps(3, 1, [70, 52, 40], 0.9, 'boat' + col);
  const cab = new THREE.Mesh(new THREE.BoxGeometry(1.2, 0.8, 1.0), new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.2, roughness: 0.8 })); cab.position.set(len * 0.28, 1.0, 0); g.add(cab);
  g.add(box(1.35, 0.12, 1.15, paint, len * 0.28, 1.45, 0));
  if (cargo === 'crates') for (let i = 0; i < 4; i++) g.add(box(0.7, 0.6, 0.9, M.cloth(pick([0x3a5a7a, 0x8a3a2a, 0xa08040, 0x4a6a3a])), -len * 0.3 + i * 0.75 - 0.4, 0.92, 0)).children.at(-1);
  else if (cargo === 'tank') { const t = cyl(0.55, 0.55, len * 0.45, M.metal(), 16, -len * 0.12, 1.05, 0); t.rotation.z = Math.PI / 2; g.add(t); }
  else { for (let i = 0; i < 3; i++) g.add(cyl(0.3, 0.3, 0.7, M.rust(), 10, -len * 0.25 + i * 0.7, 0.95, 0)); }
  const n = cyl(0.45, 0.3, 0.6, cop, 14, -len / 2 - 0.35, 0, 0); n.rotation.z = Math.PI / 2; g.add(n);
  const ng = cyl(0.3, 0.3, 0.05, L.M.lampGlow(0x8fc8e8), 14, -len / 2 - 0.66, 0, 0); ng.rotation.z = Math.PI / 2; g.add(ng);
  g.add(P.lamp(0xff5030, 0.06)); g.children.at(-1).position.set(len / 2, 0.4, 0.5);
  g.add(P.lamp(0x50ff80, 0.06)); g.children.at(-1).position.set(len / 2, 0.4, -0.5);
  return L.shadowAll(g);
}
function dockArm(from, to) {
  const g = new THREE.Group(); scene.add(g);
  const d = new THREE.Vector3().subVectors(to, from); const len = d.length();
  const t = L.trussBeam(len, 0.45, M.yellow()); t.position.copy(from); t.position.y -= 0.2; t.rotation.y = -Math.atan2(d.z, d.x); g.add(t);
  for (const p of [from, to]) { const c = new THREE.Mesh(new THREE.TorusGeometry(0.4, 0.12, 8, 18), dm); c.position.copy(p); c.lookAt(p.clone().add(d)); g.add(c); }
  const clamp = box(0.7, 0.9, 0.5, M.hazard(), to.x, to.y, to.z - Math.sign(d.z) * 0.15); g.add(clamp);
  // fuel hose sagging under the arm
  const mid = from.clone().lerp(to, 0.5); mid.y -= 1.0;
  const curve = new THREE.QuadraticBezierCurve3(from.clone().add(new THREE.Vector3(0.6, -0.5, 0)), mid, to.clone().add(new THREE.Vector3(0.6, -0.3, 0)));
  g.add(new THREE.Mesh(new THREE.TubeGeometry(curve, 20, 0.08, 6), M.black()));
  return L.shadowAll(g);
}
const boatDefs = [[-13.5, 1, 0x7a4a2a, 'crates', 5], [-3, 1, 0x3a5a70, 'tank', 4.5], [7, 1, 0x6a6a3a, 'barrels', 4.2], [-11, -1, 0x6a3030, 'crates', 4.6], [1.5, -1, 0x8a6a3a, 'tank', 5], [12, -1, 0x4a5a4a, 'crates', 4]];
for (const [x, side, col, cargo, len] of boatDefs) {
  const z = side * 9.6; const b = boat(len, col, cargo); b.position.set(x, -1.9, z); b.rotation.y = rr(-0.05, 0.05); scene.add(b);
  dockArm(new THREE.Vector3(x + 0.5, -1.7, side * 2.2), new THREE.Vector3(x + 0.5, -1.5, side * 8.8));
  dockArm(new THREE.Vector3(x - 1.2, -2.2, side * 2.2), new THREE.Vector3(x - 1.2, -1.9, side * 8.8));
}
// fuel depot + parts rack on the front (player trade bay)
{
  const g = new THREE.Group(); g.position.set(-KL / 2 + 4.5, -0.9, -1.3); scene.add(g);
  for (const [x, z] of [[0, 2.6], [1.6, 2.6]]) { g.add(cyl(0.65, 0.65, 1.9, P.detailMat({ color: 0x9a3a28, roughness: 0.5, metalness: 0.4 }, { tex: P.detail.panels(), scale: 1, bump: 0.5 }), 16, x, 0.95, z)); g.add(cyl(0.7, 0.7, 0.1, brass, 16, x, 1.9, z)); g.add(box(0.12, 1.4, 0.05, L.M.lampGlow(0xffb060), x, 0.9, z + 0.66)); }
  const fs = sign('FUEL', 1.2, 0.35); fs.position.set(0.8, 2.4, 2.6); g.add(fs);
  L.shadowAll(g);
}
// player trade bay on the -z/front side: a docked player ship + parts rack with stock tags
{
  const g = new THREE.Group(); g.position.set(16, -1.6, 7.6); scene.add(g);
  g.add(box(6, 0.3, 3.2, keelM, 0, 0, -0.2));
  for (let i = 0; i < 6; i++) g.add(box(0.12, 0.05, 2.8, L.M.lampGlow(i % 2 ? 0xffb040 : 0x8fc8e8), -2.6 + i * 1.04, 0.17, -0.2));
  // rack with parts
  const rack = new THREE.Group(); rack.position.set(-1.2, 0.15, -1.4); g.add(rack);
  for (const x of [-1.5, 0, 1.5]) rack.add(box(0.1, 2.2, 0.1, dm, x, 1.1, 0));
  for (const y of [0.7, 1.5, 2.2]) rack.add(box(3.1, 0.08, 0.6, dm, 0, y, 0.1));
  // engine
  { const e = cyl(0.3, 0.22, 0.7, cop, 14, -0.8, 1.05, 0.1); e.rotation.z = Math.PI / 2; rack.add(e); const n = cyl(0.22, 0.22, 0.04, L.M.lampGlow(0x8fc8e8), 14, -1.16, 1.05, 0.1); n.rotation.z = Math.PI / 2; rack.add(n); }
  // armour plates
  for (let i = 0; i < 3; i++) { const p = box(0.5, 0.45, 0.06, brass, 0.4 + i * 0.12, 0.98, 0.1 - i * 0.08); p.rotation.y = 0.2; rack.add(p); }
  // turret
  rack.add(cyl(0.25, 0.3, 0.25, M.metal(), 12, -0.7, 1.67, 0.1)); { const b = cyl(0.05, 0.05, 0.6, dm, 6, -0.45, 1.75, 0.1); b.rotation.z = Math.PI / 2; rack.add(b); }
  rack.add(cyl(0.2, 0.2, 0.4, L.M.lampGlow(0x80d0ff), 12, 0.7, 1.75, 0.1));
  rack.add(box(0.6, 0.35, 0.5, M.cloth(0x8a3a2a), 0.7, 2.42, 0.1)); rack.add(box(0.5, 0.3, 0.5, M.cloth(0x3a5a7a), -0.6, 2.4, 0.1));
  for (let i = 0; i < 5; i++) { const t = box(0.22, 0.1, 0.02, L.M.lampGlow(0xffe0a0), -1.2 + i * 0.6, 0.55, 0.42); rack.add(t); }
  const ps = sign('PARTS  TRADE', 2.8, 0.45, '#9fe0ff'); ps.position.set(0, 2.85, 0.1); rack.add(ps);
  // player ship docked
  const sh = new THREE.Group(); sh.position.set(1.4, 1.0, 1.0); sh.rotation.y = 0.1; g.add(sh);
  const hull = new THREE.Mesh(new THREE.CapsuleGeometry(0.55, 2.2, 8, 16), P.detailMat({ color: 0x8a7a62, roughness: 0.7, metalness: 0.2 }, { tex: P.detail.panels(), scale: 1.0, bump: 0.6, mixAmt: 0.35 })); hull.rotation.z = Math.PI / 2; sh.add(hull);
  sh.add(box(0.9, 0.3, 0.6, new THREE.MeshStandardMaterial({ color: 0x8fc8e8, emissive: 0x4a90c0, emissiveIntensity: 0.6, roughness: 0.2 }), 1.0, 0.35, 0));
  for (const s of [-1, 1]) { const w = box(1.4, 0.08, 1.3, brass, -0.3, -0.05, s * 0.9); w.rotation.y = s * 0.3; sh.add(w); sh.add(box(0.5, 0.25, 0.3, cop, -0.6, 0, s * 1.4)); }
  { const n = cyl(0.42, 0.32, 0.5, cop, 14, -1.85, 0, 0); n.rotation.z = Math.PI / 2; sh.add(n); const ng = P.glowSprite(0x8fc8e8, 1.4, 0.6); ng.position.set(-2.2, 0, 0); sh.add(ng); }
  // gangway tube to the rack
  g.add(L.beamBetween(new THREE.Vector3(1.0, 0.8, 0.6), new THREE.Vector3(0.2, 0.4, -0.8), 0.35, brass));
  L.shadowAll(g); g.traverse(o => { if (o.isSprite) o.castShadow = false; });
}
// travel streaks (it's moving toward +x)
const streakM = new THREE.MeshBasicMaterial({ color: 0xffc080, transparent: true, opacity: 0.18, blending: THREE.AdditiveBlending, depthWrite: false });
for (let i = 0; i < 14; i++) { const st = box(rr(6, 14), 0.04, 0.04, streakM, -KL / 2 - rr(6, 14), rr(-4, 2), rr(-5, 5)); scene.add(st); }

camera.position.set(27, 31, 55);
camera.lookAt(1.5, -2.5, 1.5);
P.finish(S);
