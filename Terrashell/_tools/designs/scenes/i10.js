// I10 Drifter -> background scenery: a slow herd of small translucent space-drifters passing far behind
// a Terrashell farm town, so they read as ambient wildlife at a distance, not a focal object.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 1010, exposure: 0.78, key: 1.4, size: 22 });
const { scene, camera } = S;
// foreground Terrashell for scale
{
  const T = P.terrashell({ R: 6.5, cut: 0.22, ground: 'grass', base: 'rock', baseDepth: 1.3 });
  T.g.position.set(-5.5, -2.5, 0); scene.add(T.g); const gr = T.groundR;
  for (let i = 0; i < 6; i++) { const a = i / 6 * 6.28 + 0.3, r = rr(1.6, gr - 1.6); const hg = new THREE.Group(); hg.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); hg.rotation.y = -a; T.g.add(hg); const hh = rr(0.7, 1.0);
    hg.add(box(1.0, hh, 0.8, P.detailMat({ color: pick([0xc8b090, 0xa88a6c]), roughness: 0.85 }, { tex: P.detail.masonry(), scale: 2, bump: 0.5 }), 0, hh / 2, 0));
    const rf = new THREE.Mesh(new THREE.ConeGeometry(0.75, 0.55, 4), M.copper()); rf.position.y = hh + 0.27; rf.rotation.y = Math.PI / 4; hg.add(rf); hg.add(box(0.18, 0.16, 0.03, L.M.lampGlow(0xffd090), 0.2, hh * 0.6, 0.41)); }
  for (let i = 0; i < 4; i++) { L.seed(1010 + i); const tr = P.tree({ h: rr(1.6, 2.2), trunkR: 0.1, levels: 3, leaves: 220, leafSize: 0.16, clumpR: 0.55 }); const a = rand() * 6.28, r = rr(0.5, gr - 1.2); tr.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); T.g.add(tr); }
  T.g.add(P.grassTufts(gr - 0.3, 300, () => true, 0));
  for (let i = 0; i < 5; i++) { const p = L.person(); p.scale.setScalar(0.7); const a = rand() * 6.28, r = rr(1, gr - 1); p.position.set(Math.cos(a) * r, 0, Math.sin(a) * r); p.rotation.y = 2.2; T.g.add(p); }
}
// drifters: bell + skirt + trailing tentacles, additive translucency with a faint inner glow
const bellM = (c) => new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending, uniforms: { c: { value: new THREE.Color(c) } },
  vertexShader: 'varying vec3 vN; varying vec3 vV; varying vec2 vU; void main(){ vU=uv; vec4 mv=modelViewMatrix*vec4(position,1.); vN=normalize(normalMatrix*normal); vV=normalize(-mv.xyz); gl_Position=projectionMatrix*mv; }',
  fragmentShader: 'uniform vec3 c; varying vec3 vN; varying vec3 vV; varying vec2 vU; void main(){ float f=pow(1.-abs(dot(vN,vV)),2.0); float rib=0.6+0.4*pow(abs(sin(vU.x*3.14159*8.)),6.); gl_FragColor=vec4(c*(0.08+f*0.6)*rib,1.); }' });
const tentM = (c) => new THREE.MeshBasicMaterial({ color: c, transparent: true, opacity: 0.22, blending: THREE.AdditiveBlending, depthWrite: false });
function drifter(s, col) {
  const g = new THREE.Group();
  const pts = []; for (let i = 0; i <= 16; i++) { const t = i / 16; pts.push(new THREE.Vector2(Math.sin(t * Math.PI * 0.55) * (1 + 0.12 * Math.sin(t * 9)), Math.cos(t * Math.PI * 0.55) * 0.8)); }
  g.add(new THREE.Mesh(new THREE.LatheGeometry(pts, 32), bellM(col)));
  const core = P.glowSprite(col, 1.1, 0.45); core.position.y = 0.3; g.add(core);
  for (let k = 0; k < 9; k++) { const a = k / 9 * 6.28, r0 = rr(0.35, 0.85); const cp = []; for (let j = 0; j <= 10; j++) { const t = j / 10; cp.push(new THREE.Vector3(Math.cos(a) * r0 * (1 - t * 0.4) + Math.sin(t * 5 + k) * 0.2 * t, -t * rr(2.6, 4.2), Math.sin(a) * r0 * (1 - t * 0.4) + Math.cos(t * 4 + k) * 0.2 * t)); }
    g.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(cp), 24, 0.025, 4), tentM(col))); }
  for (let k = 0; k < 4; k++) { const cp = []; for (let j = 0; j <= 8; j++) { const t = j / 8; cp.push(new THREE.Vector3(Math.sin(t * 6 + k * 2) * 0.25, 0.1 - t * 2.0, Math.cos(t * 5 + k) * 0.25)); } g.add(new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(cp), 16, 0.08, 6), tentM(col))); }
  g.scale.setScalar(s); return g;
}
const cols = [0x7fd8ff, 0x9fb8ff, 0x8fffe0, 0xc8a8ff];
const herd = [[6, 6, -26, 1.0], [10, 8.5, -30, 0.8], [3, 9.5, -34, 0.65], [13, 5, -36, 0.6], [8, 11.5, -40, 0.5], [16, 9, -44, 0.45], [1, 4.5, -40, 0.42], [19, 6.5, -50, 0.35], [12, 13, -52, 0.3]];
herd.forEach(([x, y, z, s], i) => { const d = drifter(s, cols[i % 4]); d.position.set(x, y, z); d.rotation.set(rr(-0.25, 0.1), rand() * 6, rr(-0.35, -0.15)); scene.add(d); });
// faint drift trail of motes behind the herd
for (let i = 0; i < 60; i++) { const t = rand(); const sp = P.glowSprite(pick(cols), rr(0.15, 0.4), rr(0.15, 0.4)); sp.position.set(-6 + t * 30 + rr(-2, 2), 4 + t * 6 + rr(-2, 2), -24 - t * 26 + rr(-3, 3)); scene.add(sp); }
// distant nebula haze to sit them in the background
{ const hz = P.glowSprite(0x203a60, 60, 0.35); hz.position.set(10, 8, -70); scene.add(hz); }
L.shadowAll(scene); scene.traverse(o => { if (o.isSprite || o.material?.blending === THREE.AdditiveBlending) o.castShadow = false; });
camera.position.set(3, 8, 44);
camera.lookAt(1, 1.5, -10);
P.finish(S);
