// J8 Shard: an abandoned Terrashell. The glass is cracked into real panes: see-through, bright fresnel edges, crack lines,
// holes punched out with shards drifting away and fallen glass on the ground. Inside: a dead, dark town.
import * as P from './_places.js';
const { L, THREE, M, box, cyl, rr, rand, pick } = P;
const S = P.start({ seed: 808, exposure: 0.85, key: 1.8, size: 18, fill: 0x7090c0, fillI: 0.5 });
const { scene, camera } = S;

const R = 10, cut = 0.28;
const T = P.terrashell({ R, cut, ground: 'dirt', base: 'metal', baseDepth: 0.75, glass: { a0: 0, ra: 0, spec: 0 }, portholes: true });
T.shell.visible = false; scene.add(T.g);
const c = R * cut, gr = T.groundR, th = Math.acos(c / R);
// darken the portholes: the place is dead
T.g.traverse(o => { if (o.isMesh && o.material && o.material.emissiveIntensity === 3 && o.material.color && o.material.color.getHex() === new THREE.Color(0xffc070).getHex()) o.material = M.black(); });

// --- Voronoi shards over the dome ---
const sg = new THREE.SphereGeometry(R, 120, 70, 0, Math.PI * 2, 0, th).toNonIndexed(); sg.translate(0, -c, 0);
const pos = sg.attributes.position; const nTri = pos.count / 3;
const seeds = []; for (let i = 0; i < 34; i++) { const a = rand() * 6.28, y = rr(0.02, 1.0); const p = new THREE.Vector3(Math.cos(a) * Math.sqrt(1 - y * y), y, Math.sin(a) * Math.sqrt(1 - y * y)); seeds.push(p); }
const cellOf = new Int32Array(nTri); const v = new THREE.Vector3(), cen = new THREE.Vector3();
for (let t = 0; t < nTri; t++) {
  cen.set(0, 0, 0); for (let k = 0; k < 3; k++) cen.add(v.fromBufferAttribute(pos, t * 3 + k)); cen.multiplyScalar(1 / 3); cen.y += c; cen.normalize();
  const j = P.fbm3(cen.x * 6, cen.y * 6, cen.z * 6, 3) * 0.25;
  let best = 0, bd = 1e9; for (let i = 0; i < seeds.length; i++) { const d = cen.distanceTo(seeds[i]) + j * (i % 3) * 0.3; if (d < bd) { bd = d; best = i; } }
  cellOf[t] = best;
}
// which cells are gone: a big impact hole front-right plus scattered missing panes
const impact = new THREE.Vector3(0.35, 0.62, 0.7).normalize();
const state = seeds.map((s, i) => { const d = s.distanceTo(impact); if (d < 0.62) return rand() < 0.6 ? 'float' : 'gone'; if (rand() < 0.14) return 'gone'; return 'intact'; });
const glassOpts = { a0: 0.05, ra: 0.6, spec: 1.0, tint: 0xa8c8e0, rim: 0xe8f4ff };
function cellGeo(cell) {
  const arr = [];
  for (let t = 0; t < nTri; t++) if (cellOf[t] === cell) for (let k = 0; k < 3; k++) { v.fromBufferAttribute(pos, t * 3 + k); arr.push(v.x, v.y, v.z); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(arr, 3)); g.computeVertexNormals(); return g;
}
// intact panes as one geometry
{
  const arr = [];
  for (let t = 0; t < nTri; t++) if (state[cellOf[t]] === 'intact') for (let k = 0; k < 3; k++) { v.fromBufferAttribute(pos, t * 3 + k); arr.push(v.x, v.y, v.z); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(arr, 3)); g.computeVertexNormals();
  // smooth normals = radial
  const p = g.attributes.position, n = g.attributes.normal; for (let i = 0; i < p.count; i++) { v.set(p.getX(i), p.getY(i) + c, p.getZ(i)).normalize(); n.setXYZ(i, v.x, v.y, v.z); }
  scene.add(P.glassShell(g, glassOpts));
}
// crack + broken-edge lines
{
  const key = (x, y, z) => `${x.toFixed(3)},${y.toFixed(3)},${z.toFixed(3)}`;
  const edges = new Map();
  for (let t = 0; t < nTri; t++) for (let k = 0; k < 3; k++) {
    const a = t * 3 + k, b = t * 3 + (k + 1) % 3;
    const ka = key(pos.getX(a), pos.getY(a), pos.getZ(a)), kb = key(pos.getX(b), pos.getY(b), pos.getZ(b));
    const kk = ka < kb ? ka + '|' + kb : kb + '|' + ka;
    if (!edges.has(kk)) edges.set(kk, { a, b, cells: [] }); edges.get(kk).cells.push(cellOf[t]);
  }
  const crackE = [], rimE = [];
  for (const e of edges.values()) {
    if (e.cells.length < 2) continue;
    const [c1, c2] = e.cells; if (c1 === c2) continue;
    const s1 = state[c1], s2 = state[c2];
    if (s1 === 'intact' && s2 === 'intact') crackE.push(e); else if (s1 === 'intact' || s2 === 'intact') rimE.push(e);
  }
  const ctrS = new THREE.Vector3(0, -c, 0);
  const smoothLines = (list) => {
    const P0 = new Map(), nb = new Map();
    const kOf = (i) => key(pos.getX(i), pos.getY(i), pos.getZ(i));
    for (const e of list) { const ka = kOf(e.a), kb = kOf(e.b);
      if (!P0.has(ka)) P0.set(ka, new THREE.Vector3().fromBufferAttribute(pos, e.a)); if (!P0.has(kb)) P0.set(kb, new THREE.Vector3().fromBufferAttribute(pos, e.b));
      (nb.get(ka) || nb.set(ka, []).get(ka)).push(kb); (nb.get(kb) || nb.set(kb, []).get(kb)).push(ka); }
    let cur = P0;
    for (let it = 0; it < 6; it++) {
      const nx = new Map();
      for (const [k, p] of cur) { const ns = nb.get(k); if (ns.length !== 2) { nx.set(k, p.clone()); continue; }
        const q = cur.get(ns[0]).clone().add(cur.get(ns[1])).multiplyScalar(0.5); nx.set(k, p.clone().lerp(q, 0.6)); }
      cur = nx;
    }
    const out = [];
    for (const e of list) for (const k of [kOf(e.a), kOf(e.b)]) { const q = cur.get(k).clone().sub(ctrS).normalize().multiplyScalar(R + 0.02).add(ctrS); out.push(q.x, q.y, q.z); }
    return out;
  };
  const crack = smoothLines(crackE), rim = smoothLines(rimE);
  const lg = (arr, col, op) => { const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(arr, 3)); return new THREE.LineSegments(g, new THREE.LineBasicMaterial({ color: col, transparent: true, opacity: op, depthWrite: false })); };
  const l1 = lg(crack, 0xc8e4f8, 0.55); l1.renderOrder = 12; scene.add(l1);
  const l2 = lg(rim, 0xffffff, 0.95); l2.renderOrder = 12; scene.add(l2);
}
// floating shards drifting out of the impact hole
seeds.forEach((s, i) => {
  if (state[i] !== 'float') return;
  const g = cellGeo(i); g.computeBoundingSphere(); const ctr = g.boundingSphere.center.clone(); g.translate(-ctr.x, -ctr.y, -ctr.z);
  const shard = new THREE.Group(); const out = ctr.clone(); out.y += c; const dir = out.clone().normalize();
  shard.position.copy(ctr).addScaledVector(dir, rr(0.8, 3.2)); shard.position.x += rr(0.5, 2.5); shard.rotation.set(rr(-0.6, 0.6), rr(-0.6, 0.6), rr(-0.6, 0.6)); shard.scale.setScalar(rr(0.6, 0.95));
  shard.add(P.glassShell(g, { ...glassOpts, a0: 0.09, ra: 0.7 }));
  const eg = new THREE.EdgesGeometry(g, 30); const el = new THREE.LineSegments(eg, new THREE.LineBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.8, depthWrite: false })); el.renderOrder = 12; shard.add(el);
  scene.add(shard);
});
// small glinting fragments
for (let i = 0; i < 60; i++) {
  const sz = rr(0.15, 0.5); const g = new THREE.BufferGeometry(); const a = [0, 0, 0, sz, rr(-0.2, 0.2), rr(0.1, 0.3), rr(-0.3, 0.3) * sz, sz * rr(0.8, 1.4), 0]; g.setAttribute('position', new THREE.Float32BufferAttribute(a, 3)); g.computeVertexNormals();
  const m = new THREE.Mesh(g, P.glassMat({ ...glassOpts, a0: 0.25, ra: 0.6, side: THREE.DoubleSide })); m.renderOrder = 11;
  const d = impact.clone().add(new THREE.Vector3(rr(-0.4, 0.4), rr(-0.3, 0.4), rr(-0.4, 0.4))).normalize(); m.position.copy(d).multiplyScalar(R + rr(0.5, 8)); m.position.y -= c; m.rotation.set(rand() * 6, rand() * 6, rand() * 6); scene.add(m);
}
// fallen panes on the ground inside
for (let i = 0; i < 26; i++) {
  const sz = rr(0.3, 1.0); const g = new THREE.BufferGeometry(); const a = [0, 0, 0, sz, 0, rr(-0.3, 0.3) * sz, rr(-0.2, 0.5) * sz, 0, sz * rr(0.6, 1.2)]; g.setAttribute('position', new THREE.Float32BufferAttribute(a, 3)); g.computeVertexNormals();
  const m = new THREE.Mesh(g, P.glassMat({ ...glassOpts, a0: 0.2, ra: 0.5, side: THREE.DoubleSide })); m.renderOrder = 11;
  const ang = rr(-0.3, 1.4), r = rr(2, gr - 0.8); m.position.set(Math.cos(ang) * r, 0.04, Math.sin(ang) * r); m.rotation.set(rr(-0.15, 0.15), rand() * 6, rr(-0.15, 0.15)); scene.add(m);
}

// --- dead town inside ---
const town = new THREE.Group(); scene.add(town);
const deadWalls = [[70, 62, 56], [60, 54, 50], [82, 70, 58]];
const spots = [[-5, -3, 2.4, 3.6, 2.2], [-2, -5.5, 2.0, 4.8, 2.0], [1.5, -5.8, 2.6, 3.0, 2.2], [4.5, -3.8, 2.0, 2.6, 2.0], [-6.2, 1.5, 2.2, 2.2, 2.0], [-3.2, 2.8, 2.0, 1.8, 1.8], [5.6, 0.2, 2.0, 2.0, 1.8], [-0.6, -2.0, 2.2, 3.0, 2.2]];
for (const [x, z, w, h, d] of spots) {
  const b = L.building({ w, h, d, wall: pick(deadWalls), lit: 0.02, key: 'dead' + x }); b.position.set(x, 0, z); b.rotation.y = rr(-0.2, 0.2); town.add(b);
  b.traverse(o => { if (o.isMesh && o.material && o.material.emissiveIntensity) { o.material = o.material.clone(); o.material.emissiveIntensity = 0.05; } });
  // collapsed corner: rubble pile
  for (let k = 0; k < 6; k++) { const rb = box(rr(0.2, 0.6), rr(0.15, 0.4), rr(0.2, 0.5), M.rust(), x + w / 2 + rr(-0.2, 0.8), rr(0.05, 0.3), z + d / 2 + rr(-0.3, 0.6)); rb.rotation.set(rand(), rand(), rand()); town.add(rb); }
}
// one window still flickering
{ const l = box(0.25, 0.3, 0.04, L.M.lampGlow(0xffa050), -0.6 + 0.4, 1.4, -2.0 + 1.12); town.add(l); L.pointGlow(scene, -0.3, 1.4, -0.5, 0xffa050, 1.5, 3); }
// toppled crane across the square
{ const cr = L.towerCrane({ h: 9, jib: 7, counter: 3, rot: 0, hook: 2 }); cr.rotation.z = -1.35; cr.rotation.y = 0.5; cr.position.set(-1.0, 0.6, 3.2); cr.scale.setScalar(0.75); cr.traverse(o => { if (o.isMesh && o.material === M.yellow()) o.material = M.rust(); if (o.isMesh && o.material && o.material.emissiveIntensity === 3) o.material = M.black(); }); town.add(cr); }
// dead trees
for (const [x, z] of [[3.2, 3.6], [6.2, -2.4], [-4.6, 4.8], [1.0, 5.6]]) { L.seed(Math.floor(x * 100 + z)); const t = P.tree({ h: 2.4, trunkR: 0.12, levels: 2, leaves: 0, barkCol: 0x4a3a30 }); t.position.set(x, 0, z); town.add(t); }
// abandoned truck
{ const t = L.truck({ cargo: 'ore', tint: 0x5a4a3a }); t.position.set(3.6, 0, 1.8); t.rotation.set(0, 1.0, 0.18); t.scale.setScalar(1.3); t.traverse(o => { if (o.isMesh && o.material && o.material.emissiveIntensity === 3) o.material = M.black(); }); town.add(t); }
// dust drifts
const dustM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0x8a7a6a, transparent: true, opacity: 0.18, depthWrite: false });
for (let i = 0; i < 18; i++) { const s = new THREE.Sprite(dustM); const sc = rr(1.5, 3.5); s.scale.set(sc, sc * 0.5, 1); s.position.set(rr(-7, 7), rr(0.3, 1.2), rr(-6, 6)); scene.add(s); }
L.shadowAll(town);
town.traverse(o => { if (o.isMesh && o.material && o.material.emissiveIntensity === 3 && o.material.color.r > 0.5 && o.material.color.g < 0.3) o.material = M.black(); });
// cold rim light to show off the glass edges
const rl = new THREE.DirectionalLight(0x9fc0ff, 0.8); rl.position.set(30, 20, -40); scene.add(rl);

camera.position.set(-6, 15, 40);
camera.lookAt(1.2, 2.5, 0);
P.finish(S);
