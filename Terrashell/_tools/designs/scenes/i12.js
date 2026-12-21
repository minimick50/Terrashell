// I12 Monolith -> Ancient beacon / data obelisk: segmented stone column split open around a glowing data core,
// counter-rotating brass rings, glyph channels, orbiting shards, an upward signal pulse, stepped base on a rock.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 1212, exposure: 0.8, key: 1.5, size: 20, bloom: [0.55, 0.45, 0.85] });
const { scene, camera } = S;
const brass = M.brass(), dm = M.darkMetal();
const stone = P.detailMat({ color: 0x5c6470, roughness: 0.85, metalness: 0.05 }, { tex: P.detail.masonry(), scale: 0.9, bump: 1.4, mixAmt: 0.6 });
const stoneDk = P.detailMat({ color: 0x3a4048, roughness: 0.9 }, { tex: P.detail.rock(), scale: 0.8, bump: 2.0, mixAmt: 0.6 });
const glyph = P.glyphMat ? P.glyphMat(0x8fd8ff) : L.M.lampGlow(0x8fd8ff);
const G = new THREE.Group(); scene.add(G); G.position.y = -6;

// rock island
{
  const geo = P.rockGeo(7.5, { detail: 6, seed: 12, rough: 0.25, freq: 1.3, flatTop: 0, bottomDepth: 1.0, taper: 0.8, stretch: [1, 0.55, 1], colorFn: P.strataColors([[0.27, 0.29, 0.32], [0.2, 0.21, 0.24], [0.34, 0.35, 0.37], [0.23, 0.22, 0.23]], 0, 4) });
  const r = new THREE.Mesh(geo, P.rockMat()); r.position.y = -0.05; G.add(r);
}
// stepped base: three octagonal tiers with glyph channels
let y = 0.0;
for (const [rad, h] of [[5.0, 0.6], [4.0, 0.55], [3.0, 0.5]]) {
  const t = cyl(rad, rad + 0.15, h, stone, 8, 0, y + h / 2, 0); G.add(t);
  const ch = new THREE.Mesh(new THREE.TorusGeometry(rad + 0.02, 0.035, 4, 8), glyph); ch.rotation.x = Math.PI / 2; ch.rotation.z = Math.PI / 8; ch.position.y = y + h * 0.55; G.add(ch);
  y += h;
}
// stairs on the front
for (let i = 0; i < 6; i++) G.add(box(1.6, 0.27, 0.5, stone, 0, i * 0.275 + 0.13, 5.4 - i * 0.42));
// the obelisk: four stacked segments, the middle split open on the front to show the core
const baseY = y, colW = 1.5;
const seg = (y0, h, w0, w1) => { const g = new THREE.CylinderGeometry(w1 * 0.7071, w0 * 0.7071, h, 4, 1); g.rotateY(Math.PI / 4); const m = new THREE.Mesh(g, stone); m.position.y = y0 + h / 2; return m; };
G.add(seg(baseY, 2.2, colW * 1.25, colW * 1.15));
// split section: two halves pulled apart
const coreY0 = baseY + 2.5, coreH = 3.2;
for (const s of [-1, 1]) { const h = box(colW * 0.42, coreH, colW * 1.1, stone, s * (colW * 0.62), coreY0 + coreH / 2, 0); G.add(h);
  for (let k = 0; k < 5; k++) G.add(box(0.05, 0.36, 0.03, glyph, s * colW * 0.62, coreY0 + 0.4 + k * 0.6, colW * 0.56)); }
G.add(box(colW * 1.1, 0.3, colW * 1.15, stoneDk, 0, coreY0 - 0.15, 0));
G.add(box(colW * 1.1, 0.3, colW * 1.15, stoneDk, 0, coreY0 + coreH + 0.15, 0));
// data core: stacked glowing crystal lattice plates
{
  const cm = new THREE.MeshStandardMaterial({ color: 0x9fe4ff, emissive: 0x58c8ff, emissiveIntensity: 2.4, roughness: 0.1, transparent: true, opacity: 0.85 });
  for (let k = 0; k < 9; k++) { const p = box(0.55, 0.08, 0.55, cm, 0, coreY0 + 0.3 + k * 0.33, 0); p.rotation.y = k * 0.35; G.add(p); }
  const rod = cyl(0.09, 0.09, coreH, cm, 8, 0, coreY0 + coreH / 2, 0); G.add(rod);
  const sp = P.glowSprite(0x7fd0ff, 3.4, 0.8); sp.position.set(0, coreY0 + coreH / 2, 0.3); G.add(sp);
  const pl = new THREE.PointLight(0x7fd0ff, 25, 14, 1.6); pl.position.set(0, coreY0 + coreH / 2, 1.2); G.add(pl);
}
// upper segments and capstone
const upY = coreY0 + coreH + 0.3;
G.add(seg(upY, 2.4, colW * 1.1, colW * 0.95));
G.add(seg(upY + 2.4, 1.6, colW * 0.95, colW * 0.75));
const capY = upY + 4.0;
{ const cg = new THREE.ConeGeometry(colW * 0.75 * 0.7071 * 1.0, 1.4, 4); cg.rotateY(Math.PI / 4); const c = new THREE.Mesh(cg, stoneDk); c.position.y = capY + 0.7; G.add(c);
  const lens = new THREE.Mesh(new THREE.OctahedronGeometry(0.35), new THREE.MeshStandardMaterial({ color: 0xcff0ff, emissive: 0x8fd8ff, emissiveIntensity: 3 })); lens.position.y = capY + 1.7; G.add(lens);
  const ls = P.glowSprite(0x9fe0ff, 2.6, 0.9); ls.position.y = capY + 1.7; G.add(ls); }
// glyph columns on the upper faces
for (let f = 0; f < 4; f++) { const a = f * Math.PI / 2; for (let k = 0; k < 7; k++) { const w = k % 2 ? 0.28 : 0.16; const g = box(w, 0.07, 0.03, glyph, 0, upY + 0.3 + k * 0.5, 0); const r = colW * 0.52 - k * 0.018; g.position.x = Math.sin(a) * r; g.position.z = Math.cos(a) * r; g.rotation.y = a; G.add(g); } }
// counter-rotating brass rings around the core section, tilted, with node lamps
for (const [r, tx, tz, n] of [[2.0, 1.15, 0.35, 8], [2.5, 0.75, -0.45, 10], [3.0, 1.5, 0.15, 12]]) {
  const rg = new THREE.Group(); rg.position.y = coreY0 + coreH / 2; rg.rotation.set(tx, 0, tz); G.add(rg);
  const t = new THREE.Mesh(new THREE.TorusGeometry(r, 0.08, 10, 96), brass); rg.add(t);
  const t2 = new THREE.Mesh(new THREE.TorusGeometry(r, 0.025, 6, 96), glyph); t2.position.z = 0.09; rg.add(t2);
  for (let i = 0; i < n; i++) { const a = i / n * 6.283; const nd = box(0.2, 0.2, 0.25, dm, Math.cos(a) * r, Math.sin(a) * r, 0); nd.rotation.z = a; rg.add(nd); if (i % 2 === 0) { const l = cyl(0.05, 0.05, 0.27, glyph, 6, Math.cos(a) * r, Math.sin(a) * r, 0); l.rotation.x = Math.PI / 2; rg.add(l); } }
}
// orbiting stone shards with glyph faces
for (let i = 0; i < 9; i++) {
  const a = i / 9 * 6.283 + 0.3, r = rr(3.8, 4.6), yy = coreY0 + rr(-1.5, 4.5);
  const geo = P.rockGeo(rr(0.3, 0.55), { detail: 2, seed: 50 + i, rough: 0.35, stretch: [0.6, 1.6, 0.6] });
  const s = new THREE.Mesh(geo, stoneDk); s.position.set(Math.cos(a) * r, yy, Math.sin(a) * r); s.rotation.set(rr(-0.4, 0.4), rand() * 6, rr(-0.4, 0.4)); G.add(s);
  const gl = box(0.05, 0.4, 0.02, glyph, 0, 0, 0); gl.position.copy(s.position).multiplyScalar(0.94); gl.position.y = yy; gl.rotation.y = -a + Math.PI / 2; G.add(gl);
}
// upward signal pulse: beam column plus expanding rings
{
  const bm = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, uniforms: {},
    vertexShader: 'varying vec2 vU; void main(){ vU=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
    fragmentShader: 'varying vec2 vU; void main(){ float a=(1.-vU.y)*0.55*(0.6+0.4*sin(vU.y*60.)); gl_FragColor=vec4(0.5,0.85,1.0,a); }' });
  const beam = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.3, 14, 16, 1, true), bm); beam.position.y = capY + 1.9 + 7; G.add(beam);
  for (let k = 0; k < 4; k++) { const rg = new THREE.Mesh(new THREE.TorusGeometry(0.7 + k * 0.55, 0.03, 6, 64), new THREE.MeshBasicMaterial({ color: 0x8fd8ff, transparent: true, opacity: 0.8 - k * 0.17 })); rg.rotation.x = Math.PI / 2; rg.position.y = capY + 2.6 + k * 1.6; G.add(rg); }
}
// scattered broken stones and a small survey drone for scale
for (let i = 0; i < 10; i++) { const a = rand() * 6.28, r = rr(5.3, 6.6); const b = box(rr(0.3, 0.7), rr(0.2, 0.4), rr(0.3, 0.6), stone, Math.cos(a) * r, 0.15, Math.sin(a) * r); b.rotation.set(rr(-0.3, 0.3), rand() * 3, rr(-0.3, 0.3)); G.add(b); }
{ const d = new THREE.Group(); d.position.set(4.6, 6.5, 4.0); G.add(d); d.add(new THREE.Mesh(new THREE.SphereGeometry(0.25, 16, 12), M.metal())); for (const s of [-1, 1]) d.add(box(0.5, 0.04, 0.12, brass, s * 0.35, 0, 0)); const l = P.lamp(0xffd090, 0.06); l.position.set(0, -0.1, 0.25); d.add(l); }
L.shadowAll(G); G.traverse(o => { if (o.isSprite) o.castShadow = false; });
camera.position.set(5, 10, 44);
camera.lookAt(0, 0.6, 0);
P.finish(S);
