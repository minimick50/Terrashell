// J1 Orbital town: a walled city under a big Terrashell, built on a deck clamped to a huge orbital ring.
// Ring sweeps back to a hub with spokes; docks, cranes and ships around the deck make it a port town, not a satellite.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 1101, exposure: 0.8, key: 1.5, size: 34, bloom: [0.5, 0.45, 0.88] });
const { scene, camera } = S;
const brass = M.brass(), dm = M.darkMetal(), metal = M.metal(), yel = M.yellow();
const hullM = P.detailMat({ color: 0x7a6a58, roughness: 0.55, metalness: 0.6 }, { tex: P.detail.panels(), scale: 0.35, bump: 0.8, mixAmt: 0.5 });

// the orbital ring, hub and spokes
const RG = 30, RC = new THREE.Vector3(0, -3.2, -RG);
{
  const ring = new THREE.Mesh(new THREE.TorusGeometry(RG, 1.3, 20, 240), hullM); ring.rotation.x = Math.PI / 2; ring.position.copy(RC); scene.add(ring);
  for (const dy of [-1.0, 1.0]) { const t = new THREE.Mesh(new THREE.TorusGeometry(RG + 1.2, 0.12, 6, 240), brass); t.rotation.x = Math.PI / 2; t.position.copy(RC).add(new THREE.Vector3(0, dy * 0.6, 0)); scene.add(t); }
  const fm = L.facadeMaps(400, 1, [60, 52, 46], 0.7, 'orbring'); fm.map.wrapS = fm.emissiveMap.wrapS = THREE.RepeatWrapping;
  const band = new THREE.Mesh(new THREE.CylinderGeometry(RG + 1.32, RG + 1.32, 0.8, 240, 1, true), new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.2, roughness: 0.6 }));
  band.position.copy(RC); scene.add(band);
  for (let i = 0; i < 48; i++) { const a = i / 48 * 6.283; const rb = box(0.4, 3.0, 3.0, dm, RC.x + Math.cos(a) * RG, RC.y, RC.z + Math.sin(a) * RG); rb.rotation.y = -a; scene.add(rb); }
  const hub = new THREE.Group(); hub.position.copy(RC); scene.add(hub);
  hub.add(cyl(4, 4, 3, hullM, 32, 0, 0, 0)); hub.add(cyl(2, 2.6, 6, metal, 24, 0, 3.5, 0)); hub.add(cyl(1.0, 1.0, 10, dm, 16, 0, 0, 0));
  const hl = P.glowSprite(0x9fd0ff, 4, 0.6); hl.position.y = 6.8; hub.add(hl);
  for (let i = 0; i < 6; i++) { const a = i / 6 * 6.283 + 0.4; const p1 = new THREE.Vector3(Math.cos(a) * 4, 0, Math.sin(a) * 4).add(RC), p2 = new THREE.Vector3(Math.cos(a) * (RG - 1.2), 0, Math.sin(a) * (RG - 1.2)).add(RC);
    const t = L.trussBeam(p1.distanceTo(p2), 0.9, brass); t.position.copy(p1); t.position.y -= 0.45; t.rotation.y = -a; scene.add(t);
    scene.add(L.beamBetween(p1.clone().setY(RC.y + 0.6), p2.clone().setY(RC.y + 0.6), 0.2, metal)); }
  // other small bubble towns further round the ring
  for (const a of [Math.PI / 2 + 0.85, Math.PI / 2 - 0.85, Math.PI / 2 + 1.9, Math.PI / 2 - 1.9]) {
    const T = P.terrashell({ R: 3.2, cut: 0.2, ground: 'grass', base: 'metal', portholes: false });
    T.g.position.set(RC.x + Math.cos(a) * RG, RC.y + 1.6, RC.z + Math.sin(a) * RG); scene.add(T.g);
    for (let k = 0; k < 7; k++) { const ba = k / 7 * 6.28, rd = rr(0.6, 1.8); const b = box(0.6, rr(0.5, 1.4), 0.6, P.detailMat({ color: pick([0xb89a7a, 0x9c7f66]), roughness: 0.8 }, { tex: P.detail.masonry(), scale: 2, bump: 0.4 }), Math.cos(ba) * rd, 0.5, Math.sin(ba) * rd); T.g.add(b); }
  }
}
// the city deck clamped onto the ring
const D = new THREE.Group(); scene.add(D);
const DR = 13.5;
D.add(cyl(DR, DR - 1.5, 1.6, hullM, 96, 0, -0.8, 0));
D.add(cyl(DR - 1.5, 4, 2.2, dm, 64, 0, -2.7, 0));
{ const t = new THREE.Mesh(new THREE.TorusGeometry(DR, 0.18, 8, 128), brass); t.rotation.x = Math.PI / 2; D.add(t); }
for (const s of [-1, 1]) { const cl = box(3.2, 2.6, 3.4, hullM, s * 3.4, -3.2, 0); D.add(cl); D.add(box(3.4, 0.3, 3.6, brass, s * 3.4, -1.9, 0)); }
const deckTop = P.detailMat({ color: 0x5a524a, roughness: 0.7, metalness: 0.5 }, { tex: P.detail.panels(), scale: 0.5, bump: 0.6 });
{ const ring = new THREE.Mesh(new THREE.RingGeometry(11.0, DR, 96), deckTop); ring.rotation.x = -Math.PI / 2; ring.position.y = 0.01; D.add(ring); }
// the city Terrashell
const T = P.terrashell({ R: 12.5, cut: 0.2, ground: 'paving', base: 'none', portholes: true });
const R = T.R, c = T.c, gr = T.groundR; D.add(T.g);
const domeH = (r) => Math.sqrt(Math.max(0, R * R - r * r)) - c;
const occ = [];
const free = (x, z, rad) => occ.every(([ox, oz, orr]) => Math.hypot(x - ox, z - oz) > rad + orr);
// central spire hall
{ const g = new THREE.Group(); T.g.add(g);
  g.add(cyl(1.6, 1.9, 2.2, P.detailMat({ color: 0xa89074, roughness: 0.8 }, { tex: P.detail.masonry(), scale: 1.5, bump: 0.6 }), 16, 0, 1.1, 0));
  const fm = L.facadeMaps(14, 3, [150, 120, 90], 0.85, 'hall'); const tw = new THREE.Mesh(new THREE.CylinderGeometry(1.0, 1.2, 5.5, 16, 1, true), new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.1, roughness: 0.7 })); tw.position.y = 2.2 + 2.75; g.add(tw);
  g.add(cyl(1.25, 1.25, 0.25, brass, 16, 0, 7.9, 0)); const sp = new THREE.Mesh(new THREE.ConeGeometry(1.0, 1.4, 16), M.copper()); sp.position.y = 8.7; g.add(sp);
  occ.push([0, 0, 2.4]); }
// streets: ring road and radial avenues
{ const rd = L.ringRoad(6.2, 1.0, 0.02); T.g.add(rd); }
for (let i = 0; i < 4; i++) { const a = i / 4 * 6.283 + 0.785; const av = box(0.9, 0.03, gr - 2.6, M.dirt ? M.dirt() : dm, Math.cos(a) * (gr / 2 + 1.0), 0.02, Math.sin(a) * (gr / 2 + 1.0)); av.rotation.y = -a + Math.PI / 2; T.g.add(av);
  for (let k = 3; k < gr - 0.8; k += 2.2) { const lp = L.lampPost(0.9); lp.position.set(Math.cos(a) * k + Math.sin(a) * 0.7, 0, Math.sin(a) * k - Math.cos(a) * 0.7); T.g.add(lp); } }
const onRoad = (x, z) => { const r = Math.hypot(x, z); if (Math.abs(r - 6.2) < 1.0) return true; const a = Math.atan2(z, x); for (let i = 0; i < 4; i++) { const aa = i / 4 * 6.283 + 0.785; const dx = Math.cos(aa), dz = Math.sin(aa); const along = x * dx + z * dz, perp = Math.abs(-x * dz + z * dx); if (along > 0 && perp < 1.0) return true; } return false; };
// buildings: taller near the centre
const walls = [[150, 118, 88], [128, 100, 78], [170, 140, 110], [110, 92, 80], [160, 150, 130]];
let placed = 0;
for (let t = 0; t < 1500 && placed < 70; t++) {
  const a = rand() * 6.283, r = Math.sqrt(rand()) * (gr - 1.0); const x = Math.cos(a) * r, z = Math.sin(a) * r;
  const w = rr(0.9, 1.6), d = rr(0.9, 1.5), rad = Math.max(w, d) * 0.62;
  if (onRoad(x, z) || !free(x, z, rad)) continue;
  let h = rr(1.0, 2.0) + Math.max(0, 6 - r) * rr(0.2, 0.55);
  h = Math.min(h, domeH(r + rad) - 0.6); if (h < 0.7) continue;
  const b = L.building({ w, h, d, wall: pick(walls), lit: 0.75, key: 'ot' + t }); b.position.set(x, 0, z); b.rotation.y = -a + Math.PI / 2;
  let top = 0; b.updateMatrixWorld(true); new THREE.Box3().setFromObject(b).max.y > domeH(r + rad) - 0.3 ? top = 1 : 0; if (top) continue;
  T.g.add(b); occ.push([x, z, rad]); placed++;
}
// park with trees and people
for (let i = 0; i < 10; i++) { const a = rand() * 6.283, r = rr(gr - 2.0, gr - 0.6); const x = Math.cos(a) * r, z = Math.sin(a) * r; if (!free(x, z, 0.5) || onRoad(x, z)) continue; L.seed(1200 + i); const tr = P.tree({ h: rr(1.2, 1.8), trunkR: 0.08, levels: 2, leaves: 120, leafSize: 0.14, clumpR: 0.45 }); tr.position.set(x, 0, z); T.g.add(tr); occ.push([x, z, 0.5]); }
for (let i = 0; i < 26; i++) { const a = rand() * 6.283, r = rr(2.6, gr - 0.6); const x = Math.cos(a) * r, z = Math.sin(a) * r; if (!onRoad(x, z)) continue; const p = L.person(); p.scale.setScalar(0.55); p.position.set(x, 0, z); p.rotation.y = rand() * 6; T.g.add(p); }
// docks round the outside of the deck with ships, cranes and cargo
const shipM = P.detailMat({ color: 0x9a8a70, roughness: 0.55, metalness: 0.45 }, { tex: P.detail.panels(), scale: 0.9, bump: 0.6 });
function ship(len) { const g = new THREE.Group(); const hull = new THREE.Mesh(new THREE.CapsuleGeometry(len * 0.17, len * 0.6, 6, 14), shipM); hull.rotation.z = Math.PI / 2; g.add(hull);
  g.add(box(len * 0.35, len * 0.15, len * 0.2, metal, -len * 0.1, len * 0.18, 0)); g.add(box(len * 0.1, len * 0.06, len * 0.25, L.M.lampGlow(0x9fd8ff), len * 0.12, len * 0.18, 0));
  for (const s of [-1, 1]) g.add(box(len * 0.3, 0.05, len * 0.3, brass, -len * 0.15, 0, s * len * 0.25));
  const n = cyl(len * 0.12, len * 0.16, len * 0.15, M.copper(), 12, -len * 0.5, 0, 0); n.rotation.z = Math.PI / 2; g.add(n); const gl = P.glowSprite(0x8fc8ff, len * 0.4, 0.6); gl.position.x = -len * 0.6; g.add(gl); return g; }
for (const [a, len] of [[0.55, 3.6], [2.55, 3.0], [3.8, 4.2], [-0.5, 2.6], [1.6, 2.2]]) {
  const g = new THREE.Group(); g.position.set(Math.cos(a) * DR, -0.3, Math.sin(a) * DR); g.rotation.y = -a; D.add(g);
  g.add(box(3.2, 0.3, 1.1, deckTop, 1.6, 0, 0)); g.add(box(3.2, 0.06, 0.06, yel, 1.6, 0.2, 0.55)); g.add(box(3.2, 0.06, 0.06, yel, 1.6, 0.2, -0.55));
  const s = ship(len); s.position.set(3.4, 0.2, len * 0.45 + 0.8); s.rotation.y = Math.PI / 2; g.add(s);
  g.add(L.beamBetween(new THREE.Vector3(3.0, 0.2, 0.5), new THREE.Vector3(3.3, 0.2, 0.9), 0.08, dm));
}
for (const a of [1.0, 3.1, -1.2]) { const cr = L.towerCrane({ h: 3.5, jib: 4, counter: 1.4, hook: 2 }); cr.scale.setScalar(0.65); cr.position.set(Math.cos(a) * (DR - 1.0), 0, Math.sin(a) * (DR - 1.0)); cr.rotation.y = -a + Math.PI; D.add(cr); }
for (let i = 0; i < 22; i++) { const a = rand() * 6.283, r = rr(11.5, DR - 0.5); const cb = box(0.55, 0.45, 0.45, M.cloth(pick([0xa04020, 0x305878, 0x7a6a30, 0x406040])), Math.cos(a) * r, 0.22, Math.sin(a) * r); cb.rotation.y = rand() * 3; D.add(cb); }
// traffic
for (let i = 0; i < 6; i++) { const s = ship(rr(0.8, 1.4)); s.position.set(rr(-22, 22), rr(4, 12), rr(-30, -6)); s.rotation.y = rand() * 6; scene.add(s); }
L.shadowAll(scene); scene.traverse(o => { if (o.isSprite) o.castShadow = false; });
camera.position.set(0, 27, 54);
camera.lookAt(0, -1.5, -6);
P.finish(S);
