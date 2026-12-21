// D11 Hush corvette — redesign: a small ancient hunter that lurks in ruins.
// Scene: two of them bursting out of an abandoned ancient shrine set into an asteroid.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(1111);
const S = B.stage({ exposure: 0.85, bloom: [0.5, 0.45, 0.82], key: 1.7, warm: 0xfff2e4, fill: 0x8aa8ff, fillI: 0.6, size: 30 });
const { scene, camera } = S;
const rockM = B.coldRockMat(), ruin = B.ruinMat();
const root = new THREE.Group(); scene.add(root);

// asteroid with a carved shrine front
const ast = B.rock(9, rockM, 4, 2.3, [1.3, 0.9, 1]); ast.position.set(-6, -2, -10); root.add(ast);
for (let i = 0; i < 9; i++) { const r = B.rock(rr(0.4, 1.5), rockM, 2, i * 3.1); r.position.set(rr(-16, 6), rr(-8, 6), rr(-8, 6)); root.add(r); }
// shrine facade: steps, pillars (one snapped), lintel with glyphs, dark doorway lit violet within
const sh = new THREE.Group(); sh.position.set(-3.5, -2.5, -2.2); sh.rotation.y = 0.35; root.add(sh);
for (let i = 0; i < 4; i++) sh.add(box(9 - i * 0.6, 0.45, 2.0 - i * 0.3, ruin, 0, i * 0.45, 1.2 - i * 0.15));
sh.add(box(10, 8.5, 1.0, ruin, 0, 4.4, -1.4));
const doorM = new THREE.MeshBasicMaterial({ color: 0x0a0614 });
sh.add(box(4.2, 5.2, 0.2, doorM, 0, 4.2, -0.85));
for (const x of [-3.6, -2.4, 2.4, 3.6]) {
  const broken = x === 3.6;
  const h = broken ? 3.2 : 6.2;
  sh.add(cyl(0.42, 0.48, h, ruin, 12, x, 1.8 + h / 2, 0)); sh.add(box(1.1, 0.4, 1.1, ruin, x, 2.0, 0));
  if (!broken) sh.add(box(1.1, 0.4, 1.1, ruin, x, 1.8 + h, 0));
  for (let k = 0; k < 8; k++) sh.add(box(0.06, h * 0.9, 0.06, M.darkMetal(), x + Math.cos(k / 8 * 6.28) * 0.46, 1.8 + h / 2, Math.sin(k / 8 * 6.28) * 0.46));
}
// fallen drum of the broken pillar
{ const d = cyl(0.42, 0.42, 2.0, ruin, 12, 4.6, 2.3, 1.6); d.rotation.z = 1.4; d.rotation.y = 0.4; sh.add(d); }
sh.add(box(9.2, 1.1, 1.4, ruin, 0, 8.6, -0.2)); // lintel
sh.add(box(9.6, 0.3, 1.6, ruin, 0, 9.3, -0.2));
// pediment
{ const s = new THREE.Shape(); s.moveTo(-5, 0); s.lineTo(5, 0); s.lineTo(0, 2.2); s.closePath(); const pm = new THREE.Mesh(new THREE.ExtrudeGeometry(s, { depth: 1.2, bevelEnabled: false }), ruin); pm.position.set(0, 9.45, -0.8); sh.add(pm); }
// glowing violet rune ring above the doorway, cracked
sh.add(B.ring(1.0, 0.09, B.glowMat(B.VIOLET, 3), 48, 6, Math.PI * 1.7)); sh.children.at(-1).position.set(0, 7.6, -0.75);
sh.add(B.mesh(new THREE.CircleGeometry(0.6, 6), B.glowMat(B.VIOLET, 2), 0, 7.6, -0.74));
// doorway inner glow
{ const h = B.halo(B.VIOLET, 9, 0.55); h.position.set(0, 4.3, 0.3); sh.add(h); }
L.pointGlow(scene, -3.0, 2.5, 1.5, B.VIOLET, 30, 16);
// cracked blocks and debris flung out of the doorway
for (let i = 0; i < 26; i++) {
  const b = box(rr(0.2, 0.9), rr(0.2, 0.7), rr(0.2, 0.9), i % 3 ? ruin : rockM, rr(-4, 6), rr(-1, 7), rr(0, 9)); b.rotation.set(rand() * 3, rand() * 3, rand() * 3); root.add(b);
}
// dust burst sprites
{ const m = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0x8a86a0, transparent: true, opacity: 0.35, depthWrite: false });
  for (let i = 0; i < 14; i++) { const s = new THREE.Sprite(m); s.position.set(rr(-5, 1), rr(1, 6), rr(0, 5)); const sc = rr(2, 5); s.scale.set(sc, sc, 1); root.add(s); } }
L.shadowAll(sh);

// two corvettes: one just out of the door, one already swinging toward the viewer
const s1 = B.hushShip(); s1.position.set(-2.9, 2.4, 0.2); s1.rotation.set(-0.05, 0.3, 0.0); root.add(s1);
const s2 = B.hushShip(); s2.position.set(6.2, 7.5, 4); s2.rotation.set(0.1, 0.85, -0.3); root.add(s2);

camera.position.set(-4.5, 15, 33); camera.lookAt(2.0, 3.5, 0);
S.render();
L.done();
