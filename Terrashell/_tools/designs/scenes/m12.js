// M12-M14 Trucks: six kinds on one chassis family (forward = +z)
import { L, THREE, M, rr, rand, pick, studio, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, glow, glassM, containerM, paint, rock, shadow, fabricM, ctex } from './_industry.js';

L.seed(1214);
const St = studio({ exposure: 0.85, key: 2.1, size: 14, fov: 28, amb: 0.2 });
const { scene, camera } = St;
const tyreM = L.mat('tyreM12', { map: ctex('tread', 64, 16, (g, w, h) => { g.fillStyle = '#1a1816'; g.fillRect(0, 0, w, h); g.fillStyle = '#2c2a26'; for (let x = 0; x < w; x += 8) { g.fillRect(x, 0, 4, h / 2 - 1); g.fillRect(x + 4, h / 2 + 1, 4, h / 2); } }, [6, 1]), roughness: 0.9 });
function wheel(p, x, y, z, r = 0.36, w = 0.26) {
  const g = new THREE.Group(); g.position.set(x, y, z); p.add(g);
  const t = CX(g, r, w, tyreM, 0, 0, 0, 24); CX(g, r * 0.62, w + 0.02, M.darkMetal(), 0, 0, 0, 16);
  CX(g, r * 0.5, w + 0.04, M.brass(), 0, 0, 0, 12); CX(g, r * 0.16, w + 0.08, M.darkMetal(), 0, 0, 0, 8);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; CX(g, 0.025, w + 0.06, M.metal(), 0, Math.cos(a) * r * 0.33, Math.sin(a) * r * 0.33, 6); }
  return g;
}
function chassis(p, len, axles, paintM) {
  // ladder frame
  for (const s of [-1, 1]) B(p, 0.12, 0.18, len, M.darkMetal(), s * 0.42, 0.42, 0);
  for (let z = -len / 2 + 0.2; z < len / 2; z += 0.6) B(p, 0.84, 0.08, 0.08, M.darkMetal(), 0, 0.42, z);
  for (const az of axles) {
    CX(p, 0.06, 1.3, M.darkMetal(), 0, 0.36, az, 8);
    for (const s of [-1, 1]) {
      wheel(p, s * 0.68, 0.36, az);
      B(p, 0.36, 0.05, 0.95, paintM, s * 0.68, 0.8, az); B(p, 0.36, 0.2, 0.05, paintM, s * 0.68, 0.7, az + 0.47); B(p, 0.36, 0.2, 0.05, paintM, s * 0.68, 0.7, az - 0.47);
      B(p, 0.3, 0.28, 0.02, L.M.black(), s * 0.68, 0.32, az - 0.5);
    }
  }
  // fuel tank + toolbox + steps
  CX(p, 0.16, 0.5, M.metal(), -0.62, 0.55, 0.2, 12); CX(p, 0.17, 0.04, M.brass(), -0.62, 0.55, 0.0, 12);
  B(p, 0.3, 0.22, 0.4, P.dark(0.2), 0.62, 0.55, 0.2);
}
function cab(p, z, paintM, { nose = false, beacon = 0xff9030 } = {}) {
  const g = new THREE.Group(); g.position.z = z; p.add(g);
  if (nose) { // bonneted cab: engine hood in front
    rbox(g, 1.3, 0.55, 0.9, 0.12, paintM, 0, 0.85, 0.75);
    for (const s of [-1, 1]) for (let i = 0; i < 5; i++) B(g, 0.02, 0.03, 0.3, M.darkMetal(), s * 0.66, 0.95, 0.5 + i * 0.12);
    B(g, 0.9, 0.36, 0.04, M.darkMetal(), 0, 0.88, 1.21); for (let i = 0; i < 5; i++) B(g, 0.86, 0.025, 0.03, M.brass(), 0, 0.74 + i * 0.07, 1.24);
    for (const s of [-1, 1]) { CZ(g, 0.09, 0.08, glow(0xfff0d0, 3), s * 0.5, 0.92, 1.22, 12); CZ(g, 0.11, 0.05, M.brass(), s * 0.5, 0.92, 1.2, 12); }
    B(g, 1.4, 0.12, 0.12, M.darkMetal(), 0, 0.6, 1.25);
  }
  const cz = nose ? -0.1 : 0.3;
  rbox(g, 1.3, 1.0, 1.0, 0.16, paintM, 0, 1.25, cz);
  B(g, 1.1, 0.42, 0.04, glassM(), 0, 1.45, cz + 0.5);
  B(g, 0.04, 0.44, 0.06, M.darkMetal(), 0, 1.45, cz + 0.51);
  for (const s of [-1, 1]) {
    B(g, 0.04, 0.36, 0.5, glassM(), s * 0.65, 1.45, cz + 0.05);
    B(g, 0.03, 0.4, 0.04, M.darkMetal(), s * 0.66, 1.3, cz - 0.25); // door seam
    B(g, 0.04, 0.05, 0.12, M.brass(), s * 0.67, 1.2, cz - 0.1);     // handle
    // mirror arm + mirror
    tube(g, [s * 0.65, 1.5, cz + 0.4], [s * 0.85, 1.55, cz + 0.45], 0.015, M.darkMetal()); B(g, 0.04, 0.22, 0.12, M.darkMetal(), s * 0.87, 1.5, cz + 0.45);
    // step
    B(g, 0.2, 0.04, 0.3, M.metal(), s * 0.58, 0.7, cz + 0.1);
  }
  if (!nose) {
    B(g, 1.1, 0.32, 0.04, M.darkMetal(), 0, 0.95, cz + 0.51); for (let i = 0; i < 4; i++) B(g, 1.06, 0.025, 0.03, M.brass(), 0, 0.84 + i * 0.07, cz + 0.53);
    for (const s of [-1, 1]) { CZ(g, 0.09, 0.08, glow(0xfff0d0, 3), s * 0.45, 0.88, cz + 0.52, 12); CZ(g, 0.11, 0.05, M.brass(), s * 0.45, 0.88, cz + 0.5, 12); lamp(g, s * 0.62, 0.78, cz + 0.51, 0xff9030, 0.04); }
    B(g, 1.4, 0.14, 0.14, M.darkMetal(), 0, 0.62, cz + 0.55); B(g, 1.0, 0.06, 0.02, M.hazard(), 0, 0.62, cz + 0.63);
  }
  // roof: sun visor, lights, beacon, horn; exhaust stack behind the cab
  B(g, 1.2, 0.04, 0.2, M.darkMetal(), 0, 1.72, cz + 0.55).rotation.x = 0.2;
  for (const x of [-0.3, -0.1, 0.1, 0.3]) lamp(g, x, 1.79, cz + 0.4, 0xffc070, 0.035);
  C(g, 0.06, 0.07, 0.1, glow(beacon, 2.6), 10, 0.45, 1.82, cz - 0.3);
  C(g, 0.05, 0.06, 1.1, M.copper(), 10, -0.58, 1.4, cz - 0.55); C(g, 0.07, 0.07, 0.05, M.darkMetal(), 10, -0.58, 1.97, cz - 0.55);
  B(g, 0.8, 0.12, 0.3, P.dark(0.2), 0, 1.81, cz - 0.15);
  return g;
}
function plate(p, z, txt) { const t = ctex('plt' + txt, 96, 32, (g, w, h) => { g.fillStyle = '#e8d8a8'; g.fillRect(0, 0, w, h); g.fillStyle = '#2a1a10'; g.font = 'bold 20px monospace'; g.fillText(txt, 8, 23); }); const m = new THREE.Mesh(new THREE.PlaneGeometry(0.34, 0.11), new THREE.MeshStandardMaterial({ map: t })); m.position.set(0, 0.6, z); m.rotation.y = Math.PI; p.add(m); }

// ---------- six kinds ----------
function dumpTruck() {
  const g = new THREE.Group(); const pm = P.ochre(0.4);
  chassis(g, 3.4, [1.0, -0.7, -1.3], pm); cab(g, 1.1, pm);
  const bed = new THREE.Group(); bed.position.set(0, 0.62, -0.75); bed.rotation.x = 0.12; g.add(bed);
  B(bed, 1.4, 0.08, 2.2, P.rustRed(0.4), 0, 0.05, 0);
  for (const s of [-1, 1]) { B(bed, 0.06, 0.7, 2.2, P.rustRed(0.4), s * 0.7, 0.4, 0); for (let k = 0; k < 5; k++) B(bed, 0.04, 0.7, 0.06, M.darkMetal(), s * 0.74, 0.4, -0.9 + k * 0.45); }
  B(bed, 1.4, 0.8, 0.06, P.rustRed(0.4), 0, 0.42, 1.1); B(bed, 1.5, 0.08, 0.5, P.rustRed(0.4), 0, 0.85, 1.3);
  B(bed, 1.4, 0.6, 0.06, P.rustRed(0.4), 0, 0.35, -1.1); B(bed, 1.45, 0.06, 0.08, M.hazard(), 0, 0.68, -1.12);
  for (let i = 0; i < 22; i++) { const r = new THREE.Mesh(new THREE.DodecahedronGeometry(rr(0.1, 0.2)), rand() < 0.15 ? glow(0xffa848, 1.1) : L.M.rock()); r.position.set(rr(-0.5, 0.5), 0.55 + rr(0, 0.25), rr(-0.9, 0.9)); bed.add(r); }
  tube(g, [0, 0.5, 0.0], [0, 0.85, -0.1], 0.06, L.mat('chromeM12', { color: 0xd0d0d0, metalness: 1, roughness: 0.2 }));
  return g;
}
function tanker() {
  const g = new THREE.Group(); const pm = P.cream(0.4);
  chassis(g, 3.6, [1.1, -0.6, -1.3], pm); cab(g, 1.2, pm, { nose: false });
  const tk = new THREE.Group(); tk.position.set(0, 1.12, -0.75); g.add(tk);
  CZ(tk, 0.58, 2.3, paint(0x8a9298, { key: 'tankM12', metal: 0.7, rough: 0.35 }), 0, 0, 0, 28);
  for (const e of [-1, 1]) S(tk, 0.58, paint(0x8a9298, { key: 'tankM12', metal: 0.7, rough: 0.35 }), 0, 0, e * 1.15, 1, 1, 0.35, 20);
  for (const z of [-0.8, 0, 0.8]) CZ(tk, 0.61, 0.08, M.brass(), 0, 0, z, 28);
  for (const z of [-0.5, 0.5]) { C(tk, 0.15, 0.15, 0.12, M.darkMetal(), 14, 0, 0.62, z); C(tk, 0.17, 0.17, 0.03, M.brass(), 14, 0, 0.69, z); }
  for (const s of [-1, 1]) B(tk, 0.03, 0.03, 2.2, M.brass(), s * 0.3, 0.6, 0);
  // ladder at the back + valves + hazard diamond
  for (let y = -0.4; y < 0.6; y += 0.15) B(tk, 0.3, 0.025, 0.025, M.metal(), 0.2, y, -1.4);
  for (const s of [-1, 1]) B(tk, 0.025, 1.0, 0.025, M.metal(), 0.2 + s * 0.15, 0.1, -1.4);
  for (const s of [-1, 1]) { CX(tk, 0.06, 0.2, M.copper(), s * 0.6, -0.45, -0.6, 8); C(tk, 0.06, 0.06, 0.06, glow(0x80d0ff, 1.4), 8, s * 0.7, -0.38, -0.6); }
  for (const s of [-1, 1]) { const d = B(tk, 0.02, 0.32, 0.32, L.mat('diamond', { color: 0xd84020, emissive: 0x401008, roughness: 0.6 }), s * 0.59, 0.05, 0.3); d.rotation.x = Math.PI / 4; }
  return g;
}
function containerTruck() {
  const g = new THREE.Group(); const pm = P.teal(0.4);
  chassis(g, 3.8, [1.2, -0.6, -1.3], pm); cab(g, 1.3, pm, { nose: true });
  B(g, 1.5, 0.1, 2.6, P.dark(0.4), 0, 0.6, -0.65);
  for (const s of [-1, 1]) for (const z of [-1.85, 0.55]) B(g, 0.1, 0.1, 0.1, M.brass(), s * 0.68, 0.7, z);
  B(g, 1.4, 1.25, 2.4, containerM(0x8e3a22, 'tr'), 0, 1.3, -0.65);
  for (const e of [-1, 1]) B(g, 1.45, 1.3, 0.06, M.darkMetal(), 0, 1.3, -0.65 + e * 1.2);
  for (const dx of [-0.3, 0.3]) B(g, 0.04, 1.2, 0.04, M.metal(), dx, 1.3, -1.9);
  return g;
}
function craneTruck() {
  const g = new THREE.Group(); const pm = L.M.yellow();
  chassis(g, 3.6, [1.1, -0.5, -1.2], pm); cab(g, 1.2, pm, { beacon: 0xff6020 });
  B(g, 1.4, 0.12, 2.4, P.dark(0.3), 0, 0.6, -0.6);
  // turntable + boom + hook
  C(g, 0.45, 0.5, 0.2, P.dark(0.3), 20, 0, 0.75, -0.9);
  rbox(g, 0.8, 0.5, 0.8, 0.08, pm, 0, 1.1, -0.9); B(g, 0.4, 0.3, 0.04, glassM(), 0.2, 1.2, -0.49);
  const boomA = [0, 1.3, -1.1], boomB = [0, 2.6, 0.9];
  const bm = L.trussBeam(Math.hypot(2.0, 1.3), 0.3, pm); bm.position.set(...boomA); bm.rotation.y = -Math.PI / 2; bm.rotation.order = 'YXZ'; bm.rotation.z = Math.atan2(1.3, 2.0); g.add(bm);
  tube(g, [0, 1.15, -0.6], [0, 2.0, 0.0], 0.06, L.mat('chromeM12', {}));
  tube(g, [0, 2.75, 0.9], [0, 1.9, 0.95], 0.012, M.darkMetal()); B(g, 0.12, 0.16, 0.1, M.hazard(), 0, 1.82, 0.95); const hk = new THREE.Mesh(new THREE.TorusGeometry(0.06, 0.015, 6, 12, 4.5), M.metal()); hk.position.set(0, 1.68, 0.95); g.add(hk);
  // outriggers
  for (const s of [-1, 1]) for (const z of [0.1, -1.6]) { B(g, 0.5, 0.1, 0.12, pm, s * 0.95, 0.5, z); B(g, 0.08, 0.45, 0.08, M.darkMetal(), s * 1.18, 0.25, z); B(g, 0.22, 0.04, 0.22, M.darkMetal(), s * 1.18, 0.02, z); }
  B(g, 1.3, 0.06, 0.06, M.hazard(), 0, 0.68, -1.82);
  return g;
}
function farmTruck() {
  const g = new THREE.Group(); const pm = P.brick(0.4);
  chassis(g, 3.4, [1.0, -0.9], pm); cab(g, 1.1, pm, { nose: true, beacon: 0xffc040 });
  // wooden slatted bed
  B(g, 1.45, 0.08, 2.1, L.M.wood(), 0, 0.62, -0.75);
  for (const s of [-1, 1]) { for (let k = 0; k < 3; k++) B(g, 0.05, 0.1, 2.1, L.M.wood(), s * 0.72, 0.8 + k * 0.18, -0.75); for (let k = 0; k < 5; k++) B(g, 0.07, 0.6, 0.07, M.darkMetal(), s * 0.74, 0.95, -1.75 + k * 0.5); }
  for (let k = 0; k < 3; k++) B(g, 1.45, 0.1, 0.05, L.M.wood(), 0, 0.8 + k * 0.18, -1.8);
  // crates of produce, sacks, a hay bale
  const fruit = [0xd84020, 0xe8a030, 0x6aa040, 0xa05030];
  for (const [x, z, c] of [[-0.35, -0.3, 0], [0.35, -0.3, 1], [-0.35, -0.9, 2]]) {
    B(g, 0.6, 0.35, 0.5, L.M.wood(), x, 0.85, z);
    for (let i = 0; i < 10; i++) S(g, 0.07, L.mat('fruit' + c, { color: fruit[c], roughness: 0.5 }), x + rr(-0.22, 0.22), 1.05, z + rr(-0.18, 0.18), 1, 1, 1, 8);
  }
  for (let i = 0; i < 2; i++) S(g, 0.22, fabricM(0xb8a070, { key: 'sack2' }), 0.3 + i * 0.05, 0.85, -1.0 - i * 0.35, 1, 0.75, 1.2, 10);
  const hay = CX(g, 0.3, 0.6, L.mat('hay', { map: L.tex.wood([1, 1]), color: 0xd8b860, roughness: 1 }), -0.3, 0.95, -1.45, 16);
  return g;
}
function iceHauler() {
  const g = new THREE.Group(); const pm = P.navy(0.4);
  chassis(g, 3.6, [1.1, -0.6, -1.3], pm); cab(g, 1.2, pm, { beacon: 0x60c0ff });
  // insulated cold box with frost, chiller unit and blue marker lights
  const box = rbox(g, 1.45, 1.35, 2.4, 0.1, paint(0xa8aeb8, { key: 'coldbox', stencil: true }), 0, 1.32, -0.7);
  for (let k = 0; k < 6; k++) B(g, 1.47, 0.04, 0.04, M.metal(), 0, 0.7 + k * 0.25, -1.9) && 0;
  for (let k = 0; k < 7; k++) for (const s of [-1, 1]) B(g, 0.02, 1.3, 0.04, M.metal(), s * 0.73, 1.32, -1.8 + k * 0.36);
  rbox(g, 1.0, 0.55, 0.3, 0.06, P.dark(0.2), 0, 1.6, 0.6);
  for (let k = 0; k < 6; k++) B(g, 0.9, 0.03, 0.02, M.metal(), 0, 1.4 + k * 0.08, 0.76);
  CZ(g, 0.18, 0.02, M.darkMetal(), 0.25, 1.6, 0.77, 16);
  for (const s of [-1, 1]) for (let k = 0; k < 4; k++) lamp(g, s * 0.74, 2.0, -1.7 + k * 0.6, 0x60c0ff, 0.035, 3);
  const frost = L.mat('frost', { color: 0xa8bcd0, roughness: 0.9, transparent: true, opacity: 0.6 });
  B(g, 1.48, 0.08, 2.42, frost, 0, 2.02, -0.7);
  for (let i = 0; i < 8; i++) { const ic = new THREE.Mesh(new THREE.ConeGeometry(0.02, rr(0.08, 0.18), 5), L.mat('icicle12', { color: 0xcfeaff, emissive: 0x3a80d0, emissiveIntensity: 0.4 })); ic.rotation.x = Math.PI; ic.position.set(rr(-0.6, 0.6), 0.6, -1.92); g.add(ic); }
  // a couple of ice blocks strapped on the rear deck
  return g;
}

const kinds = [dumpTruck, tanker, containerTruck, craneTruck, farmTruck, iceHauler];
const pos = [[-5.2, 2.6], [0, 2.6], [5.2, 2.6], [-5.2, -3.2], [0, -3.2], [5.2, -3.2]];
const floorM = paint(0x3a3634, { key: 'floor12', stencil: false, panel: 128 });
kinds.forEach((k, i) => {
  const [x, z] = pos[i];
  const pad = B(scene, 4.4, 0.12, 5.0, floorM, x, -0.06, z); pad.receiveShadow = true;
  B(scene, 4.5, 0.06, 0.08, M.hazard(), x, 0.01, z + 2.45);
  const t = k(); t.position.set(x, 0.0, z); t.rotation.y = 0.55; scene.add(shadow(t));
});
camera.position.set(-3.5, 15.5, 21);
camera.lookAt(1.0, 0.0, -0.6);
St.render();
L.done();
