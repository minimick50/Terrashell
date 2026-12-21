// I3 Bones -> the Reliquary: an Ossuary Choir town sealed in a Terrashell, held in a cage of carved bone-stone ribs on a skull-niche plinth.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 303, exposure: 0.85, key: 1.9, size: 22, fill: 0x88aacc, fillI: 0.5 });
const { scene, camera } = S;
const carved = P.detailMat({ color: 0x5a544a, roughness: 0.9 }, { tex: P.detail.masonry(), scale: 0.6, bump: 1.6, mixAmt: 0.55 }), raw = P.detailMat({ color: 0xb0a690, roughness: 0.85 }, { tex: P.detail.rock(), scale: 0.8, bump: 1.4, mixAmt: 0.45 }), verd = P.verdigris();

const T = P.terrashell({ R: 9, cut: 0.28, ground: 'bone', base: 'none', baseDepth: 0.55, glass: { tint: 0xa8e8c0, rim: 0xd8ffe8 } });
scene.add(T.g);
const town = new THREE.Group(); T.g.add(town);
P.necroTown(town, T.groundR, { houses: 16, graves: 40, people: 14, seed: 31, R: T.R, c: T.c });
const top = T.R - T.c;

// plinth: stacked carved drums with skull niches
const PL = new THREE.Group(); scene.add(PL);
const y0 = -T.bandH;
const drums = [[T.groundR * 0.95, T.groundR * 0.8, 1.2], [T.groundR * 0.78, T.groundR * 0.62, 1.4], [T.groundR * 0.6, T.groundR * 0.36, 1.6]];
let y = y0;
for (const [r0, r1, h] of drums) {
  const d = cyl(r1, r0, h, carved, 40, 0, y - h / 2, 0); PL.add(d);
  const t = new THREE.Mesh(new THREE.TorusGeometry(r0, 0.1, 6, 64), verd); t.rotation.x = Math.PI / 2; t.position.y = y - 0.05; PL.add(t);
  const n = Math.round(r0 * 2.2);
  for (let i = 0; i < n; i++) {
    const a = i / n * Math.PI * 2, rm = (r0 + r1) / 2 + 0.02, ym = y - h / 2;
    const niche = box(0.55, 0.65, 0.5, L.mat('niche', { color: 0x0a0806, roughness: 1 }), Math.cos(a) * rm, ym, Math.sin(a) * rm); niche.lookAt(0, ym, 0); PL.add(niche);
    const sk = new THREE.Mesh(new THREE.SphereGeometry(0.17, 10, 8), raw); sk.scale.set(1, 1.1, 0.95); sk.position.set(Math.cos(a) * (rm + 0.22), ym, Math.sin(a) * (rm + 0.22)); PL.add(sk);
    for (const s of [-1, 1]) { const e = P.lamp(P.NECRO.green, 0.03); const ta = a + s * 0.012 * (8 / rm); e.position.set(Math.cos(ta) * (rm + 0.37), ym + 0.03, Math.sin(ta) * (rm + 0.37)); PL.add(e); }
  }
  y -= h;
}
{ const tip = new THREE.Mesh(new THREE.ConeGeometry(drums[2][1], 2.6, 24), carved); tip.rotation.x = Math.PI; tip.position.y = y - 1.3; PL.add(tip); const l = P.lamp(P.NECRO.green, 0.25); l.position.y = y - 2.7; PL.add(l); }
L.shadowAll(PL);

// the cage: 6 carved ribs from the band up over the dome to a crown
const ribs = 6; const crownY = top + 1.6;
const ribGeo = (a) => {
  const pts = [];
  for (let i = 0; i <= 24; i++) {
    const t = i / 24; const ph = t * Math.PI / 2;
    const rr_ = (T.R + 0.55) * Math.cos(ph) * (1 - t * 0.05), yy = -T.c + (T.R + 0.55) * Math.sin(ph) + t * 0.9;
    pts.push(new THREE.Vector3(Math.cos(a) * rr_, yy - 0.9 * (1 - t) * 0.0, Math.sin(a) * rr_));
  }
  pts[0].y = -T.bandH * 0.5;
  return new THREE.CatmullRomCurve3(pts);
};
for (let i = 0; i < ribs; i++) {
  const a = i / ribs * Math.PI * 2;
  const curve = ribGeo(a);
  const tube = new THREE.Mesh(new THREE.TubeGeometry(curve, 60, 0.32, 10, false), raw); tube.castShadow = true; scene.add(tube);
  // carved ridges + verdigris bands + thorns along the rib
  for (let k = 1; k < 12; k++) {
    const t = k / 12, p = curve.getPoint(t), tg = curve.getTangent(t);
    const ring = new THREE.Mesh(new THREE.TorusGeometry(0.36, k % 3 === 0 ? 0.08 : 0.05, 6, 16), k % 3 === 0 ? verd : raw); ring.position.copy(p); ring.lookAt(p.clone().add(tg)); scene.add(ring);
    if (k % 2 === 0) { const th = new THREE.Mesh(new THREE.ConeGeometry(0.1, 0.55, 6), raw); th.position.copy(p).add(p.clone().setY(0).normalize().multiplyScalar(0.4)); th.lookAt(p.clone().add(p.clone().setY(0).normalize().multiplyScalar(3))); th.rotateX(Math.PI / 2); scene.add(th); }
  }
  // clawed foot gripping the band
  const f = curve.getPoint(0);
  const foot = new THREE.Mesh(new THREE.SphereGeometry(0.6, 12, 10), raw); foot.scale.set(1, 0.8, 1); foot.position.copy(f); scene.add(foot);
  for (const s of [-0.12, 0, 0.12]) { const cl = new THREE.Mesh(new THREE.ConeGeometry(0.12, 0.9, 6), raw); const aa = a + s; cl.position.set(Math.cos(aa) * (T.groundR + 0.15), -T.bandH - 0.3, Math.sin(aa) * (T.groundR + 0.15)); cl.rotation.x = Math.PI; scene.add(cl); }
  // a green lantern hung from each rib
  const hp = curve.getPoint(0.55); const l = P.lamp(P.NECRO.green, 0.12); l.position.copy(hp).add(hp.clone().setY(0).normalize().multiplyScalar(0.55)); l.position.y -= 0.5; scene.add(l);
}
// crown with soul-light
{
  const g = new THREE.Group(); g.position.y = crownY; scene.add(g);
  g.add(cyl(0.9, 1.3, 0.6, carved, 18, 0, 0, 0)); g.add(cyl(1.32, 1.32, 0.2, P.glyphMat(), 24, 0, -0.1, 0, true));
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; const sp = new THREE.Mesh(new THREE.ConeGeometry(0.14, 0.9, 6), raw); sp.position.set(Math.cos(a) * 1.0, 0.7, Math.sin(a) * 1.0); sp.rotation.z = -Math.cos(a) * 0.25; sp.rotation.x = Math.sin(a) * 0.25; g.add(sp); }
  const orb = P.lamp(P.NECRO.green, 0.5); orb.position.y = 1.0; g.add(orb);
  const gl = P.glowSprite(P.NECRO.green, 5, 0.55); gl.position.y = 1.0; g.add(gl);
  L.shadowAll(g); orb.castShadow = false;
}
L.pointGlow(scene, 0, crownY + 1, 0, P.NECRO.green, 8, 14);
L.pointGlow(scene, 0, 2, 0, P.NECRO.green, 3, 9);

camera.position.set(0, 11, 47);
camera.lookAt(0, -0.8, 0);
P.finish(S);
