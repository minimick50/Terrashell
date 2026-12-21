// E2 The Reed — no longer a boss: a normal + elite "lancer" enemy of the ancient family.
// Bundled reed-stalk hull with node joints, binding bands, a crystal lance and a feathered vane tail.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(202);
const S = B.stage({ exposure: 0.85, bloom: [0.5, 0.45, 0.82], key: 1.7, warm: 0xfff4ea, fill: 0x8aa8ff, fillI: 0.6, size: 30 });
const { scene, camera } = S;
const ICE = B.ICE, VIO = B.VIOLET;
const stalkM = B.ancientMat('reed', { glow: ICE, gi: 1.3, rep: [1, 4], tint: 0xaab4c6, density: 0.3 });
const bandM = B.ancientMat('reedB', { glow: VIO, gi: 1.8, rep: [2, 1], tint: 0x7c84a0, base: [150, 156, 172], density: 0.8 });
const dark = L.mat('rDark', { map: L.tex.metal([1, 1], [40, 44, 56]), roughness: 0.4, metalness: 0.8 });
const crystal = new THREE.MeshStandardMaterial({ color: 0xd8f0ff, emissive: 0x7ac0ff, emissiveIntensity: 1.2, roughness: 0.05, metalness: 0.2, transparent: true, opacity: 0.85 });

function reed(elite) {
  const g = new THREE.Group(); // forward = +z
  const n = elite ? 6 : 4, R = elite ? 0.55 : 0.4, len = elite ? 9 : 7;
  for (let i = 0; i < n; i++) {
    const a = i / n * Math.PI * 2, x = Math.cos(a) * R, y = Math.sin(a) * R;
    const l = len * (0.85 + (i % 2) * 0.15);
    const st = cyl(0.17, 0.2, l, stalkM, 10, x, y, -l / 2 + len * 0.45); st.rotation.x = Math.PI / 2; g.add(st);
    for (let k = 1; k < 6; k++) { const nd = cyl(0.24, 0.24, 0.14, dark, 10, x, y, len * 0.45 - k * l / 6); nd.rotation.x = Math.PI / 2; g.add(nd); }
    // the stalk ends split into tail vanes (the "reed head")
    const vane = new THREE.Shape(); vane.moveTo(0, 0); vane.quadraticCurveTo(0.5, -1.2, 0.15, -2.6); vane.quadraticCurveTo(-0.2, -1.2, 0, 0);
    const vm = new THREE.Mesh(new THREE.ExtrudeGeometry(vane, { depth: 0.04, bevelEnabled: false }), bandM);
    const vh = new THREE.Group(); vh.position.set(x * 1.1, y * 1.1, len * 0.45 - l); vh.add(vm);
    vh.rotation.set(Math.PI / 2 - 0.0, 0, a - Math.PI / 2); vm.rotation.x = 0; vh.rotateX(-0.35);
    g.add(vh);
  }
  bandM.side = THREE.DoubleSide;
  // core spine with violet seam
  const core = cyl(0.22, 0.22, len, dark, 10, 0, 0, -len * 0.05); core.rotation.x = Math.PI / 2; g.add(core);
  // binding bands with glyph glow
  for (const z of elite ? [-2.8, -0.8, 1.2, 3.0] : [-2, 0.2, 2.2]) { const b = cyl(R + 0.3, R + 0.3, 0.4, bandM, 16, 0, 0, z); b.rotation.x = Math.PI / 2; g.add(b); g.add(B.ring(R + 0.32, 0.04, B.glowMat(VIO, 1.8), 24, 4)); g.children.at(-1).position.z = z; }
  // pod "eye" under the front band
  g.add(B.mesh(new THREE.SphereGeometry(0.3, 12, 8), B.glowMat(VIO, 4), 0, -(R + 0.35), 2.6));
  // the lance: tapered shaft + crystal tip
  const lz = len * 0.45;
  const shaft = cyl(0.05, R * 0.8, elite ? 4 : 3, bandM, 12, 0, 0, lz + (elite ? 2 : 1.5)); shaft.rotation.x = Math.PI / 2; g.add(shaft);
  const tip = new THREE.Mesh(new THREE.OctahedronGeometry(0.5, 0), crystal); tip.scale.set(0.6, 0.6, 2.4); tip.position.z = lz + (elite ? 4.8 : 3.8); g.add(tip);
  const th = B.halo(ICE, elite ? 4 : 2.5, 0.8); th.position.copy(tip.position); g.add(th);
  if (elite) {
    // charge rings spinning up around the lance + side guard fins
    for (let k = 0; k < 3; k++) { const rg = B.ring(0.9 - k * 0.2, 0.05, B.basicGlow(ICE, 0.8), 32, 4); rg.position.z = lz + 1.2 + k * 1.2; g.add(rg); }
    for (const s of [-1, 1]) { const f = new THREE.Shape(); f.moveTo(0, 0); f.lineTo(1.8, -0.6); f.lineTo(2.1, -2.4); f.lineTo(0.3, -1.6); f.closePath(); const fm = new THREE.Mesh(new THREE.ExtrudeGeometry(f, { depth: 0.08, bevelEnabled: false }), bandM); fm.rotation.x = Math.PI / 2; const h = new THREE.Group(); h.add(fm); h.position.set(s * (R + 0.2), 0, 1.6); h.scale.x = s; g.add(h); }
  }
  // cattail pod: the armoured seed-head body around the middle (cockpit + core)
  const podM = B.ancientMat('reedPod', { glow: ICE, gi: 1.4, rep: [4, 2], tint: 0xb8c0d0 });
  const pod = B.lathe([[0, -2.2], [R + 0.45, -1.9], [R + 0.75, -0.6], [R + 0.8, 0.8], [R + 0.55, 1.9], [0.3, 2.4], [0, 2.45]], podM, 24); pod.rotation.x = Math.PI / 2; pod.position.z = elite ? 0.4 : 0.2; g.add(pod);
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; const rib = B.taperTube([[Math.cos(a) * (R + 0.48), Math.sin(a) * (R + 0.48), pod.position.z - 1.9], [Math.cos(a) * (R + 0.85), Math.sin(a) * (R + 0.85), pod.position.z], [Math.cos(a) * (R + 0.6), Math.sin(a) * (R + 0.6), pod.position.z + 1.9]], 0.09, 0.05, dark, 16, 5); g.add(rib); }
  g.add(B.mesh(new THREE.SphereGeometry(0.32, 12, 8), B.glowMat(VIO, 4), 0, R + 0.55, pod.position.z + 1.4));
  // long leaf-blade wings sweeping back from the pod
  const nl = elite ? 4 : 2;
  for (let i = 0; i < nl; i++) {
    const a = (i / nl) * Math.PI * 2 + (elite ? Math.PI / 4 : 0);
    const c = Math.cos(a), sn = Math.sin(a);
    const pts = [[c * (R + 0.6), sn * (R + 0.6), 0.8], [c * (R + 2.2), sn * (R + 2.2), -1.5], [c * (R + 3.0), sn * (R + 3.0), -4.5], [c * (R + 2.7), sn * (R + 2.7), -6.5]];
    const leaf = B.taperTube(pts, 0.32, 0.02, podM, 30, 8); leaf.scale.set(1, 1, 1); g.add(leaf);
    g.add(B.taperTube(pts.map(p => [p[0] * 1.06, p[1] * 1.06, p[2]]), 0.06, 0.01, B.glowMat(VIO, 2.2), 30, 4));
  }
  // drives
  for (let i = 0; i < (elite ? 3 : 2); i++) {
    const a = i / (elite ? 3 : 2) * Math.PI * 2 + 0.5; const x = Math.cos(a) * R * 0.7, y = Math.sin(a) * R * 0.7;
    g.add(B.mesh(new THREE.SphereGeometry(0.16, 8, 6), B.glowMat(ICE, 4), x, y, -len * 0.55));
    const h = B.halo(ICE, 1.8, 0.7); h.position.set(x, y, -len * 0.6); g.add(h);
  }
  return L.shadowAll(g);
}
const root = new THREE.Group(); scene.add(root);
const e = reed(true); e.position.set(0, 0, 3); root.add(e);
const n1 = reed(false); n1.position.set(-6.5, 1.5, -5); root.add(n1);
const n2 = reed(false); n2.position.set(6, -1.0, -6); root.add(n2);
// speed streaks behind each
const sM = B.basicGlow(ICE, 0.25);
for (const s of [e, n1, n2]) for (let i = 0; i < 6; i++) { const p = s.position.clone().add(new THREE.Vector3(rr(-0.8, 0.8), rr(-0.8, 0.8), -5)); root.add(L.beamBetween(p, p.clone().add(new THREE.Vector3(0, 0, -rr(4, 9))), 0.03, sM)); }
root.rotation.y = 0.75;
// labels via small tags would clutter; elite is the larger one in front
B.frame(camera, root, [1.0, 0.65, 0.05], 0.68, [0.5, -0.5, 2.5]);
S.render();
L.done();
