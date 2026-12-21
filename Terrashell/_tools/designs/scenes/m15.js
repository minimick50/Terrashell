// M15 Airship: more detail and an obvious direction: rounded nose forward, fins and pusher propellers at the back,
// searchlight and bridge at the front of the gondola, exhaust trailing behind. Forward = +x.
import { L, THREE, M, rr, rand, pick, studio, stars, P, B, C, CX, CZ, S, tube, pipe, rbox, rivets, greebles, lamp, glow, glassM, windowsM, ctex, shadow, fabricM, BLUE } from './_industry.js';

L.seed(1515);
const St = studio({ exposure: 0.8, key: 2.0, bloom: [0.3, 0.4, 0.95], size: 14, fov: 28 });
const { scene, camera } = St;
stars(scene);
const ship = new THREE.Group(); scene.add(ship);

// envelope fabric: gores, seams, cream band, rust patches, name
const envTex = ctex('env15', 1024, 512, (g, w, h) => {
  const img = g.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const n = L.fbm(x * 0.01, y * 0.02, 4) - 0.5, i = (y * w + x) * 4; img.data[i] = 150 + n * 40; img.data[i + 1] = 62 + n * 26; img.data[i + 2] = 40 + n * 20; img.data[i + 3] = 255; }
  g.putImageData(img, 0, 0);
  // gore seams around (u) and stitched rings along (v)
  for (let x = 0; x < w; x += w / 24) { g.fillStyle = 'rgba(40,14,8,0.55)'; g.fillRect(x, 0, 3, h); g.fillStyle = 'rgba(255,220,190,0.12)'; g.fillRect(x + 4, 0, 2, h); }
  for (let y = 0; y < h; y += 32) { g.fillStyle = 'rgba(40,14,8,0.3)'; g.fillRect(0, y, w, 2); }
  // cream band along the middle of each side
  for (const u of [0.25, 0.75]) { g.fillStyle = 'rgba(226,206,160,0.95)'; g.fillRect(0, 0, 0, 0); }
  for (let i = 0; i < 40; i++) { g.fillStyle = `rgba(${pick(['120,50,30', '90,30,20', '180,90,60'])},0.5)`; g.fillRect(rand() * w, rand() * h, rr(12, 40), rr(10, 30)); }
  for (let i = 0; i < 80; i++) { g.strokeStyle = 'rgba(40,14,8,0.4)'; g.beginPath(); const x = rand() * w, y = rand() * h; g.moveTo(x, y); g.lineTo(x + rr(-8, 8), y + rr(10, 30)); g.stroke(); }
});
envTex.wrapS = envTex.wrapT = THREE.RepeatWrapping;
const envM = new THREE.MeshStandardMaterial({ map: envTex, roughness: 0.8 });
const prof = [[0, -6.4], [0.35, -6.2], [0.9, -5.4], [1.5, -4.2], [2.0, -2.4], [2.2, -0.6], [2.2, 1.2], [2.05, 2.8], [1.7, 4.0], [1.2, 4.9], [0.6, 5.5], [0.15, 5.75], [0, 5.8]];
const env = new THREE.Mesh(new THREE.LatheGeometry(prof.map(([r, y]) => new THREE.Vector2(r, y)), 48), envM);
env.rotation.z = -Math.PI / 2; env.position.y = 3.6; ship.add(env);
// cream stripe band + brass rib rings
const ringAt = (x) => { const y = -x; let r = 0; for (let i = 0; i < prof.length - 1; i++) { const [r0, y0] = prof[i], [r1, y1] = prof[i + 1]; const yy = x; if (yy >= y0 && yy <= y1) r = r0 + (r1 - r0) * (yy - y0) / (y1 - y0); } return r; };
for (let x = -5; x <= 5; x += 1.0) { const r = ringAt(x); if (r < 0.3) continue; const t = new THREE.Mesh(new THREE.TorusGeometry(r + 0.01, 0.035, 6, 48), M.brass()); t.rotation.y = Math.PI / 2; t.position.set(x, 3.6, 0); ship.add(t); }
// long cream stripe along both sides (thin lathe strips approximated with scaled tubes)
for (const s of [-1, 1]) {
  const pts = []; for (let x = -5.6; x <= 5.4; x += 0.2) pts.push(new THREE.Vector3(x, 3.6 + ringAt(x) * 0.15, s * (ringAt(x) * 0.99)));
  ship.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 80, 0.12, 6), fabricM(0xa89068, { key: 'stripe15' })));
  const pts2 = []; for (let x = -5.6; x <= 5.4; x += 0.2) pts2.push(new THREE.Vector3(x, 3.6 - ringAt(x) * 0.25, s * (ringAt(x) * 0.97)));
  ship.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts2), 80, 0.05, 6), M.brass()));
}
// nose cap (forward) with mooring spike and running light
{ const cap = new THREE.Mesh(new THREE.SphereGeometry(0.62, 20, 12, 0, Math.PI * 2, 0, Math.PI / 2), M.brass()); cap.rotation.z = -Math.PI / 2; cap.position.set(5.22, 3.6, 0); cap.scale.set(1, 0.95, 0.95); ship.add(cap);
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; const rb = B(ship, 0.7, 0.04, 0.04, M.darkMetal(), 5.0, 3.6 + Math.cos(a) * 0.75, Math.sin(a) * 0.75); rb.rotation.x = a; rb.rotation.z = Math.sin(a) * 0; }
  CX(ship, 0.04, 0.6, M.darkMetal(), 6.0, 3.6, 0, 8); lamp(ship, 6.3, 3.6, 0, 0xfff0d0, 0.08, 3); }
// name panel on the side
{ const t = ctex('name15', 512, 96, (g, w, h) => { g.fillStyle = 'rgba(0,0,0,0)'; g.clearRect(0, 0, w, h); g.fillStyle = '#b89a62'; g.font = 'bold 64px serif'; g.textAlign = 'center'; g.fillText('TERRA  WREN', w / 2, 70); });
  const pl = new THREE.Mesh(new THREE.PlaneGeometry(4.2, 0.8), new THREE.MeshStandardMaterial({ map: t, transparent: true, roughness: 0.7 })); pl.position.set(0.6, 4.6, 2.03); pl.rotation.x = -0.45; ship.add(pl); }

// ---- tail fins (at the back, -x) ----
const finM = fabricM(0x7a2a1a, { key: 'fin15' });
for (let i = 0; i < 4; i++) {
  const a = i * Math.PI / 2; const g = new THREE.Group(); g.position.set(-4.4, 3.6, 0); g.rotation.x = a; ship.add(g);
  const sh = new THREE.Shape(); sh.moveTo(0.6, 0.0); sh.lineTo(-1.5, 0.0); sh.lineTo(-2.1, 1.7); sh.lineTo(-0.9, 1.7); sh.closePath();
  const fin = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.08, bevelEnabled: false }), finM); fin.position.set(0, 0.9, -0.04); g.add(fin);
  // brass frame + hinged control surface at the trailing edge
  B(g, 2.2, 0.05, 0.1, M.brass(), -0.75, 0.92, 0); B(g, 0.05, 0.85, 0.12, M.brass(), -1.95, 2.2, 0);
  const cs = B(g, 0.5, 0.75, 0.06, fabricM(0xa89068, { key: 'stripe15' }), -2.25, 2.2, 0); cs.rotation.y = 0.25;
  for (let k = 0; k < 4; k++) B(g, 0.03, 0.7, 0.1, M.darkMetal(), -0.3 - k * 0.4, 1.35 + k * 0.08, 0);
  lamp(g, -2.45, 2.6, 0, i === 1 ? 0xff4030 : i === 3 ? 0x40ff80 : 0xffffff, 0.06, 3);
}
// ---- propeller helper: pusher prop facing backwards (-x) ----
function propeller(p, x, y, z, r = 0.9) {
  const g = new THREE.Group(); g.position.set(x, y, z); p.add(g);
  const hub = new THREE.Mesh(new THREE.ConeGeometry(0.16, 0.4, 14), M.brass()); hub.rotation.z = Math.PI / 2; hub.position.x = -0.2; g.add(hub);
  for (let i = 0; i < 4; i++) { const a = i * Math.PI / 2 + 0.3; const bg = new THREE.BoxGeometry(0.04, r, 0.2); bg.translate(0, r / 2 + 0.1, 0);
    const bl = new THREE.Mesh(bg, M.wood()); bl.position.x = -0.08; bl.rotation.x = a; bl.rotateY(0.5); g.add(bl);
    const tg = new THREE.BoxGeometry(0.05, 0.12, 0.21); tg.translate(0, r + 0.04, 0); const tip = new THREE.Mesh(tg, M.brass()); tip.position.x = -0.08; tip.rotation.x = a; tip.rotateY(0.5); g.add(tip); }
  // motion blur disc
  const disc = new THREE.Mesh(new THREE.CircleGeometry(r * 1.02, 32), new THREE.MeshBasicMaterial({ color: 0xd8c8a0, transparent: true, opacity: 0.05, side: THREE.DoubleSide, depthWrite: false })); disc.rotation.y = Math.PI / 2; disc.position.x = -0.1; g.add(disc);
  return g;
}
// tail pusher on the centreline, behind the fins
CX(ship, 0.18, 0.9, M.darkMetal(), -6.5, 3.6, 0, 12);
propeller(ship, -7.0, 3.6, 0, 1.1);
// side engine nacelles on struts: engine in front, propeller at the back pushing
for (const s of [-1, 1]) {
  const n = new THREE.Group(); n.position.set(-1.6, 1.9, s * 2.4); ship.add(n);
  const body = new THREE.Mesh(new THREE.CapsuleGeometry(0.32, 1.2, 6, 16), fabricM(0x5a3a22, { pattern: 'leather', key: 'nac' })); body.rotation.z = Math.PI / 2; n.add(body);
  for (const x of [-0.4, 0.2]) CX(n, 0.34, 0.08, M.brass(), x, 0, 0, 16);
  for (let k = 0; k < 5; k++) B(n, 0.25, 0.04, 0.5, M.copper(), 0.5 - k * 0.12, 0.33, 0);
  CX(n, 0.06, 0.4, M.copper(), -0.6, 0.25, 0, 8);
  propeller(n, -1.05, 0, 0, 0.75);
  // exhaust smoke trailing BEHIND (toward -x)
  const sm = L.smokePuffs(0, 0, 0, 6, 0.35); sm.rotation.z = Math.PI / 2 + 0.1; sm.position.set(-1.2, 0.3, 0); n.add(sm);
  tube(ship, [-1.2, 1.9, s * 2.1], [-0.6, 2.4, s * 0.9], 0.05, M.darkMetal()); tube(ship, [-2.0, 1.9, s * 2.1], [-1.4, 2.4, s * 0.9], 0.05, M.darkMetal());
  tube(ship, [-1.6, 2.2, s * 2.3], [-1.6, 3.2, s * 1.9], 0.03, M.darkMetal());
}
// ---- gondola ----
{
  const g = new THREE.Group(); g.position.set(0.6, 1.1, 0); ship.add(g);
  const hullM = L.mat('gondWood', { map: L.tex.wood([3, 1]), roughness: 0.75 });
  rbox(g, 4.4, 0.9, 1.2, 0.2, hullM, 0, 0, 0);
  // keel tapering to the bow (front, +x)
  const bow = C(g, 0.0, 0.6, 1.0, hullM, 4, 2.55, 0.0, 0); bow.rotation.z = Math.PI / 2; bow.rotation.x = Math.PI / 4; bow.scale.set(1, 1, 0.85);
  B(g, 4.5, 0.08, 1.25, M.brass(), 0, -0.45, 0);
  B(g, 4.5, 0.06, 1.25, M.brass(), 0, 0.45, 0);
  // lit windows all along + big bridge glass at the bow
  for (const s of [-1, 1]) { const w = new THREE.Mesh(new THREE.PlaneGeometry(3.4, 0.36), windowsM(9, 1, { key: 'gond' + s, lit: 0.95, wall: [70, 46, 28] })); w.position.set(-0.3, 0.05, s * 0.611); if (s < 0) w.rotation.y = Math.PI; g.add(w); }
  const br = B(g, 0.06, 0.5, 1.0, glow(0xffd8a0, 1.2), 2.24, 0.05, 0); B(g, 0.08, 0.04, 1.05, M.brass(), 2.25, 0.32, 0);
  for (const z of [-0.3, 0, 0.3]) B(g, 0.08, 0.5, 0.03, M.brass(), 2.25, 0.05, z);
  // searchlight pointing forward
  CX(g, 0.14, 0.3, M.brass(), 2.6, -0.35, 0, 14); CX(g, 0.12, 0.02, glow(0xfff4dc, 4), 2.76, -0.35, 0, 14);
  // deck rail on top of gondola + aft engine room with stacks
  for (let x = -2; x <= 2; x += 0.4) for (const s of [-1, 1]) B(g, 0.03, 0.25, 0.03, M.brass(), x, 0.6, s * 0.58);
  for (const s of [-1, 1]) B(g, 4.1, 0.03, 0.03, M.brass(), 0, 0.72, s * 0.58);
  rbox(g, 1.0, 0.5, 0.9, 0.1, P.dark(0.3), -1.6, 0.7, 0); C(g, 0.08, 0.09, 0.6, M.copper(), 10, -1.9, 1.15, 0.2);
  for (let k = 0; k < 4; k++) B(g, 0.03, 0.4, 0.9, M.copper(), -1.2 - k * 0.15, 0.7, 0);
  // little flag at the stern pointing back with the wind
  C(g, 0.015, 0.015, 0.8, M.darkMetal(), 4, -2.3, 0.4, 0); const fl = B(g, 0.45, 0.25, 0.01, fabricM(0x2a5a7a, { key: 'flag' }), -2.55, 0.7, 0);
  // rigging lines up to the envelope
  for (let x = -1.8; x <= 1.8; x += 0.9) for (const s of [-1, 1]) tube(ship, [0.6 + x, 1.55, s * 0.55], [0.6 + x * 1.15, 1.9 + 0.2, s * 1.5], 0.012, M.darkMetal());
  for (const x of [-1.2, 0, 1.2]) tube(ship, [0.6 + x, 1.55, 0], [0.6 + x, 1.45 + 0.1, 0], 0.03, M.darkMetal());
  // keel struts
  for (const x of [-1.5, 0, 1.5]) B(ship, 0.12, 0.5, 0.12, M.darkMetal(), 0.6 + x, 1.65, 0);
}
shadow(ship);
ship.traverse(o => { if (o.isSprite || (o.material && o.material.transparent)) o.castShadow = false; });
ship.rotation.y = -0.55;
camera.position.set(3.0, 9.5, 21);
camera.lookAt(-0.3, 2.6, 0);
St.render();
L.done();
