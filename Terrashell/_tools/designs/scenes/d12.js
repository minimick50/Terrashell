// D12 Hush flagship — redesign: the bigger elite of the Hush family, met while exploring.
// Scene: it rises out of a broken ancient ring-hangar set in an asteroid, two corvettes as escort.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(1212);
const S = B.stage({ exposure: 0.85, bloom: [0.5, 0.45, 0.82], key: 1.7, warm: 0xfff2e4, fill: 0x8aa8ff, fillI: 0.6, size: 40 });
const { scene, camera } = S;
const rockM = B.coldRockMat(), ruin = B.ruinMat();
const dark = L.mat('hushDark', { map: L.tex.metal([1, 1], [40, 44, 56]), roughness: 0.4, metalness: 0.8 });
const root = new THREE.Group(); scene.add(root);

// asteroid bed
const ast = B.rock(14, rockM, 4, 5.1, [1.4, 0.55, 1.1]); ast.position.set(0, -9, -4); root.add(ast);
for (let i = 0; i < 12; i++) { const r = B.rock(rr(0.5, 2), rockM, 2, i * 1.7); r.position.set(rr(-22, 18), rr(-6, 10), rr(-14, 10)); root.add(r); }
// sunken ring-hangar: a huge broken ring of glyph blocks around a glowing pit
const hg = new THREE.Group(); hg.position.set(0, -1.6, 0); root.add(hg);
const RR = 9, n = 40;
for (let i = 0; i < n; i++) {
  const a = i / n * Math.PI * 2;
  if (i > 27 && i < 33) continue; // collapsed section
  const h = (i > 24 && i < 36) ? rr(0.8, 2.0) : rr(2.6, 3.4);
  const b = box(1.5, h, 1.8, ruin, Math.cos(a) * RR, h / 2, Math.sin(a) * RR); b.rotation.y = -a; hg.add(b);
  if (i % 5 === 0 && h > 2.5) { // pylons with violet lamps
    hg.add(cyl(0.3, 0.45, 3.5, ruin, 8, Math.cos(a) * (RR + 1.2), 1.75, Math.sin(a) * (RR + 1.2)));
    hg.add(B.mesh(new THREE.OctahedronGeometry(0.35), B.glowMat(B.VIOLET, 3), Math.cos(a) * (RR + 1.2), 3.9, Math.sin(a) * (RR + 1.2)));
  }
  if (i % 2 === 0) { const r2 = box(0.4, 0.12, 2.0, B.glowMat(B.ICE, 1.6), Math.cos(a) * (RR - 0.8), 0.06, Math.sin(a) * (RR - 0.8)); r2.rotation.y = -a; hg.add(r2); }
}
// fallen blocks from the collapsed part
for (let i = 0; i < 10; i++) { const a = rr(4.4, 5.3); const b = box(1.4, rr(0.8, 2), 1.6, ruin, Math.cos(a) * rr(10, 13), rr(-0.5, 0.5), Math.sin(a) * rr(10, 13)); b.rotation.set(rr(-0.6, 0.6), rand() * 3, rr(-0.6, 0.6)); hg.add(b); }
// inner docking clamps (now open) and the glowing pit
for (let i = 0; i < 6; i++) {
  const a = i / 6 * Math.PI * 2 + 0.3;
  const c = new THREE.Group(); c.position.set(Math.cos(a) * 6.4, 0.3, Math.sin(a) * 6.4); c.rotation.y = -a; hg.add(c);
  c.add(box(1.0, 0.6, 1.6, dark, 0, 0, 0));
  const arm = box(2.4, 0.35, 0.5, ruin, -1.0, 1.0, 0); arm.rotation.z = 0.9; c.add(arm);
  c.add(box(0.5, 0.25, 0.9, B.glowMat(B.VIOLET, 2), -1.9, 2.0, 0));
}
{ const pit = new THREE.Mesh(new THREE.CircleGeometry(7.6, 48), new THREE.MeshBasicMaterial({ map: B.radialTex([[0, '#f4e8ff'], [0.25, '#b48cff'], [0.6, '#3a1a6a'], [1, '#08040f']], 'pit') })); pit.rotation.x = -Math.PI / 2; pit.position.y = 0.05; hg.add(pit); }
for (const r of [3, 5, 7]) { const rg = B.ring(r, 0.06, B.basicGlow(B.VIOLET, 0.5), 64, 4); rg.rotation.x = Math.PI / 2; rg.position.y = 0.15; hg.add(rg); }
L.pointGlow(scene, 0, 2, 0, B.VIOLET, 60, 24);
L.shadowAll(hg);
// light shaft rising from the pit
{ const m = new THREE.MeshBasicMaterial({ color: B.VIOLET, transparent: true, opacity: 0.12, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide });
  for (let i = 0; i < 4; i++) { const h = B.halo(B.VIOLET, 14 - i * 2.5, 0.35); h.position.set(0, 1 + i * 2.5, 0); root.add(h); } }

// the flagship rising out of the pit, two corvettes peeling away
const f = B.hushShip({ big: true }); f.scale.setScalar(2.0); f.position.set(0, 7.5, 1.0); f.rotation.set(-0.35, 0.55, 0.05); root.add(f);
const c1 = B.hushShip(); c1.position.set(-11, 9, 7); c1.rotation.set(0, -0.2, 0.35); root.add(c1);
const c2 = B.hushShip(); c2.position.set(12, 11, 4); c2.rotation.set(0.05, 0.9, -0.4); root.add(c2);

camera.position.set(-6, 26, 52); camera.lookAt(0, 4, 0);
S.render();
L.done();
