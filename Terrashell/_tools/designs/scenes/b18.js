// B18 Ice World — redesign
// Keeps the dark steel works and cranes; the crystal pile becomes a working ice quarry:
// a glacier cut into stepped benches, a gantry saw on rails, a wire saw on the face,
// blocks being lifted, stacked, hauled and melted down for water.
import * as L from '../lib.js';
const { THREE, M, box, cyl, rr, rand, pick } = L;

L.seed(1818);
const p = new URLSearchParams(location.search);
const W = +(p.get('w') || 1600), H = +(p.get('h') || 1300);
const S = L.setup({ width: W, height: H, fov: 30, exposure: 0.62, bloom: [0.45, 0.4, 0.97] });
const { scene, camera } = S;
L.lights(scene, { key: 1.5, warm: 0xfff0e0, fill: 0x88aaff, fillI: 0.5, size: 34, amb: 0.15 });

// ---------- textures ----------
function ctex(w, h, draw, rep = [1, 1]) {
  const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep);
  t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; return t;
}
function noisePx(g, w, h, base, amt, sc, oct = 5) {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const n = L.fbm(x * sc, y * sc, oct) - 0.5, i = (y * w + x) * 4;
    img.data[i] = base[0] + n * amt; img.data[i + 1] = base[1] + n * amt; img.data[i + 2] = base[2] + n * amt * 0.6; img.data[i + 3] = 255;
  }
  g.putImageData(img, 0, 0);
}
const snowTex = ctex(256, 256, (g, w, h) => {
  noisePx(g, w, h, [178, 190, 208], 50, 0.03);
  for (let i = 0; i < 500; i++) { g.fillStyle = `rgba(${rand() < 0.5 ? '255,255,255' : '160,180,210'},${rr(0.2, 0.6)})`; g.fillRect(rand() * w, rand() * h, rr(1, 2), rr(1, 2)); }
  for (let i = 0; i < 30; i++) { g.strokeStyle = 'rgba(140,160,190,0.35)'; g.lineWidth = rr(2, 5); const x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); g.lineTo(x + rr(10, 50), y + rr(-4, 4)); g.stroke(); }
}, [8, 8]);
const iceLayers = (g, w, h) => {
  const gr = g.createLinearGradient(0, 0, 0, h);
  gr.addColorStop(0, '#9fd0f2'); gr.addColorStop(0.3, '#4f90d0'); gr.addColorStop(1, '#173f86');
  g.fillStyle = gr; g.fillRect(0, 0, w, h);
  for (let y = 0; y < h;) { const bh = rr(6, 24); g.fillStyle = `rgba(${pick(['255,255,255', '30,80,160', '200,235,255'])},${rr(0.06, 0.22)})`; g.fillRect(0, y, w, bh); y += bh; }
  for (let i = 0; i < 260; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.2, 0.7)})`; g.beginPath(); g.arc(rand() * w, rand() * h, rr(0.6, 2.2), 0, 7); g.fill(); }
};
const iceNatTex = ctex(256, 256, (g, w, h) => {
  iceLayers(g, w, h);
  for (let i = 0; i < 30; i++) { g.strokeStyle = `rgba(255,255,255,${rr(0.25, 0.6)})`; g.lineWidth = rr(0.6, 1.6); let x = rand() * w, y = rand() * h; g.beginPath(); g.moveTo(x, y); for (let j = 0; j < 5; j++) { x += rr(-20, 20); y += rr(-20, 20); g.lineTo(x, y); } g.stroke(); }
});
const iceCutTex = ctex(256, 256, (g, w, h) => {
  iceLayers(g, w, h);
  // saw arcs from the blade
  for (let i = 0; i < 26; i++) { g.strokeStyle = `rgba(255,255,255,${rr(0.12, 0.3)})`; g.lineWidth = 1; g.beginPath(); g.arc(w * 0.5 + rr(-30, 30), -h * 0.6, h * 0.9 + i * 9, 0.6, 2.5); g.stroke(); }
  g.fillStyle = 'rgba(255,255,255,0.35)'; g.fillRect(0, 0, w, 4);
});
const iceTopTex = ctex(256, 256, (g, w, h) => {
  noisePx(g, w, h, [130, 178, 222], 50, 0.03);
  g.fillStyle = 'rgba(40,110,190,0.85)';
  for (let x = 0; x <= w; x += 64) g.fillRect(x - 2, 0, 4, h);
  for (let y = 0; y <= h; y += 64) g.fillRect(0, y - 2, w, 4);
  for (let i = 0; i < 300; i++) { g.fillStyle = `rgba(255,255,255,${rr(0.3, 0.8)})`; g.fillRect(rand() * w, rand() * h, 2, 2); }
});
function iceMat(t, rx, ry, glow = 0.35) {
  const m = t.clone(); m.needsUpdate = true; m.repeat.set(rx, ry);
  return new THREE.MeshStandardMaterial({ map: m, color: 0xffffff, emissive: 0x1d5aa8, emissiveIntensity: glow * 0.6, roughness: 0.15, metalness: 0.05 });
}
// box of ice with its own face treatments: order +x,-x,+y,-y,+z,-z
function iceBox(w, h, d, { front = 'cut', sides = 'nat', back = 'nat', top = 'grid', glow = 0.35 } = {}, x = 0, y = 0, z = 0) {
  const T = { cut: iceCutTex, nat: iceNatTex };
  const mats = [
    iceMat(T[sides], d / 3, 1, glow), iceMat(T[sides], d / 3, 1, glow),
    top === 'grid' ? iceMat(iceTopTex, w / 2.5, d / 2.5, glow * 0.5) : snowM,
    iceMat(T.nat, 1, 1, glow),
    iceMat(T[front], w / 3, 1, glow), iceMat(T[back], w / 3, 1, glow),
  ];
  const me = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mats); me.position.set(x, y + h / 2, z);
  me.castShadow = me.receiveShadow = true; return me;
}
const snowM = new THREE.MeshStandardMaterial({ map: snowTex, roughness: 0.92, color: 0xd8e0ec });

// ---------- disc ----------
const R = 24;
const disc = L.cityDisc(R, { top: 'paving' });
disc.children[0].material = [M.metal(), snowM, M.darkMetal()];
scene.add(disc);
scene.add(L.ringRoad(20.6, 2.0, 0.03));
for (let i = 0; i < 28; i++) { const a = i / 28 * Math.PI * 2; const l = L.lampPost(1.5); l.position.set(Math.cos(a) * 22, 0, Math.sin(a) * 22); l.rotation.y = -a + Math.PI; scene.add(l); }

// ---------- the ice quarry ----------
const Q = new THREE.Group(); Q.position.set(6.5, 0, -4.5); Q.rotation.y = -0.35; scene.add(Q);
// glacier body, stepped down toward the front (+z)
Q.add(iceBox(15, 7.5, 5, { front: 'cut', top: 'snow' }, 0, 0, -4.5));
Q.add(iceBox(15, 5.2, 3.2, { front: 'cut' }, 0, 0, -0.4));
Q.add(iceBox(15, 3.0, 3.2, { front: 'cut' }, 0, 0, 2.8));
// the lowest bench is half cut away: separate blocks with gaps (the saw lines)
for (let i = 0; i < 6; i++) {
  if (i === 2 || i === 4) continue;
  Q.add(iceBox(2.3, 1.3, 2.3, { front: 'cut', sides: 'cut', back: 'cut' }, -6.2 + i * 2.45, 0, 5.6));
}
// natural ragged ends of the glacier + snow cap on the top
for (const sx of [-1, 1]) for (let i = 0; i < 9; i++) {
  const h = rr(1.5, 7), c = iceBox(rr(1, 2), h, rr(1.2, 2.4), { front: 'nat', sides: 'nat', top: 'snow', glow: 0.45 }, sx * rr(7.3, 8.1), 0, rr(-6.5, 3.5) * (h > 5 ? 0.6 : 1) - (h > 5 ? 2.5 : 0));
  c.rotation.y = rr(-0.3, 0.3); Q.add(c);
}
for (let i = 0; i < 22; i++) {
  const s = new THREE.Mesh(new THREE.SphereGeometry(1, 10, 6), snowM);
  s.scale.set(rr(1.2, 2.6), rr(0.3, 0.7), rr(1, 2)); s.position.set(rr(-7, 7), 7.5, rr(-6.5, -2.4)); s.castShadow = s.receiveShadow = true; Q.add(s);
}
// icicles under the top lip
const icicleM = new THREE.MeshStandardMaterial({ color: 0xcfeaff, emissive: 0x3a80d0, emissiveIntensity: 0.5, roughness: 0.1 });
for (let i = 0; i < 40; i++) { const ic = new THREE.Mesh(new THREE.ConeGeometry(rr(0.05, 0.12), rr(0.3, 0.9), 6), icicleM); ic.rotation.x = Math.PI; ic.position.set(rr(-7.3, 7.3), 7.3 - ic.geometry.parameters.height / 2, -1.98); Q.add(ic); }

// steel safety frames + rails along each bench edge
const steel = L.mat('steelB18', { map: L.tex.metal([1, 1], [70, 74, 84]), roughness: 0.5, metalness: 0.6 });
const railM = L.mat('railY', { color: 0xd8b040, roughness: 0.5, metalness: 0.3 });
for (const [yTop, z] of [[7.5, -2.0], [5.2, 1.2], [3.0, 4.4]]) {
  for (let x = -7; x <= 7.01; x += 1.75) {
    Q.add(box(0.06, 0.6, 0.06, railM, x, yTop + 0.3, z - 0.15));
  }
  Q.add(box(14.2, 0.06, 0.06, railM, 0, yTop + 0.6, z - 0.15)); Q.add(box(14.2, 0.05, 0.05, railM, 0, yTop + 0.32, z - 0.15));
}
// steel stair tower up the left end of the face
{
  const g = new THREE.Group(); g.position.set(-8.8, 0, 2.5); Q.add(g);
  const tc = L.trussColumn(1.6, 7.6, steel, 1.25); g.add(tc);
  for (let y = 1.25; y < 7.6; y += 1.25) { g.add(box(1.6, 0.06, 1.6, M.darkMetal(), 0, y, 0)); g.add(L.beamBetween(new THREE.Vector3(-0.6, y - 1.25, 0.6), new THREE.Vector3(0.6, y, 0.6), 0.12, railM)); }
  g.add(box(1.4, 0.08, 4.5, M.darkMetal(), 1.4, 7.55, -2.6));
}

// gantry saw riding rails across the top bench
{
  const g = new THREE.Group(); g.position.set(-2.5, 5.2, -0.4); Q.add(g);
  for (const z of [-1.4, 1.4]) Q.add(box(15, 0.12, 0.18, M.darkMetal(), 0, 5.26, -0.4 + z));
  for (const x of [-1.6, 1.6]) for (const z of [-1.4, 1.4]) { g.add(box(0.25, 2.6, 0.25, M.yellow(), x, 1.3, z)); g.add(box(0.5, 0.3, 0.5, M.darkMetal(), x, 0.15, z)); }
  g.add(box(3.6, 0.35, 0.35, M.yellow(), 0, 2.6, -1.4)); g.add(box(3.6, 0.35, 0.35, M.yellow(), 0, 2.6, 1.4));
  g.add(box(0.5, 0.35, 3.2, M.yellow(), -1.6, 2.6, 0)); g.add(box(0.5, 0.35, 3.2, M.yellow(), 1.6, 2.6, 0));
  // saw carriage + blade biting into the ice
  g.add(box(1.0, 0.8, 1.2, M.metal(), 0.3, 2.3, 0.2));
  g.add(box(0.7, 0.35, 0.05, M.lampGlow(0xffd8a0), 0.3, 2.4, 0.82));
  const blade = cyl(1.2, 1.2, 0.06, L.mat('blade', { color: 0xb8c0c8, roughness: 0.25, metalness: 0.9 }), 40, 0.3, 0.9, 0.2); blade.rotation.z = Math.PI / 2; blade.rotation.y = Math.PI / 2; g.add(blade);
  for (let i = 0; i < 20; i++) { const a = i / 20 * Math.PI * 2; const t = box(0.07, 0.16, 0.07, M.darkMetal(), 0.3 + Math.cos(a) * 1.22 * 0, 0.9 + Math.sin(a) * 1.22, 0.2 + Math.cos(a) * 1.22); t.rotation.x = -a; g.add(t); }
  g.add(cyl(0.18, 0.18, 0.2, M.copper(), 12, 0.3, 0.9, 0.2)).children.at(-1).rotation.z = Math.PI / 2;
  // ice spray
  const sprayM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0xe8f6ff, transparent: true, opacity: 0.6, depthWrite: false });
  for (let i = 0; i < 9; i++) { const s = new THREE.Sprite(sprayM); s.position.set(0.3 + rr(-0.3, 0.3), rr(0.1, 0.9), 0.2 + rr(0.3, 1.6)); const sc = rr(0.4, 1.0); s.scale.set(sc, sc, 1); g.add(s); }
  // fresh saw groove in the bench top
  Q.add(box(0.08, 0.02, 3.2, L.mat('groove', { color: 0x0a2a60 }), -2.2, 5.21, -0.4));
  g.add(cyl(0.04, 0.04, 1.0, M.darkMetal(), 4, 1.6, 3.3, 1.4)); g.add(cyl(0.08, 0.08, 0.08, L.M.lampGlow(0xff9030), 6, 1.6, 3.85, 1.4));
}
// wire saw frame on the face of the middle bench
{
  const g = new THREE.Group(); g.position.set(4.2, 3.0, 2.8); Q.add(g);
  g.add(box(0.2, 2.4, 0.2, M.yellow(), -1.2, 1.2, 1.7)); g.add(box(0.2, 2.4, 0.2, M.yellow(), 1.2, 1.2, 1.7));
  g.add(box(2.6, 0.25, 0.25, M.yellow(), 0, 2.4, 1.7));
  g.add(box(1.0, 0.7, 0.8, M.metal(), 0, 0.35, 2.4)); g.add(box(0.6, 0.3, 0.05, L.M.lampGlow(0xffd8a0), 0, 0.45, 2.81));
  const wire = L.mat('wire', { color: 0xdde4ec, metalness: 0.9, roughness: 0.3 });
  g.add(L.beamBetween(new THREE.Vector3(-1.2, 2.3, 1.7), new THREE.Vector3(-1.2, 0.1, -1.4), 0.035, wire));
  g.add(L.beamBetween(new THREE.Vector3(1.2, 2.3, 1.7), new THREE.Vector3(1.2, 0.1, -1.4), 0.035, wire));
  g.add(L.beamBetween(new THREE.Vector3(-1.2, 0.1, -1.4), new THREE.Vector3(1.2, 0.1, -1.4), 0.035, wire));
}
// lights on the quarry
for (const [x, y, z] of [[-5, 7.5, -2.3], [1, 7.5, -2.3], [6, 7.5, -2.3], [-4, 3, 4.2], [6.5, 5.2, 0.9]]) {
  Q.add(cyl(0.04, 0.05, 1.4, M.darkMetal(), 6, x, y + 0.7, z)); const l = box(0.4, 0.22, 0.14, L.M.lampGlow(0xfff0d0), x, y + 1.45, z + 0.08); l.rotation.x = 0.6; Q.add(l);
}
// workers on the benches
for (const [x, y, z] of [[-6, 5.2, 0.5], [3, 5.2, 0.2], [5.5, 3.0, 3.7], [-1, 3.0, 3.6], [-3.5, 7.5, -3], [4, 7.5, -3.5], [-5.6, 0, 7.5], [0.5, 0, 7.4]]) {
  const pp = L.person({ hat: 'hard', hi: rand() < 0.6 }); pp.position.set(x, y, z); pp.rotation.y = rr(-1, 1); Q.add(pp);
}
L.shadowAll(Q);
Q.traverse(o => { if (o.isSprite) o.castShadow = false; });

// ---------- cut blocks: stacked, lifted and hauled ----------
const blockGeo = new THREE.BoxGeometry(1, 1, 1);
const blockMats = [iceMat(iceCutTex, 1, 1, 0.4), iceMat(iceCutTex, 1, 1, 0.4), iceMat(iceTopTex, 0.4, 0.4, 0.25), iceMat(iceCutTex, 1, 1, 0.4), iceMat(iceCutTex, 1, 1, 0.4), iceMat(iceCutTex, 1, 1, 0.4)];
function iceBlock(s = 1) { const b = new THREE.Mesh(blockGeo, blockMats); b.scale.set(1.1 * s, 0.9 * s, 1.1 * s); b.castShadow = b.receiveShadow = true; return b; }
function pallet(x, z, layers, ry = 0) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  g.add(box(2.5, 0.2, 2.5, M.wood(), 0, 0.1, 0));
  for (let l = 0; l < layers; l++) for (const [bx, bz] of [[-0.6, -0.6], [0.6, -0.6], [-0.6, 0.6], [0.6, 0.6]]) {
    if (l === layers - 1 && rand() < 0.3) continue;
    const b = iceBlock(); b.position.set(bx, 0.2 + 0.45 + l * 0.92, bz); b.rotation.y = rr(-0.05, 0.05); g.add(b);
  }
  L.shadowAll(g);
}
pallet(10.5, 7.5, 3, 0.2); pallet(13.5, 5.0, 2, -0.3); pallet(7.5, 10, 2, 0.1); pallet(14.5, 1.5, 3, -0.5);

// cranes, one lifting a block off the bench
function craneWithLoad(x, z, h, jib, rot, hook) {
  const c = L.towerCrane({ h, jib, counter: 3.5, rot, hook }); c.position.set(x, 0, z); scene.add(c);
  const tx = jib * 0.6, hy = h + 0.6 + 0.45 - hook;
  const b = iceBlock(1.3); b.position.set(x + Math.cos(rot) * tx, hy - 1.0, z - Math.sin(rot) * tx); scene.add(b);
  const chain = L.mat('chain', { color: 0x333333, metalness: 0.8, roughness: 0.4 });
  for (const [dx, dz] of [[-0.6, -0.6], [0.6, 0.6], [-0.6, 0.6], [0.6, -0.6]]) scene.add(L.beamBetween(new THREE.Vector3(b.position.x, hy - 0.15, b.position.z), new THREE.Vector3(b.position.x + dx, hy - 0.45, b.position.z + dz), 0.025, chain));
}
craneWithLoad(15.5, -9, 13, 11, 2.2, 6.5);
craneWithLoad(-10, -11.5, 12, 10, -0.3, 4.5);

// flatbed hauler on the road with ice blocks
for (const [a] of [[0.55], [2.4]]) {
  const t = L.truck({ cargo: 'tank', tint: 0x3a5670 }); t.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); t.rotation.y = -a; t.scale.setScalar(1.25); scene.add(t);
}
{
  const a = 1.05; const g = new THREE.Group(); g.position.set(Math.cos(a) * 20.6, 0.05, Math.sin(a) * 20.6); g.rotation.y = -a; g.scale.setScalar(1.25); scene.add(g);
  const tk = L.truck({ cargo: 'none', tint: 0xb07030 }); g.add(tk);
  g.add(box(0.95, 0.1, 1.35, M.darkMetal(), 0, 0.42, -0.3));
  for (const zz of [-0.62, 0.02]) { const b = iceBlock(0.6); b.position.set(0, 0.75, zz - 0.3); g.add(b); }
}
// sled conveyor from the lowest bench to the melt works
{
  const from = new THREE.Vector3(1, 1.6, 4.5), to = new THREE.Vector3(-4.5, 3.2, 3.5);
  const cv = new THREE.Group(); scene.add(cv);
  const belt = L.beamBetween(from, to, 0.8, M.darkMetal()); belt.scale.set(1, 1, 0.2); cv.add(belt);
  for (let t = 0.1; t < 0.95; t += 0.25) { const b = iceBlock(0.55); b.position.lerpVectors(from, to, t).add(new THREE.Vector3(0, 0.33, 0)); cv.add(b); }
  for (let t = 0.0; t <= 1.01; t += 0.33) { const m = new THREE.Vector3().lerpVectors(from, to, t); const c = L.trussColumn(0.45, m.y, M.yellow()); c.position.set(m.x, 0, m.z); cv.add(c); }
  L.shadowAll(cv);
}

// ---------- the works: dark steel buildings (kept from the original) ----------
function works(x, z, w, h, d, ry, tall = false) {
  const g = new THREE.Group(); g.position.set(x, 0, z); g.rotation.y = ry; scene.add(g);
  const b = L.building({ w, h, d, wall: [58, 60, 68], lit: 0.75, key: 'ice' + x }); g.add(b);
  // steel lattice frame around it, like the original
  for (const [cx, cz] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) { const c = L.trussColumn(0.45, h + (tall ? 3 : 1.2), steel); c.position.set(cx * (w / 2 + 0.25), 0, cz * (d / 2 + 0.25)); g.add(c); }
  // snow on the roof
  const sn = box(w + 0.1, 0.2, d + 0.1, snowM, 0, h + 0.28, 0); g.add(sn);
  if (tall) {
    const cab = L.building({ w: w * 0.7, h: 1.8, d: d * 0.7, wall: [58, 60, 68], lit: 0.9, key: 'cab' + x }); cab.position.y = h + 1.2; g.add(cab);
    g.add(box(w * 0.75, 0.15, d * 0.75, snowM, 0, h + 3.1, 0));
  }
  return L.shadowAll(g);
}
works(-12, -2, 4, 4.5, 3.5, 0.5, true);
works(-6.5, -6.5, 3.5, 3.2, 3, 0.2);
works(-14, 6.5, 3.4, 3.0, 3, 1.1);
works(-8.5, 10.5, 3.2, 2.6, 3, 0.7);

// melt & pump station: tanks with glowing water gauges, pipes to the city
{
  const g = new THREE.Group(); g.position.set(-5, 0, 3.2); scene.add(g);
  const waterM = L.mat('waterGlow', { color: 0x60c0ff, emissive: 0x3aa8ff, emissiveIntensity: 2.4, roughness: 0.2 });
  for (const [tx, tz, th] of [[0, 0, 3.2], [2.2, 1.4, 2.6], [-2.0, 1.8, 2.8]]) {
    g.add(cyl(1.0, 1.0, th, L.mat('tankSteel', { map: L.tex.metal([2, 1], [80, 86, 96]), metalness: 0.6, roughness: 0.45 }), 24, tx, th / 2, tz));
    g.add(cyl(1.05, 1.05, 0.12, M.brass(), 24, tx, th, tz)); g.add(cyl(1.05, 1.05, 0.12, M.brass(), 24, tx, 0.1, tz));
    g.add(box(0.22, th * 0.7, 0.1, waterM, tx, th * 0.45, tz + 1.0));
    const dome = new THREE.Mesh(new THREE.SphereGeometry(1.0, 20, 10, 0, 7, 0, 1.5), snowM); dome.position.set(tx, th, tz); dome.scale.y = 0.35; g.add(dome);
  }
  const pipeM = M.copper();
  for (const pts of [[[0, 2.6, 0], [0, 2.6, 4], [-6, 2.6, 4], [-6, 0.4, 4]], [[2.2, 1.8, 1.4], [6, 1.8, 1.4], [6, 1.8, 6], [6, 0.3, 6]]]) {
    for (let i = 0; i < pts.length - 1; i++) g.add(L.beamBetween(new THREE.Vector3(...pts[i]), new THREE.Vector3(...pts[i + 1]), 0.22, pipeM));
  }
  for (const [x, z] of [[0, 2], [-3, 4], [6, 3.5]]) g.add(box(0.15, 2.6, 0.15, M.darkMetal(), x, 1.3, z));
  L.shadowAll(g);
  L.pointGlow(scene, -5, 2, 5, 0x70c0ff, 8, 7);
}

// people in parkas and mechs around the yard
const PARKA = [0xc04030, 0x2a5a8a, 0xd8a030, 0x3a3a40, 0x6a8a3a];
for (let i = 0; i < 26; i++) {
  const a = rr(0.1, Math.PI - 0.1), r = rr(6, 18.5);
  const x = Math.cos(a) * r, z = Math.sin(a) * r;
  if (x > 0 && z < 9 && x < 15) continue;
  const pp = L.person({ hat: pick(['hard', 'cap', 'flat']), hi: rand() < 0.3 }); pp.position.set(x, 0, z); pp.rotation.y = rand() * 6;
  pp.children[4].material = L.M.cloth(pick(PARKA)); scene.add(pp);
}
for (const [x, z, ry, carry] of [[3, 11, -0.4, true], [-1.5, 8.5, 0.6, false], [11, 11, -0.8, true], [-10, 3, 1.2, false]]) {
  const m = L.mech({ tool: 'claw', tint: 0x4a5260 }); m.position.set(x, 0, z); m.rotation.y = ry; m.scale.setScalar(1.15); scene.add(m);
  if (carry) { const b = iceBlock(0.6); b.position.set(x + Math.sin(ry) * 0.55, 1.2, z + Math.cos(ry) * 0.55); b.rotation.y = ry; scene.add(b); }
}
// snow drifts
for (let i = 0; i < 18; i++) {
  const a = rand() * Math.PI * 2, r = rr(17.5, 19.3);
  const s = new THREE.Mesh(new THREE.SphereGeometry(1, 12, 6), snowM); s.scale.set(rr(0.8, 1.8), rr(0.2, 0.45), rr(0.6, 1.2));
  s.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); s.rotation.y = -a; s.receiveShadow = true; scene.add(s);
}
L.pointGlow(scene, 8, 3, 6, 0xffc080, 8, 9);
L.pointGlow(scene, -9, 3, 8, 0xffb060, 8, 9);

camera.position.set(-3, 35, 55);
camera.lookAt(0, 2.5, -2.5);
S.render();
L.done();
