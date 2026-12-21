// E1 The Keeper — walking lighthouse boss. More detail, plus its powers:
// FREEZE (frost beam from the lamp locks a player ship in ice) and BLINK (teleport rift + violet after-image).
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(101);
const S = B.stage({ exposure: 0.85, bloom: [0.55, 0.45, 0.82], key: 1.6, warm: 0xfff4ea, fill: 0x8aa8ff, fillI: 0.6, size: 40 });
const { scene, camera } = S;
const ICE = B.ICE, VIO = B.VIOLET;
const plate = B.ancientMat('keep', { glow: ICE, gi: 1.5, rep: [3, 2], tint: 0xd0d6e2 });
const plateD = B.ancientMat('keepD', { glow: VIO, gi: 1.5, rep: [3, 1], tint: 0x8a92a8, base: [150, 156, 170], density: 0.6 });
const dark = L.mat('kDark', { map: L.tex.metal([1, 1], [44, 48, 60]), roughness: 0.4, metalness: 0.8 });
const brassC = L.mat('kBrass', { map: L.tex.brass(), color: 0xc8d4e8, roughness: 0.3, metalness: 0.9 }); // cold silvered brass
const root = new THREE.Group(); scene.add(root);

function keeper(ghost = false) {
  const g = new THREE.Group();
  const P = ghost ? B.basicGlow(VIO, 0.1) : plate, PD = ghost ? B.basicGlow(VIO, 0.14) : plateD, D = ghost ? B.basicGlow(VIO, 0.1) : dark;
  // tower: stacked tiers, each with a glyph band and window slits
  const tiers = [[3.0, 2.6, 2.2], [2.6, 2.2, 2.4], [2.2, 1.85, 2.4], [1.85, 1.55, 2.2]];
  let y = 0;
  for (const [r0, r1, h] of tiers) {
    g.add(cyl(r1, r0, h, P, 32, 0, y + h / 2, 0));
    g.add(cyl(r0 + 0.12, r0 + 0.12, 0.25, PD, 32, 0, y + 0.12, 0));
    if (!ghost) {
      for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2 + y; const r = (r0 + r1) / 2 + 0.02; const w = box(0.18, h * 0.45, 0.08, B.glowMat(0xdff0ff, 1.8), Math.cos(a) * r, y + h * 0.55, Math.sin(a) * r); w.rotation.y = -a + Math.PI / 2; g.add(w); }
      for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + 0.3; const bt = box(0.35, h, 0.4, PD, Math.cos(a) * ((r0 + r1) / 2 + 0.1), y + h / 2, Math.sin(a) * ((r0 + r1) / 2 + 0.1)); bt.rotation.y = -a; g.add(bt); }
    }
    y += h;
  }
  // gallery + lamp room
  g.add(cyl(2.4, 1.7, 0.4, PD, 32, 0, y + 0.2, 0));
  if (!ghost) { for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; g.add(cyl(0.03, 0.03, 0.6, brassC, 4, Math.cos(a) * 2.3, y + 0.7, Math.sin(a) * 2.3)); } g.add(B.ring(2.3, 0.04, brassC, 64, 4)); g.children.at(-1).rotation.x = Math.PI / 2; g.children.at(-1).position.y = y + 1.0; }
  const ly = y + 0.4;
  const glass = new THREE.Mesh(new THREE.CylinderGeometry(1.4, 1.4, 2.4, 16, 1, true), ghost ? PD : new THREE.MeshStandardMaterial({ color: 0xbfe6ff, emissive: 0x6ab8ff, emissiveIntensity: 0.6, transparent: true, opacity: 0.35, roughness: 0.05, side: THREE.DoubleSide }));
  glass.position.y = ly + 1.2; g.add(glass);
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; g.add(box(0.1, 2.4, 0.1, ghost ? D : brassC, Math.cos(a) * 1.42, ly + 1.2, Math.sin(a) * 1.42)); }
  if (!ghost) {
    // the lamp: a faceted lens around a cold white core
    g.add(B.mesh(new THREE.IcosahedronGeometry(0.75, 1), B.glowMat(0xeaf6ff, 5), 0, ly + 1.2, 0));
    for (let k = 0; k < 3; k++) { const rg = B.ring(0.95, 0.05, brassC, 32, 4); rg.position.y = ly + 1.2; rg.rotation.set(k * 1.0, k * 0.7, 0); g.add(rg); }
    const h = B.halo(0xcfeaff, 7, 0.8); h.position.y = ly + 1.2; g.add(h);
  }
  // cap: domed roof with a spire and vent
  const cap = B.lathe([[1.7, 0], [1.6, 0.4], [1.1, 1.0], [0.5, 1.6], [0.15, 2.2], [0.0, 2.4]], P, 32); cap.position.y = ly + 2.4; g.add(cap);
  g.add(cyl(0.04, 0.1, 2.4, D, 6, 0, ly + 5.8, 0));
  if (!ghost) g.add(B.mesh(new THREE.SphereGeometry(0.15, 8, 6), B.glowMat(VIO, 4), 0, ly + 7.0, 0));
  // tilted orbit ring of rune plates around the middle (original idea, detailed)
  const orb = new THREE.Group(); orb.position.y = 5.2; orb.rotation.set(0.28, 0, 0.12); g.add(orb);
  orb.add(B.ring(4.6, 0.12, ghost ? D : brassC, 96, 8));
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; const pl = box(0.9, 0.5, 0.18, PD, Math.cos(a) * 4.6, 0, Math.sin(a) * 4.6); pl.rotation.y = -a + Math.PI / 2; orb.add(pl); if (!ghost && i % 2 === 0) orb.add(B.mesh(new THREE.SphereGeometry(0.12, 8, 6), B.glowMat(ICE, 3), Math.cos(a) * 4.85, 0, Math.sin(a) * 4.85)); }
  for (let i = 0; i < 4; i++) { const a = i / 4 * Math.PI * 2 + 0.4; orb.add(L.beamBetween(new THREE.Vector3(Math.cos(a) * 2.5, 0, Math.sin(a) * 2.5), new THREE.Vector3(Math.cos(a) * 4.5, 0, Math.sin(a) * 4.5), 0.12, ghost ? D : dark)); }
  // base: skirt + four walking legs
  g.add(cyl(3.0, 2.0, 1.0, PD, 32, 0, -0.5, 0));
  g.add(B.lathe([[2.0, 0], [1.4, -1.2], [0.6, -2.4], [0.0, -3.0]], P, 24)); g.children.at(-1).position.y = -1.0;
  for (let i = 0; i < 4; i++) {
    const a = i / 4 * Math.PI * 2 + Math.PI / 4;
    const c = Math.cos(a), s = Math.sin(a);
    const p0 = [c * 2.4, -0.6, s * 2.4], p1 = [c * 5.0, 1.4, s * 5.0], p2 = [c * 6.4, -4.5, s * 6.4];
    g.add(B.taperTube([p0, [c * 3.8, 1.0, s * 3.8], p1], 0.5, 0.35, PD, 16, 8));
    g.add(B.taperTube([p1, [c * 6.0, -1.5, s * 6.0], p2], 0.35, 0.08, P, 16, 8));
    g.add(B.mesh(new THREE.SphereGeometry(0.55, 12, 8), ghost ? D : dark, ...p1));
    if (!ghost) g.add(B.mesh(new THREE.SphereGeometry(0.18, 8, 6), B.glowMat(ICE, 3), p1[0], p1[1] + 0.35, p1[2]));
  }
  return g;
}
const K = keeper(); root.add(K); L.shadowAll(K);
K.traverse(o => { if (o.isMesh && o.material.transparent) o.castShadow = false; });

// FREEZE: frost beam from the lamp to a player ship frozen in an ice crystal
const lampY = 9.6 + 0.4 + 1.2;
const target = new THREE.Vector3(12, 4, 5);
{
  const from = new THREE.Vector3(0.8, lampY, 0.5);
  root.add(L.beamBetween(from, target, 0.5, B.basicGlow(0x9fd8ff, 0.35)));
  root.add(L.beamBetween(from, target, 0.16, B.basicGlow(0xeaf8ff, 0.9)));
  const ship = B.playerShip(1.1); ship.position.copy(target); ship.rotation.set(0.3, -1.9, 0.4); root.add(ship);
  const iceM = new THREE.MeshStandardMaterial({ color: 0xcfefff, emissive: 0x4aa0e0, emissiveIntensity: 0.5, transparent: true, opacity: 0.5, roughness: 0.05, metalness: 0.1, depthWrite: false });
  for (let i = 0; i < 14; i++) {
    const c = new THREE.Mesh(new THREE.OctahedronGeometry(1, 0), iceM); c.scale.set(rr(0.3, 0.6), rr(1.2, 2.4), rr(0.3, 0.6));
    c.position.copy(target).add(new THREE.Vector3(rr(-1, 1), rr(-0.8, 0.8), rr(-1, 1))); c.rotation.set(rr(-1.2, 1.2), rand() * 3, rr(-1.2, 1.2)); root.add(c);
  }
  const fh = B.halo(0xbfe8ff, 6, 0.6); fh.position.copy(target); root.add(fh);
  // frost motes along the beam
  for (let i = 0; i < 40; i++) { const t = rand(); const p = from.clone().lerp(target, t).add(new THREE.Vector3(rr(-0.6, 0.6), rr(-0.6, 0.6), rr(-0.6, 0.6))); root.add(B.mesh(new THREE.OctahedronGeometry(rr(0.04, 0.1)), B.glowMat(0xeaf8ff, 3), p.x, p.y, p.z)); }
  L.pointGlow(scene, target.x, target.y, target.z, 0x9fd8ff, 20, 10);
}
// BLINK: after-image where it just was + rift rings at both points
{
  const gh = keeper(true); gh.position.set(-12, 1.5, -6); root.add(gh);
  for (const [p, s] of [[[-12, -3.8, -6], 1], [[0, -4.4, 0], 1.2]]) {
    for (let k = 0; k < 3; k++) { const rg = B.ring((5 + k * 1.3) * s, 0.06 + k * 0.03, B.basicGlow(VIO, 0.6 - k * 0.15), 96, 6); rg.rotation.x = Math.PI / 2; rg.position.set(...p); rg.position.y += k * 0.25; root.add(rg); }
    const disc = new THREE.Mesh(new THREE.CircleGeometry(5 * s, 48), new THREE.MeshBasicMaterial({ map: B.radialTex([[0, 'rgba(240,220,255,0.9)'], [0.4, 'rgba(160,110,255,0.45)'], [1, 'rgba(20,0,40,0)']], 'rift'), transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
    disc.rotation.x = -Math.PI / 2; disc.position.set(...p); root.add(disc);
  }
  // streaks from old to new position
  for (let i = 0; i < 18; i++) { const a = new THREE.Vector3(-12 + rr(-2, 2), rr(-2, 10), -6 + rr(-2, 2)); const b = a.clone().lerp(new THREE.Vector3(0, a.y, 0), rr(0.3, 0.8)); root.add(L.beamBetween(a, b, 0.04, B.basicGlow(VIO, 0.5))); }
}

camera.position.set(8, 22, 64); camera.lookAt(0, 3.5, 0);
S.render();
L.done();
