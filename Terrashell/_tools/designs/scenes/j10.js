// J10-J17 Rocks and deposits: real textured asteroids (craters, strata, fractures, regolith), and deposits where the resource is part of the rock:
// ore veins, metal seams and nuggets, a crystal geode, an ice crust with icicles, glowing plasma fissures.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 1010, exposure: 0.8, key: 1.4, size: 30, fov: 24, fillI: 0.5 });
const { scene, camera } = S;
{ const rl = new THREE.DirectionalLight(0xffe4c8, 2.2); rl.position.set(-60, 18, 25); scene.add(rl); const bl = new THREE.DirectionalLight(0x8fb0ff, 0.6); bl.position.set(50, -10, -20); scene.add(bl); }
const fb = P.fbm3, rg = P.ridged3;
const dirOf = (geo, i, out) => out.fromBufferAttribute(geo.attributes.position, i).normalize();
const V = new THREE.Vector3();
const slots = [[-10.5, 4.2], [-3.5, 4.2], [3.5, 4.2], [10.5, 4.2], [-10.5, -4.2], [-3.5, -4.2], [3.5, -4.2], [10.5, -4.2]];
function put(obj, k, rot = [0.3, 0.4, 0.1]) { obj.position.set(slots[k][0], slots[k][1], 0); obj.rotation.set(...rot); scene.add(obj); return obj; }

// J10 rubble rock: dark carbonaceous, cratered, embedded boulders
{
  const g = new THREE.Group();
  const geo = P.rockGeo(2.3, { detail: 6, fine: 0.07, terrace: 0.5, seed: 10, rough: 0.22, freq: 1.3, ridge: 0.1, craters: 22, craterSize: [0.1, 0.5], stretch: [1.15, 0.9, 1], colorFn: P.rockColors([0.32, 0.29, 0.27], [0.42, 0.37, 0.32], [0.14, 0.13, 0.12], 1) });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  for (let i = 0; i < 0; i++) { const d = new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)).normalize(); const b = P.rockMesh(rr(0.35, 0.7), { detail: 3, seed: 100 + i, rough: 0.3, colorFn: P.rockColors([0.36, 0.32, 0.29], [0.46, 0.4, 0.34], [0.15, 0.14, 0.13], i) }); b.position.copy(d).multiplyScalar(2.2); g.add(b); }
  L.shadowAll(g); put(g, 0);
}
// J11 banded stony rock: elongated, layered strata, ridges
{
  const geo = P.rockGeo(2.0, { detail: 6, fine: 0.06, terrace: 0.6, seed: 11, rough: 0.18, freq: 1.1, ridge: 0.22, craters: 8, stretch: [1.55, 0.85, 1.0], colorFn: P.strataColors([[0.62, 0.52, 0.42], [0.36, 0.3, 0.27], [0.72, 0.66, 0.56], [0.3, 0.26, 0.24], [0.56, 0.42, 0.32]], 11, 5) });
  const m = new THREE.Mesh(geo, P.rockMat()); m.castShadow = m.receiveShadow = true; put(m, 1, [0.25, 0.2, 0.35]);
}
// J12 fractured angular chunk, rusty iron-rich
{
  const geo = P.rockGeo(2.1, { detail: 6, fine: 0.05, seed: 12, rough: 0.12, freq: 0.9, ridge: 0.55, craters: 5, stretch: [1.0, 1.15, 0.9],
    dispFn: (v, h) => { const q = Math.round(h * 9) / 9; return h * 0.4 + q * 0.6; },
    colorFn: P.rockColors([0.46, 0.34, 0.27], [0.56, 0.42, 0.3], [0.2, 0.14, 0.11], 12) });
  const m = new THREE.Mesh(geo, P.rockMat()); m.castShadow = m.receiveShadow = true; put(m, 2, [0.4, 0.8, 0.2]);
}
// J13 ore deposit: copper/gold veins running through the rock
{
  const g = new THREE.Group();
  L.seed(1313); const vein = P.veinField(5, 0.04, 13, 0.18);
  const geo = P.rockGeo(2.2, { detail: 6, fine: 0.07, terrace: 0.4, seed: 13, rough: 0.2, freq: 1.3, ridge: 0.12, craters: 8,
    dispFn: (v, h) => h - vein(v) * 0.04,
    colorFn: (v, h, out) => { P.rockColors([0.36, 0.3, 0.26], [0.46, 0.38, 0.3], [0.16, 0.13, 0.11], 13)(v, h, out); const t = 0; out[0] = out[0] * (1 - t) + 0.75 * t; out[1] = out[1] * (1 - t) + 0.45 * t; out[2] = out[2] * (1 - t) + 0.2 * t; } });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  
  const gold = P.detailMat({ color: 0xe0a040, roughness: 0.28, metalness: 0.95, emissive: 0x5a3008, emissiveIntensity: 0.4 }, { tex: P.detail.rock(), scale: 2.2, bump: 1.5, mixAmt: 0.35 });
  for (const tg of P.surfaceVeins(geo, { n: 7, arc: [1.6, 3.4], radius: 0.075, sink: 0.25, branches: 2, seedOff: 13, smooth: 3 })) g.add(new THREE.Mesh(tg, gold));
  // a few chunky nuggets breaking the surface along veins
  let n = 0; const pa = geo.attributes.position;
  for (let i = 0; i < pa.count && n < 10; i += 97) { if (false) { const nu = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.12, 0.22), 0), gold); nu.position.fromBufferAttribute(pa, i); nu.rotation.set(rand() * 3, rand() * 3, 0); g.add(nu); n++; } }
  L.shadowAll(g); put(g, 3, [0.3, -0.4, 0.1]);
}
// J14 metal deposit: silver seams in strata + native metal lumps
{
  const g = new THREE.Group();
  L.seed(1414); const seamF = P.veinField(3, 0.05, 14, 0.12); const seam = (v) => seamF(v);
  const geo = P.rockGeo(2.1, { detail: 6, fine: 0.07, terrace: 0.4, seed: 14, rough: 0.18, freq: 1.2, ridge: 0.18, craters: 7, stretch: [1.2, 1, 0.95],
    
    colorFn: P.strataColors([[0.34, 0.3, 0.28], [0.22, 0.2, 0.2], [0.42, 0.37, 0.33], [0.18, 0.17, 0.17]], 14, 7) });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  const silver = P.detailMat({ color: 0xd8dce4, roughness: 0.35, metalness: 0.55, emissive: 0x30343a, emissiveIntensity: 0.5 }, { tex: P.detail.rock(), scale: 2.5, bump: 1.2, mixAmt: 0.25 });
  for (const tg of P.surfaceVeins(geo, { n: 8, arc: [2.0, 4.0], radius: 0.1, sink: 0.35, warp: 0.08, seedOff: 14, smooth: 4 })) { const m = new THREE.Mesh(tg, silver); m.scale.set(1, 1, 1); g.add(m); }
  for (let i = 0; i < 6; i++) { const d = new THREE.Vector3(rr(-1, 1), rr(-0.6, 1), rr(-1, 1)).normalize(); const lump = new THREE.Mesh(new THREE.BoxGeometry(rr(0.25, 0.4), rr(0.25, 0.4), rr(0.25, 0.4)), silver); lump.position.copy(d).multiplyScalar(2.0); lump.rotation.set(rand() * 3, rand() * 3, rand() * 3); g.add(lump); const l2 = lump.clone(); l2.scale.setScalar(0.6); l2.position.addScaledVector(new THREE.Vector3(rr(-1, 1), rr(-1, 1), rr(-1, 1)), 0.25); g.add(l2); continue; lump.lookAt(d.clone().multiplyScalar(5)); g.add(lump); }
  L.shadowAll(g); put(g, 4, [0.2, 0.5, 0.15]);
}
// J15 crystal deposit: a split geode with crystals growing from the cavity and a fissure
{
  const g = new THREE.Group();
  const cav = new THREE.Vector3(0.3, 0.55, 0.78).normalize();
  const geo = P.rockGeo(2.2, { detail: 6, fine: 0.07, terrace: 0.4, seed: 15, rough: 0.2, freq: 1.3, ridge: 0.15, craters: 6,
    dispFn: (v, h) => { const d = v.distanceTo(cav); return d < 0.8 ? h - Math.pow((0.8 - d) / 0.8, 0.7) * 0.55 + (d > 0.7 ? 0.04 : 0) : h; },
    colorFn: (v, h, out) => { P.rockColors([0.34, 0.32, 0.36], [0.42, 0.4, 0.44], [0.14, 0.13, 0.16], 15)(v, h, out); const d = v.distanceTo(cav); if (d < 0.72) { const t = Math.min(1, (0.72 - d) * 6); out[0] = out[0] * (1 - t) + 0.62 * t; out[1] = out[1] * (1 - t) + 0.5 * t; out[2] = out[2] * (1 - t) + 0.78 * t; } } });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  const cm = new THREE.MeshPhysicalMaterial({ color: 0xa080f0, emissive: 0x5a28c0, emissiveIntensity: 0.7, roughness: 0.08, metalness: 0.0, transparent: true, opacity: 0.85, clearcoat: 1, flatShading: true });
  const cm2 = cm.clone(); cm2.color.set(0x90b8ff); cm2.emissive.set(0x3060d0);
  function prism(len, r) { const pg = new THREE.Group(); const c = new THREE.CylinderGeometry(r, r * 1.05, len, 6); c.translate(0, len / 2, 0); const t = new THREE.ConeGeometry(r, r * 2.2, 6); t.translate(0, len + r * 1.1, 0); pg.add(new THREE.Mesh(c, rand() < 0.6 ? cm : cm2), new THREE.Mesh(t, cm)); return pg; }
  const pa = geo.attributes.position; const p = new THREE.Vector3(), n = new THREE.Vector3();
  let placed = 0;
  for (let i = 0; i < pa.count && placed < 130; i += 5) {
    dirOf(geo, i, n); const d = n.distanceTo(cav); if (d > 0.62) continue;
    p.fromBufferAttribute(pa, i); if (rand() < 0.45) continue; const pr = prism(rr(0.6, 1.5) * (1 - d * 0.8), rr(0.1, 0.22)); pr.position.copy(p).addScaledVector(n, -0.05);
    const dir = n.clone().lerp(cav, 0.4).add(new THREE.Vector3(rr(-0.35, 0.35), rr(-0.35, 0.35), rr(-0.35, 0.35))).normalize(); pr.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir); g.add(pr); placed++;
  }
  // a few big crystals bursting out of a side fissure
  for (let i = 0; i < 5; i++) { const pr = prism(rr(0.8, 1.5), rr(0.14, 0.22)); const d = new THREE.Vector3(-0.8 + rr(-0.15, 0.15), -0.2 + i * 0.12, 0.45).normalize(); pr.position.copy(d).multiplyScalar(2.0); pr.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), d.clone().add(new THREE.Vector3(rr(-0.3, 0.3), 0.3, rr(-0.3, 0.3))).normalize()); g.add(pr); }
  const gl = P.glowSprite(0x9a70ff, 3.2, 0.45); gl.position.copy(cav).multiplyScalar(1.7); g.add(gl);
  L.shadowAll(g); g.traverse(o => { if (o.isSprite) o.castShadow = false; }); put(g, 5, [0, 0, 0]);
}
// J16 ice deposit: a rock wearing a thick ice crust, cracked, with frost and icicles
{
  const g = new THREE.Group();
  const crust = (v) => v.y * 0.9 + (fb(v.x * 2.5 + 4, v.y * 2.5, v.z * 2.5, 4) - 0.5) * 1.1 + v.z * 0.3;
  const geo = P.rockGeo(2.15, { detail: 6, fine: 0.07, terrace: 0.4, seed: 16, rough: 0.2, freq: 1.3, ridge: 0.15, craters: 8, colorFn: P.rockColors([0.3, 0.3, 0.32], [0.38, 0.38, 0.4], [0.14, 0.14, 0.16], 16) });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  const ice = P.detailMat({ color: 0x7fb4d8, emissive: 0x1a4a80, emissiveIntensity: 0.18, roughness: 0.12, metalness: 0.1, transparent: true, opacity: 0.92 }, { tex: P.detail.ice(), scale: 1.2, bump: 2.0, mixAmt: 0.35 });
  const frost = P.detailMat({ color: 0x8898a8, roughness: 0.85 }, { tex: P.detail.ice(), scale: 2.5, bump: 1.0, mixAmt: 0.3 });
  g.add(new THREE.Mesh(P.faceSubset(geo, (i) => crust(dirOf(geo, i, V)) > 0.0, 0.12), ice));
  g.add(new THREE.Mesh(P.faceSubset(geo, (i) => { const c = crust(dirOf(geo, i, V)); return c > 0.8; }, 0.13), frost));
  // icicles along the crust's lower edge
  const pa = geo.attributes.position, nrm = geo.attributes.normal; let k = 0;
  for (let i = 0; i < pa.count && k < 40; i += 7) { const c = crust(dirOf(geo, i, V)); if (c > 0.0 && c < 0.06 && V.y < 0.4) { const ic = new THREE.Mesh(new THREE.ConeGeometry(rr(0.04, 0.09), rr(0.25, 0.7), 6), ice); const p = new THREE.Vector3().fromBufferAttribute(pa, i); const n = new THREE.Vector3().fromBufferAttribute(nrm, i); ic.position.copy(p).addScaledVector(n, 0.2); ic.position.y -= ic.geometry.parameters.height / 2; ic.rotation.x = Math.PI; g.add(ic); k++; } }
  L.shadowAll(g); put(g, 6, [0.15, 0.6, 0.05]);
}
// J17 plasma deposit: black basalt split by glowing plasma fissures, venting wisps
{
  const g = new THREE.Group();
  L.seed(1717); const crack = P.veinField(6, 0.03, 17, 0.22);
  const geo = P.rockGeo(2.2, { detail: 6, fine: 0.07, terrace: 0.4, seed: 17, rough: 0.2, freq: 1.4, ridge: 0.2, craters: 5,
    
    colorFn: (v, h, out) => { P.rockColors([0.2, 0.19, 0.21], [0.27, 0.25, 0.27], [0.08, 0.08, 0.09], 17)(v, h, out); const t = 0; out[0] = out[0] * (1 - t) + 0.7 * t; out[1] = out[1] * (1 - t) + 0.25 * t; out[2] = out[2] * (1 - t) + 0.6 * t; } });
  g.add(new THREE.Mesh(geo, P.rockMat()));
  const plasma = new THREE.MeshStandardMaterial({ color: 0xff70e0, emissive: 0xff40d0, emissiveIntensity: 2.4, roughness: 0.4 });
  for (const tg of P.surfaceVeins(geo, { n: 6, arc: [1.2, 2.8], radius: 0.06, sink: 0.55, warp: 0.25, branches: 2, seedOff: 17 })) g.add(new THREE.Mesh(tg, plasma));
  const pa = geo.attributes.position; let k = 0;
  for (let i = 0; i < pa.count && k < 9; i += 211) { if (rand() < 0.004) { const s = P.glowSprite(pick([0xff50e0, 0x60e0ff]), rr(0.8, 1.6), 0.55); s.position.fromBufferAttribute(pa, i).multiplyScalar(1.12); g.add(s); k++; } }
  const pl = new THREE.PointLight(0xff50e0, 6, 6, 2); g.add(pl);
  L.shadowAll(g); g.traverse(o => { if (o.isSprite) o.castShadow = false; }); put(g, 7, [0.2, -0.3, 0.1]);
}
camera.position.set(0, 8, 44);
camera.lookAt(0, 0, 0);
P.finish(S);
