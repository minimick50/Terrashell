// J9 Halo -> Sun-catcher: a ring habitat built round a captured mini-star. Solar collector panels line the inside face,
// spokes carry power to the ring, bubble towns ride on the rim, radiator fins and docks on the outside. Clearly not a gate.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 909, exposure: 0.8, key: 1.4, size: 24, bloom: [0.6, 0.5, 0.85] });
const { scene, camera } = S;
const brass = M.brass(), dm = M.darkMetal(), cop = M.copper();
const H = new THREE.Group(); scene.add(H); H.rotation.set(0.12, 0, -0.08);
const RR = 12, RW = 2.2, RT = 1.1; // ring radius, axial width, radial thickness

// captured star + containment gimbals
{
  const star = new THREE.Mesh(new THREE.SphereGeometry(1.5, 48, 32), new THREE.MeshStandardMaterial({ color: 0xffd090, emissive: 0xffa040, emissiveIntensity: 3.2 }));
  H.add(star);
  const tx = P.ctex(256, 128, (g, w, h) => { P.noisePx(g, w, h, [255, 200, 120], 140, 0.05, 4); }, {});
  star.material.emissiveMap = tx;
  H.add(P.glowSprite(0xffb050, 9, 0.85)); H.add(P.glowSprite(0xffe0a0, 4.5, 0.9));
  const pl = new THREE.PointLight(0xffb060, 60, 40, 1.6); H.add(pl);
  for (const [rx, rz, r] of [[Math.PI / 2, 0, 2.6], [Math.PI / 2, 1.0, 3.0], [0.4, 0.3, 3.4]]) {
    const t = new THREE.Mesh(new THREE.TorusGeometry(r, 0.12, 10, 64), brass); t.rotation.set(rx, 0, rz); H.add(t);
    for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; const c = new THREE.Group(); c.position.set(Math.cos(a) * r, Math.sin(a) * r, 0); c.add(cyl(0.22, 0.22, 0.4, cop, 12, 0, 0, 0)); c.add(cyl(0.12, 0.12, 0.42, L.M.lampGlow(0x8fc8e8), 12, 0, 0, 0)); c.rotation.z = a; const w = new THREE.Group(); w.rotation.set(rx, 0, rz); w.add(c); H.add(w); }
  }
}
// spokes with power conduits
for (let i = 0; i < 6; i++) {
  const a = i / 6 * Math.PI * 2 + 0.26;
  const p1 = new THREE.Vector3(Math.cos(a) * 3.4, 0, Math.sin(a) * 3.4), p2 = new THREE.Vector3(Math.cos(a) * (RR - RT / 2), 0, Math.sin(a) * (RR - RT / 2));
  const t = L.trussBeam(p1.distanceTo(p2), 0.5, brass); t.position.copy(p1); t.position.y -= 0.25; t.rotation.y = -a; H.add(t);
  H.add(L.beamBetween(p1.clone().setY(0.42), p2.clone().setY(0.42), 0.1, L.M.lampGlow(0xffb050)));
  // relay pods mid-spoke
  const mid = p1.clone().lerp(p2, 0.55); H.add(cyl(0.45, 0.45, 0.7, M.metal(), 14, mid.x, 0.1, mid.z));
}
// the ring body: inner face = solar collectors, outer face = lit habitat decks, top = walkway deck
const panelTex = P.ctex(512, 128, (g, w, h) => {
  g.fillStyle = '#0c1630'; g.fillRect(0, 0, w, h);
  for (let x = 0; x < w; x += 16) for (let y = 0; y < h; y += 16) { const v = 30 + Math.random() * 25; g.fillStyle = `rgb(${v * 0.5},${v * 0.8},${v * 1.8})`; g.fillRect(x + 1, y + 1, 14, 14); g.fillStyle = 'rgba(160,200,255,0.25)'; g.fillRect(x + 1, y + 1, 14, 2); }
  g.fillStyle = '#b08040'; for (let x = 0; x < w; x += 64) g.fillRect(x, 0, 3, h); g.fillRect(0, h / 2 - 2, w, 4);
}, { rep: [24, 1] });
const panelM = new THREE.MeshStandardMaterial({ map: panelTex, roughness: 0.2, metalness: 0.7, side: THREE.BackSide, emissive: 0x0a1a40, emissiveIntensity: 0.4 });
H.add(new THREE.Mesh(new THREE.CylinderGeometry(RR - RT / 2, RR - RT / 2, RW, 160, 1, true), panelM));
const fm = L.facadeMaps(160, 2, [80, 62, 48], 0.65, 'halo'); fm.map.wrapS = fm.emissiveMap.wrapS = THREE.RepeatWrapping;
const outM = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.3, roughness: 0.7 });
H.add(new THREE.Mesh(new THREE.CylinderGeometry(RR + RT / 2, RR + RT / 2, RW, 160, 1, true), outM));
const deckM = P.detailMat({ color: 0x6a5444, roughness: 0.6, metalness: 0.5 }, { tex: P.detail.panels(), scale: 0.6, bump: 0.6, mixAmt: 0.45 });
for (const y of [RW / 2, -RW / 2]) { const d = new THREE.Mesh(new THREE.RingGeometry(RR - RT / 2, RR + RT / 2, 160, 1), deckM); d.rotation.x = y > 0 ? -Math.PI / 2 : Math.PI / 2; d.position.y = y; H.add(d); }
for (const r of [RR - RT / 2, RR + RT / 2]) for (const y of [RW / 2, -RW / 2]) { const t = new THREE.Mesh(new THREE.TorusGeometry(r, 0.08, 6, 160), brass); t.rotation.x = Math.PI / 2; t.position.y = y; H.add(t); }
// ribs every 15 degrees
for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; const rb = box(RT + 0.3, RW + 0.25, 0.22, dm, Math.cos(a) * RR, 0, Math.sin(a) * RR); rb.rotation.y = -a; H.add(rb); }
// bubble towns on the upper deck (people live under glass)
for (let i = 0; i < 6; i++) {
  const a = i / 6 * Math.PI * 2 + 0.52 + 0.26;
  const T = P.terrashell({ R: 1.9, cut: 0.2, ground: i % 2 ? 'grass' : 'paving', base: 'none', portholes: false, lights: false });
  T.g.position.set(Math.cos(a) * RR, RW / 2 + 0.35, Math.sin(a) * RR); H.add(T.g);
  for (let k = 0; k < 6; k++) { const ba = k / 6 * 6.28 + i; const hh = rr(0.35, 0.6); const hg = new THREE.Group(); hg.position.set(Math.cos(ba) * 0.95, 0, Math.sin(ba) * 0.95); hg.rotation.y = -ba; T.g.add(hg);
    hg.add(box(0.42, hh, 0.36, P.detailMat({ color: pick([0xb89a7a, 0x9c7f66, 0xc8b090]), roughness: 0.8 }, { tex: P.detail.masonry(), scale: 3, bump: 0.5 }), 0, hh / 2, 0));
    const rf = new THREE.Mesh(new THREE.ConeGeometry(0.33, 0.25, 4), M.copper()); rf.position.y = hh + 0.12; rf.rotation.y = Math.PI / 4; hg.add(rf);
    hg.add(box(0.1, 0.1, 0.02, L.M.lampGlow(0xffd090), 0.1, hh * 0.6, 0.19)); hg.add(box(0.1, 0.1, 0.02, L.M.lampGlow(0xffd090), -0.1, hh * 0.6, 0.19)); }
  if (i % 2) { L.seed(900 + i); const tr = P.tree({ h: 1.0, trunkR: 0.05, levels: 2, leaves: 80, leafSize: 0.1, clumpR: 0.3 }); T.g.add(tr); }
  else { const tw = cyl(0.18, 0.24, 1.3, M.brass(), 12, 0, 0.65, 0); T.g.add(tw); T.g.add(P.lamp(0xffd090, 0.12)); T.g.children.at(-1).position.y = 1.35; }
}
// radiator fins on the outside, and docks with ships
for (let i = 0; i < 12; i++) {
  const a = i / 12 * Math.PI * 2;
  if (i % 3 === 1) {
    const g = new THREE.Group(); g.position.set(Math.cos(a) * (RR + RT / 2), 0, Math.sin(a) * (RR + RT / 2)); g.rotation.y = -a; H.add(g);
    g.add(box(1.6, 0.35, 0.6, dm, 0.8, 0, 0)); g.add(box(0.1, 0.5, 0.5, L.M.lampGlow(0x8fc8e8), 1.62, 0, 0));
    const sh = new THREE.Group(); sh.position.set(2.6, 0, 0.6); g.add(sh);
    const hull = new THREE.Mesh(new THREE.CapsuleGeometry(0.3, 1.1, 6, 12), P.detailMat({ color: 0x9a8a70, roughness: 0.6, metalness: 0.4 }, { tex: P.detail.panels(), scale: 1.2, bump: 0.6 })); hull.rotation.x = Math.PI / 2; sh.add(hull);
    sh.add(cyl(0.2, 0.26, 0.3, cop, 10, 0, 0, -0.85)); sh.children.at(-1).rotation.x = Math.PI / 2; sh.add(P.lamp(0x8fc8e8, 0.07)); sh.children.at(-1).position.set(0, 0, -1.05);
    for (const s of [-1, 1]) sh.add(box(0.7, 0.05, 0.4, brass, s * 0.4, 0, 0.1));
  } else {
    const g = new THREE.Group(); g.position.set(Math.cos(a) * (RR + RT / 2), 0, Math.sin(a) * (RR + RT / 2)); g.rotation.y = -a; H.add(g);
    for (let k = 0; k < 4; k++) g.add(box(1.8, 0.04, 0.5, M.copper(), 0.95, -0.6 + k * 0.4, 0));
    g.add(box(0.15, 1.4, 0.15, dm, 0.1, 0, 0));
  }
}
// collector glints on the inner panels facing the star
for (let i = 0; i < 18; i++) { const a = rand() * 6.28; const s = P.glowSprite(0xffd090, 0.6, 0.35); s.position.set(Math.cos(a) * (RR - RT / 2 - 0.05), rr(-0.8, 0.8), Math.sin(a) * (RR - RT / 2 - 0.05)); H.add(s); }
L.shadowAll(H); H.traverse(o => { if (o.isSprite) o.castShadow = false; });

camera.position.set(0, 25, 36);
camera.lookAt(0, -0.5, 0);
P.finish(S);
