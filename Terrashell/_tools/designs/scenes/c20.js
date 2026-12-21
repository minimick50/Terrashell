// C20 Tram: basic tram (home hub level 1) next to the upgraded tram (higher hub level) with better road,
// rails and overhead line, both running out through glass doors in the Terrashell wall.
import { L, THREE, M, rr, rand, pick, studio, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, glow, glassM, clearGlass, windowsM, BLUE, shadow, ctex } from './_industry.js';

L.seed(2020);
const St = studio({ exposure: 0.82, key: 2.0, size: 22, fov: 30 });
const { scene, camera } = St;

function winBand(p, w, h, n, x, y, z, ry, key) { const m = windowsM(n, 1, { key: key + n, lit: 0.95, wall: [30, 26, 22], inten: 1.4 }); const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), m); pl.position.set(x, y, z); pl.rotation.y = ry; p.add(pl); return pl; }
function bogie(p, z, w = 1.2) {
  B(p, w, 0.18, 1.1, M.darkMetal(), 0, 0.3, z);
  for (const dz of [-0.35, 0.35]) for (const s of [-1, 1]) { const wh = CX(p, 0.2, 0.1, M.black(), s * (w / 2 - 0.08), 0.22, z + dz, 14); CX(p, 0.1, 0.11, M.brass(), s * (w / 2 - 0.08), 0.22, z + dz, 8); }
  B(p, w - 0.2, 0.06, 0.06, M.copper(), 0, 0.38, z);
}
function pantograph(p, z, h = 1.1, y0 = 2.0) {
  B(p, 0.6, 0.08, 0.5, M.darkMetal(), 0, y0, z);
  tube(p, [0, y0 + 0.05, z - 0.2], [0, y0 + h * 0.55, z + 0.25], 0.025, M.darkMetal()); tube(p, [0, y0 + h * 0.55, z + 0.25], [0, y0 + h, z - 0.1], 0.02, M.darkMetal());
  B(p, 0.9, 0.04, 0.08, M.copper(), 0, y0 + h, z - 0.1);
}

// ---------- basic tram (level 1) ----------
function basicTram() {
  const g = new THREE.Group();
  const body = P.cream(0.5), lower = P.brick(0.5);
  for (const [z, nose] of [[1.6, 1], [-1.6, -1]]) {
    const car = new THREE.Group(); car.position.z = z; g.add(car);
    rbox(car, 1.4, 0.75, 3.0, 0.15, lower, 0, 0.75, 0);
    rbox(car, 1.4, 0.85, 3.0, 0.2, body, 0, 1.55, 0);
    B(car, 1.46, 0.08, 3.02, M.brass(), 0, 1.12, 0);
    rbox(car, 1.3, 0.12, 2.8, 0.05, P.dark(0.3), 0, 2.03, 0);
    for (const s of [-1, 1]) {
      winBand(car, 2.4, 0.42, 6, s * 0.711, 1.55, 0, s * Math.PI / 2, 'bt' + z + s);
      B(car, 0.02, 0.8, 0.5, M.wood(), s * 0.71, 0.95, -0.9); // door
      B(car, 0.03, 0.05, 2.6, M.darkMetal(), s * 0.72, 0.5, 0); rivets(car, [s * 0.71, 0.45, -1.3], [s * 0.71, 0.45, 1.3], 12, 0.02);
    }
    // end: windscreen, headlamp, number board
    B(car, 1.1, 0.42, 0.04, glow(0xffd8a0, 0.9), 0, 1.6, nose * 1.51);
    B(car, 0.04, 0.44, 0.06, M.darkMetal(), 0, 1.6, nose * 1.53);
    CZ(car, 0.1, 0.06, glow(0xfff0d0, 3), 0, 0.9, nose * 1.52, 12);
    B(car, 0.5, 0.15, 0.04, glow(0xffa040, 1.5), 0, 1.92, nose * 1.52);
    B(car, 1.4, 0.12, 0.14, M.darkMetal(), 0, 0.45, nose * 1.55);
    bogie(car, 0.8, 1.2); bogie(car, -0.8, 1.2);
    greebles(car, 0, 2.09, -0.5, 1.0, 1.2, 4, undefined, 0.7);
  }
  B(g, 1.0, 1.2, 0.3, L.M.black(), 0, 1.2, 0); // coupling
  pantograph(g, 1.6, 0.85, 2.09);
  return g;
}

// ---------- upgraded tram ----------
function upTram() {
  const g = new THREE.Group();
  const body = P.teal(0.6), trim = M.brass();
  const cars = [[3.4, 1], [0, 0], [-3.4, -1]];
  for (const [z, nose] of cars) {
    const car = new THREE.Group(); car.position.z = z; g.add(car);
    rbox(car, 1.6, 0.6, 3.1, 0.12, P.dark(0.4), 0, 0.72, 0);
    rbox(car, 1.6, 1.25, 3.1, 0.3, body, 0, 1.6, 0);
    // big glass sides with ribs and passengers' warm light
    for (const s of [-1, 1]) {
      winBand(car, 2.6, 0.62, 5, s * 0.811, 1.62, 0, s * Math.PI / 2, 'ut' + z + s);
      for (let k = 0; k < 6; k++) B(car, 0.04, 0.66, 0.05, trim, s * 0.82, 1.62, -1.25 + k * 0.5);
      B(car, 0.03, 0.06, 3.0, trim, s * 0.82, 2.0, 0); B(car, 0.03, 0.08, 3.0, trim, s * 0.82, 1.18, 0);
      B(car, 0.02, 0.06, 3.0, glow(BLUE, 1.8), s * 0.82, 0.95, 0);
      B(car, 0.03, 0.9, 0.7, glassM(), s * 0.8, 1.3, 0.2);  // sliding door
      B(car, 0.04, 0.92, 0.03, trim, s * 0.82, 1.3, 0.2);
    }
    // glass roof light
    B(car, 1.0, 0.08, 2.4, glow(0xffd8a0, 0.35), 0, 2.24, 0);
    for (let k = 0; k < 6; k++) B(car, 1.1, 0.1, 0.05, trim, 0, 2.27, -1.1 + k * 0.44);
    if (nose) {
      // streamlined nose: big curved windscreen
      const n = S(car, 0.8, body, 0, 1.45, nose * 1.5, 1, 0.95, 0.75, 20);
      const ws = S(car, 0.72, glassM(), 0, 1.75, nose * 1.62, 1, 0.55, 0.62, 20);
      B(car, 1.62, 0.07, 0.07, trim, 0, 1.18, nose * 1.6);
      for (const s of [-1, 1]) { CZ(car, 0.09, 0.08, glow(0xfff0d0, 3.5), s * 0.5, 1.0, nose * 1.98, 12); CZ(car, 0.12, 0.05, trim, s * 0.5, 1.0, nose * 1.95, 12); }
      B(car, 0.6, 0.14, 0.04, glow(0xffb050, 1.8), 0, 2.05, nose * 1.9).rotation.x = nose * 0.3;
      B(car, 1.4, 0.15, 0.3, M.hazard(), 0, 0.5, nose * 1.75);
    }
    bogie(car, 1.0, 1.4); bogie(car, -1.0, 1.4);
    greebles(car, 0.0, 2.25, nose ? -nose * 0.9 : 0.9, 0.6, 0.5, 4, undefined, 0.6);
  }
  // bellows between cars
  for (const z of [1.7, -1.7]) { CZ(g, 0.7, 0.4, L.M.black(), 0, 1.45, z, 16); for (const dz of [-0.12, 0, 0.12]) CZ(g, 0.74, 0.04, M.darkMetal(), 0, 1.45, z + dz, 16); }
  pantograph(g, 0, 0.75, 2.3);
  return g;
}

// ---------- ground, roads ----------
const WZ = -7.5;
const ground = B(scene, 30, 0.5, 34, P.dark(4), 0, -0.26, -6);
const paveM = L.mat('pave20', { map: L.tex.paving([6, 14]), bumpMap: L.tex.paving([6, 14]), bumpScale: 0.6, roughness: 0.9 });
const dirtM = L.mat('dirt20', { map: L.tex.dirt([2, 8]), roughness: 1 });
const railM = L.mat('rail20', { color: 0xb0aaa0, metalness: 0.9, roughness: 0.35 });
function track(x, z0, z1, rich) {
  const len = z1 - z0, zc = (z0 + z1) / 2;
  if (rich) {
    B(scene, 3.6, 0.06, len, paveM, x, 0.03, zc);
    for (const s of [-1, 1]) { B(scene, 0.25, 0.14, len, P.steel(2), x + s * 1.9, 0.07, zc); for (let z = z0 + 1; z < z1; z += 5) { const l = L.lampPost(2.4); l.position.set(x + s * 2.15, 0, z); l.rotation.y = s > 0 ? Math.PI : 0; scene.add(l); } }
    // overhead line gantries
    for (let z = z0 + 2.2; z < z1; z += 5) {
      for (const s of [-1, 1]) B(scene, 0.12, 3.4, 0.12, M.darkMetal(), x + s * 1.75, 1.7, z);
      B(scene, 3.6, 0.1, 0.1, M.darkMetal(), x, 3.35, z); lamp(scene, x + 1.75, 3.45, z, 0xff5030, 0.04);
    }
    B(scene, 0.03, 0.03, len, M.copper(), x, 3.1, zc);
  } else {
    B(scene, 2.6, 0.05, len, dirtM, x, 0.025, zc);
  }
  for (const s of [-1, 1]) B(scene, 0.07, 0.08, len, railM, x + s * 0.55, 0.09, zc);
  for (let z = z0; z < z1; z += rich ? 0.6 : 0.8) B(scene, 1.5, 0.05, 0.22, rich ? M.darkMetal() : L.M.wood(), x, 0.06, z);
}
track(-3.2, WZ + 0.4, 12, false);
track(3.4, WZ + 0.4, 12, true);

// ---------- Terrashell glass wall with tram doors ----------
{
  // the Terrashell: a big glass dome sitting on a brass base ring; its front edge is where the tracks enter
  const R = 13, CY = -4, CZc = WZ - Math.sqrt(R * R - CY * CY) + 0.3;
  const baseR = Math.sqrt(R * R - CY * CY);
  const glass = new THREE.Mesh(new THREE.SphereGeometry(R, 72, 36, 0, Math.PI * 2, 0, Math.acos(-CY / R)), L.mat('shellGlass', { color: 0xa8d0f0, transparent: true, opacity: 0.1, roughness: 0.05, metalness: 0.3, depthWrite: false, side: THREE.DoubleSide, envMapIntensity: 2 }));
  glass.position.set(0, CY, CZc); scene.add(glass);
  const ribM = M.brass();
  for (let i = 0; i < 16; i++) { 
    // torus arc starts at +x; rotate so arc runs from pole down to the base
    const arc = new THREE.Group(); arc.position.set(0, CY, CZc); arc.rotation.y = i / 16 * Math.PI * 2; scene.add(arc);
    const t = new THREE.Mesh(new THREE.TorusGeometry(R, 0.06, 6, 90, Math.acos(-CY / R)), ribM); t.rotation.z = Math.PI / 2 - Math.acos(-CY / R); arc.add(t); }
  for (const yy of [2.5, 5.5]) { const rr_ = Math.sqrt(R * R - (yy - CY) ** 2); const ring = new THREE.Mesh(new THREE.TorusGeometry(rr_, 0.05, 6, 120), ribM); ring.rotation.x = Math.PI / 2; ring.position.set(0, yy, CZc); scene.add(ring); }
  const base = new THREE.Mesh(new THREE.CylinderGeometry(baseR + 0.3, baseR + 0.45, 0.7, 96, 1, true), P.ochre(4)); base.position.set(0, 0.35, CZc); scene.add(base);
  const baseTop = new THREE.Mesh(new THREE.RingGeometry(baseR - 0.1, baseR + 0.32, 96), M.brass()); baseTop.rotation.x = -Math.PI / 2; baseTop.position.set(0, 0.71, CZc); scene.add(baseTop);
  for (let i = 0; i < 60; i++) { const a = i / 60 * Math.PI * 2; lamp(scene, Math.sin(a) * (baseR + 0.42), 0.45, CZc + Math.cos(a) * (baseR + 0.42), 0xffc070, 0.035, 2); }
  const floorIn = new THREE.Mesh(new THREE.CircleGeometry(baseR, 72), L.mat('grass20', { color: 0x4f6e2c, roughness: 1, map: L.tex.dirt([8, 8]) })); floorIn.rotation.x = -Math.PI / 2; floorIn.position.set(0, 0.04, CZc); scene.add(floorIn);
  // portals: brass arch frames with glass sliding doors
  for (const [x, open, w] of [[-3.2, 0.6, 2.4], [3.4, 1.0, 2.9]]) {
    const pg = new THREE.Group(); pg.position.set(x, 0, WZ + 0.2); scene.add(pg);
    const h = w === 2.4 ? 2.8 : 3.4;
    for (const s of [-1, 1]) { B(pg, 0.35, h, 0.7, P.ochre(0.6), s * (w / 2 + 0.17), h / 2, 0); for (let k = 0; k < 5; k++) lamp(pg, s * (w / 2 + 0.17), 0.4 + k * (h - 0.8) / 4, 0.37, 0xffc070, 0.04); }
    B(pg, w + 0.7, 0.45, 0.75, P.ochre(0.6), 0, h + 0.2, 0);
    B(pg, w * 0.6, 0.25, 0.05, glow(0x80ff9a, 1.6), 0, h + 0.2, 0.39);
    B(pg, w + 0.72, 0.12, 0.77, M.hazard(), 0, h - 0.02, 0);
    // two glass door leaves slid apart into the frame
    for (const s of [-1, 1]) {
      const leaf = new THREE.Group(); leaf.position.set(s * (w / 4 + open * w / 4), h / 2, 0.42); pg.add(leaf);
      B(leaf, w / 2, h - 0.1, 0.04, L.mat('doorGlass', { color: 0x9ed0f0, transparent: true, opacity: 0.25, roughness: 0.05, metalness: 0.3, depthWrite: false }), 0, 0, 0);
      for (const [ww, hh, xx, yy] of [[w / 2, 0.06, 0, (h - 0.1) / 2], [w / 2, 0.06, 0, -(h - 0.1) / 2], [0.06, h - 0.1, w / 4, 0], [0.06, h - 0.1, -w / 4, 0], [w / 2, 0.04, 0, 0]]) B(leaf, ww, hh, 0.06, M.brass(), xx, yy, 0);
    }
    // warm interior light spilling through the door
    const spill = B(pg, w, h, 0.02, new THREE.MeshBasicMaterial({ color: 0xffb060, transparent: true, opacity: 0.12, depthWrite: false }), 0, h / 2, -0.4);
  }
  // inside the bubble: grass and small lit houses behind the glass (life stays inside)
  for (let i = 0; i < 9; i++) { const b = L.building({ w: rr(1.4, 2.2), h: rr(1.5, 3.5), d: rr(1.4, 2), roof: pick(['pitched', 'flat']), wall: pick([[120, 90, 60], [96, 70, 50], [140, 110, 80]]) }); b.position.set(-8 + i * 2.0 + rr(-0.3, 0.3), 0.05, WZ - rr(3.5, 8.5) - Math.abs(i - 4) * 0.2); if (Math.abs(b.position.x - 3.4) < 2.2 || Math.abs(b.position.x + 3.2) < 1.8) b.position.z -= 4; scene.add(b); }
  for (let i = 0; i < 12; i++) { const t = new THREE.Group(); C(t, 0.06, 0.08, 0.6, L.M.wood(), 6, 0, 0.3, 0); S(t, 0.45, L.mat('leaf20', { color: 0x3e6a2a, roughness: 0.9 }), 0, 0.9, 0, 1, 1.2, 1, 10); t.position.set(rr(-8, 8), 0.05, WZ - rr(1.5, 3.5)); if (Math.abs(t.position.x - 3.4) < 2 || Math.abs(t.position.x + 3.2) < 1.6) continue; scene.add(shadow(t)); }
  // tracks continue inside
  for (const x of [-3.2, 3.4]) for (const s of [-1, 1]) B(scene, 0.07, 0.08, 8, railM, x + s * 0.55, 0.12, WZ - 4);
}

// ---------- trams ----------
const bt = basicTram(); bt.position.set(-3.2, 0, 1.8); scene.add(shadow(bt));
const ut = upTram(); ut.position.set(3.4, 0, 0.4); scene.add(shadow(ut));
L.pointGlow(scene, 3.4, 2, -6.5, 0xffb060, 6, 8); L.pointGlow(scene, -3.2, 2, -6.5, 0xffb060, 5, 7);

// little signs on the ground: "LV 1" / "LV 10"
function sign(x, z, text, col) {
  const t = ctex('sign' + text, 256, 96, (g2, w, h) => { g2.fillStyle = '#1a1614'; g2.fillRect(0, 0, w, h); g2.strokeStyle = '#c89838'; g2.lineWidth = 6; g2.strokeRect(4, 4, w - 8, h - 8); g2.fillStyle = col; g2.font = 'bold 42px sans-serif'; g2.textAlign = 'center'; g2.fillText(text, w / 2, 63); });
  const pl = new THREE.Mesh(new THREE.BoxGeometry(1.6, 0.6, 0.06), [M.darkMetal(), M.darkMetal(), M.darkMetal(), M.darkMetal(), new THREE.MeshStandardMaterial({ map: t, emissive: 0xffffff, emissiveMap: t, emissiveIntensity: 0.5 }), M.darkMetal()]);
  pl.position.set(x, 1.1, z); scene.add(pl); B(scene, 0.06, 0.8, 0.06, M.darkMetal(), x, 0.4, z);
}
sign(-5.6, 6.5, 'HUB LV 1', '#e8d8b8'); sign(0.4, 8.2, 'HUB LV 10', '#9fe0c0');

camera.position.set(-12, 10, 25);
camera.lookAt(0.5, 2.6, -4);
St.render();
L.done();
