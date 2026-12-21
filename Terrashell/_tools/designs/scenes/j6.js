// J6 Ice berg (and the A7 ice asteroid): a real ice body. Layered strata (clear blue, white, dust bands), glowing deep cracks,
// frost and snow on the upper faces, icicles under overhangs, sheared faces and calved blocks drifting off.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 606, exposure: 0.62, key: 1.2, size: 20, warm: 0xfff4e8, fill: 0x88aaff, fillI: 0.6 });
const { scene, camera } = S;
{ const rl = new THREE.DirectionalLight(0xdfe8ff, 1.1); rl.position.set(-50, 12, 20); scene.add(rl); const bl = new THREE.DirectionalLight(0x6a90ff, 0.8); bl.position.set(40, -20, -30); scene.add(bl); }

const pal = [[0.4, 0.6, 0.78], [0.66, 0.76, 0.84], [0.24, 0.42, 0.64], [0.42, 0.4, 0.4], [0.52, 0.68, 0.82], [0.18, 0.32, 0.56]];
const iceMat = (extra = {}) => P.detailMat({ vertexColors: true, roughness: 0.18, metalness: 0.08, emissive: 0x0a2a5a, emissiveIntensity: 0.3, ...extra }, { tex: P.detail.ice(), scale: 0.7, bump: 3.0, mixAmt: 0.3 });
const shear = new THREE.Vector3(0.2, 0.1, 1).normalize();
const geo = P.rockGeo(6, { detail: 6, seed: 61, rough: 0.16, freq: 1.2, ridge: 0.22, fine: 0.04, terrace: 0.35, craters: 6, craterSize: [0.15, 0.35], stretch: [1.5, 0.85, 0.95],
  dispFn: (v, h) => { const s = v.dot(shear); return s > 0.55 ? h - (s - 0.55) * 0.9 : h; },
  colorFn: P.strataColors(pal, 6, 5) });
const berg = new THREE.Group(); scene.add(berg);
berg.add(new THREE.Mesh(geo, iceMat()));
// snow / frost on upward faces
const nrm = geo.attributes.normal, V = new THREE.Vector3();
const snowM = P.detailMat({ color: 0x9aa8b8, roughness: 0.95 }, { tex: P.detail.rock(), scale: 1.6, bump: 1.2, mixAmt: 0.2 });
const up = (i) => nrm.getY(i) + (P.fbm3(geo.attributes.position.getX(i) * 0.5, geo.attributes.position.getY(i) * 0.5, geo.attributes.position.getZ(i) * 0.5, 3) - 0.5) * 0.9;
berg.add(new THREE.Mesh(P.faceSubset(geo, (i) => up(i) > 0.7, 0.05), snowM));
// glowing deep cracks
const crackM = new THREE.MeshStandardMaterial({ color: 0x9fe0ff, emissive: 0x3aa8ff, emissiveIntensity: 1.6, roughness: 0.2 });
L.seed(66);
for (const tg of P.surfaceVeins(geo, { n: 7, arc: [0.8, 2.2], radius: 0.08, sink: 0.45, warp: 0.25, branches: 2, seedOff: 6 })) berg.add(new THREE.Mesh(tg, crackM));
// dark dust bands (rock inclusions)
for (let i = 0; i < 14; i++) { const d = new THREE.Vector3(rr(-1, 1), rr(-0.5, 0.5), rr(-1, 1)).normalize(); const r = P.rockMesh(rr(0.25, 0.6), { detail: 3, seed: 600 + i, rough: 0.3, colorFn: P.rockColors([0.25, 0.23, 0.22], [0.32, 0.3, 0.28], [0.1, 0.1, 0.1], i) }); r.position.set(d.x * 8.4, d.y * 4.6, d.z * 5.4); berg.add(r); }
// icicles under overhangs
const icM = new THREE.MeshStandardMaterial({ color: 0xcfeaff, emissive: 0x2a70c0, emissiveIntensity: 0.4, roughness: 0.08, transparent: true, opacity: 0.9 });
{ const pa = geo.attributes.position; let k = 0; for (let i = 0; i < pa.count && k < 90; i += 3) { if (nrm.getY(i) < -0.45 && nrm.getY(i) > -0.8 && rand() < 0.08) { const h = rr(0.3, 1.2); const ic = new THREE.Mesh(new THREE.ConeGeometry(rr(0.05, 0.14), h, 6), icM); ic.position.fromBufferAttribute(pa, i); ic.position.y -= h / 2; ic.rotation.x = Math.PI; berg.add(ic); k++; } } }
// clear ice spires on the top ridge
for (let i = 0; i < 7; i++) {
  const h = rr(1.2, 3.2), r = rr(0.25, 0.5); const g = new THREE.ConeGeometry(r, h, 5); g.translate(0, h / 2, 0);
  const sp = new THREE.Mesh(g, new THREE.MeshPhysicalMaterial({ color: 0xbfe6ff, emissive: 0x2a6ab0, emissiveIntensity: 0.4, roughness: 0.05, transparent: true, opacity: 0.85, flatShading: true, clearcoat: 1 }));
  sp.position.set(rr(-4.5, 3.5), 3.6 + rr(-0.4, 0.3), rr(-1.5, 1.5)); sp.rotation.set(rr(-0.4, 0.4), rand() * 3, rr(-0.4, 0.4)); berg.add(sp);
}
// calved blocks drifting off the sheared face
for (let i = 0; i < 7; i++) {
  const s = rr(0.35, 1.1); const bg = P.rockGeo(s, { detail: 1, seed: 700 + i, rough: 0.35, freq: 1.2, stretch: [1.4, 0.7, 1], colorFn: P.strataColors(pal, i, 5) });
  const b = new THREE.Mesh(bg, iceMat({ flatShading: true })); b.position.set(10 + i * 1.1 + rr(0, 0.8), rr(-3.5, 3.5), rr(-3, 5)); b.rotation.set(rand() * 3, rand() * 3, rand() * 3); berg.add(b);
}
// sparkle frost glints
for (let i = 0; i < 0; i++) { const sp = P.glowSprite(0xe8f6ff, rr(0.15, 0.4), 0.8); const d = new THREE.Vector3(rr(-1, 1), rr(0.2, 1), rr(-0.2, 1)).normalize(); sp.position.set(d.x * 8.5, d.y * 4.7, d.z * 5.5); berg.add(sp); }
L.shadowAll(berg); berg.traverse(o => { if (o.isSprite) o.castShadow = false; });
berg.rotation.set(0.15, -0.35, 0.05);
// tiny survey drone for scale
{ const d = new THREE.Group(); d.position.set(-9.5, 4.5, 4); scene.add(d); d.add(new THREE.Mesh(new THREE.SphereGeometry(0.2, 12, 8), M.brass())); d.add(P.lamp(0x8fc8e8, 0.06)); d.children.at(-1).position.set(0.2, 0, 0.1); for (const s of [-1, 1]) d.add(box(0.5, 0.03, 0.2, M.copper(), s * 0.35, 0, 0)); }
camera.position.set(4, 15, 42);
camera.lookAt(2.5, 0.2, 0);
P.finish(S);
