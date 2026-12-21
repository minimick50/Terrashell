// B19 Ice World 2 — redesign, rendered as an animation strip (?frame=1|2|3)
// Frozen lake cut into blocks, a sled-mounted ice saw (blade turns + spray between frames),
// igloo village whose people step out of the doors and go back in, dark steel works at the rim.
import * as L from '../lib.js';
import * as W from './_worlds.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

L.seed(1919);
const p = new URLSearchParams(location.search);
const Wd = +(p.get('w') || 1600), Ht = +(p.get('h') || 1300);
const F = Math.max(1, Math.min(3, +(p.get('frame') || 1)));
const S = L.setup({ width: Wd, height: Ht, fov: 30, exposure: 0.66, bloom: [0.42, 0.4, 0.95] });
const { scene, camera } = S;
L.lights(scene, { key: 1.5, warm: 0xfff0e0, fill: 0x88aaff, fillI: 0.5, size: 30, amb: 0.17 });
// frame-only random (keeps the rest of the scene identical between frames)
let fs = 77 + F * 131; const fr = () => { fs = (fs * 16807) % 2147483647; return fs / 2147483647; };

const snowM = L.mat('b19snow', { map: W.IceT.snow(), roughness: 0.92, color: 0xd8e0ec });
const R = 24;
const disc = L.cityDisc(R, { top: 'paving' });
disc.children[0].material = [M.metal(), snowM, M.darkMetal()];
scene.add(disc);
scene.add(L.ringRoad(20.6, 2.0, 0.03));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; const l = L.lampPost(1.5); l.position.set(Math.cos(a) * 22, 0, Math.sin(a) * 22); l.rotation.y = -a + Math.PI; scene.add(l); }

// ---------- ice block materials ----------
const cutTex = W.ctex('b19cut', 128, 128, (g, w, h) => {
  const gr = g.createLinearGradient(0, 0, 0, h); gr.addColorStop(0, '#bfe4ff'); gr.addColorStop(0.4, '#6fb0e8'); gr.addColorStop(1, '#2f6cc0');
  g.fillStyle = gr; g.fillRect(0, 0, w, h);
  for (let i = 0; i < 14; i++) { g.strokeStyle = `rgba(255,255,255,${rr(0.1, 0.3)})`; g.beginPath(); g.arc(w / 2, -h * 0.7, h + i * 6, 0.6, 2.5); g.stroke(); }
  for (let i = 0; i < 60; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.3, 0.8)})`; g.fillRect(rand() * w, rand() * h, 1.5, 1.5); }
  g.strokeStyle = 'rgba(255,255,255,0.7)'; g.lineWidth = 3; g.strokeRect(1, 1, w - 2, h - 2);
});
const blockM = L.mat('b19block', { map: cutTex, color: 0xffffff, emissive: 0x1d5aa8, emissiveIntensity: 0.25, roughness: 0.15 });
const blockGeo = new THREE.BoxGeometry(1, 1, 1);
function iceBlock(s = 1, x = 0, y = 0, z = 0, ry = 0) { const b = new THREE.Mesh(blockGeo, blockM); b.scale.set(1.1 * s, 0.85 * s, 1.1 * s); b.position.set(x, y + 0.425 * s, z); b.rotation.y = ry; b.castShadow = b.receiveShadow = true; return b; }

// ---------- frozen lake ----------
const LC = new THREE.Vector3(1.5, 0, 2.5), LR = 10.5;
const lakeTex = W.IceT.lake();
const lakeM = L.mat('b19lake', { map: lakeTex, color: 0xffffff, emissive: 0x1a4a90, emissiveIntensity: 0.22, roughness: 0.4, metalness: 0.0 });
{
  const lk = cyl(LR, LR + 0.3, 0.3, [L.mat('lakeEdge', { color: 0xbcd8f0, roughness: 0.3, emissive: 0x2050a0, emissiveIntensity: 0.2 }), lakeM, M.darkMetal()], 96, LC.x, 0.15, LC.z);
  lk.receiveShadow = true; scene.add(lk);
  // snow bank ring around the lake
  for (let i = 0; i < 40; i++) { const a = i / 40 * Math.PI * 2 + rr(-0.05, 0.05); const s = new THREE.Mesh(new THREE.SphereGeometry(1, 10, 6), snowM); s.scale.set(rr(0.8, 1.4), rr(0.25, 0.45), rr(0.5, 0.8)); s.position.set(LC.x + Math.cos(a) * (LR + 0.6), 0.05, LC.z + Math.sin(a) * (LR + 0.6)); s.rotation.y = -a; s.receiveShadow = true; scene.add(s); }
}
const LY = 0.31; // lake surface
const grooveM = L.mat('groove19', { color: 0x0a2a60, emissive: 0x0a3a80, emissiveIntensity: 0.4 });
const holeM = L.mat('hole19', { color: 0x061430, roughness: 0.05, metalness: 0.3, emissive: 0x08204a, emissiveIntensity: 0.5 });
// cutting field: grid of saw lines in the front-left of the lake, some blocks already lifted out
{
  const g = new THREE.Group(); g.position.set(LC.x - 3.5, LY, LC.z + 1.5); g.rotation.y = 0.15; scene.add(g);
  const N = 5, cs = 1.25;
  for (let i = 0; i <= N; i++) { g.add(box(N * cs, 0.01, 0.07, grooveM, 0, 0.005, -N * cs / 2 + i * cs)); g.add(box(0.07, 0.01, N * cs, grooveM, -N * cs / 2 + i * cs, 0.005, 0)); }
  const holes = [[1, 1], [1, 2], [2, 1], [3, 3], [0, 4], [4, 0]];
  for (const [i, j] of holes) {
    const x = -N * cs / 2 + (i + 0.5) * cs, z = -N * cs / 2 + (j + 0.5) * cs;
    g.add(box(cs - 0.1, 0.02, cs - 0.1, holeM, x, 0.0, z));
    if ((i + j) % 2) { const fb = iceBlock(0.6, x + 0.1, -0.35, z); fb.rotation.z = 0.15; g.add(fb); }
  }
  // blocks lifted out and lying beside the holes
  g.add(iceBlock(1.0, 4.2, 0, -1.0, 0.3)); g.add(iceBlock(1.0, 4.0, 0, 0.4, -0.2)); g.add(iceBlock(1.0, -4.2, 0, 1.6, 0.1));
  // A-frame hoist lifting a block out of a hole
  const hx = -N * cs / 2 + 1.5 * cs, hz = -N * cs / 2 + 1.5 * cs;
  for (const s of [-1, 1]) { g.add(L.beamBetween(new THREE.Vector3(hx - 1.0, 0, hz + s * 0.9), new THREE.Vector3(hx, 3.6, hz + s * 0.2), 0.1, M.yellow())); g.add(L.beamBetween(new THREE.Vector3(hx + 1.0, 0, hz + s * 0.9), new THREE.Vector3(hx, 3.6, hz + s * 0.2), 0.1, M.yellow())); }
  g.add(box(0.15, 0.15, 0.6, M.darkMetal(), hx, 3.6, hz));
  g.add(cyl(0.18, 0.18, 0.3, M.brass(), 10, hx, 2.45, hz)).children.at(-1).rotation.x = Math.PI / 2;
  const liftY = [0.15, 1.15, 2.15][F - 1];
  g.add(cyl(0.03, 0.03, 3.4 - liftY - 0.75, M.darkMetal(), 4, hx, (3.4 + liftY + 0.75) / 2, hz));
  g.add(iceBlock(0.9, hx, liftY - 0.2, hz, 0.05 * F));
  for (const [dx, dz] of [[-0.4, -0.4], [0.4, 0.4], [-0.4, 0.4], [0.4, -0.4]]) g.add(L.beamBetween(new THREE.Vector3(hx, liftY + 0.8, hz), new THREE.Vector3(hx + dx, liftY + 0.5, hz + dz), 0.02, M.darkMetal()));
  L.shadowAll(g);
}

// ---------- the ice saw (sled mounted, big yellow/black machine) ----------
{
  const SC = 2.0;                                // chunky: twice the old size
  const t = (F - 1) * 1.6;                       // creeps forward each frame
  const sx0 = LC.x + 4.2 - t, sz0 = LC.z + 4.4;
  const g = new THREE.Group(); g.position.set(sx0, LY, sz0); g.rotation.y = -Math.PI / 2 + 0.05; g.scale.setScalar(SC); scene.add(g);
  // the groove it has cut so far, behind it
  const gl = 3.0 + t; scene.add(box(gl, 0.014, 0.16, grooveM, sx0 + 1.15 * SC * 0 + gl / 2 + 0.5, LY + 0.007, sz0 + 1.15 * SC));
  const yel = L.mat('sawYel', { map: L.tex.metal([1, 1], [200, 190, 170]), color: 0xe8b020, roughness: 0.5, metalness: 0.3 });
  const blk = M.darkMetal();
  // runners
  for (const s of [-1, 1]) { g.add(box(0.14, 0.1, 3.6, blk, s * 0.75, 0.05, 0)); const tip = box(0.14, 0.1, 0.5, blk, s * 0.75, 0.18, 1.9); tip.rotation.x = -0.6; g.add(tip); for (const z of [-1.1, 0, 1.1]) g.add(box(0.1, 0.35, 0.1, blk, s * 0.75, 0.25, z)); }
  g.add(box(1.8, 0.22, 3.1, blk, 0, 0.45, 0));
  g.add(box(1.84, 0.12, 3.14, M.hazard(), 0, 0.6, 0));
  // engine house: yellow with black vents, hazard bands, exhaust, gauge
  g.add(box(1.5, 1.0, 1.4, yel, 0, 1.15, -0.7));
  for (let i = 0; i < 5; i++) g.add(box(1.52, 0.05, 0.7, blk, 0, 0.85 + i * 0.14, -0.85));
  g.add(box(1.56, 0.14, 1.46, blk, 0, 1.7, -0.7));
  g.add(box(1.54, 0.18, 0.05, M.hazard(), 0, 1.45, 0.01));
  g.add(cyl(0.1, 0.12, 1.0, blk, 8, 0.5, 2.25, -1.1)); g.add(cyl(0.14, 0.1, 0.12, blk, 8, 0.5, 2.75, -1.1));
  g.add(box(0.5, 0.3, 0.05, M.lampGlow(0xffd8a0), -0.35, 1.15, 0.01));
  // operator cab frame + seat + operator
  g.add(box(0.7, 0.1, 0.7, blk, 0, 0.75, 0.6)); g.add(box(0.7, 0.7, 0.1, yel, 0, 1.1, 0.25));
  for (const [x, z] of [[-0.4, 0.25], [0.4, 0.25], [-0.4, 1.0], [0.4, 1.0]]) g.add(box(0.06, 1.2, 0.06, blk, x, 1.25, z));
  g.add(box(0.95, 0.08, 0.9, yel, 0, 1.86, 0.62));
  const op = L.person({ hat: 'hard' }); op.position.set(0, 0.62, 0.6); op.children[4].material = L.M.cloth(0x2a5a8a); g.add(op);
  for (const s of [-1, 1]) g.add(box(0.16, 0.12, 0.06, M.lampGlow(0xfff0d0), s * 0.6, 0.7, 1.58));
  g.add(cyl(0.09, 0.09, 0.14, M.lampGlow(0xff9030), 8, 0.35, 1.97, 0.62));
  // blade arm + blade on the near side, biting into the ice
  const bx = 1.2, by = 0.55, bz = 0.6;
  g.add(box(0.16, 0.24, 1.6, yel, bx - 0.25, 0.8, bz - 0.4)); g.add(box(0.18, 0.08, 1.6, M.hazard(), bx - 0.25, 0.95, bz - 0.4));
  const bladeG = new THREE.Group(); bladeG.position.set(bx, by, bz); g.add(bladeG);
  const spin = new THREE.Group(); spin.name = 'saw_spin'; spin.rotation.x = -(F - 1) * 2.1; bladeG.add(spin);   // ~120 degrees per frame
  const bladeM = L.mat('blade19', { color: 0xd8dee6, roughness: 0.35, metalness: 0.45 });
  const disk = cyl(1.0, 1.0, 0.05, bladeM, 40, 0, 0, 0); disk.rotation.z = Math.PI / 2; spin.add(disk);
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; const th = box(0.07, 0.16, 0.1, blk, 0, Math.sin(a) * 1.04, Math.cos(a) * 1.04); th.rotation.x = -a; spin.add(th); }
  // one bold red marker spoke + a yellow/black one opposite-ish, so the turn is obvious
  spin.add(box(0.08, 0.85, 0.2, L.mat('redMark', { color: 0xd02a1a, emissive: 0x401008, roughness: 0.5 }), 0, 0.5, 0));
  { const s2 = box(0.08, 0.55, 0.14, M.hazard(), 0, 0, 0); s2.position.set(0, -Math.sin(Math.PI / 6) * 0.35, Math.cos(Math.PI / 6) * 0.35); s2.rotation.x = -2 * Math.PI / 3; spin.add(s2); }
  spin.add(cyl(0.22, 0.22, 0.14, M.copper(), 12, 0, 0, 0)).children.at(-1).rotation.z = Math.PI / 2;
  // small guard over the back-top quarter only
  const guard = new THREE.Mesh(new THREE.CylinderGeometry(1.16, 1.16, 0.16, 16, 1, false, Math.PI, Math.PI / 2), yel); guard.rotation.set(0, 0, Math.PI / 2); guard.position.set(bx + 0.12, by, bz); g.add(guard);
  g.add(box(0.12, 0.014, 2.1, grooveM, bx, 0.007, bz));
  L.shadowAll(g);
  // spray of ice chips thrown back from the blade: different per frame
  const sprayM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0xeaf6ff, transparent: true, opacity: 0.7, depthWrite: false });
  const chipM = L.mat('chip', { color: 0xe8f6ff, emissive: 0x5a90d0, emissiveIntensity: 0.6, roughness: 0.2 });
  const wp = new THREE.Vector3(bx, by, bz - 1.0); g.localToWorld(wp);
  for (let i = 0; i < 16; i++) {
    const s = new THREE.Sprite(sprayM.clone()); const k = fr();
    s.position.set(wp.x + (0.4 + k * 4.5) + (fr() - 0.5) * 0.8, LY + 0.4 + k * 2.6 * (0.6 + fr()), wp.z + (fr() - 0.5) * 1.6);
    const sc = 0.8 + k * 1.8; s.scale.set(sc, sc, 1); s.material.opacity = 0.75 * (1 - k * 0.55); scene.add(s);
  }
  for (let i = 0; i < 40; i++) {
    const c = new THREE.Mesh(new THREE.OctahedronGeometry(0.08 + fr() * 0.08), chipM); const k = fr();
    c.position.set(wp.x + 0.3 + k * 5.0, LY + 0.2 + Math.sin(k * Math.PI) * (1.4 + fr() * 1.6), wp.z + (fr() - 0.5) * 1.8); c.rotation.set(fr() * 3, fr() * 3, 0); scene.add(c);
  }
  for (let i = 0; i < 20; i++) { const c = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.06, 0.14)), chipM); c.position.set(sx0 + 2 + rr(0, 4), LY + 0.04, sz0 + 2.4 + rr(-0.5, 0.5)); scene.add(c); }
}

// ---------- stepped block pyramid (kept from the original, now with texture + ladder) ----------
{
  const g = new THREE.Group(); g.position.set(-10.5, 0, -2.5); g.rotation.y = 0.35; scene.add(g);
  for (let l = 0; l < 4; l++) for (let i = 0; i < 4 - l; i++) for (let j = 0; j < 3; j++) g.add(iceBlock(1.0, (i - (3 - l) / 2) * 1.12, l * 0.86, (j - 1) * 1.12 - l * 0.25, rr(-0.03, 0.03)));
  for (const s of [-1, 1]) g.add(L.beamBetween(new THREE.Vector3(2.6, 0, 1.6 + s * 0.25), new THREE.Vector3(1.4, 3.4, 0.7 + s * 0.25), 0.06, M.wood()));
  for (let t = 0.1; t < 1; t += 0.13) g.add(L.beamBetween(new THREE.Vector3(2.6 - 1.2 * t, 3.4 * t, 1.35 - 0.9 * t), new THREE.Vector3(2.6 - 1.2 * t, 3.4 * t, 1.85 - 0.9 * t), 0.04, M.wood()));
  const w = L.person({ hat: 'hard', hi: true }); w.position.set(0, 3.44, -0.5); w.rotation.y = 0.6; w.scale.multiplyScalar(1.3); g.add(w);
  L.shadowAll(g);
}

// ---------- igloo village ----------
const PARKA = [0xc04030, 0x2a5a8a, 0xd8a030, 0x6a8a3a, 0x8a3a6a];
function parkaPerson(col, hat = 'flat') {
  const pp = L.person({ hat }); pp.children[4].material = L.M.cloth(col);
  // fur hood ring + scarf
  pp.add(new THREE.Mesh(new THREE.TorusGeometry(0.11, 0.035, 6, 12), L.mat('fur', { color: 0xe8dcc8, roughness: 1 }))).children.at(-1).position.y = 1.04;
  pp.add(cyl(0.12, 0.12, 0.06, L.M.cloth(0xe8d8a0), 10, 0, 0.9, 0));
  pp.scale.multiplyScalar(1.6); return pp;
}
// igloos: [x, z, radius, door angle (0 = facing +z)]
const IG = [[-4.2, -10.0, 2.5, 0.15], [3.6, -11.2, 2.2, -0.1], [10.2, -7.8, 2.4, -0.55], [-8.0, 8.5, 2.2, 0.55]];
// per-igloo phase so each frame shows all three states: 0=in doorway, 1=walking out, 2=walking back
const PHASE = [1, 2, 0, 0];
IG.forEach(([x, z, r, da], idx) => {
  const ig = W.igloo({ r, doorAngle: da }); ig.position.set(x, 0, z); scene.add(ig);
  const doorD = r * 0.92 + 1.4 - 0.3;           // tunnel mouth distance from centre
  const st = (PHASE[idx] + F - 1) % 3;
  const dir = new THREE.Vector3(Math.sin(da), 0, Math.cos(da));
  const pp = parkaPerson(PARKA[idx % PARKA.length], idx % 2 ? 'flat' : 'cap');
  if (idx === 3) pp.scale.multiplyScalar(1.3);
  let d, face;
  if (st === 0) { d = doorD + 0.2; face = da; }            // stooping out of the doorway
  else if (st === 1) { d = doorD + 1.6; face = da; }         // walking away from the door
  else { d = doorD + 0.9; face = da + Math.PI; }             // walking back in
  pp.position.set(x + dir.x * d, 0, z + dir.z * d); pp.rotation.y = face;
  if (idx === 3) { d = [doorD + 0.05, doorD + 3.2, doorD + 1.7][st]; pp.position.set(x + dir.x * d, 0, z + dir.z * d); }
  if (st === 0) pp.rotation.x = 0.25;
  // stride: tilt legs by rotating the leg cylinders a little
  if (st !== 0) { pp.children[0].rotation.x = 0.35; pp.children[1].rotation.x = -0.35; pp.children[2].position.z += 0.06; pp.children[3].position.z -= 0.06; }
  scene.add(pp);
  // a companion who carries a fish/ice block and follows a step behind (different timing)
  if (idx < 3) {
    const st2 = (st + 2) % 3; const q = parkaPerson(PARKA[(idx + 2) % PARKA.length], 'hair');
    const d2 = st2 === 0 ? doorD + 0.2 : st2 === 1 ? doorD + 2.6 : doorD + 1.8; const side = new THREE.Vector3(dir.z, 0, -dir.x).multiplyScalar(0.55);
    q.position.set(x + dir.x * d2 + side.x, 0, z + dir.z * d2 + side.z); q.rotation.y = st2 === 2 ? da + Math.PI : da;
    if (st2 !== 0) { q.children[0].rotation.x = -0.35; q.children[1].rotation.x = 0.35; }
    if (st2 === 0) q.rotation.x = 0.25;
    const bl = iceBlock(0.32, 0, 0.55, 0.22); q.add(bl);
    scene.add(q);
  }
  // footprint path from the door toward the lake
  for (let i = 0; i < 10; i++) { const dd = doorD + 0.4 + i * 0.45; const fp = new THREE.Mesh(new THREE.CircleGeometry(0.07, 6), L.mat('fprint', { color: 0x8a9ab8, roughness: 1 })); fp.rotation.x = -Math.PI / 2; fp.position.set(x + dir.x * dd + (i % 2 ? 0.1 : -0.1) * dir.z, 0.02, z + dir.z * dd - (i % 2 ? 0.1 : -0.1) * dir.x); scene.add(fp); }
  scene.add(L.smokePuffs(x - r * 0.35, r * 0.85 + 1.0, z - r * 0.3, 5, 0.45));
});
L.pointGlow(scene, -4, 1.5, -6.5, 0xffa040, 6, 6);
L.pointGlow(scene, 4, 1.5, -7.8, 0xffa040, 6, 6);
L.pointGlow(scene, 8.6, 1.5, -4.8, 0xffa040, 6, 6);

// drying racks with fish + sled + fishing hut by the lake
{
  const g = new THREE.Group(); g.position.set(-1.0, 0, -6.8); scene.add(g);
  for (const s of [-1, 1]) for (const z of [-0.6, 0.6]) g.add(L.beamBetween(new THREE.Vector3(s * 1.2, 0, z), new THREE.Vector3(s * 1.2, 1.4, 0), 0.06, M.wood()));
  g.add(box(2.6, 0.06, 0.06, M.wood(), 0, 1.35, 0));
  for (let i = 0; i < 7; i++) { const f = new THREE.Mesh(new THREE.SphereGeometry(0.1, 8, 6), L.mat('fish', { color: 0xa8b0b8, metalness: 0.6, roughness: 0.3 })); f.scale.set(0.5, 1.8, 0.8); f.position.set(-1.0 + i * 0.33, 1.05, 0); g.add(f); }
  L.shadowAll(g);
  // sled with crates
  const sl = new THREE.Group(); sl.position.set(6.5, 0, -5.0); sl.rotation.y = 0.8; scene.add(sl);
  for (const s of [-1, 1]) sl.add(box(0.06, 0.06, 2.0, M.darkMetal(), s * 0.45, 0.05, 0));
  sl.add(box(1.0, 0.1, 1.7, M.wood(), 0, 0.25, 0));
  sl.add(iceBlock(0.6, -0.2, 0.3, -0.3)); sl.add(iceBlock(0.6, 0.2, 0.3, 0.4));
  L.shadowAll(sl);
}
{
  const g = new THREE.Group(); g.position.set(LC.x + 6.5, LY, LC.z - 3.5); g.rotation.y = -0.6; scene.add(g);
  g.add(box(1.6, 1.4, 1.3, W.WM.planks('r'), 0, 0.7, 0));
  const rf = W.pitchedRoof(1.6, 1.3, 0.6, snowM, 0.15); rf.position.y = 1.4; g.add(rf);
  W.litWindow(g, 0.35, 0.85, 0.66, 0.34, 0.3, 0, { shutters: false });
  g.add(box(0.45, 0.9, 0.05, M.darkMetal(), -0.4, 0.45, 0.66));
  g.add(cyl(0.06, 0.06, 0.6, M.darkMetal(), 6, 0.5, 1.8, -0.3));
  g.add(cyl(0.35, 0.35, 0.02, holeM, 16, 1.3, 0, 0.6));
  const fisher = parkaPerson(0x6a8a3a, 'flat'); fisher.position.set(1.3, 0, 1.15); fisher.rotation.y = Math.PI; g.add(fisher);
  g.add(L.beamBetween(new THREE.Vector3(1.3, 0.8, 0.95), new THREE.Vector3(1.3, 1.4, 0.45), 0.02, M.wood()));
  L.shadowAll(g);
}

// ---------- dark steel works at the rim (kept from the original) ----------
const steel = L.mat('steel19', { map: L.tex.metal([1, 1], [70, 74, 84]), roughness: 0.5, metalness: 0.6 });
function works(a, rad, w, h, d, tall = false) {
  const g = new THREE.Group(); g.position.set(Math.cos(a) * rad, 0, Math.sin(a) * rad); g.rotation.y = -a - Math.PI / 2; scene.add(g);
  const b = L.building({ w, h, d, wall: [58, 60, 68], lit: 0.75, key: 'w19' + a }); g.add(b);
  for (const [cx, cz] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) { const c = L.trussColumn(0.4, h + (tall ? 2.4 : 0.8), steel); c.position.set(cx * (w / 2 + 0.22), 0, cz * (d / 2 + 0.22)); g.add(c); }
  g.add(box(w + 0.1, 0.2, d + 0.1, snowM, 0, h + 0.28, 0));
  for (let i = 0; i < 6; i++) { const ic = new THREE.Mesh(new THREE.ConeGeometry(0.06, rr(0.25, 0.5), 5), L.mat('icicle19', { color: 0xcfeaff, emissive: 0x3a80d0, emissiveIntensity: 0.4 })); ic.rotation.x = Math.PI; ic.position.set(rr(-w / 2, w / 2), h - 0.1, d / 2 + 0.1); g.add(ic); }
  if (tall) { const cab = L.building({ w: w * 0.7, h: 1.8, d: d * 0.7, wall: [58, 60, 68], lit: 0.9, key: 'cab19' + a }); cab.position.y = h + 0.4; g.add(cab); g.add(box(w * 0.75, 0.15, d * 0.75, snowM, 0, h + 2.35, 0)); }
  return L.shadowAll(g);
}
works(-2.0, 17.8, 3.6, 4.2, 3.0, true);
works(-1.35, 18.0, 3.0, 3.0, 2.8);
works(-0.7, 18.0, 3.0, 3.6, 2.8, true);
works(2.5, 17.8, 3.2, 3.0, 2.8);
works(-2.8, 17.6, 3.0, 2.6, 2.6);
works(0.25, 18.2, 2.6, 2.6, 2.4);
works(3.3, 17.5, 3.0, 3.2, 2.6);
// drill tower at the back-left with a lit cab
{
  const g = new THREE.Group(); g.position.set(-11, 0, -13); scene.add(g);
  const tc = L.trussColumn(1.4, 11, steel, 1.1); g.add(tc);
  g.add(box(2.2, 1.4, 2.2, M.darkMetal(), 0, 11.6, 0)); g.add(box(1.6, 0.5, 0.05, M.lampGlow(0xffd090), 0, 11.7, 1.11));
  g.add(cyl(0.12, 0.12, 0.15, M.lampGlow(0xff4020), 8, 0, 12.5, 0));
  g.add(cyl(0.15, 0.15, 11, M.copper(), 10, 0, 5.5, 0));
  g.add(box(3, 0.4, 3, M.darkMetal(), 0, 0.2, 0));
  L.shadowAll(g);
}
// snowy pines (inside the shell)
for (let i = 0; i < 16; i++) {
  const a = rand() * Math.PI * 2, r = rr(14.5, 18.8);
  const x = Math.cos(a) * r, z = Math.sin(a) * r; if (z < -10 && Math.abs(x) < 15) continue;
  const g = new THREE.Group(); g.position.set(x, 0, z); const s = rr(0.8, 1.2); g.scale.setScalar(s); scene.add(g);
  g.add(cyl(0.1, 0.14, 0.6, W.WM.timber(), 6, 0, 0.3, 0));
  for (let k = 0; k < 3; k++) { const c = new THREE.Mesh(new THREE.ConeGeometry(0.9 - k * 0.22, 0.9, 8), L.mat('pine', { color: 0x2a4a3a, roughness: 0.9, flatShading: true })); c.position.y = 0.8 + k * 0.5; g.add(c); const sn = new THREE.Mesh(new THREE.ConeGeometry(0.62 - k * 0.16, 0.35, 8), snowM); sn.position.y = 1.1 + k * 0.5; g.add(sn); }
  L.shadowAll(g);
}
// more villagers and mechs carrying blocks
for (let i = 0; i < 22; i++) {
  const a = rr(0, Math.PI * 2), r = rr(12.5, 18.5);
  const pp = parkaPerson(pick(PARKA), pick(['flat', 'cap', 'hard'])); pp.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); pp.rotation.y = rand() * 6; pp.scale.multiplyScalar(0.8); scene.add(pp);
}
for (const [x, z, ry] of [[4.5, 15.0, 0.3], [12.5, 8.5, -0.9]]) {
  const m = L.mech({ tool: 'claw', tint: 0x4a5260 }); m.position.set(x, 0, z); m.rotation.y = ry; m.scale.setScalar(1.2); scene.add(m);
  scene.add(iceBlock(0.6, x + Math.sin(ry) * 0.65, 0.95, z + Math.cos(ry) * 0.65, ry));
}
for (const a of [0.7, 2.3]) { const t = L.truck({ cargo: 'tank', tint: 0x3a5670 }); t.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); t.rotation.y = -a; t.scale.setScalar(1.25); scene.add(t); }
// snow drifts
for (let i = 0; i < 20; i++) { const a = rand() * Math.PI * 2, r = rr(12.5, 19.3); const s = new THREE.Mesh(new THREE.SphereGeometry(1, 12, 6), snowM); s.scale.set(rr(0.8, 1.6), rr(0.15, 0.35), rr(0.6, 1.1)); s.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); s.rotation.y = -a; s.receiveShadow = true; scene.add(s); }


camera.position.set(-2, 34, 53);
camera.lookAt(0, 2.0, -2.0);
S.render();
L.done();
