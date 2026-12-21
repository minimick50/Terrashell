// J7 Floating isle: now inside a Terrashell. The isle hovers on glowing lift pylons above a lake; a real waterfall pours off its lip into the lake with mist and ripples.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 717, exposure: 0.85, key: 2.0, size: 18 });
const { scene, camera } = S;

const T = P.terrashell({ R: 12, cut: 0.2, ground: 'grass', base: 'metal', baseDepth: 0.7 });
scene.add(T.g);
const gr = T.groundR;

// lake
const waterTex = P.ctex(256, 256, (g, w, h) => {
  P.noisePx(g, w, h, [30, 70, 96], 40, 0.03, 4);
  for (let i = 0; i < 160; i++) { g.strokeStyle = `rgba(180,220,240,${rr(0.08, 0.25)})`; g.lineWidth = 1; const x = rand() * w, y = rand() * h; g.beginPath(); g.ellipse(x, y, rr(4, 18), rr(1, 3), 0, 0, 7); g.stroke(); }
}, { rep: [4, 4] });
const waterM = new THREE.MeshStandardMaterial({ map: waterTex, color: 0x9ac8e0, roughness: 0.08, metalness: 0.3, emissive: 0x0a2838, emissiveIntensity: 0.6 });
const LK = new THREE.Vector3(-1.0, 0, 1.0), LR = 5.6;
{ const lake = new THREE.Mesh(new THREE.CircleGeometry(LR, 64), waterM); lake.rotation.x = -Math.PI / 2; lake.position.set(LK.x, 0.04, LK.z); lake.receiveShadow = true; scene.add(lake); }
{ const shore = new THREE.Mesh(new THREE.RingGeometry(LR - 0.1, LR + 0.7, 64), new THREE.MeshStandardMaterial({ map: L.tex.dirt([6, 1]), color: 0xc8b090, roughness: 1 })); shore.rotation.x = -Math.PI / 2; shore.position.set(LK.x, 0.03, LK.z); scene.add(shore); }
for (let i = 0; i < 40; i++) { const a = rand() * 6.28; const st = P.rockMesh(rr(0.12, 0.35), { detail: 2, seed: i + 9, colorFn: P.rockColors() }); st.position.set(LK.x + Math.cos(a) * (LR + rr(0, 0.5)), 0.04, LK.z + Math.sin(a) * (LR + rr(0, 0.5))); scene.add(st); }
// reeds
for (let i = 0; i < 120; i++) { const a = rand() * 6.28; const r = LR + rr(-0.2, 0.3); const rd = cyl(0.01, 0.015, rr(0.3, 0.7), L.M.cloth(0x5a6a2a), 3, LK.x + Math.cos(a) * r, 0.25, LK.z + Math.sin(a) * r); rd.rotation.z = rr(-0.2, 0.2); scene.add(rd); }

// the isle
const IY = 5.6, IR = 3.6;
const isle = new THREE.Group(); isle.position.set(-1.6, IY, -0.2); scene.add(isle);
{
  const rk = P.rockMesh(IR, { detail: 5, seed: 71, rough: 0.12, freq: 2.8, ridge: 0.28, flatTop: 0, bottomDepth: 0.75, taper: 0.85, colorFn: P.strataColors(undefined, 7, 9) });
  isle.add(rk);
  const top = new THREE.Mesh(new THREE.CircleGeometry(IR * 0.93, 48), P.grassMat()); top.rotation.x = -Math.PI / 2; top.position.y = 0.02; top.receiveShadow = true; isle.add(top);
  isle.add(P.grassTufts(IR * 0.85, 1400, (x, z) => !(x > -0.5 && x < 0.5 && z > -0.6), 0.02));
  const cot = L.building({ w: 1.6, h: 1.2, d: 1.3, wall: [180, 150, 110], lit: 0.85, roof: 'pitched', key: 'isle' }); cot.position.set(-1.0, 0, -0.9); cot.rotation.y = 0.4; isle.add(cot);
  L.seed(55); const t1 = P.tree({ h: 2.6, trunkR: 0.13, levels: 2, leaves: 150, leafSize: 0.17, clumpR: 0.55 }); t1.position.set(0.6, 0, -1.8); isle.add(t1);
  L.seed(56); const t2 = P.tree({ h: 2.0, trunkR: 0.1, levels: 2, leaves: 130, leafSize: 0.16, clumpR: 0.45 }); t2.position.set(-2.3, 0, 0.8); isle.add(t2);
  // stream across the top to the lip (+x)
  const stream = box(0.6, 0.03, IR * 0.95, waterM, 0, 0.03, IR * 0.5); isle.add(stream);
  const pond = new THREE.Mesh(new THREE.CircleGeometry(0.6, 24), waterM); pond.rotation.x = -Math.PI / 2; pond.position.set(0.1, 0.04, 0); isle.add(pond);
  for (let i = 0; i < 4; i++) { const p = L.person({ hat: pick(['hair', 'cap', 'flat']) }); p.position.set(rr(0.7, 2.0) * (i % 2 ? 1 : -1), 0, rr(0.3, 1.8)); p.rotation.y = rand() * 6; isle.add(p); }
  // little bridge over the stream
  isle.add(box(1.0, 0.08, 0.5, M.wood(), 0, 0.15, 1.6));
  // lift pylons under the isle
  for (let i = 0; i < 3; i++) {
    const a = i / 3 * Math.PI * 2 + 0.5;
    const pg = new THREE.Group(); pg.position.set(Math.cos(a) * 1.4, -IR * 0.9, Math.sin(a) * 1.4); isle.add(pg);
    pg.add(cyl(0.3, 0.15, 0.9, M.brass(), 10, 0, 0, 0)); pg.add(cyl(0.18, 0.18, 0.2, L.M.lampGlow(0x8fc8e8), 10, 0, -0.5, 0));
    const gl = P.glowSprite(0x8fc8e8, 1.4, 0.7); gl.position.y = -0.6; pg.add(gl);
  }
  const center = cyl(0.6, 0.2, 1.4, M.darkMetal(), 12, 0, -IR * 1.05, 0); isle.add(center);
  L.shadowAll(isle); isle.traverse(o => { if (o.isSprite) o.castShadow = false; });
}
// lift beams to the lake bed (soft light columns)
const beamM = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
  vertexShader: 'varying vec2 vU; void main(){ vU = uv; gl_Position = projectionMatrix*modelViewMatrix*vec4(position,1.0); }',
  fragmentShader: 'varying vec2 vU; void main(){ float a = 0.18 * vU.y * (1.0 - pow(abs(vU.x*2.0-1.0), 2.0)); gl_FragColor = vec4(0.56,0.78,0.91,a); }', side: THREE.DoubleSide });
for (let i = 0; i < 3; i++) { const a = i / 3 * Math.PI * 2 + 0.5; const h = IY - IR * 0.9 - 0.5; const c = new THREE.Mesh(new THREE.CylinderGeometry(0.18, 0.5, h, 16, 1, true), beamM); c.position.set(-1.6 + Math.cos(a) * 1.4, h / 2, -0.2 + Math.sin(a) * 1.4); scene.add(c); }

// waterfall: ribbon falling off the lip at +x
const fallTex = P.ctex(128, 256, (g, w, h) => {
  g.clearRect(0, 0, w, h);
  for (let i = 0; i < 260; i++) { const x = rand() * w; const a = rr(0.15, 0.7); g.strokeStyle = `rgba(${pick(['255,255,255', '200,230,255', '160,210,240'])},${a})`; g.lineWidth = rr(1, 4); const y0 = rand() * h * 0.3; g.beginPath(); g.moveTo(x, y0); g.lineTo(x + rr(-2, 2), y0 + rr(h * 0.4, h)); g.stroke(); }
  const gr_ = g.createLinearGradient(0, 0, w, 0); gr_.addColorStop(0, 'rgba(0,0,0,1)'); gr_.addColorStop(0.15, 'rgba(0,0,0,0)'); gr_.addColorStop(0.85, 'rgba(0,0,0,0)'); gr_.addColorStop(1, 'rgba(0,0,0,1)');
  g.globalCompositeOperation = 'destination-out'; g.fillStyle = gr_; g.fillRect(0, 0, w, h);
}, { rep: [1, 2] });
function ribbon(x0, y0, z0, width, drop, out, layerOff = 0) {
  const segs = 30, pos = [], uv = [], idx = [];
  for (let i = 0; i <= segs; i++) {
    const t = i / segs; const z = z0 + out * Math.sqrt(t) + t * 0.4 + layerOff, y = y0 - drop * t * t * 0.3 - drop * t * 0.7;
    const wv = width * (1 + t * 0.5);
    pos.push(x0 - wv / 2, y, z, x0 + wv / 2, y, z); uv.push(0, 1 - t, 1, 1 - t);
    if (i < segs) { const k = i * 2; idx.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); }
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); g.setIndex(idx); g.computeVertexNormals();
  return g;
}
const lipX = -1.6, lipZ = -0.2 + IR * 0.93, lipY = IY + 0.02;
for (const [off, op, wv] of [[0, 0.95, 0.75], [0.07, 0.6, 0.95], [-0.06, 0.55, 0.6]]) {
  const m = new THREE.MeshStandardMaterial({ map: fallTex, color: 0xe8f6ff, emissive: 0x6aa8d0, emissiveIntensity: 0.35, transparent: true, opacity: op, depthWrite: false, side: THREE.DoubleSide, roughness: 0.2 });
  const f = new THREE.Mesh(ribbon(lipX, lipY, lipZ, wv, IY, 0.9, off), m); scene.add(f);
}
// splash: mist sprites + foam rings where it lands
const landX = lipX, landZ = lipZ + 1.3;
const mistM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0xe8f6ff, transparent: true, opacity: 0.45, depthWrite: false });
for (let i = 0; i < 14; i++) { const s = new THREE.Sprite(mistM.clone()); s.material.opacity = rr(0.2, 0.5); const sc = rr(0.6, 1.8); s.scale.set(sc, sc, 1); s.position.set(landX + rr(-0.8, 0.8), rr(0.1, 1.2), landZ + rr(-0.8, 0.8)); scene.add(s); }
for (let i = 0; i < 4; i++) { const r = new THREE.Mesh(new THREE.RingGeometry(0.4 + i * 0.45, 0.48 + i * 0.45, 40), new THREE.MeshBasicMaterial({ color: 0xd8f0ff, transparent: true, opacity: 0.5 - i * 0.1 })); r.rotation.x = -Math.PI / 2; r.position.set(landX, 0.06, landZ); scene.add(r); }
L.pointGlow(scene, landX, 1, landZ, 0x8fc8e8, 3, 5);

// lakeside village and dock
for (const [a, w] of [[2.2, 1.8], [2.75, 1.6], [3.4, 2.0], [4.0, 1.7], [5.9, 1.9], [0.4, 1.5]]) { const b = L.building({ w, h: rr(1.4, 2.2), d: 1.5, wall: pick([[180, 150, 110], [140, 100, 70], [160, 130, 100], [120, 90, 70]]), lit: 0.8, roof: 'pitched', key: 'lk' + a }); b.position.set(Math.cos(a) * (gr - 1.8), 0, Math.sin(a) * (gr - 1.8)); b.rotation.y = -a - Math.PI / 2; scene.add(b); }
{ const dock = box(0.8, 0.1, 2.6, M.wood(), LK.x - 1.5, 0.12, LK.z + LR - 0.4); scene.add(dock); for (const z of [-1, 0, 1]) for (const x of [-0.35, 0.35]) scene.add(cyl(0.05, 0.05, 0.5, M.wood(), 5, LK.x - 1.5 + x, 0, LK.z + LR - 0.4 + z));
  const boatG = new THREE.Group(); boatG.position.set(LK.x - 0.6, 0.1, LK.z + LR - 1.6); boatG.rotation.y = 0.3; scene.add(boatG); const hb = new THREE.Mesh(new THREE.CapsuleGeometry(0.25, 0.9, 4, 10), M.wood()); hb.rotation.x = Math.PI / 2; hb.scale.set(1, 1, 0.5); boatG.add(hb); L.shadowAll(boatG); }
for (let i = 0; i < 9; i++) { const a = rand() * 6.28; const r = rr(LR + 1, gr - 3); const p = L.person({ hat: pick(['hair', 'cap', 'flat']) }); p.position.set(LK.x + Math.cos(a) * r * 0.9, 0, LK.z + Math.sin(a) * r * 0.9); if (Math.hypot(p.position.x, p.position.z) > gr - 0.6) continue; p.rotation.y = rand() * 6; scene.add(p); }
for (const [x, z, h, sd] of [[7.5, -4, 2.6, 1], [-8.5, -3.5, 2.8, 2], [8.2, 3.6, 2.2, 3], [-6, -7, 2.4, 4], [3.5, -8.2, 2.5, 5]]) { L.seed(600 + sd); const t = P.tree({ h, trunkR: 0.14, levels: 2, leaves: 150, leafSize: 0.18, clumpR: 0.55 }); t.position.set(x, 0, z); scene.add(t); }
scene.add(P.grassTufts(gr - 0.3, 4000, (x, z) => Math.hypot(x - LK.x, z - LK.z) > LR + 0.8));
L.pointGlow(scene, -1.6, IY + 1.5, -0.2, 0xffb060, 3, 6);

camera.position.set(2, 15, 46);
camera.lookAt(0, 2.8, 0);
P.finish(S);
