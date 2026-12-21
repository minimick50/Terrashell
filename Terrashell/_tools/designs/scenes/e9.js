// E9 The Crimson Throne — final boss. A colossal flying throne-fortress of the Dominion:
// tiered citadel base, grand stair lined with obelisks, a throne whose arms are siege cannons,
// a burning crimson heart in the seat, blade-wings and a spiked halo crown. Tiny ships for scale.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(909);
const S = B.stage({ exposure: 1.08, bloom: [0.32, 0.4, 0.93], key: 2.2, warm: 0xfff0e6, fill: 0x9098c8, fillI: 0.7, size: 60, starN: 700 });
const { scene, camera } = S;
const RED = 0xff5a44;
const arm = B.domMat('thr', { rep: [2, 2], gi: 1.0, tint: 0xe0dcdc });
const armS = B.domMat('thrS', { rep: [1, 1], slits: 0.2, gi: 1.0, tint: 0xe0dcdc });
const black = L.mat('thBlack', { map: L.tex.metal([2, 2], [30, 26, 28]), roughness: 0.35, metalness: 0.8 });
const gold = L.mat('thGold', { map: L.tex.brass(), color: 0x9a6a38, roughness: 0.3, metalness: 0.95 });
const redG = B.glowMat(0xe07a66, 1.1), redHot = B.glowMat(0xff6a50, 2.2);
const root = new THREE.Group(); scene.add(root);

// ---------- citadel base: tiered octagon with red-window walls ----------
let y = 0;
for (const [r, h] of [[26, 3], [22, 3.5], [18, 3.5]]) {
  const fm = B.domFacade(Math.round(r * 5), Math.round(h * 1.5), 'thb' + r, 0.6);
  const wm = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffc0b0, emissiveIntensity: 1.1, roughness: 0.6, metalness: 0.5 });
  const t = new THREE.Mesh(new THREE.CylinderGeometry(r - 0.6, r, h, 8, 1, true), wm); t.position.y = y + h / 2; t.rotation.y = Math.PI / 8; root.add(t);
  root.add(cyl(r - 0.6, r - 0.6, 0.3, arm, 8, 0, y + h, 0)); root.children.at(-1).rotation.y = Math.PI / 8;
  root.add(cyl(r + 0.2, r + 0.2, 0.35, gold, 8, 0, y + h - 0.1, 0)); root.children.at(-1).rotation.y = Math.PI / 8;
  for (let i = 0; i < 8; i++) { // corner bastions with spikes
    const a = i / 8 * Math.PI * 2; const bx = Math.cos(a) * r, bz = Math.sin(a) * r;
    root.add(cyl(1.4, 1.7, h + 2, armS, 8, bx, y + (h + 2) / 2, bz));
    root.add(cyl(0, 1.2, 3.5, black, 6, bx, y + h + 2 + 1.75, bz));
    root.add(cyl(1.75, 1.75, 0.25, gold, 8, bx, y + h + 2, bz));
  }
  y += h;
}
const topY = y;
// underside: inverted stepped cone bristling with spires and a red reactor
root.add(cyl(26, 14, 6, arm, 8, 0, -3, 0)); root.children.at(-1).rotation.y = Math.PI / 8;
root.add(cyl(14, 4, 8, arm, 8, 0, -10, 0)); root.children.at(-1).rotation.y = Math.PI / 8;
for (let i = 0; i < 18; i++) { const a = rand() * Math.PI * 2, r = rr(5, 22); const l = rr(4, 12) * (1 - r / 30); root.add(cyl(rr(0.6, 1.4), 0, l, black, 6, Math.cos(a) * r, -6 - l / 2 + (22 - r) * -0.4, Math.sin(a) * r)); }
root.add(B.mesh(new THREE.SphereGeometry(2.2, 20, 14), redHot, 0, -14.5, 0));
{ const h = B.halo(RED, 9, 0.6); h.position.y = -15; root.add(h); }
// ---------- grand stair to the throne, lined with obelisks and braziers ----------
for (let i = 0; i < 14; i++) root.add(box(9 - i * 0.15, 0.5, 1.2, i % 2 ? arm : black, 0, topY + i * 0.5 + 0.25, 16 - i * 1.0));
for (const s of [-1, 1]) for (let i = 0; i < 5; i++) {
  const z = 15 - i * 2.8, yy = topY + Math.max(0, (16 - z)) * 0.5;
  root.add(box(1.0, 5, 1.0, armS, s * 6.5, yy + 2.5, z)); root.add(cyl(0, 0.75, 1.8, black, 4, s * 6.5, yy + 5.9, z));
  root.add(cyl(0.6, 0.4, 0.5, gold, 8, s * 6.5, yy + 5.2, z)); root.add(B.mesh(new THREE.SphereGeometry(0.35, 8, 6), redHot, s * 6.5, yy + 5.6, z));
  // red banner between obelisks
  if (i < 4) { const bn = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 3.2), L.mat('thBan', { color: 0x8a0c08, roughness: 0.9, side: THREE.DoubleSide, emissive: 0x300000 })); bn.position.set(s * 6.5, yy + 2.6, z + 0.52); root.add(bn); }
}
// ---------- the throne ----------
const T = new THREE.Group(); T.position.set(0, topY + 7, -4); T.scale.setScalar(1.35); root.add(T);
// dais
T.add(cyl(10, 11, 1.2, arm, 8, 0, -0.6, 0)); T.children.at(-1).rotation.y = Math.PI / 8;
T.add(cyl(11.1, 11.1, 0.25, gold, 8, 0, -0.1, 0)); T.children.at(-1).rotation.y = Math.PI / 8;
// seat + front skirt with gold filigree bands
T.add(box(12, 5, 8, arm, 0, 2.5, 0));
for (const yy of [0.6, 2.5, 4.4]) T.add(box(12.2, 0.25, 8.2, gold, 0, yy, 0));
for (let i = -5; i <= 5; i += 1.25) T.add(box(0.2, 4.6, 0.2, gold, i, 2.5, 4.05));
T.add(box(9, 0.8, 7.0, B.domMat('cushion', { rep: [2, 2], gi: 1.0 }), 0, 5.4, 0.3));
// back: towering gothic slab with ribbed buttresses, pointed top
{
  const sh = new THREE.Shape(); sh.moveTo(-6, 0); sh.lineTo(6, 0); sh.lineTo(6, 14); sh.lineTo(3.5, 18); sh.lineTo(0, 24); sh.lineTo(-3.5, 18); sh.lineTo(-6, 14); sh.closePath();
  const hole = new THREE.Path(); hole.absarc(0, 14, 2.6, 0, Math.PI * 2, true); sh.holes.push(hole);
  const back = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 2.2, bevelEnabled: true, bevelSize: 0.3, bevelThickness: 0.3, bevelSegments: 1 }), arm);
  const m = back.material; m.map.repeat.set(0.15, 0.15); m.emissiveMap.repeat.set(0.15, 0.15); m.bumpMap.repeat.set(0.15, 0.15);
  back.position.set(0, 4.8, -4.2); T.add(back);
  // gold edge + ribs
  for (const x of [-4, -1.5, 1.5, 4]) T.add(box(0.35, 13, 0.5, gold, x, 11, -1.8));
  T.add(B.ring(2.75, 0.3, gold, 48, 8)); T.children.at(-1).position.set(0, 18.8, -1.7);
  // the sigil-eye in the back's oculus
  T.add(B.mesh(new THREE.CircleGeometry(2.6, 40), B.glowMat(0xff3020, 2.8), 0, 18.8, -3.0));
  T.add(B.mesh(new THREE.CircleGeometry(0.9, 24), B.glowMat(0x1a0202, 0.1), 0, 18.8, -2.95));
  // flanking pinnacles on the back
  for (const s of [-1, 1]) { T.add(box(1.4, 20, 1.6, armS, s * 6.6, 10.5, -3.1)); T.add(cyl(0, 0.9, 5, black, 4, s * 6.6, 22.8, -3.1)); T.add(cyl(1.1, 1.1, 0.3, gold, 4, s * 6.6, 20.4, -3.1)); }
}
// arms: armrests that are siege cannons, with claw hands
for (const s of [-1, 1]) {
  const a = new THREE.Group(); a.position.set(s * 7.6, 0, 0); T.add(a);
  a.add(box(3.2, 7.5, 9, arm, 0, 3.75, 0));
  a.add(box(3.4, 0.3, 9.2, gold, 0, 7.4, 0)); a.add(box(3.4, 0.3, 9.2, gold, 0, 1.0, 0));
  a.add(B.mesh(new THREE.SphereGeometry(1.6, 16, 12), black, 0, 7.8, 4.0));
  const br = cyl(0.9, 1.25, 9, black, 16, 0, 7.8, 8.5); br.rotation.x = Math.PI / 2; a.add(br);
  for (let k = 0; k < 4; k++) { const rg = cyl(1.4, 1.4, 0.4, gold, 16, 0, 7.8, 5.5 + k * 2.2); rg.rotation.x = Math.PI / 2; a.add(rg); }
  const mz = cyl(1.5, 1.2, 1.2, arm, 16, 0, 7.8, 13.2); mz.rotation.x = Math.PI / 2; a.add(mz);
  a.add(B.mesh(new THREE.CircleGeometry(0.9, 20), redHot, 0, 7.8, 13.82));
  const mh = B.halo(RED, 3.5, 0.6); mh.position.set(0, 7.8, 14.4); a.add(mh);
  // talons gripping the front of the armrest
  for (let k = 0; k < 3; k++) a.add(B.taperTube([[(-0.9 + k * 0.9), 7.0, 4.4], [(-0.9 + k * 0.9) * 1.2, 5.6, 5.4], [(-0.9 + k * 0.9), 3.6, 5.0]], 0.35, 0.03, gold, 12, 6));
  // hanging banners
  const bn = new THREE.Mesh(new THREE.PlaneGeometry(2.4, 6.5), L.mat('thBan2', { color: 0x9a1008, roughness: 0.9, side: THREE.DoubleSide, emissive: 0x400000 })); bn.position.set(s * 1.62, 3.6, 1.2); bn.rotation.y = s * Math.PI / 2; a.add(bn);
}
// the crimson heart enthroned: a burning core held by gold claws, crowned
{
  const hy = 9.6;
  T.add(B.mesh(new THREE.IcosahedronGeometry(2.4, 2), B.glowMat(0xff3018, 4), 0, hy, 0.8));
  T.add(B.mesh(new THREE.IcosahedronGeometry(2.9, 0), new THREE.MeshStandardMaterial({ color: 0x400808, transparent: true, opacity: 0.35, roughness: 0.1, metalness: 0.5, wireframe: true }), 0, hy, 0.8));
  { const h = B.halo(0xff4020, 9, 0.7); h.position.set(0, hy, 1.0); T.add(h); }
  for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; const c = Math.cos(a), s = Math.sin(a);
    T.add(B.taperTube([[c * 1.0, hy - 3.6, 0.8 + s * 1.0], [c * 3.2, hy - 1.2, 0.8 + s * 3.2], [c * 2.8, hy + 1.6, 0.8 + s * 2.8], [c * 1.2, hy + 2.6, 0.8 + s * 1.2]], 0.35, 0.04, gold, 20, 6)); }
  T.add(cyl(1.0, 0.6, 1.0, gold, 8, 0, hy - 3.8, 0.8));
  // crown floating above the heart
  const cr = new THREE.Group(); cr.position.set(0, hy + 4.0, 0.8); T.add(cr);
  cr.add(cyl(1.6, 1.4, 0.8, gold, 16, 0, 0, 0, true)); cr.children.at(-1).material = gold;
  for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2; cr.add(cyl(0, 0.3, k % 2 ? 1.2 : 2.0, gold, 4, Math.cos(a) * 1.5, k % 2 ? 0.9 : 1.3, Math.sin(a) * 1.5)); cr.add(B.mesh(new THREE.SphereGeometry(0.16, 8, 6), redHot, Math.cos(a) * 1.55, 0.1, Math.sin(a) * 1.55)); }
  L.pointGlow(scene, 0, topY + 7 + hy * 1.35, 6, 0xff5030, 45, 40);
}
// spiked halo behind the throne
{
  const hg = new THREE.Group(); hg.position.set(0, 20, -9); T.add(hg);
  hg.add(B.ring(15, 0.6, black, 128, 10)); hg.add(B.ring(15.6, 0.18, gold, 128, 6)); hg.add(B.ring(14.2, 0.12, redG, 128, 6));
  for (let i = 0; i < 36; i++) {
    const a = i / 36 * Math.PI * 2; const L_ = i % 3 === 0 ? 7 : i % 3 === 1 ? 3.5 : 4.8;
    const sp = cyl(0, 0.55, L_, i % 3 === 0 ? gold : black, 4); sp.position.set(Math.cos(a) * (15 + L_ / 2), Math.sin(a) * (15 + L_ / 2), 0); sp.rotation.z = a - Math.PI / 2; hg.add(sp);
    if (i % 3 === 0) hg.add(B.mesh(new THREE.SphereGeometry(0.35, 8, 6), redHot, Math.cos(a) * (15 + L_ + 0.2), Math.sin(a) * (15 + L_ + 0.2), 0));
  }
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; hg.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * 3, Math.sin(a) * 3, 0.5), new THREE.Vector3(Math.cos(a) * 14.5, Math.sin(a) * 14.5, 0), 0.25, black)); }
}
// blade wings: layered black blades with red veins fanning out from behind the throne
for (const s of [-1, 1]) for (let k = 0; k < 6; k++) {
  const ang = 0.15 + k * 0.2; const len = 26 - k * 2.5;
  const sh = new THREE.Shape(); sh.moveTo(0, -0.9); sh.lineTo(len * 0.75, -1.6); sh.lineTo(len, 0); sh.lineTo(len * 0.7, 1.1); sh.lineTo(0, 0.9); sh.closePath();
  const bl = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.4, bevelEnabled: false }), arm);
  const vein = box(len * 0.85, 0.12, 0.1, redG, len * 0.45, 0, 0.45);
  const h = new THREE.Group(); h.add(bl); h.add(vein); h.position.set(s * 7, 14, -7.5 - k * 0.5); h.rotation.set(0, s > 0 ? -0.35 : Math.PI + 0.35, s > 0 ? ang - 0.25 : -(ang - 0.25)); if (s < 0) h.rotation.x = Math.PI; T.add(h);
}
L.shadowAll(root);
root.traverse(o => { if (o.isSprite || (o.material && o.material.blending === THREE.AdditiveBlending)) o.castShadow = false; });
// ---------- scale: a swarm of Dominion fighters, and a small player squadron facing it ----------
function fighter() { const f = new THREE.Group(); const hl = B.lathe([[0, -1.6], [0.32, -1.2], [0.38, 0], [0.22, 1.2], [0, 1.8]], arm, 6); hl.rotation.x = Math.PI / 2; f.add(hl); for (const s of [-1, 1]) { const wg = box(1.6, 0.06, 0.9, arm, s * 0.9, 0, -0.6); wg.rotation.y = s * 0.45; f.add(wg); } f.add(B.mesh(new THREE.SphereGeometry(0.2, 8, 6), redHot, 0, 0, -1.6)); const h = B.halo(RED, 1.6, 0.8); h.position.z = -1.8; f.add(h); return f; }
for (let i = 0; i < 16; i++) { const f = fighter(); f.position.set(rr(-34, 34), rr(12, 44), rr(-10, 26)); f.rotation.set(rr(-0.3, 0.3), rr(-0.6, 0.6), rr(-0.5, 0.5)); f.scale.setScalar(rr(0.8, 1.1)); root.add(f); }
for (let i = 0; i < 3; i++) { const p = B.playerShip(1.0); p.position.set(24 + i * 3, 16 + i * 2, 70 - i * 3); p.rotation.set(0.15, Math.PI + 0.35, 0.25); p.scale.setScalar(1.3); root.add(p); }
L.pointGlow(scene, 0, -18, 20, 0xff5030, 25, 40);
{ const k2 = new THREE.DirectionalLight(0xdde4ff, 0.9); k2.position.set(40, 30, 80); scene.add(k2); }
camera.position.set(36, 30, 182); camera.lookAt(0, 22, 0);
S.render();
L.done();
