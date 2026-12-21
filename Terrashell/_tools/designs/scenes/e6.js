// E6 The Long Rib, body — segments in the head's bone-and-lamp style. No more grey cylinder:
// each vertebra is a bone cage around a glowing core, with spine, ribs and sinew joints that can snap.
// Shown: three joined segments and a fourth breaking away (the fight sheds them until only the head is left).
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand } = L;
L.seed(606);
const S = B.stage({ exposure: 0.75, bloom: [0.5, 0.45, 0.86], key: 1.3, warm: 0xffe8d0, fill: 0x8aa0d0, fillI: 0.5, size: 30 });
const { scene, camera } = S;
const bone = B.boneMat('lr', { rep: [1, 2], base: [226, 206, 188] });
const boneD = B.boneMat('lrD', { rep: [1, 1], base: [180, 158, 140] });
const sinew = L.mat('sinew', { map: L.tex.rust(), color: 0x8a4038, roughness: 0.6, metalness: 0.1 });
const CORE = 0xffb060;
const coreM = B.glowMat(CORE, 1.4), seamM = B.glowMat(0xff8a3a, 3);
const v3 = (x, y, z) => new THREE.Vector3(x, y, z);

function segment(i, torn = false) {
  const g = new THREE.Group(); // along z, length ~4.4
  // vertebral end plates
  for (const z of [-2.0, 2.0]) {
    const pl = B.lathe([[0, -0.35], [1.3, -0.35], [1.45, -0.15], [1.4, 0.15], [1.2, 0.35], [0, 0.35]], boneD, 28); pl.rotation.x = Math.PI / 2; pl.position.z = z; g.add(pl);
    g.add(B.ring(1.42, 0.08, bone, 40, 6)); g.children.at(-1).position.z = z;
    for (let k = 0; k < 10; k++) { const a = k / 10 * Math.PI * 2; g.add(B.mesh(new THREE.SphereGeometry(0.1, 6, 4), bone, Math.cos(a) * 1.25, Math.sin(a) * 1.25, z + Math.sign(z) * 0.32)); }
  }
  // bone cage bars between plates
  for (let k = 0; k < 9; k++) {
    const a = k / 9 * Math.PI * 2 + 0.17; const c = Math.cos(a), s = Math.sin(a);
    g.add(B.taperTube([[c * 1.15, s * 1.15, -1.8], [c * 1.45, s * 1.45, 0], [c * 1.15, s * 1.15, 1.8]], 0.2, 0.16, bone, 16, 8));
  }
  // glowing core inside (like the head's lamp)
  const core = B.mesh(new THREE.SphereGeometry(1.0, 24, 16), coreM); core.scale.set(1, 1, 1.5); g.add(core);
  const h = B.halo(CORE, 3.5, 0.3); g.add(h);
  // neural spine sweeping back with barbs
  g.add(B.taperTube([[0, 1.3, 0.8], [0, 2.6, 0.2], [0, 3.8, -1.0], [0, 4.4, -2.4]], 0.45, 0.04, bone, 30, 10));
  for (const t of [[0, 2.5, 0.25], [0, 3.4, -0.6]]) g.add(B.taperTube([t, [0, t[1] + 0.5, t[2] + 0.5]], 0.12, 0.02, bone, 6, 6));
  // transverse processes
  for (const sx of [-1, 1]) g.add(B.taperTube([[sx * 1.3, 0.3, 0.6], [sx * 2.2, 0.5, 0.2], [sx * 2.8, 0.2, -0.6]], 0.28, 0.05, bone, 16, 8));
  // ribs: three pairs wrapping down, with knuckles at the roots
  for (const [z, len] of [[1.3, 1.0], [0, 1.15], [-1.3, 0.95]]) for (const sx of [-1, 1]) {
    g.add(B.mesh(new THREE.SphereGeometry(0.28, 10, 8), boneD, sx * 1.4, 0.6, z));
    const pts = [[sx * 1.45, 0.6, z], [sx * 2.9 * len, 0.2, z - 0.2], [sx * 3.3 * len, -1.6, z - 0.5], [sx * 2.6 * len, -3.0, z - 0.6], [sx * 1.3 * len, -3.6, z - 0.4]];
    g.add(B.taperTube(pts, 0.22, 0.05, bone, 30, 8));
  }
  // fracture lines: glowing seams around each plate (where it will break)
  for (const z of [-2.38, 2.38]) { const sm = B.ring(1.0, 0.05, seamM, 40, 4); sm.position.z = z; g.add(sm); }
  return L.shadowAll(g);
}
// joint between two segments: ball + sinew bands
function joint(a, b, torn = false) {
  const g = new THREE.Group();
  const mid = a.clone().lerp(b, 0.5);
  g.add(B.mesh(new THREE.SphereGeometry(0.75, 20, 14), boneD, mid.x, mid.y, mid.z));
  g.add(B.mesh(new THREE.SphereGeometry(0.4, 12, 8), B.glowMat(0xff8a3a, 2.2), mid.x, mid.y + 0.45, mid.z));
  const dir = b.clone().sub(a).normalize(), up = v3(0, 1, 0), side = dir.clone().cross(up).normalize();
  for (let k = 0; k < 6; k++) {
    const ang = k / 6 * Math.PI * 2; const off = side.clone().multiplyScalar(Math.cos(ang) * 1.0).add(up.clone().multiplyScalar(Math.sin(ang) * 1.0));
    const p0 = a.clone().add(off), p1 = b.clone().add(off);
    if (!torn) g.add(B.tube([p0, mid.clone().add(off.clone().multiplyScalar(0.7)), p1], 0.11, sinew, 12, 6));
    else { // snapped sinew: two frayed stubs
      g.add(B.taperTube([p0, p0.clone().lerp(p1, 0.35).add(v3(rr(-0.3, 0.3), rr(-0.4, 0), rr(-0.3, 0.3)))], 0.11, 0.02, sinew, 8, 6));
      g.add(B.taperTube([p1, p1.clone().lerp(p0, 0.3).add(v3(rr(-0.3, 0.3), rr(-0.4, 0), rr(-0.3, 0.3)))], 0.11, 0.02, sinew, 8, 6));
    }
  }
  return L.shadowAll(g);
}
const root = new THREE.Group(); scene.add(root);
// a gentle S-curve of segments, head would be off to the +z side
const path = [v3(0, 0, 13), v3(1.4, 0.3, 6.8), v3(1.8, 0.4, 0.6), v3(0.6, 0.1, -5.6), v3(-1.0, -0.4, -12.0), v3(-4.5, -3.5, -19.5)];
const segs = [];
for (let i = 0; i < 4; i++) {
  const s = segment(i); const p = i === 3 ? path[4].clone().lerp(path[5], 0.5) : path[i].clone().lerp(path[i + 1], 0.5);
  s.position.copy(p); s.lookAt(i === 3 ? path[3] : path[i]); s.rotateY(Math.PI); s.rotateZ(i === 3 ? 0.5 : (i - 1) * 0.08);
  root.add(s); segs.push(s);
}
segs[3].rotateX(0.25);
// joints: 0-1, 1-2 intact; 2-3 torn (segment drifting away)
const jointPos = i => path[i + 1];
for (let i = 0; i < 2; i++) { const a = segs[i].position, b = segs[i + 1].position; root.add(joint(a.clone().lerp(b, 0.3), a.clone().lerp(b, 0.7))); }
root.add(joint(segs[2].position.clone().lerp(segs[3].position, 0.25), segs[2].position.clone().lerp(segs[3].position, 0.62), true));
// front stub where the next segment / head attaches
root.add(joint(segs[0].position.clone().add(v3(0, 0, 2.2)), segs[0].position.clone().add(v3(0, 0, 3.4))));
// break-away burst: bone chips, embers and a flare at the snapped joint
{
  const bp = segs[2].position.clone().lerp(segs[3].position, 0.45);
  const fl = B.halo(0xff9040, 5, 0.5); fl.position.copy(bp); root.add(fl);
  L.pointGlow(scene, bp.x, bp.y, bp.z, 0xff8a3a, 25, 12);
  for (let k = 0; k < 26; k++) { const c = new THREE.Mesh(new THREE.TetrahedronGeometry(rr(0.08, 0.3)), bone); c.position.copy(bp).add(v3(rr(-2.5, 2.5), rr(-2, 2.5), rr(-2.5, 2.5))); c.rotation.set(rand() * 3, rand() * 3, 0); root.add(c); }
  for (let k = 0; k < 30; k++) { const e = B.mesh(new THREE.SphereGeometry(rr(0.03, 0.08), 6, 4), B.glowMat(0xffa050, 4)); e.position.copy(bp).add(v3(rr(-3.5, 3.5), rr(-2.5, 3), rr(-3.5, 3.5))); root.add(e); }
}
camera.position.set(-42, 24, 10); camera.lookAt(0, -1.5, -3.0);
S.render();
L.done();
