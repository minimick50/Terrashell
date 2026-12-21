// I7 Frozen chapel: a hidden discovery sealed in a frosted Terrashell. The crypt beneath the chapel is open and the reward shows:
// an ancient drive core frozen in a block of ice, plus a cache of cryo-crystals.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 707, exposure: 0.8, key: 1.6, size: 16, warm: 0xfff0e0, fill: 0x88aaff, fillI: 0.55 });
const { scene, camera } = S;

const T = P.terrashell({ R: 11.5, cut: 0.22, ground: 'snow', base: 'rock', baseDepth: 0.9, glass: { tint: 0xb8d8f0, rim: 0xe8f4ff, frost: 0.9 } });
scene.add(T.g);
const gr = T.groundR;
const iceM = P.detailMat({ color: 0x9fd0f0, emissive: 0x2a70c0, emissiveIntensity: 0.35, roughness: 0.12, metalness: 0.1, transparent: true, opacity: 0.88 }, { tex: P.detail.ice(), scale: 0.8, bump: 1.0, mixAmt: 0.35 });
const snowM = P.snowMat();

// chapel: nave + apse + bell spire with a stopped clock
const C = new THREE.Group(); C.position.set(-0.5, 0, -2.2); C.scale.setScalar(0.85); scene.add(C);
{
  const nave = P.necroHouse({ w: 5.4, h: 3.0, d: 3.2, lit: 0.6, blue: true }); nave.rotation.y = Math.PI / 2; C.add(nave);
  const tower = new THREE.Group(); tower.position.set(0, 0, 3.2); C.add(tower);
  const st = P.detailMat({ color: 0x8a8a90, roughness: 0.9 }, { tex: P.detail.masonry(), scale: 0.9, bump: 1.4, mixAmt: 0.5 });
  tower.add(box(1.8, 5.4, 1.8, st, 0, 2.7, 0));
  tower.add(box(2.0, 0.2, 2.0, st, 0, 5.4, 0));
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) tower.add(box(0.3, 5.6, 0.3, st, sx * 0.95, 2.8, sz * 0.95));
  const clock = cyl(0.6, 0.6, 0.08, new THREE.MeshStandardMaterial({ color: 0xe8e0c8, emissive: 0x405870, emissiveIntensity: 0.5 }), 24, 0, 4.4, 0.92); clock.rotation.x = Math.PI / 2; tower.add(clock);
  const rim = new THREE.Mesh(new THREE.TorusGeometry(0.62, 0.06, 6, 24), M.brass()); rim.position.set(0, 4.4, 0.96); tower.add(rim);
  for (let i = 0; i < 12; i++) { const a = i / 12 * 6.28; tower.add(box(0.03, 0.1, 0.02, M.black(), Math.cos(a) * 0.5, 4.4 + Math.sin(a) * 0.5, 0.98)); }
  { const h1 = box(0.04, 0.4, 0.02, M.black(), 0.1, 4.55, 1.0); h1.rotation.z = -0.5; tower.add(h1); const h2 = box(0.03, 0.5, 0.02, M.black(), -0.15, 4.6, 1.0); h2.rotation.z = 0.6; tower.add(h2); }
  // belfry + spire
  tower.add(box(1.5, 1.3, 1.5, M.black(), 0, 6.1, 0));
  for (const sx of [-1, 1]) for (const sz of [-1, 1]) tower.add(box(0.22, 1.3, 0.22, st, sx * 0.7, 6.1, sz * 0.7));
  tower.add(cyl(0.35, 0.45, 0.5, M.brass(), 12, 0, 6.0, 0));
  const sp = new THREE.Mesh(new THREE.ConeGeometry(1.2, 3.4, 4), P.slate()); sp.position.y = 8.5; sp.rotation.y = Math.PI / 4; tower.add(sp);
  tower.add(box(0.06, 0.7, 0.06, M.brass(), 0, 10.5, 0)); tower.add(box(0.4, 0.06, 0.06, M.brass(), 0, 10.6, 0));
  // snow on roofs + icicles
  const capN = box(3.3, 0.18, 5.8, snowM, 0, 3.15, 0); C.add(capN);
  for (let i = 0; i < 30; i++) { const ic = new THREE.Mesh(new THREE.ConeGeometry(rr(0.03, 0.07), rr(0.2, 0.6), 5), iceM); ic.rotation.x = Math.PI; const side = rand() < 0.5 ? -1 : 1; ic.position.set(side * 1.72, 2.85, rr(-2.6, 2.6)); C.add(ic); }
  L.shadowAll(C);
}
// ice crystal clusters overtaking the chapel grounds
function crystals(x, z, n, s = 1) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  for (let i = 0; i < n; i++) {
    const h = rr(0.6, 2.2) * s, r = rr(0.12, 0.3) * s;
    const geo = new THREE.CylinderGeometry(r, r, h, 6); geo.translate(0, h / 2, 0);
    const tip = new THREE.ConeGeometry(r, r * 2.2, 6); tip.translate(0, h + r * 1.1, 0);
    const c = new THREE.Group(); c.add(new THREE.Mesh(geo, iceM)); c.add(new THREE.Mesh(tip, iceM));
    c.rotation.set(rr(-0.6, 0.6), rand() * 6, rr(-0.6, 0.6)); c.position.set(rr(-0.4, 0.4) * s, 0, rr(-0.4, 0.4) * s); g.add(c);
  }
  return g;
}
crystals(-5.6, -2.0, 9, 1.2); crystals(4.8, -3.8, 8, 1.1); crystals(-3.6, 4.6, 6, 0.9); crystals(6.4, 2.6, 6, 0.8); crystals(1.8, -6.6, 7, 1.0);
// snow-laden pines
for (const [x, z, h] of [[-6.6, 1.6, 2.6], [-4.4, -5.6, 3.0], [5.8, -1.0, 2.4], [3.6, -7.0, 2.2], [-7.4, -2.8, 2.0], [7.2, 4.4, 1.8]]) {
  const g = new THREE.Group(); g.position.set(x, 0, z); scene.add(g);
  g.add(cyl(0.1, 0.14, h * 0.3, M.wood(), 6, 0, h * 0.15, 0));
  for (let k = 0; k < 4; k++) { const r = (0.9 - k * 0.18) * h * 0.4; const y = h * 0.25 + k * h * 0.2; g.add(new THREE.Mesh(new THREE.ConeGeometry(r, h * 0.35, 9), new THREE.MeshStandardMaterial({ color: 0x24402e, roughness: 0.9 }))); g.children.at(-1).position.y = y + h * 0.17; const sn = new THREE.Mesh(new THREE.ConeGeometry(r * 0.85, h * 0.14, 9), snowM); sn.position.y = y + h * 0.29; g.add(sn); }
  L.shadowAll(g);
}
// snow drifts
for (let i = 0; i < 16; i++) { const a = rand() * 6.28, r = rr(3, gr - 0.6); const s = new THREE.Mesh(new THREE.SphereGeometry(1, 12, 6), snowM); s.scale.set(rr(0.6, 1.5), rr(0.15, 0.35), rr(0.5, 1.1)); s.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); s.receiveShadow = true; scene.add(s); }

// THE REWARD: crypt hatch thrown open in front of the chapel, stairs down, and the frozen drive core on a plinth
const R = new THREE.Group(); R.position.set(0.6, 0, 3.4); scene.add(R);
{
  const st = P.necroStoneRaw();
  R.add(box(2.6, 0.18, 2.0, st, 0, 0.09, 0));
  R.add(box(1.6, 0.2, 1.1, L.M.lampGlow(0x70c8ff), 0, 0.1, 0));
  const lid = box(1.7, 0.14, 1.2, st, 0, 0.75, -0.95); lid.rotation.x = -1.2; R.add(lid);
  for (let i = 0; i < 4; i++) R.add(box(1.4, 0.06, 0.22, st, 0, 0.06 - i * 0.0, 0.42 - i * 0.24));
  // plinth with ice block
  const pl = new THREE.Group(); pl.position.set(-2.3, 0, 3.0); pl.scale.setScalar(2); R.add(pl);
  pl.add(cyl(0.75, 0.9, 0.45, st, 8, 0, 0.22, 0)); pl.add(cyl(0.6, 0.7, 0.3, P.glyphMat(0x70c8ff), 8, 0, 0.6, 0));
  const core = new THREE.Group(); core.position.y = 1.55; pl.add(core);
  core.add(new THREE.Mesh(new THREE.SphereGeometry(0.3, 16, 12), new THREE.MeshStandardMaterial({ color: 0x40a0ff, emissive: 0x3090ff, emissiveIntensity: 2.6 }))); const cg = P.glowSprite(0x3aa0ff, 1.6, 0.55); cg.renderOrder = 20; core.add(cg);
  for (const [rx, ry] of [[0, 0], [Math.PI / 2, 0], [0.8, 0.8]]) { const t = new THREE.Mesh(new THREE.TorusGeometry(0.48, 0.06, 8, 32), M.brass()); t.rotation.set(rx, ry, 0); core.add(t); }
  for (const s of [-1, 1]) { const n = cyl(0.18, 0.25, 0.35, M.copper(), 12, 0, s * 0.62, 0); core.add(n); }
  const block = new THREE.Mesh(new THREE.BoxGeometry(1.5, 1.7, 1.5), new THREE.MeshStandardMaterial({ color: 0xbfe6ff, emissive: 0x3080d0, emissiveIntensity: 0.25, roughness: 0.08, transparent: true, opacity: 0.22, depthWrite: false }));
  block.position.y = 1.55; block.rotation.y = 0.3; pl.add(block);
  const edges = new THREE.LineSegments(new THREE.EdgesGeometry(block.geometry), new THREE.LineBasicMaterial({ color: 0xe0f4ff, transparent: true, opacity: 0.7 })); edges.position.copy(block.position); edges.rotation.copy(block.rotation); pl.add(edges);
  const gl = P.glowSprite(0x80d0ff, 2.4, 0.35); gl.position.y = 1.55; pl.add(gl);
  L.pointGlow(scene, R.position.x - 2.3, 3.2, R.position.z + 3.0 + 1.2, 0x80c8ff, 9, 9);
  // resource cache: opened crate of cryo crystals
  const cr = new THREE.Group(); cr.position.set(1.9, 0, 3.2); cr.rotation.y = -0.35; cr.scale.setScalar(2); R.add(cr);
  cr.add(box(1.0, 0.55, 0.7, M.wood(), 0, 0.28, 0)); for (const x of [-0.5, 0.5]) cr.add(box(0.06, 0.58, 0.74, M.brass(), x, 0.29, 0));
  const lid2 = box(1.0, 0.06, 0.7, M.wood(), 0, 0.75, -0.4); lid2.rotation.x = -1.1; cr.add(lid2);
  for (let i = 0; i < 7; i++) { const c = new THREE.Mesh(new THREE.OctahedronGeometry(rr(0.1, 0.18), 0), new THREE.MeshStandardMaterial({ color: 0x9fe8ff, emissive: 0x40b0ff, emissiveIntensity: 2.0, roughness: 0.1 })); c.scale.y = 1.8; c.position.set(rr(-0.35, 0.35), 0.62, rr(-0.2, 0.2)); c.rotation.z = rr(-0.5, 0.5); cr.add(c); }
  const cg2 = P.glowSprite(0x60c0ff, 1.4, 0.4); cg2.position.set(0, 0.75, 0); cr.add(cg2);
  L.pointGlow(scene, R.position.x + 1.9, 2.2, R.position.z + 3.2 + 0.8, 0x70c8ff, 5, 6);
  L.shadowAll(R); R.traverse(o => { if (o.isSprite || o.isLineSegments) o.castShadow = false; });
}
// light shafts falling through the frosted dome onto the reward
{
  const shaftM = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending,
    vertexShader: 'varying vec2 vU; varying vec3 vN; varying vec3 vV; void main(){ vU=uv; vec4 mv=modelViewMatrix*vec4(position,1.); vN=normalize(normalMatrix*normal); vV=normalize(-mv.xyz); gl_Position=projectionMatrix*mv; }',
    fragmentShader: 'varying vec2 vU; varying vec3 vN; varying vec3 vV; void main(){ float e=pow(abs(dot(vN,vV)),1.5); float a=smoothstep(0.,0.06,vU.y)*smoothstep(1.,0.6,vU.y)*e*0.2; gl_FragColor=vec4(0.62,0.85,1.0,a); }' });
  for (const [x, z, rt, rb] of [[R.position.x - 2.3, R.position.z + 3.0, 0.5, 2.0], [R.position.x + 1.9, R.position.z + 3.2, 0.4, 1.5]]) {
    const sh = new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, 7.5, 32, 1, true), shaftM); sh.position.set(x, 3.75, z); scene.add(sh);
    const pool = P.glowSprite(0x80c8ff, rb * 2.2, 0.25); pool.position.set(x, 0.1, z); scene.add(pool);
  }
  const hatch = P.glowSprite(0x70c8ff, 1.8, 0.4); hatch.position.set(R.position.x, 0.5, R.position.z); scene.add(hatch);
}
// footprints in the snow leading to the find (an explorer's lander outside)
for (let i = 0; i < 16; i++) { const t = i / 15; const f = box(0.12, 0.02, 0.22, L.mat('fp', { color: 0x8fa0b8, roughness: 1 }), 4.4 + t * 4.0 + (i % 2) * 0.15, 0.02, 7.6 + t * 1.6); f.rotation.y = -0.6; scene.add(f); }
{ const p = L.person({ hat: 'hard' }); p.position.set(4.6, 0, 7.4); p.rotation.y = -1.9; p.children[4].material = L.M.cloth(0xd06030); scene.add(p); }
L.pointGlow(scene, -0.5, 2, 0.5, 0x8fb8ff, 3, 8);

camera.position.set(2, 12, 37);
camera.lookAt(0, 1.8, 2.0);
P.finish(S);
