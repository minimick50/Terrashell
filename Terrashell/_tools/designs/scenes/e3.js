// E3 + E4 The Choir — one boss in two parts: the great Bell (conductor) and its ring of Voices (singers).
// Choir moves shown: the bell's toll shockwave rings, the voices' harmony beams meeting in a chord.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(303);
const S = B.stage({ exposure: 0.85, bloom: [0.55, 0.45, 0.82], key: 1.6, warm: 0xfff4ea, fill: 0x8aa8ff, fillI: 0.6, size: 40 });
const { scene, camera } = S;
const ICE = B.ICE, VIO = B.VIOLET;
const bellM = B.ancientMat('bell', { glow: ICE, gi: 1.6, rep: [6, 2], tint: 0xd4dae6, density: 0.5 });
const bandM = B.ancientMat('bellB', { glow: VIO, gi: 2.0, rep: [8, 1], tint: 0x8a92aa, base: [150, 156, 172], density: 0.9 });
const silver = L.mat('chSilver', { map: L.tex.brass(), color: 0xc0cce0, roughness: 0.28, metalness: 0.95 });
const dark = L.mat('chDark', { map: L.tex.metal([1, 1], [40, 44, 56]), roughness: 0.4, metalness: 0.8 });
const root = new THREE.Group(); scene.add(root);

// ---------- THE BELL ----------
const bell = new THREE.Group(); bell.position.set(0, 9, -3); root.add(bell);
{
  const prof = [[0.01, 7.2], [1.6, 7.1], [2.3, 6.6], [2.6, 5.6], [2.8, 4.2], [3.2, 2.6], [4.0, 1.2], [4.9, 0.3], [5.2, 0.0], [5.0, -0.2], [4.7, -0.1]];
  const shell = B.lathe(prof, bellM, 64); shell.material.side = THREE.DoubleSide; bell.add(shell);
  // bands: glyph girdles + raised rings
  for (const [y, r] of [[6.4, 2.45], [4.9, 2.72], [2.0, 3.55], [0.6, 4.65]]) { bell.add(cyl(r + 0.08, r + 0.12, 0.35, bandM, 64, 0, y, 0)); bell.add(B.ring(r + 0.14, 0.05, silver, 96, 6)); bell.children.at(-1).rotation.x = Math.PI / 2; bell.children.at(-1).position.y = y + 0.2; }
  // relief: rows of singing mouths around the waist
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2; const r = 2.95; const m = B.ring(0.22, 0.06, B.glowMat(ICE, 2.5), 16, 4); m.position.set(Math.cos(a) * r, 3.5, Math.sin(a) * r); m.lookAt(Math.cos(a) * 9, 3.3, Math.sin(a) * 9); bell.add(m); }
  // crown / yoke: arched handles + halo
  for (let i = 0; i < 4; i++) { const h = B.ring(1.1, 0.22, silver, 32, 8, Math.PI); h.rotation.y = i * Math.PI / 4; h.position.y = 7.1; bell.add(h); }
  bell.add(B.mesh(new THREE.SphereGeometry(0.4, 12, 8), B.glowMat(VIO, 3), 0, 8.4, 0));
  const halo = B.ring(3.4, 0.08, bandM, 96, 6); halo.position.y = 8.2; halo.rotation.x = Math.PI / 2 - 0.2; bell.add(halo);
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; const sp = cyl(0, 0.09, i % 2 ? 0.6 : 1.1, silver, 4); sp.position.set(Math.cos(a) * 3.4, 8.2 + Math.sin(a) * 3.4 * Math.sin(0.2), Math.sin(a) * 3.4 * Math.cos(0.2)); sp.lookAt(0, 8.2, 0); sp.rotateX(-Math.PI / 2); bell.add(sp); }
  // resonance tines around the lip (instead of loose strings)
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; const c = Math.cos(a), s = Math.sin(a);
    bell.add(B.taperTube([[c * 4.8, 0, s * 4.8], [c * 5.2, -1.2, s * 5.2], [c * 4.9, -2.6 - (i % 2) * 0.8, s * 4.9]], 0.16, 0.03, i % 2 ? silver : bandM, 12, 6));
    if (i % 2 === 0) bell.add(B.mesh(new THREE.SphereGeometry(0.1, 6, 4), B.glowMat(ICE, 3), c * 4.9, -2.65, s * 4.9)); }
  // clapper: violet core hanging inside the mouth
  bell.add(cyl(0.08, 0.08, 4.5, dark, 8, 0, 4.0, 0));
  bell.add(B.mesh(new THREE.SphereGeometry(1.0, 24, 16), B.glowMat(VIO, 4), 0, 1.2, 0));
  const ch = B.halo(VIO, 8, 0.75); ch.position.y = 0.8; bell.add(ch);
  L.pointGlow(scene, 0, 9.5, -3, VIO, 40, 18);
  // TOLL: expanding shockwave rings pushed out from the mouth
  for (let k = 0; k < 2; k++) { const rg = B.ring(6 + k * 3.2, 0.12 - k * 0.02, B.basicGlow(k % 2 ? ICE : VIO, 0.55 - k * 0.1), 128, 6); rg.rotation.x = Math.PI / 2; rg.position.y = -1.0 - k * 1.2; bell.add(rg); }
  const wave = new THREE.Mesh(new THREE.CircleGeometry(14, 64), new THREE.MeshBasicMaterial({ map: B.radialTex([[0, 'rgba(200,160,255,0.0)'], [0.35, 'rgba(200,160,255,0.0)'], [0.42, 'rgba(200,170,255,0.35)'], [0.5, 'rgba(120,180,255,0.0)'], [0.7, 'rgba(120,180,255,0.18)'], [0.78, 'rgba(0,0,0,0)'], [1, 'rgba(0,0,0,0)']], 'toll'), transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide }));
  
  L.shadowAll(bell); bell.traverse(o => { if (o.material && o.material.blending === THREE.AdditiveBlending) o.castShadow = false; });
}

// ---------- THE VOICES ----------
function voice(colour) {
  const g = new THREE.Group();
  const robe = B.lathe([[0.01, 4.2], [0.55, 4.0], [0.72, 3.4], [0.58, 2.6], [0.7, 1.6], [0.95, 0.2], [1.2, -1.4], [1.05, -1.6], [0.6, -1.2]], bellM, 32); robe.material.side = THREE.DoubleSide; g.add(robe);
  // hood
  const hood = new THREE.Mesh(new THREE.SphereGeometry(1.05, 24, 16, Math.PI * 0.75, Math.PI * 1.5, 0, Math.PI * 0.62), bandM); hood.position.y = 3.3; g.add(hood);
  // face: dark hollow with a glowing singing "O" mouth and two eye slits
  g.add(B.mesh(new THREE.CircleGeometry(0.62, 24), new THREE.MeshBasicMaterial({ color: 0x06040c }), 0, 3.3, 0.82));
  const mo = B.ring(0.22, 0.07, B.glowMat(colour, 2.5), 24, 6); mo.position.set(0, 3.05, 0.86); g.add(mo);
  g.add(B.mesh(new THREE.CircleGeometry(0.18, 16), B.glowMat(colour, 1), 0, 3.05, 0.85));
  for (const s of [-1, 1]) g.add(box(0.18, 0.05, 0.02, B.glowMat(colour, 3), s * 0.22, 3.5, 0.86));
  // collar bands + chest plate with glyph
  for (const y of [2.6, 1.4, 0.2]) { g.add(B.ring(y === 2.6 ? 0.9 : y === 1.4 ? 1.12 : 1.6, 0.06, silver, 48, 6)); g.children.at(-1).rotation.x = Math.PI / 2; g.children.at(-1).position.y = y; }
  // organ pipes on the back (their "lungs")
  for (let i = 0; i < 5; i++) { const x = -0.6 + i * 0.3, h = 1.6 + Math.sin(i / 4 * Math.PI) * 1.4; g.add(cyl(0.11, 0.11, h, silver, 10, x, 1.6 + h / 2, -0.85)); g.add(cyl(0.12, 0.12, 0.08, B.glowMat(colour, 3), 10, x, 1.6 + h + 0.02, -0.85)); }
  // hands: two thin arms held open
  for (const s of [-1, 1]) { g.add(B.taperTube([[s * 0.8, 2.6, 0.2], [s * 1.6, 2.2, 0.7], [s * 2.0, 2.8, 1.0]], 0.14, 0.06, bandM, 12, 6)); g.add(B.mesh(new THREE.SphereGeometry(0.14, 8, 6), B.glowMat(colour, 3), s * 2.0, 2.85, 1.0)); }
  const h = B.halo(colour, 1.0, 0.5); h.position.set(0, 3.05, 1.0); g.add(h);
  return L.shadowAll(g);
}
const chord = new THREE.Vector3(0, 6.5, 14); // where the voices' harmony meets
const nV = 5;
for (let i = 0; i < nV; i++) {
  const a = (i / (nV - 1) - 0.5) * 2.2; // arc in front of the bell
  const col = i % 2 ? VIO : ICE;
  const v = voice(col);
  v.position.set(Math.sin(a) * 12, 1.0 + Math.abs(a) * 2.0, -3 + Math.cos(a) * 9);
  v.lookAt(-13 * 0.6, v.position.y, 46); v.scale.setScalar(1.25);
  root.add(v);
  // HARMONY: each voice sings rings of sound outward
  for (let k = 1; k < 4; k++) { const rg = B.ring(0.3 + k * 0.3, 0.03, B.basicGlow(col, 0.6 - k * 0.14), 32, 4); rg.position.set(0, 3.05, 1.6 + k * 1.6); v.add(rg); }
  // thread of light tying each voice to the bell (they draw power from it)
  root.add(L.beamBetween(v.position.clone().add(new THREE.Vector3(0, 4.3, 0)), new THREE.Vector3(0, 9.5, -3), 0.03, B.basicGlow(VIO, 0.3)));
}
camera.position.set(-13, 9, 46); camera.lookAt(0, 7.5, 1);
S.render();
L.done();
