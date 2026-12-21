// B20 Dominion Spire — enemy city disc. Black and red, scary. Several distinct Dominion building types.
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand, pick } = L;

L.seed(2020);
const S = B.stage({ exposure: 0.85, bloom: [0.55, 0.45, 0.8], key: 1.25, warm: 0xffd8c8, fill: 0x8890c0, fillI: 0.4, size: 34, amb: 0.12, starN: 300 });
const { scene, camera } = S;
{ const k = new THREE.DirectionalLight(0xffa080, 1.3); k.position.set(-30, 28, 45); scene.add(k);
  const rim = new THREE.DirectionalLight(0xff5a44, 2.0); rim.position.set(10, 22, -45); scene.add(rim);
  const rim2 = new THREE.DirectionalLight(0xff7050, 1.0); rim2.position.set(45, 15, 5); scene.add(rim2);
  scene.add(new THREE.HemisphereLight(0xffb0a0, 0x401010, 0.2)); }
const bLight = (x, y, z, i = 14, d = 9) => L.pointGlow(scene, x, y, z, 0xff8060, i, d);

const R = 24;
const RED = 0xff5a44;
const armour = B.domMat('arm', { rep: [2, 2] });
const armourS = B.domMat('arms', { rep: [1, 1], slits: 0.25 });
const black = L.mat('domBlack', { map: L.tex.metal([2, 2], [34, 30, 32]), roughness: 0.45, metalness: 0.7 });
const steel = L.mat('domSteel', { map: L.tex.metal([1, 1], [70, 64, 64]), roughness: 0.4, metalness: 0.8 });
const redGlow = B.glowMat(RED, 1.6);
const redHot = B.glowMat(0xff7a40, 4);
const bannerM = L.mat('banner', { map: B.ctex(64, 256, (g, w, h) => {
  g.fillStyle = '#7a0e0a'; g.fillRect(0, 0, w, h);
  g.fillStyle = '#3a0604'; for (let y = 0; y < h; y += 6) g.fillRect(0, y, w, 1);
  g.fillStyle = '#111'; g.fillRect(6, 0, 4, h); g.fillRect(w - 10, 0, 4, h);
  // Dominion emblem: spiked crown over eye
  g.fillStyle = '#0c0c0c'; g.beginPath(); g.moveTo(14, 70); for (let i = 0; i <= 4; i++) { g.lineTo(14 + i * 9, i % 2 ? 50 : 36); } g.lineTo(50, 70); g.fill();
  g.beginPath(); g.ellipse(32, 96, 16, 9, 0, 0, 7); g.fill(); g.fillStyle = '#ff5a44'; g.beginPath(); g.arc(32, 96, 5, 0, 7); g.fill();
  g.fillStyle = '#0c0c0c'; g.beginPath(); g.moveTo(10, h); g.lineTo(32, h - 30); g.lineTo(54, h); g.fill();
}), roughness: 0.9, side: THREE.DoubleSide });

// ---------- disc: black armoured plate with red-lit rim ----------
const disc = L.cityDisc(R, { top: 'paving' });
const deck = B.domMat('deck', { rep: [10, 10], slits: 0.05, gi: 1.5 });
disc.children[0].material = [black, deck, M.darkMetal()];
disc.children[1].material = steel; // the old brass trim
{
  const fm = B.domFacade(Math.round(R * 9), 2, 'rim', 0.55);
  const rimM = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 2.2, roughness: 0.7 });
  disc.children[2].material = rimM;
  disc.children[5].material = redGlow;
}
scene.add(disc);
// spiked perimeter wall with gun nests
{
  const wallR = R - 0.6;
  const n = 64;
  for (let i = 0; i < n; i++) {
    const a = i / n * Math.PI * 2;
    if (Math.abs(a - 1.45) < 0.12) continue; // main gate gap toward camera
    const w = box(2 * Math.PI * wallR / n + 0.05, 1.4, 0.6, armourS, Math.cos(a) * wallR, 0.7, Math.sin(a) * wallR); w.rotation.y = -a + Math.PI / 2; scene.add(w);
    const sp = cyl(0, 0.16, 1.2, black, 4, Math.cos(a) * (wallR + 0.1), 1.9, Math.sin(a) * (wallR + 0.1)); scene.add(sp);
    if (i % 2) { const s2 = cyl(0, 0.1, 0.8, steel, 4, Math.cos(a) * (wallR + 0.35), 1.3, Math.sin(a) * (wallR + 0.35)); s2.rotation.z = 0.5 * Math.cos(a); s2.rotation.x = -0.5 * Math.sin(a); scene.add(s2); }
    if (i % 8 === 0) { // wall gun nest
      const g = new THREE.Group(); g.position.set(Math.cos(a) * wallR, 1.4, Math.sin(a) * wallR); g.rotation.y = -a; scene.add(g);
      g.add(cyl(0.7, 0.85, 0.7, armour, 8, 0, 0.35, 0)); g.add(cyl(0.55, 0.7, 0.3, black, 8, 0, 0.85, 0));
      for (const z of [-0.16, 0.16]) { const b = cyl(0.07, 0.09, 1.5, steel, 8, 0.85, 0.85, z); b.rotation.z = Math.PI / 2 - 0.25; g.add(b); }
      g.add(box(0.05, 0.12, 0.4, redGlow, 0.56, 0.6, 0));
    }
  }
  // gatehouse at the gap
  const a = 1.45, g = new THREE.Group(); g.position.set(Math.cos(a) * wallR, 0, Math.sin(a) * wallR); g.rotation.y = -a + Math.PI / 2; scene.add(g);
  for (const x of [-1.9, 1.9]) {
    g.add(box(1.4, 4.2, 1.4, armour, x, 2.1, 0)); g.add(cyl(0, 0.75, 1.6, black, 4, x, 5.0, 0)).children.at(-1).rotation.y = Math.PI / 4;
    g.add(box(0.06, 2.4, 0.3, redGlow, x, 2.4, 0.72));
  }
  g.add(box(5.2, 1.0, 1.2, armour, 0, 3.7, 0));
  for (let i = 0; i < 7; i++) g.add(box(0.12, 1.4, 0.12, steel, -1.05 + i * 0.35, 2.4, 0.1)); // portcullis
  g.add(box(2.4, 0.15, 0.2, redGlow, 0, 3.15, 0.55));
  const bn = new THREE.Mesh(new THREE.PlaneGeometry(1.0, 2.6), bannerM); bn.position.set(0, 2.3, 0.64); g.add(bn);
  L.shadowAll(g);
}
// military ring road (dark) with red guide lights
{
  const rd = L.ringRoad(19.6, 2.2, 0.03); rd.material.color.set(0x5a4a4a); scene.add(rd);
  for (let i = 0; i < 48; i++) { const a = i / 48 * Math.PI * 2; scene.add(box(0.12, 0.06, 0.12, redGlow, Math.cos(a) * 18.35, 0.05, Math.sin(a) * 18.35)); }
}

// ---------- building types ----------
function facadeBlock(w, h, d, key, lit = 0.6) {
  const fw = B.domFacade(Math.max(1, Math.round(w / 0.8)), Math.max(1, Math.round(h / 1.0)), key + 'w', lit);
  const fd = B.domFacade(Math.max(1, Math.round(d / 0.8)), Math.max(1, Math.round(h / 1.0)), key + 'd', lit);
  const mW = new THREE.MeshStandardMaterial({ map: fw.map, emissiveMap: fw.emissiveMap, emissive: 0xffffff, emissiveIntensity: 2.0, roughness: 0.6, metalness: 0.4 });
  const mD = new THREE.MeshStandardMaterial({ map: fd.map, emissiveMap: fd.emissiveMap, emissive: 0xffffff, emissiveIntensity: 2.0, roughness: 0.6, metalness: 0.4 });
  return new THREE.Mesh(new THREE.BoxGeometry(w, h, d), [mD, mD, black, black, mW, mW]);
}
function spikes(g, w, d, y, n = 6, hgt = 0.9) {
  for (let i = 0; i < n; i++) {
    const t = (i + 0.5) / n;
    for (const s of [-1, 1]) { g.add(cyl(0, 0.1, hgt, black, 4, -w / 2 + t * w, y + hgt / 2, s * d / 2)); }
  }
}
// 1. BARRACKS: long low hall, sloped armour roof, buttresses, red strip lights
function barracks(x, z, ry, len = 6) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  const b = facadeBlock(len, 1.8, 2.4, 'bar' + x, 0.75); b.position.y = 0.9; g.add(b);
  const roof = new THREE.Mesh(new THREE.CylinderGeometry(0.01, 1.7, 1.1, 4, 1), armour); roof.rotation.y = Math.PI / 4; roof.scale.set(len / 2.4 * 0.98, 1, 0.98); roof.position.y = 2.35; g.add(roof);
  for (let i = 0; i <= 4; i++) { const xx = -len / 2 + i * len / 4; for (const s of [-1, 1]) { const bt = box(0.3, 1.9, 0.5, black, xx, 0.95, s * 1.35); g.add(bt); g.add(cyl(0, 0.08, 0.6, steel, 4, xx, 2.1, s * 1.35)); } }
  g.add(box(len - 0.4, 0.06, 0.06, redGlow, 0, 1.95, 1.22)); g.add(box(len - 0.4, 0.06, 0.06, redGlow, 0, 1.95, -1.22));
  g.add(box(0.9, 1.1, 0.1, steel, 0, 0.55, 1.23)); g.add(box(0.5, 0.08, 0.05, redGlow, 0, 1.2, 1.3));
  for (let i = 0; i < 3; i++) g.add(cyl(0.15, 0.2, 0.7, black, 8, -len / 3 + i * len / 3, 2.6, 0));
  g.add(box(len * 0.98, 0.07, 0.07, redGlow, 0, 2.9, 0)); for (const s_ of [-1, 1]) g.add(box(len - 0.2, 0.06, 0.06, redGlow, 0, 1.82, s_ * 1.3));
  g.add(box(0.7, 0.9, 0.05, redHot, 0, 0.5, 1.26));
  bLight(x + Math.sin(ry) * 3, 3.5, z + Math.cos(ry) * 3);
  return L.shadowAll(g);
}
// 2. FLAK TOWER: round armoured tower with twin-barrel turret on top
function flakTower(x, z, h = 5, rot = 0) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  g.add(cyl(1.3, 1.6, 0.6, black, 10, 0, 0.3, 0));
  const fm = B.domFacade(8, Math.round(h), 'flak' + x, 0.4);
  const tm = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 2, roughness: 0.6, metalness: 0.4 });
  g.add(cyl(1.0, 1.25, h, tm, 10, 0, 0.6 + h / 2, 0));
  for (let i = 0; i < 5; i++) { const a = i / 5 * Math.PI * 2; g.add(box(0.25, h, 0.3, armour, Math.cos(a) * 1.15, 0.6 + h / 2, Math.sin(a) * 1.15)).children.at(-1).rotation.y = -a; }
  g.add(cyl(1.45, 1.1, 0.5, armour, 10, 0, h + 0.85, 0));
  const t = new THREE.Group(); t.position.y = h + 1.1; t.rotation.y = rot; g.add(t);
  t.add(cyl(0.85, 0.95, 0.6, armour, 8, 0, 0.3, 0));
  t.add(box(1.0, 0.55, 1.0, black, 0, 0.7, 0));
  for (const zz of [-0.22, 0.22]) { const br = cyl(0.08, 0.11, 2.4, steel, 8, 1.2, 1.1, zz); br.rotation.z = Math.PI / 2 - 0.55; t.add(br); t.add(cyl(0.13, 0.13, 0.25, black, 8, 2.15, 1.75, zz)).children.at(-1).rotation.z = Math.PI / 2 - 0.55; }
  t.add(box(0.06, 0.18, 0.6, redGlow, 0.52, 0.75, 0));
  g.add(cyl(1.47, 1.47, 0.08, redGlow, 10, 0, h + 1.05, 0)); g.add(cyl(1.27, 1.27, 0.08, redGlow, 10, 0, 0.62, 0)); g.add(box(0.5, 0.8, 0.05, redHot, 0, 1.0, 1.24));
  bLight(x + 1.5, h + 2.5, z + 2.5, 12, 8);
  g.add(cyl(0.02, 0.02, 1.2, steel, 4, -0.6, h + 1.8, -0.4)); g.add(cyl(0.07, 0.07, 0.07, redGlow, 6, -0.6, h + 2.45, -0.4));
  return L.shadowAll(g);
}
// 3. FORGE / FOUNDRY: squat block with smokestacks, red-hot vents and a molten trough
function forge(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  const b = facadeBlock(4.2, 2.6, 3.4, 'forge' + x, 0.5); b.position.y = 1.3; g.add(b);
  g.add(box(4.4, 0.3, 3.6, armour, 0, 2.75, 0));
  for (const s_ of [-1, 1]) { g.add(box(4.45, 0.07, 0.07, redGlow, 0, 2.92, s_ * 1.82)); g.add(box(0.07, 0.07, 3.65, redGlow, s_ * 2.22, 2.92, 0)); }
  for (const [sx, sz, hh] of [[-1.3, -0.8, 5.5], [-0.2, -0.9, 6.5], [1.0, -0.8, 5]]) {
    g.add(cyl(0.32, 0.42, hh, armour, 10, sx, hh / 2 + 0.2, sz));
    for (let yy = 3.2; yy < hh; yy += 1.1) g.add(cyl(0.45, 0.45, 0.12, steel, 10, sx, yy, sz));
    g.add(cyl(0.34, 0.34, 0.1, redHot, 10, sx, hh + 0.2, sz));
    scene.add(L.smokePuffs(x + sx * Math.cos(ry), hh + 0.5, z - sx * Math.sin(ry), 6, 0.9));
  }
  // red-hot vents and molten pour at the front
  for (let i = 0; i < 4; i++) g.add(box(0.6, 0.12, 0.05, redHot, -1.5 + i, 0.6, 1.73));
  g.add(box(1.6, 1.4, 0.4, black, 1.1, 0.7, 1.9)); g.add(box(1.2, 0.9, 0.05, redHot, 1.1, 0.75, 2.11));
  g.add(box(0.5, 0.12, 2.2, steel, 1.1, 0.2, 3.1)); g.add(box(0.36, 0.06, 2.1, redHot, 1.1, 0.27, 3.1));
  // pipes
  g.add(L.beamBetween(new THREE.Vector3(2.1, 2.0, 0.6), new THREE.Vector3(3.2, 2.0, 0.6), 0.25, steel));
  g.add(L.beamBetween(new THREE.Vector3(3.2, 2.0, 0.6), new THREE.Vector3(3.2, 0, 0.6), 0.25, steel));
  L.pointGlow(scene, x + 1.1, 1.0, z + 2.5, 0xff5030, 10, 7);
  return L.shadowAll(g);
}
// 4. HANGAR: armoured arch with a Dominion fighter parked on the apron
function hangar(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  const arch = new THREE.Mesh(new THREE.CylinderGeometry(2.4, 2.4, 5, 16, 1, true, 0, Math.PI), armour); arch.rotation.z = Math.PI / 2; arch.rotation.y = Math.PI / 2; arch.position.y = 0; g.add(arch);
  arch.material = armour; arch.material.side = THREE.DoubleSide;
  for (let i = 0; i <= 5; i++) { const rib = B.ring(2.45, 0.1, steel, 24, 6, Math.PI); rib.position.z = -2.5 + i; g.add(rib); }
  const back = new THREE.Mesh(new THREE.CircleGeometry(2.4, 16, 0, Math.PI), black); back.position.z = -2.5; g.add(back);
  g.add(B.ring(2.45, 0.07, redGlow, 24, 4, Math.PI)); g.children.at(-1).position.z = 2.5;
  const inner = new THREE.Mesh(new THREE.CircleGeometry(2.3, 16, 0, Math.PI), B.glowMat(0xff6040, 0.9)); inner.position.z = -2.45; g.add(inner);
  bLight(x + Math.sin(ry) * 5, 3, z + Math.cos(ry) * 5, 18, 10);
  g.add(box(4.8, 0.08, 3.2, B.domMat('apron', { rep: [2, 1], slits: 0.0 }), 0, 0.04, 4.0));
  for (const s of [-1, 1]) for (let i = 0; i < 4; i++) g.add(box(0.1, 0.05, 0.1, redGlow, s * 2.2, 0.08, 2.8 + i * 0.8));
  // fighter: dagger hull, swept wings, red canopy
  const f = new THREE.Group(); f.position.set(0, 0.5, 3.8); f.rotation.y = 0.15; g.add(f);
  const hull = B.lathe([[0, -1.6], [0.32, -1.2], [0.38, 0], [0.22, 1.2], [0, 1.8]], armour, 6); hull.rotation.x = Math.PI / 2; f.add(hull);
  for (const s of [-1, 1]) { const wg = box(1.6, 0.06, 0.9, armour, s * 0.9, 0, -0.6); wg.rotation.y = s * 0.45; f.add(wg); f.add(cyl(0, 0.06, 1.2, steel, 4, s * 1.6, 0, -0.2)).children.at(-1).rotation.x = Math.PI / 2; f.add(box(0.06, 0.6, 0.6, black, s * 1.5, 0.25, -0.9)); }
  f.add(B.mesh(new THREE.SphereGeometry(0.2, 10, 8), redGlow, 0, 0.25, 0.4));
  f.add(B.mesh(new THREE.SphereGeometry(0.16, 8, 6), redHot, 0, 0, -1.6));
  for (const s of [-1, 1]) { const m = L.mech({ tint: 0x2a2626 }); m.position.set(s * 1.8, 0, 5.0); m.rotation.y = -s * 0.6; g.add(m); m.traverse(o => { if (o.isMesh && o.material.emissive && o.material.emissive.getHex() === 0xffc880) o.material = redGlow; }); }
  return L.shadowAll(g);
}
// 5. PYLON: tall spike obelisk with crackling red coil, linked by energy lines
const pylonTops = [];
function pylon(x, z, h = 8) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  g.add(cyl(0.9, 1.1, 0.5, armour, 6, 0, 0.25, 0));
  g.add(cyl(0.15, 0.55, h, black, 6, 0, h / 2 + 0.5, 0));
  for (let y = 1.2; y < h - 1; y += 0.7) g.add(cyl(0.5 - y / h * 0.35, 0.55 - y / h * 0.35, 0.15, redGlow, 6, 0, y, 0));
  for (let i = 0; i < 3; i++) { const a = i / 3 * Math.PI * 2; const fin = box(0.08, h * 0.55, 0.7, armour, Math.cos(a) * 0.55, h * 0.3 + 0.5, Math.sin(a) * 0.55); fin.rotation.y = -a; g.add(fin); }
  const tip = new THREE.Vector3(x, h + 0.7, z);
  g.add(B.mesh(new THREE.OctahedronGeometry(0.35), redHot, 0, h + 0.7, 0));
  const hl = B.halo(RED, 2.6, 0.8); hl.position.set(0, h + 0.7, 0); g.add(hl);
  pylonTops.push(tip); bLight(x + 1.5, 2.5, z + 1.5, 8, 6);
  L.shadowAll(g);
}
// 6. COMMS / SURVEILLANCE: lattice mast with a big red-eyed dish
function commsTower(x, z, ry) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  g.add(box(2.4, 1.2, 2.4, armour, 0, 0.6, 0));
  for (const s_ of [-1, 1]) { g.add(box(2.45, 0.07, 0.07, redGlow, 0, 1.22, s_ * 1.22)); g.add(box(0.07, 0.07, 2.45, redGlow, s_ * 1.22, 1.22, 0)); }
  g.add(box(0.6, 0.8, 0.05, redHot, 0, 0.45, 1.23));
  bLight(x + 1, 8.5, z + 3, 14, 8);
  const tc = L.trussColumn(1.0, 5.5, steel, 0.9); tc.position.y = 1.2; g.add(tc);
  const dish = new THREE.Mesh(new THREE.SphereGeometry(1.5, 20, 8, 0, Math.PI * 2, 0, 1.0), black); dish.material.side = THREE.DoubleSide; dish.rotation.x = -Math.PI / 2 - 0.5; dish.position.set(0, 7.2, 0.4); g.add(dish);
  g.add(cyl(0.04, 0.04, 1.4, steel, 4, 0, 7.6, 1.1)).children.at(-1).rotation.x = 1.1;
  g.add(B.mesh(new THREE.SphereGeometry(0.16, 10, 8), redHot, 0, 7.9, 1.65));
  g.add(cyl(0.05, 0.05, 2.0, steel, 4, 0.4, 8.1, -0.3)); g.add(cyl(0.08, 0.08, 0.08, redGlow, 6, 0.4, 9.1, -0.3));
  return L.shadowAll(g);
}
// 7. TROOP SILO / bunker: low dome with firing slits
function bunker(x, z, r = 1.6) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  bLight(x, r + 2, z + 2, 8, 6); g.add(box(0.6, 0.5, 0.1, redHot, 0, 0.25, r * 0.98));
  const d = new THREE.Mesh(new THREE.SphereGeometry(r, 12, 6, 0, Math.PI * 2, 0, Math.PI / 2), armour); g.add(d);
  g.add(B.ring(r * 0.92, 0.05, redGlow, 40, 4)).children.at(-1).rotation.x = Math.PI / 2; g.children.at(-1).position.y = r * 0.35;
  g.add(cyl(r * 0.35, r * 0.4, 0.4, black, 8, 0, r, 0)); g.add(cyl(0.05, 0.08, 1.2, steel, 6, 0.4, r + 0.3, 0)).children.at(-1).rotation.z = -1.1;
  return L.shadowAll(g);
}

// ---------- the Spire (center) ----------
{
  const g = new THREE.Group(); scene.add(g);
  // stepped plinth
  const tiers = [[9.0, 1.0], [7.2, 1.0], [5.6, 1.2]];
  let y = 0;
  for (const [r, h] of tiers) {
    g.add(cyl(r - 0.2, r, h, armour, 8, 0, y + h / 2, 0)).children.at(-1).rotation.y = Math.PI / 8;
    g.add(cyl(r + 0.05, r + 0.05, 0.12, redGlow, 8, 0, y + h - 0.1, 0)).children.at(-1).rotation.y = Math.PI / 8;
    y += h;
  }
  // ramp of steps up the front
  for (let i = 0; i < 9; i++) g.add(box(2.4, 0.36, 0.5, black, 0, i * 0.36 + 0.18, 9.2 - i * 0.45));
  // main shaft: octagonal, facade with slits, buttress fins that flare like claws
  const shaftH = 17;
  const fm = B.domFacade(14, 22, 'spire', 0.55);
  const sm = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 2.2, roughness: 0.55, metalness: 0.5 });
  const shaft = cyl(1.6, 3.6, shaftH, sm, 8, 0, y + shaftH / 2, 0); shaft.rotation.y = Math.PI / 8; g.add(shaft);
  for (let i = 0; i < 8; i++) {
    const a = i / 8 * Math.PI * 2;
    // buttress as a tapered claw
    const pts = [[Math.cos(a) * 6.4, y, Math.sin(a) * 6.4], [Math.cos(a) * 4.8, y + 4, Math.sin(a) * 4.8], [Math.cos(a) * 3.5, y + 8, Math.sin(a) * 3.5], [Math.cos(a) * 2.5, y + 13, Math.sin(a) * 2.5], [Math.cos(a) * 2.3, y + 16, Math.sin(a) * 2.3]];
    g.add(B.taperTube(pts, 0.6, 0.12, armour, 30, 6));
    g.add(B.taperTube(pts.map(p => [p[0] * 1.02, p[1] + 0.2, p[2] * 1.02]), 0.13, 0.04, redGlow, 30, 5));
    // spikes along buttress
    for (let k = 1; k < 4; k++) { const p = pts[k]; const sp = cyl(0, 0.14, 1.4, steel, 4, p[0] * 1.08, p[1], p[2] * 1.08); sp.rotation.z = -Math.cos(a) * 1.2; sp.rotation.x = Math.sin(a) * 1.2; g.add(sp); }
  }
  // ring galleries with spikes
  for (const [yy, r] of [[y + 5.5, 3.3], [y + 11, 2.5]]) {
    g.add(cyl(r + 0.9, r + 0.5, 0.5, armour, 8, 0, yy, 0)).children.at(-1).rotation.y = Math.PI / 8;
    g.add(cyl(r + 0.92, r + 0.92, 0.08, redGlow, 8, 0, yy - 0.2, 0)).children.at(-1).rotation.y = Math.PI / 8;
    for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; g.add(cyl(0, 0.1, 0.9, black, 4, Math.cos(a) * (r + 0.8), yy + 0.6, Math.sin(a) * (r + 0.8))); }
  }
  // the crown: claw spikes cradling a burning red eye
  const top = y + shaftH;
  g.add(cyl(2.4, 1.6, 1.2, armour, 8, 0, top + 0.6, 0));
  for (let i = 0; i < 6; i++) {
    const a = i / 6 * Math.PI * 2;
    g.add(B.taperTube([[Math.cos(a) * 2.0, top + 1, Math.sin(a) * 2.0], [Math.cos(a) * 2.9, top + 3, Math.sin(a) * 2.9], [Math.cos(a) * 2.2, top + 5.5, Math.sin(a) * 2.2], [Math.cos(a) * 0.9, top + 7.2, Math.sin(a) * 0.9]], 0.4, 0.03, black, 24, 6));
  }
  g.add(B.mesh(new THREE.SphereGeometry(1.1, 24, 16), B.glowMat(0xff4a30, 5), 0, top + 3.0, 0));
  g.add(B.mesh(new THREE.SphereGeometry(0.45, 16, 10), B.glowMat(0x200404, 0.2), 0, top + 3.0, 1.0));
  const eh = B.halo(RED, 6, 0.7); eh.position.set(0, top + 3, 0); g.add(eh);
  g.add(cyl(0.05, 0.2, 6, black, 6, 0, top + 9.5, 0));
  L.pointGlow(scene, 0, top + 3, 2, 0xff4030, 18, 16);
  // vertical red lightning strips on the shaft
  for (let i = 0; i < 4; i++) { const a = (i + 0.5) / 4 * Math.PI * 2; const st = box(0.12, shaftH * 0.9, 0.12, redGlow, Math.cos(a) * 2.45, y + shaftH * 0.45, Math.sin(a) * 2.45); st.rotation.z = Math.cos(a) * 0.09; st.rotation.x = -Math.sin(a) * 0.09; g.add(st); }
  // hanging banners on the plinth
  for (const a of [Math.PI / 2 - 0.5, Math.PI / 2 + 0.5, Math.PI / 2 + 1.6, Math.PI / 2 - 1.6]) {
    const bn = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 3.0), bannerM); bn.position.set(Math.cos(a) * 5.75, y - 1.6, Math.sin(a) * 5.75); bn.rotation.y = -a + Math.PI / 2; g.add(bn);
  }
  // great door
  g.add(box(1.6, 2.6, 0.3, steel, 0, y + 1.3, 3.5)); g.add(box(1.2, 2.2, 0.05, redHot, 0, y + 1.2, 3.66));
  L.pointGlow(scene, 0, y + 1.5, 5.0, 0xff4020, 8, 6);
  L.shadowAll(g);
}

// ---------- place the districts ----------
barracks(-12.5, 4.5, 0.4); barracks(-10.8, 9.5, 0.75, 5); barracks(11.5, 9.0, -0.75, 5.5);
flakTower(-6.5, 14.0, 4.5, 1.0); flakTower(9.5, 13.5, 5, 2.0); flakTower(16.5, -2.5, 5.5, -0.6); flakTower(-16.5, -4, 5, 2.6);
forge(12.5, 2.5, -1.25);
hangar(-12.5, -10.5, 0.85); hangar(12.5, -10.5, -0.85);
commsTower(-16.0, 1.0, 1.2);
bunker(4.5, 13.5, 1.4); bunker(-2.5, 15.0, 1.1); bunker(16, 4.6, 1.2); bunker(4.5, -16.0, 1.2);
for (const [x, z] of [[-11, -2.5], [11, -10], [-4.5, -16.5], [14.5, 10.5]]) pylon(x, z, 8);
// red energy lines between pylons and spire eye
const lineM = B.basicGlow(0xff3a20, 0.55);
for (const t of pylonTops) { const b = L.beamBetween(t, new THREE.Vector3(0, 23.2, 0), 0.07, lineM); scene.add(b); }

// troops and war-mechs drilling on the parade ground
for (let r = 0; r < 3; r++) for (let c = 0; c < 6; c++) {
  const p = L.person({ hat: 'cap' }); p.position.set(-2.6 + c * 1.0, 0, 11.8 + r * 1.0); p.rotation.y = Math.PI;
  p.traverse(o => { if (o.isMesh && o.material.color && !o.material.emissive?.getHex()) o.material = r === 0 && c === 0 ? M.cloth(0x7a0e0a) : M.cloth(0x1a1818); });
  scene.add(p);
}
for (const [x, z, ry] of [[-7.5, 4.0, 0.5], [7.0, 4.5, -0.6], [-4.0, -9.5, 0.2], [4.0, -9.5, -0.2], [9.0, -5.5, -1.0], [-9.0, -6.5, 1.0]]) {
  const m = L.mech({ tool: 'drill', tint: 0x221e1e }); m.position.set(x, 0, z); m.rotation.y = ry; m.scale.setScalar(1.6); scene.add(m);
  m.traverse(o => { if (o.isMesh && o.material.emissive && o.material.emissive.getHex() !== 0) o.material = redGlow; });
}
// dropships parked / patrol fighters overhead
function patrol(x, y, z, ry) {
  const f = new THREE.Group(); f.position.set(x, y, z); f.rotation.y = ry; f.rotation.z = 0.25; scene.add(f);
  const hull = B.lathe([[0, -1.6], [0.32, -1.2], [0.38, 0], [0.22, 1.2], [0, 1.8]], armour, 6); hull.rotation.x = Math.PI / 2; f.add(hull);
  for (const s of [-1, 1]) { const wg = box(1.6, 0.06, 0.9, armour, s * 0.9, 0, -0.6); wg.rotation.y = s * 0.45; f.add(wg); }
  f.add(B.mesh(new THREE.SphereGeometry(0.2, 8, 6), redHot, 0, 0, -1.6));
  const h = B.halo(RED, 1.5, 0.8); h.position.set(0, 0, -1.8); f.add(h);
}
patrol(-9, 16, 6, 2.2); patrol(-7.5, 15, 8.2, 2.2); patrol(10, 20, -4, -0.8);

camera.position.set(-4, 30, 52);
camera.lookAt(0, 3.0, 1.5);
S.render();
L.done();
