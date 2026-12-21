// E12 Wormhole gate — flashy and fly-through: petalled ring, spiral vortex tunnel, lightning arcs,
// a lit approach lane of buoys, and a player ship diving in.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(1212);
const S = B.stage({ exposure: 0.85, bloom: [0.6, 0.5, 0.8], key: 1.5, warm: 0xfff0e0, fill: 0x8aa8ff, fillI: 0.6, size: 40, starN: 900 });
const { scene, camera } = S;
const ICE = B.ICE, VIO = B.VIOLET;
const brass = M.brass(), copper = M.copper();
const iron = L.mat('wIron', { map: L.tex.metal([2, 1], [60, 58, 64]), bumpMap: L.tex.metal([2, 1]), bumpScale: 0.5, roughness: 0.45, metalness: 0.8 });
const anc = B.ancientMat('worm', { glow: ICE, gi: 1.5, rep: [4, 1], tint: 0xb8c0d0 });
const G = new THREE.Group(); scene.add(G); // gate in XY plane, travel along -z into it
const R = 10;
// spiral texture
function spiralTex(key, c1, c2, arms = 5, tight = 3.2) {
  return B.ctex(512, 512, (g, w, h) => {
    const img = g.createImageData(w, h);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const dx = (x - 256) / 256, dy = (y - 256) / 256, r = Math.sqrt(dx * dx + dy * dy), a = Math.atan2(dy, dx);
      const s = 0.5 + 0.5 * Math.sin(arms * a + Math.log(r + 0.02) * tight * 3 + L.fbm(x * 0.02, y * 0.02, 3) * 3);
      const fall = Math.max(0, 1 - r) ** 0.6, core = Math.max(0, 1 - r * 3.5) ** 2;
      const k = Math.pow(s, 2.2) * fall, i = (y * w + x) * 4;
      img.data[i] = Math.min(255, c1[0] * k + c2[0] * (1 - s) * fall * 0.5 + 255 * core);
      img.data[i + 1] = Math.min(255, c1[1] * k + c2[1] * (1 - s) * fall * 0.5 + 255 * core);
      img.data[i + 2] = Math.min(255, c1[2] * k + c2[2] * (1 - s) * fall * 0.5 + 255 * core);
      img.data[i + 3] = 255;
    }
    g.putImageData(img, 0, 0);
  });
}
const addM = (t, op = 1) => new THREE.MeshBasicMaterial({ map: t, transparent: true, opacity: op, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide });
// ---------- the vortex: layered spiral discs receding into a tunnel ----------
const tA = spiralTex('a', [120, 200, 255], [150, 90, 255], 5, 3.0), tB = spiralTex('b', [200, 140, 255], [60, 140, 255], 3, 4.0);
for (let k = 0; k < 7; k++) {
  const d = new THREE.Mesh(new THREE.CircleGeometry(R * (1 - k * 0.1), 64), addM(k % 2 ? tB : tA, 0.75 - k * 0.07));
  d.position.z = -k * 2.2; d.rotation.z = k * 0.7; G.add(d);
}
// tunnel funnel walls
{ const tt = tA.clone(); tt.needsUpdate = true; tt.repeat.set(3, 1);
  const f = new THREE.Mesh(new THREE.CylinderGeometry(R * 0.98, R * 0.25, 18, 48, 1, true), addM(tt, 0.35)); f.rotation.x = Math.PI / 2; f.position.z = -9; G.add(f); }
{ const h = B.halo(0xeaf4ff, 9, 0.9); h.position.z = -10; G.add(h); }
L.pointGlow(scene, 0, 0, 6, 0x9fb8ff, 60, 40);
// ---------- the ring ----------
G.add(B.ring(R + 0.8, 1.2, anc, 128, 16));
G.add(B.ring(R + 0.8, 1.25, iron, 128, 16, Math.PI * 2)); G.children.at(-1).scale.set(1, 1, 0.3);
G.add(B.ring(R - 0.3, 0.25, brass, 128, 8)); G.add(B.ring(R + 2.1, 0.2, brass, 128, 8));
for (let i = 0; i < 48; i++) { const a = i / 48 * Math.PI * 2; G.add(B.mesh(new THREE.SphereGeometry(0.12, 6, 4), i % 4 ? brass : B.glowMat(ICE, 3), Math.cos(a) * (R - 0.3), Math.sin(a) * (R - 0.3), 0.3)); }
// petal fins radiating out like a flower / sun-burst, each with a light vein
for (let i = 0; i < 12; i++) {
  const a = i / 12 * Math.PI * 2;
  const L_ = i % 2 ? 5 : 8;
  const sh = new THREE.Shape(); sh.moveTo(0, -1.2); sh.quadraticCurveTo(L_ * 0.5, -1.6, L_, 0); sh.quadraticCurveTo(L_ * 0.5, 1.0, 0, 1.2); sh.closePath();
  const p = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.5, bevelEnabled: true, bevelSize: 0.12, bevelThickness: 0.12, bevelSegments: 2 }), i % 2 ? copper : iron);
  const h = new THREE.Group(); h.add(p); p.position.z = -0.25;
  h.add(box(L_ * 0.8, 0.12, 0.1, B.glowMat(i % 2 ? VIO : ICE, 3), L_ * 0.45, 0, 0.45));
  h.add(B.mesh(new THREE.OctahedronGeometry(0.35), B.glowMat(i % 2 ? VIO : ICE, 4), L_ + 0.4, 0, 0));
  h.position.set(Math.cos(a) * (R + 1.8), Math.sin(a) * (R + 1.8), 0); h.rotation.z = a; h.rotation.y = -0.25; G.add(h);
}
// counter-rotating crystal shard ring just inside the opening
const crys = new THREE.MeshStandardMaterial({ color: 0xdff2ff, emissive: 0x6ab0ff, emissiveIntensity: 1.2, roughness: 0.05, transparent: true, opacity: 0.85 });
for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2 + 0.06; const c = new THREE.Mesh(new THREE.OctahedronGeometry(0.4, 0), crys); c.scale.set(0.5, 1.8, 0.5); c.position.set(Math.cos(a) * (R - 1.3), Math.sin(a) * (R - 1.3), 1.0); c.rotation.z = a + Math.PI / 2 + 0.5; G.add(c); }
// lightning arcs jumping across the mouth
function bolt(a0, a1, col) {
  const p0 = new THREE.Vector3(Math.cos(a0) * (R - 0.5), Math.sin(a0) * (R - 0.5), 0.6), p1 = new THREE.Vector3(Math.cos(a1) * (R - 0.5), Math.sin(a1) * (R - 0.5), 0.6);
  const pts = [p0]; for (let k = 1; k < 10; k++) { const p = p0.clone().lerp(p1, k / 10); p.multiplyScalar(0.8 + 0.2 * Math.cos(k / 10 * Math.PI)); p.add(new THREE.Vector3(rr(-0.6, 0.6), rr(-0.6, 0.6), rr(0, 1.2))); pts.push(p); } pts.push(p1);
  G.add(B.tube(pts, 0.06, B.basicGlow(0xffffff, 0.9), 60, 4)); G.add(B.tube(pts, 0.2, B.basicGlow(col, 0.35), 60, 6));
}
bolt(0.4, 2.0, ICE); bolt(3.5, 5.0, VIO); bolt(2.4, 3.3, ICE);
// streaks spiralling in
for (let i = 0; i < 18; i++) { const a = rand() * Math.PI * 2, r = rr(R * 0.6, R * 1.2); const p = new THREE.Vector3(Math.cos(a) * r, Math.sin(a) * r, rr(2, 10)); const q = new THREE.Vector3(Math.cos(a + 0.5) * r * 0.55, Math.sin(a + 0.5) * r * 0.55, p.z - 4); G.add(L.beamBetween(p, q, 0.04, B.basicGlow(i % 2 ? ICE : VIO, 0.3))); }
// support: four anchor pods with thrusters holding station
for (const a of [Math.PI / 4, 3 * Math.PI / 4, 5 * Math.PI / 4, 7 * Math.PI / 4]) {
  const x = Math.cos(a) * (R + 3.6), y = Math.sin(a) * (R + 3.6);
  const pod = B.lathe([[0, -1.4], [0.9, -1.1], [1.1, 0], [0.8, 1.2], [0, 1.5]], iron, 16); pod.position.set(x, y, -1.5); pod.rotation.x = Math.PI / 2; G.add(pod);
  G.add(B.ring(1.15, 0.12, brass, 24, 6)); G.children.at(-1).position.set(x, y, -1.5);
  G.add(B.mesh(new THREE.SphereGeometry(0.35, 8, 6), B.glowMat(ICE, 3), x, y, -3.0));
}
// ---------- approach lane: two rows of buoys leading into the gate ----------
for (let k = 1; k <= 7; k++) for (const s of [-1, 1]) {
  const z = 6 + k * 6, x = s * (5 + k * 0.6), y = -6 - k * 0.3;
  G.add(cyl(0.25, 0.4, 1.2, iron, 8, x, y, z)); G.add(B.ring(0.5, 0.08, brass, 16, 4)); G.children.at(-1).rotation.x = Math.PI / 2; G.children.at(-1).position.set(x, y + 0.2, z);
  G.add(B.mesh(new THREE.SphereGeometry(0.25, 8, 6), B.glowMat(k % 2 ? ICE : VIO, 4), x, y + 0.85, z));
  const h = B.halo(k % 2 ? ICE : VIO, 1.6, 0.7); h.position.set(x, y + 0.85, z); G.add(h);
}
// ---------- a player ship diving in, trail behind it ----------
{
  const ship = B.playerShip(1.6); ship.position.set(2, -1.5, 13); ship.rotation.set(0.06, Math.PI, -0.3); G.add(ship);
  for (let k = 0; k < 3; k++) G.add(L.beamBetween(new THREE.Vector3(2 + (k - 1) * 0.6, -1.4, 15), new THREE.Vector3(2.5 + (k - 1) * 0.8, -0.8, 34), 0.08 - k * 0.01, B.basicGlow(0x8fc8e8, 0.55)));
}
L.shadowAll(G);
G.traverse(o => { if (o.material && o.material.blending === THREE.AdditiveBlending) { o.castShadow = false; o.receiveShadow = false; } });
G.rotation.y = 0.35;
camera.position.set(-42, 20, 78); camera.lookAt(5, -3, 9);
S.render();
L.done();
