// M9-M11 Work mechs: same chunky walker, now detailed, in four biome types:
// Digger (farm worlds), Lifter (foundries), Driller (mining), Ice-cutter (ice worlds)
import { L, THREE, M, rr, rand, pick, studio, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, glow, glassM, paint, plinth, rock, sparks, dust, shadow, figure, fabricM, BLUE } from './_industry.js';

L.seed(911);
const St = studio({ exposure: 0.78, bloom: [0.3, 0.4, 0.95], key: 2.1, size: 14, fov: 26, amb: 0.2 });
const { scene, camera } = St;
const chrome = L.mat('chromeM9', { color: 0xd0d0d0, metalness: 1, roughness: 0.22 });
const hoseM = L.mat('hoseM9', { color: 0x1e1c1a, roughness: 0.8 });
function piston(p, a, b, r) { const mid = a.map((q, i) => (q + b[i]) / 2); tube(p, a, mid, r * 1.45, M.darkMetal()); tube(p, mid, b, r, chrome); S(p, r * 1.6, M.darkMetal(), ...a, 1, 1, 1, 8); S(p, r * 1.6, M.darkMetal(), ...b, 1, 1, 1, 8); }
function hose(p, pts, r = 0.035) { const c = new THREE.CatmullRomCurve3(pts.map(q => new THREE.Vector3(...q))); p.add(new THREE.Mesh(new THREE.TubeGeometry(c, 16, r, 6), hoseM)); }

const gun = paint(0x56575c, { key: 'gun9', metal: 0.55, rough: 0.5, stencil: false });
const gunD = paint(0x34353a, { key: 'gunD9', metal: 0.5, rough: 0.55, stencil: false });
function mechBody(body, trim, { lampCol = 0xfff0d0, faceCol = 0xffe0a0 } = {}) {
  const g = new THREE.Group();
  // ---- chunky segmented legs ----
  for (const s of [-1, 1]) {
    const x = s * 0.4;
    // foot: block with two toes and a heel
    rbox(g, 0.44, 0.16, 0.5, 0.05, gunD, x, 0.08, 0.02);
    for (const dx of [-0.11, 0.11]) { rbox(g, 0.17, 0.13, 0.2, 0.04, gun, x + dx, 0.065, 0.34); B(g, 0.15, 0.03, 0.04, M.brass(), x + dx, 0.1, 0.43); }
    rbox(g, 0.2, 0.12, 0.14, 0.03, gun, x, 0.06, -0.28);
    S(g, 0.12, gunD, x, 0.22, 0, 1, 1, 1, 12);
    // shin: two stacked blocks with a coloured armour plate each
    for (const [y, h] of [[0.42, 0.26], [0.72, 0.26]]) {
      rbox(g, 0.34, h, 0.34, 0.05, gun, x, y, 0);
      rbox(g, 0.28, h - 0.06, 0.05, 0.02, body, x, y, 0.18);
      rivets(g, [x - 0.11, y + h / 2 - 0.05, 0.21], [x + 0.11, y + h / 2 - 0.05, 0.21], 4, 0.014);
      B(g, 0.36, 0.03, 0.36, gunD, x, y - h / 2 - 0.01, 0);
    }
    // knee joint with a capped hub
    CX(g, 0.13, 0.42, gunD, x, 0.93, 0, 14); CX(g, 0.08, 0.46, M.brass(), x, 0.93, 0, 10);
    rbox(g, 0.24, 0.18, 0.1, 0.04, body, x, 0.95, 0.15);
    // thigh: segmented block with plate + piston + hose
    rbox(g, 0.3, 0.42, 0.32, 0.05, gun, x, 1.2, -0.02);
    rbox(g, 0.24, 0.3, 0.05, 0.02, body, x, 1.22, 0.15);
    piston(g, [x + s * 0.18, 1.38, -0.06], [x + s * 0.18, 0.78, 0.04], 0.03);
    hose(g, [[x - s * 0.12, 1.42, -0.16], [x - s * 0.18, 1.0, -0.24], [x - s * 0.12, 0.6, -0.18]]);
  }
  // hips
  rbox(g, 1.02, 0.26, 0.56, 0.07, gunD, 0, 1.47, 0);
  CX(g, 0.11, 1.14, M.darkMetal(), 0, 1.45, 0, 12);
  for (const s of [-1, 1]) rbox(g, 0.28, 0.2, 0.05, 0.02, body, s * 0.28, 1.47, 0.28);
  // ---- boxy torso ----
  const T = new THREE.Group(); T.position.y = 1.62; g.add(T);
  rbox(T, 1.2, 1.0, 0.86, 0.1, gun, 0, 0.5, 0);
  // chest-panel face: coloured plate, lit slit, dark cheek blocks
  rbox(T, 0.66, 0.5, 0.08, 0.06, body, 0, 0.5, 0.44);
  rbox(T, 0.36, 0.1, 0.04, 0.03, glow(faceCol, 2.6), 0, 0.48, 0.49);
  for (const sx of [-1, 1]) { rbox(T, 0.16, 0.36, 0.1, 0.04, gunD, sx * 0.42, 0.5, 0.44); for (let i = 0; i < 3; i++) B(T, 0.12, 0.02, 0.02, M.darkMetal(), sx * 0.42, 0.4 + i * 0.1, 0.5); }
  rivets(T, [-0.28, 0.72, 0.49], [0.28, 0.72, 0.49], 6, 0.015); rivets(T, [-0.28, 0.28, 0.49], [0.28, 0.28, 0.49], 6, 0.015);
  // belly band + headlamps
  B(T, 1.22, 0.06, 0.88, gunD, 0, 0.1, 0);
  for (const sx of [-1, 1]) { CZ(T, 0.06, 0.05, glow(lampCol, 3.0), sx * 0.45, 0.16, 0.45, 12); CZ(T, 0.08, 0.05, M.brass(), sx * 0.45, 0.16, 0.43, 12); }
  // top: pilot hatch (lid open) with pilot head showing, visor slit, antenna
  C(T, 0.2, 0.22, 0.1, gunD, 18, -0.05, 1.04, -0.05); C(T, 0.16, 0.16, 0.11, L.M.black(), 16, -0.05, 1.05, -0.05);
  const lid = C(T, 0.2, 0.2, 0.04, gun, 18, -0.05, 1.2, -0.27); lid.rotation.x = -1.2; C(T, 0.03, 0.03, 0.16, M.brass(), 6, -0.05, 1.12, -0.24).rotation.x = -1.2;
  const pilot = figure({ skin: pick([0xd8a878, 0x8a5a3a, 0xc08a60]), hair: { style: 'short', color: 0x2a1a10 }, hat: 'pilot', top: { type: 'jacket', color: 0x5a3a22, pattern: 'leather' }, belt: false });
  pilot.scale.setScalar(0.27); pilot.position.set(-0.05, 0.75, -0.05); T.add(pilot);
  rbox(T, 0.32, 0.12, 0.08, 0.03, gunD, 0.32, 1.05, 0.3); B(T, 0.22, 0.04, 0.02, glow(BLUE, 2.2), 0.32, 1.05, 0.345);
  C(T, 0.012, 0.012, 0.55, M.darkMetal(), 4, 0.42, 1.3, -0.3); lamp(T, 0.42, 1.58, -0.3, 0xff5030, 0.03);
  C(T, 0.06, 0.07, 0.08, glow(0xff9040, 2.4), 10, 0.3, 1.04, -0.2);
  // side vents, rivets, stencil plate
  for (const sx of [-1, 1]) {
    for (let i = 0; i < 4; i++) B(T, 0.03, 0.04, 0.45, M.darkMetal(), sx * 0.61, 0.25 + i * 0.09, 0.0);
    rivets(T, [sx * 0.61, 0.9, -0.35], [sx * 0.61, 0.9, 0.35], 7, 0.015);
  }
  // back: engine pack with exhaust stacks
  rbox(T, 0.8, 0.68, 0.26, 0.07, gunD, 0, 0.5, -0.55);
  for (const sx of [-1, 1]) { C(T, 0.06, 0.07, 0.8, M.copper(), 10, sx * 0.28, 1.15, -0.62); C(T, 0.08, 0.08, 0.05, M.darkMetal(), 10, sx * 0.28, 1.55, -0.62); }
  for (let i = 0; i < 4; i++) B(T, 0.6, 0.03, 0.03, M.copper(), 0, 0.3 + i * 0.1, -0.69);
  // ---- big ball shoulders with plate caps and lamps ----
  for (const sx of [-1, 1]) {
    S(T, 0.36, gun, sx * 0.84, 0.78, 0, 1, 1, 1, 20);
    const cap = new THREE.Mesh(new THREE.SphereGeometry(0.375, 20, 10, 0, Math.PI * 2, 0, 0.75), body); cap.position.set(sx * 0.84, 0.78, 0); cap.rotation.z = -sx * 0.6; T.add(cap);
    const band = new THREE.Mesh(new THREE.TorusGeometry(0.36, 0.025, 6, 28), M.brass()); band.position.set(sx * 0.84, 0.78, 0); band.rotation.y = Math.PI / 2; T.add(band);
    rivets(T, [sx * 0.84, 1.1, -0.15], [sx * 0.84, 1.1, 0.15], 4, 0.014);
    lamp(T, sx * 0.84, 0.82, 0.37, lampCol, 0.035, 3);
  }
  g.userData.T = T;
  return g;
}
// segmented arm hanging from the ball shoulder; optional 3-finger claw at the wrist
function arm(T, s, body, elbow, wrist, { claw = true, grip = 0.5 } = {}) {
  const sh = [s * 0.9, 0.55, 0.0];
  const seg = (a, b, w, m) => { const mid = a.map((q, i) => (q + b[i]) / 2); const len = new THREE.Vector3(...a).distanceTo(new THREE.Vector3(...b));
    const me = rbox(T, w, w, len, 0.05, m, ...mid); me.quaternion.setFromUnitVectors(new THREE.Vector3(0, 0, 1), new THREE.Vector3(...b).sub(new THREE.Vector3(...a)).normalize()); return me; };
  seg(sh, elbow, 0.24, gun);
  S(T, 0.15, gunD, ...elbow, 1, 1, 1, 12);
  CX(T, 0.06, 0.34, M.brass(), ...elbow, 8);
  const fa = seg(elbow, wrist, 0.3, gun);
  const mid = elbow.map((q, i) => (q + wrist[i]) / 2);
  const pl = seg(elbow.map((q, i) => q + (wrist[i] - q) * 0.15), wrist.map((q, i) => q - (wrist[i] - elbow[i]) * 0.1), 0.32, body); pl.scale.set(0.6, 1.02, 0.85);
  piston(T, [sh[0] + s * 0.1, sh[1] + 0.05, sh[2] - 0.12], [elbow[0] + s * 0.06, elbow[1] + 0.05, elbow[2] - 0.08], 0.025);
  hose(T, [[sh[0], sh[1] + 0.1, sh[2] - 0.2], [sh[0] + s * 0.18, sh[1] - 0.2, sh[2] + 0.05], elbow]);
  if (claw) {
    const dir = new THREE.Vector3(...wrist).sub(new THREE.Vector3(...elbow)).normalize();
    const hg = new THREE.Group(); hg.position.set(...wrist); hg.quaternion.setFromUnitVectors(new THREE.Vector3(0, -1, 0), dir); T.add(hg);
    C(hg, 0.13, 0.15, 0.1, gunD, 14, 0, -0.03, 0);
    for (let i = 0; i < 3; i++) { const a = i / 3 * Math.PI * 2 + 0.5; const fg = new THREE.Group(); fg.position.set(Math.cos(a) * 0.1, -0.08, Math.sin(a) * 0.1); fg.rotation.y = -a; hg.add(fg);
      const f1 = rbox(fg, 0.08, 0.2, 0.08, 0.025, gun, 0, -0.1, 0); fg.rotation.z = grip * 0; const f2g = new THREE.Group(); f2g.position.y = -0.2; fg.add(f2g); rbox(f2g, 0.07, 0.16, 0.07, 0.02, M.darkMetal(), -0.03, -0.07, 0).rotation.z = -grip * 0.9; S(fg, 0.05, M.brass(), 0, -0.2, 0, 1, 1, 1, 8);
      fg.rotation.order = 'YXZ'; fg.rotateZ(grip * 0.5); }
  }
  return wrist;
}

// ---------- the four types ----------
function digger() {
  const body = P.olive(0.5), trim = P.ochre(0.3);
  const g = mechBody(body, trim); const T = g.userData.T;
  // right arm: backhoe bucket full of soil
  const w = arm(T, -1, body, [-1.0, 0.05, 0.25], [-0.85, -0.2, 0.75], { claw: false });
  const bk = new THREE.Group(); bk.position.set(...w); bk.rotation.x = -0.5; T.add(bk);
  B(bk, 0.45, 0.05, 0.4, trim, 0, -0.1, 0.15); B(bk, 0.45, 0.35, 0.05, trim, 0, 0.05, -0.05); for (const s of [-1, 1]) B(bk, 0.05, 0.3, 0.4, trim, s * 0.22, 0.03, 0.15);
  for (let i = 0; i < 5; i++) { const t = new THREE.Mesh(new THREE.ConeGeometry(0.03, 0.12, 5), M.metal()); t.position.set(-0.18 + i * 0.09, -0.12, 0.38); t.rotation.x = Math.PI / 2; bk.add(t); }
  for (let i = 0; i < 9; i++) { const d = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.05, 0.09)), L.M.dirt()); d.position.set(rr(-0.15, 0.15), 0.05, rr(0.0, 0.3)); bk.add(d); }
  // left arm: three-prong rake/plough
  const w2 = arm(T, 1, body, [1.0, 0.05, 0.15], [1.0, -0.45, 0.35]);
  S(T, 0.17, fabricM(0x8a7048, { key: 'sack2' }), w2[0], w2[1] - 0.42, w2[2] + 0.05, 1, 1.2, 1, 12); C(T, 0.05, 0.08, 0.1, fabricM(0x8a7048, { key: 'sack2' }), 10, w2[0], w2[1] - 0.22, w2[2] + 0.05);
  // seed hopper on the back with sprouting bags
  rbox(T, 0.6, 0.5, 0.4, 0.06, trim, 0, 1.15, -0.55);
  for (let i = 0; i < 3; i++) { const sack = S(T, 0.13, fabricM(0xb8a070, { key: 'sack' }), -0.18 + i * 0.18, 1.45, -0.55, 1, 0.8, 0.9, 10); }
  for (let i = 0; i < 6; i++) { const lf = new THREE.Mesh(new THREE.ConeGeometry(0.02, 0.12, 4), L.mat('sprout', { color: 0x6aa040 })); lf.position.set(rr(-0.2, 0.2), 1.6, -0.55 + rr(-0.08, 0.08)); T.add(lf); }
  return g;
}
function lifter() {
  const body = P.rustRed(0.5), trim = P.dark(0.3);
  const g = mechBody(body, M.brass(), { lampCol: 0xffd080 }); const T = g.userData.T;
  // heat shield over the cabin
  B(T, 1.2, 0.05, 0.3, M.copper(), 0, 0.95, 0.55).rotation.x = 0.35;
  // both arms forward holding a fork carriage with a glowing ingot
  const wl = arm(T, 1, body, [1.0, 0.15, 0.3], [0.62, 0.15, 0.8], { grip: 0.2 });
  const wr = arm(T, -1, body, [-1.0, 0.15, 0.3], [-0.62, 0.15, 0.8], { grip: 0.2 });
  const car = new THREE.Group(); car.position.set(0, 0.0, 0.95); T.add(car);
  B(car, 1.3, 0.12, 0.12, M.darkMetal(), 0, 0.05, 0); B(car, 0.1, 0.6, 0.1, M.darkMetal(), -0.6, 0.0, 0); B(car, 0.1, 0.6, 0.1, M.darkMetal(), 0.6, 0.0, 0);
  for (const s of [-1, 1]) { B(car, 0.1, 0.06, 0.6, M.metal(), s * 0.3, -0.3, 0.25); B(car, 0.1, 0.3, 0.06, M.metal(), s * 0.3, -0.15, -0.02); }
  B(car, 1.3, 0.08, 0.04, M.hazard(), 0, 0.15, 0.07);
  // crucible of molten metal sitting on the forks
  const cr = C(car, 0.28, 0.22, 0.34, P.dark(0.2), 16, 0, -0.08, 0.3); C(car, 0.29, 0.29, 0.04, M.brass(), 16, 0, 0.08, 0.3);
  C(car, 0.25, 0.25, 0.02, glow(0xff7020, 3.2), 16, 0, 0.08, 0.3);
  dust(car, 0, 0.35, 0.3, 3, 0.4, 0x806050, 0.25);
  // counterweight + gauge on the back
  rbox(T, 0.9, 0.4, 0.3, 0.06, M.darkMetal(), 0, 0.25, -0.75);
  B(T, 0.9, 0.12, 0.31, M.hazard(), 0, 0.25, -0.75);
  CZ(T, 0.08, 0.03, glow(0x90e0a0, 1.2), 0.3, 0.7, -0.72, 12);
  return g;
}
function driller() {
  const body = L.M.yellow(), trim = P.dark(0.3);
  const g = mechBody(P.ochre(0.5), trim, { lampCol: 0xffffff }); const T = g.userData.T;
  // headlamp bar
  B(T, 0.9, 0.06, 0.08, M.darkMetal(), 0, 1.12, 0.38); for (const x of [-0.3, -0.1, 0.1, 0.3]) { CZ(T, 0.045, 0.05, glow(0xfff8e0, 3.4), x, 1.12, 0.43, 10); }
  // right arm: big drill
  const w = arm(T, -1, P.ochre(0.5), [-1.0, 0.1, 0.25], [-0.8, 0.0, 0.8], { claw: false });
  const dr = new THREE.Group(); dr.position.set(...w); T.add(dr);
  CZ(dr, 0.16, 0.25, M.darkMetal(), 0, 0, 0.05, 14); CZ(dr, 0.18, 0.05, M.brass(), 0, 0, 0.18, 14);
  const cone = new THREE.Mesh(new THREE.ConeGeometry(0.17, 0.75, 14), L.mat('bitM9', { map: L.tex.metal([1, 2], [130, 125, 118]), metalness: 0.85, roughness: 0.3 })); cone.rotation.x = Math.PI / 2; cone.position.z = 0.55; dr.add(cone);
  for (let i = 0; i < 12; i++) { const t = i / 12, a = t * Math.PI * 5, r = 0.17 * (1 - t); const f = B(dr, 0.05, 0.025, 0.08, M.brass(), Math.cos(a) * r, Math.sin(a) * r, 0.2 + t * 0.7); f.rotation.z = a; }
  // left arm: three-finger claw holding an ore chunk
  const w2 = arm(T, 1, P.ochre(0.5), [1.0, 0.05, 0.2], [0.95, -0.2, 0.65]);
  rock(T, 0.16, { x: w2[0], y: w2[1] - 0.1, z: w2[2] + 0.3, ore: 3, detail: 2 });
  // ore hopper on the back
  rbox(T, 0.75, 0.5, 0.45, 0.05, body, 0, 1.2, -0.6);
  for (let i = 0; i < 10; i++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.05, 0.1)), rand() < 0.3 ? glow(0xffa848, 1.2) : L.M.rock()); r.position.set(rr(-0.28, 0.28), 1.48, -0.6 + rr(-0.15, 0.15)); T.add(r); }
  return g;
}
function iceCutter() {
  const body = P.navy(0.5), trim = paint(0xd8dce4, { key: 'icew', stencil: true });
  const g = mechBody(body, trim, { lampCol: 0xd8f0ff }); const T = g.userData.T;
  // glowing heater vents keep the joints from freezing
  for (const s of [-1, 1]) { for (let i = 0; i < 3; i++) B(T, 0.03, 0.04, 0.35, glow(0xff8040, 1.6), s * 0.565, 0.32 + i * 0.09, -0.05); }
  // right arm: circular ice saw
  const w = arm(T, -1, body, [-1.0, 0.1, 0.25], [-0.95, -0.05, 0.7], { claw: false });
  const blade = CX(T, 0.42, 0.03, L.mat('sawM9', { color: 0xb0b8c0, metalness: 0.6, roughness: 0.35 }), w[0] - 0.05, w[1] - 0.15, w[2] + 0.35, 36);
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; const t = B(T, 0.035, 0.06, 0.06, M.darkMetal(), w[0] - 0.05, w[1] - 0.15 + Math.sin(a) * 0.44, w[2] + 0.35 + Math.cos(a) * 0.44); t.rotation.x = -a; }
  CX(T, 0.1, 0.1, M.brass(), w[0] - 0.05, w[1] - 0.15, w[2] + 0.35, 12);
  const guard = new THREE.Mesh(new THREE.CylinderGeometry(0.47, 0.47, 0.12, 24, 1, true, 0, Math.PI), M.hazard()); guard.rotation.z = Math.PI / 2; guard.position.set(w[0] - 0.05, w[1] - 0.15, w[2] + 0.35); guard.rotation.y = 0; T.add(guard);
  const sprayM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0xe8f6ff, transparent: true, opacity: 0.5, depthWrite: false });
  for (let i = 0; i < 5; i++) { const sp = new THREE.Sprite(sprayM); sp.position.set(w[0] - 0.05 + rr(-0.1, 0.1), w[1] - 0.6 + rr(-0.1, 0.1), w[2] + 0.6 + rr(0, 0.3)); const k = rr(0.2, 0.4); sp.scale.set(k, k, 1); T.add(sp); }
  // left arm: gripper with an ice block
  const w2 = arm(T, 1, body, [1.0, 0.1, 0.25], [0.85, -0.05, 0.7], { grip: 0.25 });
  const ice = B(T, 0.4, 0.32, 0.4, L.mat('iceM9', { color: 0xa8d8ff, emissive: 0x2a70c0, emissiveIntensity: 0.4, roughness: 0.1, transparent: true, opacity: 0.85 }), w2[0] - 0.05, w2[1] - 0.3, w2[2] + 0.25);
  
  // snow on the shoulders and roof
  const snowM = L.mat('snowM9', { color: 0xa8b0bc, roughness: 0.95 });
  for (const [x, y, z, sx] of [[0, 1.06, 0, 1.6], [-0.72, 1.02, 0, 0.8], [0.72, 1.02, 0, 0.8]]) S(T, 0.3, snowM, x, y, z, sx, 0.2, 1.2, 12);
  return g;
}

const types = [
  { make: digger, top: L.mat('farmTop', { map: L.tex.dirt([2, 2]), color: 0x8a7050, roughness: 1 }), label: 'farm' },
  { make: lifter, top: paint(0x4a4a4c, { key: 'fplate', metal: 0.6 }), label: 'foundry' },
  { make: driller, top: L.mat('rockTop', { map: L.tex.rock([1, 1]), roughness: 0.95 }), label: 'mining' },
  { make: iceCutter, top: L.mat('snowTop', { color: 0x5a6676, roughness: 0.95 }), label: 'ice' },
];
const SP = 3.4;
types.forEach((t, i) => {
  const x = (i - 1.5) * SP;
  plinth(scene, 1.45, { x, top: t.top });
  const m = t.make(); m.position.set(x, 0, 0); m.rotation.y = 0.45; scene.add(shadow(m));
  m.traverse(o => { if (o.isSprite) o.castShadow = false; });
});
// biome dressing on the plinth tops
// farm: little furrows and crop sprouts
for (let r = -2; r <= 2; r++) for (let k = 0; k < 6; k++) { const sp = new THREE.Mesh(new THREE.ConeGeometry(0.04, 0.16, 4), L.mat('crop', { color: 0x6a9a3a })); sp.position.set(-1.5 * SP + r * 0.22 + 0.1, 0.08, 0.6 + k * 0.12 - 0.3); if (Math.hypot(sp.position.x + 1.5 * SP, sp.position.z) < 1.35 && sp.position.z > 0.6) scene.add(sp); }
// foundry: glow puddle + ingots
for (let i = 0; i < 3; i++) B(scene, 0.3, 0.1, 0.14, glow(0xff8030, 1.4), -0.5 * SP + 0.8, 0.05, 0.6 + i * 0.18);
// mining: rocks
for (let i = 0; i < 5; i++) rock(scene, rr(0.1, 0.22), { x: 0.5 * SP + rr(-1.1, 1.1), y: 0.08, z: rr(0.5, 1.1), detail: 2, ore: 1 });
// ice: blocks
for (let i = 0; i < 3; i++) B(scene, 0.28, 0.24, 0.28, L.mat('iceM9', {}), 1.5 * SP + 0.75 + (i % 2) * 0.32, 0.12 + Math.floor(i / 2) * 0.24, 0.75);

camera.position.set(0, 4.4, 16.5);
camera.lookAt(0, 1.2, 0);
St.render();
L.done();
