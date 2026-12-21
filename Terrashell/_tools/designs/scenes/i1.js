// I1 Lighthouse: the keeper's island now lives inside a Terrashell; the lamp room pierces the dome through a sealed brass collar.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 101, exposure: 0.82, key: 2.0, size: 16 });
const { scene, camera } = S;

const T = P.terrashell({ R: 10, cut: 0.3, ground: 'grass', base: 'rock', baseDepth: 1.0 });
scene.add(T.g);
const gr = T.groundR, top = T.R - T.c;

// rocky shore outcrops inside
const rocks = new THREE.Group(); scene.add(rocks);
for (let i = 0; i < 14; i++) {
  const a = rr(2.2, 4.4), r = rr(gr * 0.55, gr * 0.9);
  const rk = P.rockMesh(rr(0.4, 1.3), { detail: 3, seed: i + 3, rough: 0.35, freq: 1.8, colorFn: P.rockColors([0.45, 0.42, 0.4], [0.55, 0.5, 0.45], [0.2, 0.2, 0.2], i) });
  rk.position.set(Math.cos(a) * r, rr(-0.2, 0.15), Math.sin(a) * r); rk.scale.y = rr(0.5, 0.9); rocks.add(rk);
}
// tower (masonry, cream with rust-red bands)
const tw = new THREE.Group(); tw.position.set(0, 0, -0.6); scene.add(tw);
const TH = top - 0.15;
const cream = P.detailMat({ color: 0xe0d2b4, roughness: 0.85 }, { tex: P.detail.masonry(), scale: 1.1, bump: 1.0, mixAmt: 0.35 });
const red = P.detailMat({ color: 0x9a3a28, roughness: 0.8 }, { tex: P.detail.masonry(), scale: 1.1, bump: 1.0, mixAmt: 0.35 });
const segs = 6;
for (let i = 0; i < segs; i++) {
  const y0 = i / segs * (TH - 0.6), y1 = (i + 1) / segs * (TH - 0.6);
  const r0 = 1.25 - y0 * 0.075, r1 = 1.25 - y1 * 0.075;
  tw.add(cyl(r1, r0, y1 - y0, i % 2 ? red : cream, 24, 0, y0 + (y1 - y0) / 2 + 0.3, 0));
}
tw.add(cyl(1.7, 1.8, 0.3, P.necroStoneRaw(), 16, 0, 0.15, 0));
// windows spiralling up + door
for (let i = 0; i < 6; i++) {
  const y = 1.2 + i * 0.95, a = i * 1.3 + 0.6, r = 1.25 - y * 0.075 + 0.02;
  const wv = box(0.22, 0.38, 0.06, M.lampGlow(0xffc070), Math.cos(a) * r, y, Math.sin(a) * r); wv.lookAt(Math.cos(a) * 9, y, Math.sin(a) * 9); tw.add(wv);
  const fr = box(0.32, 0.48, 0.04, M.darkMetal(), Math.cos(a) * (r - 0.01), y, Math.sin(a) * (r - 0.01)); fr.lookAt(Math.cos(a) * 9, y, Math.sin(a) * 9); tw.add(fr);
}
tw.add(box(0.55, 0.95, 0.1, M.wood(), 0, 0.78, 1.25)); tw.add(box(0.75, 0.1, 0.3, M.darkMetal(), 0, 1.3, 1.3));
// brass collar where the tower passes through the glass
const collarY = TH;
tw.add(cyl(0.95, 0.95, 0.5, M.brass(), 32, 0, collarY, 0));
{ const t = new THREE.Mesh(new THREE.TorusGeometry(1.15, 0.12, 10, 40), M.brass()); t.rotation.x = Math.PI / 2; t.position.y = collarY - 0.12; tw.add(t); }
for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; tw.add(box(0.06, 0.06, 0.06, M.darkMetal(), Math.cos(a) * 1.15, collarY + 0.02, Math.sin(a) * 1.15)); }
// gallery + lamp room outside the dome
const gy = collarY + 0.35;
tw.add(cyl(1.35, 1.2, 0.18, M.darkMetal(), 32, 0, gy, 0));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; tw.add(box(0.03, 0.45, 0.03, M.brass(), Math.cos(a) * 1.3, gy + 0.3, Math.sin(a) * 1.3)); }
{ const t = new THREE.Mesh(new THREE.TorusGeometry(1.3, 0.03, 6, 48), M.brass()); t.rotation.x = Math.PI / 2; t.position.y = gy + 0.52; tw.add(t); }
const lampRoomGlass = new THREE.Mesh(new THREE.CylinderGeometry(0.75, 0.75, 1.1, 16, 1, true), new THREE.MeshStandardMaterial({ color: 0xfff0c8, emissive: 0xffd080, emissiveIntensity: 0.6, transparent: true, opacity: 0.55, roughness: 0.1 }));
lampRoomGlass.position.y = gy + 0.65; tw.add(lampRoomGlass);
for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; tw.add(box(0.05, 1.1, 0.05, M.darkMetal(), Math.cos(a) * 0.76, gy + 0.65, Math.sin(a) * 0.76)); }
tw.add(P.lamp(0xffe8b0, 0.32)); tw.children.at(-1).position.y = gy + 0.65;
const dome = new THREE.Mesh(new THREE.SphereGeometry(0.85, 20, 10, 0, 7, 0, 1.5), M.copper()); dome.position.y = gy + 1.2; tw.add(dome);
tw.add(cyl(0.03, 0.03, 0.7, M.darkMetal(), 6, 0, gy + 2.3, 0)); tw.add(P.lamp(0xff5030, 0.06)); tw.children.at(-1).position.y = gy + 2.65;
{ const s = P.glowSprite(0xffd890, 3.2, 0.9); s.position.y = gy + 0.65; tw.add(s); }
// beams
const beamM = new THREE.ShaderMaterial({
  transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, side: THREE.DoubleSide,
  vertexShader: 'varying vec2 vU; void main(){ vU = uv; gl_Position = projectionMatrix*modelViewMatrix*vec4(position,1.0); }',
  fragmentShader: 'varying vec2 vU; void main(){ float a = vU.y; a = pow(a, 1.4) * 0.22 * (1.0 - pow(abs(vU.x*2.0-1.0),2.0)); gl_FragColor = vec4(1.0,0.85,0.55,a); }',
});
for (const [ry, len] of [[1.0, 10.5], [1.0 + Math.PI, 9]]) {
  const cg = new THREE.ConeGeometry(1.6, len, 24, 1, true); cg.translate(0, -len / 2, 0); cg.rotateZ(Math.PI / 2);
  const b = new THREE.Mesh(cg, beamM); b.position.y = gy + 0.65; b.rotation.y = ry; b.rotation.z = -0.06; tw.add(b);
}
L.shadowAll(tw); tw.traverse(o => { if (o.material === beamM || o.isSprite) o.castShadow = false; });

// keeper's cottage, garden, path, fence
const cot = L.building({ w: 2.6, h: 1.7, d: 2.0, wall: [190, 176, 150], lit: 0.8, roof: 'pitched', key: 'cot' }); cot.position.set(3.5, 0, 1.6); cot.rotation.y = -0.5; scene.add(cot);
const shed = L.building({ w: 1.2, h: 1.1, d: 1.2, wall: [120, 90, 60], lit: 0.4, roof: 'pitched', key: 'shed' }); shed.position.set(5.6, 0, -1.6); shed.rotation.y = -1.0; scene.add(shed);
// paving path from cottage to tower door
const pathM = new THREE.MeshStandardMaterial({ map: L.tex.paving([1, 1]), color: 0xb8a890, roughness: 0.9 });
for (let i = 0; i < 12; i++) { const t = i / 11; const x = 0.4 + t * 2.4, z = 1.2 + t * 0.4 + Math.sin(t * 3) * 0.35; const st = cyl(rr(0.22, 0.3), rr(0.22, 0.3), 0.06, pathM, 7, x, 0.03, z); st.receiveShadow = true; scene.add(st); }
for (let i = 0; i < 14; i++) { const t = i / 13; scene.add(L.box(0.06, 0.5, 0.06, M.wood(), 1.6 + t * 5.4, 0.25, 3.6 + Math.sin(t * 2.2) * 0.9 - t * 1.8)); }
for (let i = 0; i < 13; i++) { const t0 = i / 13, t1 = (i + 1) / 13; const a = new THREE.Vector3(1.6 + t0 * 5.4, 0.4, 3.6 + Math.sin(t0 * 2.2) * 0.9 - t0 * 1.8), b = new THREE.Vector3(1.6 + t1 * 5.4, 0.4, 3.6 + Math.sin(t1 * 2.2) * 0.9 - t1 * 1.8); scene.add(L.beamBetween(a, b, 0.04, M.wood())); }
// vegetable rows
for (let r = 0; r < 4; r++) for (let i = 0; i < 7; i++) {
  const b = new THREE.Mesh(new THREE.IcosahedronGeometry(0.16, 1), new THREE.MeshStandardMaterial({ color: new THREE.Color().setHSL(rr(0.22, 0.3), 0.55, rr(0.2, 0.3)), roughness: 0.8, flatShading: true }));
  b.position.set(4.6 + i * 0.38 - r * 0.25, 0.12, 3.0 + r * 0.45 - i * 0.2); b.castShadow = true; scene.add(b);
}
for (let r = 0; r < 4; r++) { const bed = box(2.8, 0.08, 0.3, M.dirt(), 5.75 - r * 0.25, 0.04, 2.4 + r * 0.45); bed.rotation.y = 0.48; scene.add(bed); }
// trees + bushes
for (const [x, z, h, s] of [[-4.5, 2.6, 3.2, 1], [-5.6, -1.5, 2.6, 2], [3.2, -4.6, 3.0, 3], [-2.6, -5.2, 2.2, 4]]) {
  L.seed(400 + s);
  const t = P.tree({ h, trunkR: 0.15, levels: 2, leaves: 160, leafSize: 0.2, clumpR: 0.6 }); t.position.set(x, 0, z); scene.add(t);
}
for (let i = 0; i < 16; i++) {
  const a = rand() * 6.28, r = rr(4, gr - 0.8); const x = Math.cos(a) * r, z = Math.sin(a) * r; if (Math.hypot(x - 3.5, z - 1.6) < 2.2) continue;
  const b = new THREE.Mesh(new THREE.IcosahedronGeometry(rr(0.25, 0.5), 1), new THREE.MeshStandardMaterial({ color: new THREE.Color().setHSL(rr(0.2, 0.3), 0.45, rr(0.14, 0.24)), roughness: 0.9, flatShading: true }));
  b.position.set(x, 0.15, z); b.scale.y = 0.7; b.castShadow = true; scene.add(b);
}
scene.add(P.grassTufts(gr - 0.3, 5000, (x, z) => Math.hypot(x, z + 0.6) > 1.9 && Math.hypot(x - 3.5, z - 1.6) > 1.8));
// keeper, washing line, bench, lamp posts
{ const k = L.person({ hat: 'flat' }); k.position.set(1.6, 0, 1.9); k.rotation.y = -0.6; scene.add(k); }
{ const k = L.person({ hat: 'hair' }); k.position.set(5.0, 0, 2.6); k.rotation.y = 2.4; scene.add(k); }
for (const [x, z] of [[1.0, 3.3], [3.0, 4.4]]) scene.add(L.box(0.05, 1.1, 0.05, M.wood(), x, 0.55, z));
scene.add(L.beamBetween(new THREE.Vector3(1.0, 1.05, 3.3), new THREE.Vector3(3.0, 1.05, 4.4), 0.015, M.black()));
for (let i = 0; i < 5; i++) { const t = (i + 0.5) / 5; const c = box(0.25, 0.32, 0.02, M.cloth(pick([0xd8d0c0, 0x8a3a2a, 0x3a5a7a, 0xc8a050])), 1.0 + t * 2.0, 0.86, 3.3 + t * 1.1); c.rotation.y = -0.5; scene.add(c); }
for (const [x, z] of [[1.2, 0.6], [2.6, 2.4], [-1.4, 1.5]]) { const lp = L.lampPost(1.3); lp.position.set(x, 0, z); scene.add(lp); }
// little shuttle on a docking arm outside the shell
{
  const g = new THREE.Group(); scene.add(g);
  const a = 0.35; const x0 = Math.cos(a) * (gr + 0.2), z0 = Math.sin(a) * (gr + 0.2);
  g.add(L.beamBetween(new THREE.Vector3(x0, -0.5, z0), new THREE.Vector3(x0 + 2.6, -0.6, z0 + 1.0), 0.3, M.darkMetal()));
  g.add(L.beamBetween(new THREE.Vector3(x0, -0.8, z0), new THREE.Vector3(x0 + 2.6, -0.6, z0 + 1.0), 0.12, M.brass()));
  const pad = cyl(0.9, 0.8, 0.15, M.metal(), 20, x0 + 3.0, -0.55, z0 + 1.15); g.add(pad);
  const sh = new THREE.Group(); sh.position.set(x0 + 3.0, -0.25, z0 + 1.15); sh.rotation.y = -0.8; g.add(sh);
  const hull = new THREE.Mesh(new THREE.CapsuleGeometry(0.28, 0.8, 6, 12), M.brass()); hull.rotation.z = Math.PI / 2; sh.add(hull);
  sh.add(box(0.3, 0.12, 0.2, P.glassMat ? new THREE.MeshStandardMaterial({ color: 0x8fc8e8, emissive: 0x4a90c0, emissiveIntensity: 0.6, roughness: 0.2 }) : M.black(), 0.4, 0.12, 0));
  sh.add(cyl(0.12, 0.16, 0.2, M.darkMetal(), 10, -0.68, 0, 0)); sh.children.at(-1).rotation.z = Math.PI / 2;
  sh.add(box(0.5, 0.04, 0.9, M.copper(), -0.1, -0.05, 0));
  sh.add(P.lamp(0x8fc8e8, 0.07)); sh.children.at(-1).position.set(-0.8, 0, 0);
  L.shadowAll(g);
}
L.pointGlow(scene, 3.5, 1.5, 3.3, 0xffb060, 3, 5);

camera.position.set(0, 16, 42);
camera.lookAt(0, 0.0, 0);
P.finish(S);
