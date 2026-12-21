// E11 Old gate — given a use: an ANCIENT TOLL GATE. The opening is sealed by a field;
// ships dock at the toll collar, offer crystals, and the glyph dials turn to open the way.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(1101);
const S = B.stage({ exposure: 0.85, bloom: [0.5, 0.45, 0.84], key: 1.7, warm: 0xfff2e4, fill: 0x8aa8ff, fillI: 0.6, size: 40 });
const { scene, camera } = S;
const ICE = B.ICE, VIO = B.VIOLET;
const stone = B.ancientMat('gateS', { glow: ICE, gi: 1.4, rep: [1, 1], tint: 0xa8afbe, base: [160, 164, 176], density: 0.45, rough: 0.85, metal: 0.1 });
const stoneD = B.ancientMat('gateD', { glow: VIO, gi: 1.8, rep: [2, 1], tint: 0x7a8094, base: [140, 144, 160], density: 0.8, rough: 0.8, metal: 0.1 });
const bronze = L.mat('gBronze', { map: L.tex.brass(), color: 0x8aa0a8, roughness: 0.4, metalness: 0.9 }); // verdigris-cold bronze
const dark = L.mat('gDark', { map: L.tex.metal([1, 1], [40, 44, 56]), roughness: 0.4, metalness: 0.8 });
const G = new THREE.Group(); scene.add(G); // ring stands in the XY plane, ships pass along z
const R = 11;
// heavy ring of keystones
const N = 28;
for (let i = 0; i < N; i++) {
  const a = i / N * Math.PI * 2;
  const broken = i === 9 || i === 10;
  const b = new THREE.Mesh(new THREE.BoxGeometry(2.6, broken ? 1.8 : 3.0, 3.4), stone);
  b.position.set(Math.cos(a) * (R + 1.5), Math.sin(a) * (R + 1.5), 0); b.rotation.z = a + Math.PI / 2;
  if (broken) { b.position.multiplyScalar(1.04); b.rotation.x = 0.2; }
  G.add(b);
  // raised rims front and back
  const rimA = box(2.7, 0.5, 0.4, stoneD, 0, 0, 0); rimA.position.set(Math.cos(a) * (R + 3.0), Math.sin(a) * (R + 3.0), 1.6); rimA.rotation.z = a + Math.PI / 2; G.add(rimA);
  // inner glyph strip
  const gl = box(2.4, 0.08, 1.8, B.glowMat(ICE, 0.7), 0, 0, 0); gl.position.set(Math.cos(a) * (R - 0.04), Math.sin(a) * (R - 0.04), 0); gl.rotation.z = a + Math.PI / 2; if (!broken) G.add(gl);
}
// broken chunks drifting off the damaged section
for (let i = 0; i < 9; i++) { const a = rr(2.0, 2.4); const c = box(rr(0.4, 1.2), rr(0.4, 1), rr(0.4, 1.2), stone, Math.cos(a) * rr(R + 3, R + 7), Math.sin(a) * rr(R + 3, R + 7), rr(-2, 3)); c.rotation.set(rand() * 3, rand() * 3, rand() * 3); G.add(c); }
// GLYPH DIALS: two counter-rotating rings on the front face, like a combination lock
for (const [r, n, off, mat] of [[R + 0.9, 24, 0.12, stoneD], [R - 0.6, 18, 0.0, bronze]]) {
  const d = new THREE.Group(); d.position.z = 2.0; G.add(d);
  d.add(B.ring(r, 0.18, bronze, 128, 8));
  for (let k = 0; k < n; k++) { const a = k / n * Math.PI * 2 + off; const p = box(1.0, 0.75, 0.25, mat, Math.cos(a) * r, Math.sin(a) * r, 0.15); p.rotation.z = a - Math.PI / 2; d.add(p);
    if (k % 3 === 0) d.add(B.mesh(new THREE.CircleGeometry(0.22, 12), B.glowMat(k % 2 ? VIO : ICE, 3), Math.cos(a) * r, Math.sin(a) * r, 0.3)); }
}
// alignment marker at the top: the three lit glyphs that must line up
for (let k = -1; k <= 1; k++) { const a = Math.PI / 2 + k * 0.08; G.add(box(0.12, 3.2, 0.12, B.glowMat(VIO, 3), Math.cos(a) * (R + 0.2), Math.sin(a) * (R + 0.2), 2.6)); }
// big gears at the base that drive the dials
for (const [x, r] of [[-4.5, 2.6], [4.5, 2.6], [0, 1.6]]) {
  const gg = new THREE.Group(); gg.position.set(x, -R - 3.8 - (r < 2 ? 1.2 : 0), 1.2); G.add(gg);
  gg.add(cyl(r, r, 0.6, bronze, 32)); gg.children.at(-1).rotation.x = Math.PI / 2;
  for (let k = 0; k < 16; k++) { const a = k / 16 * Math.PI * 2; const t = box(0.45, 0.5, 0.6, bronze, Math.cos(a) * (r + 0.2), Math.sin(a) * (r + 0.2), 0); t.rotation.z = a; gg.add(t); }
  gg.add(cyl(0.5, 0.5, 1.0, dark, 16)); gg.children.at(-1).rotation.x = Math.PI / 2;
  for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2; gg.add(L.beamBetween(new THREE.Vector3(0, 0, 0.35), new THREE.Vector3(Math.cos(a) * r * 0.85, Math.sin(a) * r * 0.85, 0.35), 0.22, dark)); }
}
// foundation plinth under the gate
G.add(box(16, 3, 6, stone, 0, -R - 5.6, 0));
G.add(box(17, 0.6, 6.6, stoneD, 0, -R - 4.0, 0));
// THE SEAL: hex-grid barrier filling the opening (closed until the toll is paid)
{
  const hexT = B.ctex(256, 256, (g, w, h) => {
    g.fillStyle = 'rgba(0,0,0,0)'; g.clearRect(0, 0, w, h);
    const s = 16, hh = Math.sqrt(3) * s;
    for (let row = -1; row < h / hh + 1; row++) for (let col = -1; col < w / (s * 1.5) + 1; col++) {
      const cx = col * s * 1.5, cy = row * hh + (col % 2 ? hh / 2 : 0);
      g.beginPath(); for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; g.lineTo(cx + Math.cos(a) * s * 0.95, cy + Math.sin(a) * s * 0.95); } g.closePath();
      g.fillStyle = `rgba(160,120,255,${rr(0.05, 0.22)})`; g.fill(); g.strokeStyle = 'rgba(220,200,255,0.9)'; g.lineWidth = 1.5; g.stroke();
    }
  }, [3, 3]);
  const seal = new THREE.Mesh(new THREE.CircleGeometry(R - 0.1, 64), new THREE.MeshBasicMaterial({ map: hexT, transparent: true, opacity: 0.4, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
  G.add(seal);
  const core = new THREE.Mesh(new THREE.CircleGeometry(R - 0.1, 64), new THREE.MeshBasicMaterial({ map: B.radialTex([[0, 'rgba(120,80,220,0.0)'], [0.7, 'rgba(120,80,220,0.05)'], [1, 'rgba(170,130,255,0.45)']], 'seal'), transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
  G.add(core);
  L.pointGlow(scene, 0, 0, 4, VIO, 30, 22);
}
// TOLL COLLAR: a docking arm on the right with a ring, clamps, and an offering cradle
{
  const T = new THREE.Group(); T.position.set(R + 4.2, -3.5, 2.5); G.add(T);
  T.add(box(5, 1.6, 2.2, stone, 2.2, 0, 0));
  T.add(box(1.8, 6, 1.8, stoneD, 4.6, -2.0, 0)); // support pillar to plinth
  const col = new THREE.Group(); col.position.set(5.6, 1.8, 3.0); T.add(col);
  col.add(B.ring(1.8, 0.35, bronze, 48, 10));
  for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; const cl = box(0.4, 0.9, 1.2, stoneD, Math.cos(a) * 2.1, Math.sin(a) * 2.1, 0.4); cl.rotation.z = a; col.add(cl); col.add(B.mesh(new THREE.SphereGeometry(0.12, 8, 6), B.glowMat(ICE, 3), Math.cos(a) * 2.35, Math.sin(a) * 2.35, 0.9)); }
  col.add(box(0.8, 0.8, 3.2, dark, 0, -1.6, -1.6));
  // a docked player ship, nose in the collar
  const ship = B.playerShip(1.8); ship.position.set(0, 0, 3.4); ship.rotation.y = Math.PI; col.add(ship);
  // offering cradle with toll crystals being drawn up into the gate
  const cr = new THREE.Group(); cr.position.set(1.5, 1.0, 0.6); T.add(cr);
  cr.add(B.lathe([[0, -0.4], [1.0, -0.3], [1.3, 0.3], [1.15, 0.35], [0.9, -0.15], [0, -0.2]], bronze, 24));
  const crysM = new THREE.MeshStandardMaterial({ color: 0xe6d8ff, emissive: VIO, emissiveIntensity: 1.6, roughness: 0.1, transparent: true, opacity: 0.9 });
  for (let k = 0; k < 6; k++) { const c = new THREE.Mesh(new THREE.OctahedronGeometry(0.3, 0), crysM); c.scale.y = 1.8; c.position.set(rr(-0.6, 0.6), 0.3, rr(-0.6, 0.6)); c.rotation.z = rr(-0.4, 0.4); cr.add(c); }
  for (let k = 0; k < 4; k++) { const c = new THREE.Mesh(new THREE.OctahedronGeometry(0.22, 0), crysM); c.scale.y = 1.8; c.position.set(-0.6 - k * 1.3, 1.2 + k * 1.6, 0); cr.add(c); }
  cr.add(L.beamBetween(new THREE.Vector3(0, 0.4, 0), new THREE.Vector3(-6, 8, -0.6), 0.12, B.basicGlow(VIO, 0.5)));
}
// four guardian lamps on stalks around the ring
for (const a of [0.8, 2.35, 3.95, 5.5]) {
  const x = Math.cos(a) * (R + 4.6), y = Math.sin(a) * (R + 4.6);
  G.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * (R + 2.8), Math.sin(a) * (R + 2.8), 0), new THREE.Vector3(x, y, 0), 0.6, stoneD));
  G.add(B.mesh(new THREE.OctahedronGeometry(0.6, 0), B.glowMat(ICE, 3), x, y, 0));
  const h = B.halo(ICE, 3, 0.6); h.position.set(x, y, 0); G.add(h);
}
L.shadowAll(G);
G.traverse(o => { if (o.material && o.material.blending === THREE.AdditiveBlending) { o.castShadow = false; o.receiveShadow = false; } });
G.rotation.y = -0.45;
camera.position.set(16, 18, 80); camera.lookAt(4, -3, 0);
S.render();
L.done();
