// E8 The Cathedral — flying cathedral warship. More texture and detail; broadside gun decks visible (one side firing).
import * as B from './_bosses.js';
const { L, THREE } = B;
const { M, box, cyl, rr, rand, pick } = L;
L.seed(808);
const S = B.stage({ exposure: 0.85, bloom: [0.5, 0.45, 0.85], key: 1.8, warm: 0xffe0b8, fill: 0x7890c0, fillI: 0.45, size: 34 });
const { scene, camera } = S;
const stone = B.stoneMat('cath', { base: [150, 140, 128], rep: [3, 3] });
const stoneD = B.stoneMat('cathD', { base: [110, 102, 94], rep: [2, 2] });
const iron = L.mat('cIron', { map: L.tex.metal([3, 1], [92, 84, 78]), bumpMap: L.tex.metal([3, 1]), bumpScale: 0.6, roughness: 0.5, metalness: 0.7 });
const brass = M.brass(), copper = M.copper();
const slate = L.mat('slate', { map: B.ctex(128, 128, (g, w, h) => { B.noisePx(g, w, h, [58, 64, 74], 30, 0.08, 3); g.fillStyle = 'rgba(10,12,16,0.7)'; for (let y = 0; y < h; y += 10) { g.fillRect(0, y, w, 2); for (let x = (y / 10 % 2) * 8; x < w; x += 16) g.fillRect(x, y, 1.5, 10); } }, [6, 3]), roughness: 0.6, metalness: 0.3 });
// stained-glass lancet facade (map + emissive)
function glassFacade(cols, key) {
  const w = cols * 64, h = 128; const mk = () => { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; };
  const c = mk(), e = mk(); const g = c.getContext('2d'), ge = e.getContext('2d');
  B.noisePx(g, w, h, [140, 130, 118], 40, 0.06, 4, cols); ge.fillStyle = '#000'; ge.fillRect(0, 0, w, h);
  const cols_ = ['#ff6a3a', '#3a7aff', '#ffd040', '#c04aff', '#40d0a0', '#ff4a6a'];
  for (let i = 0; i < cols; i++) {
    const x = i * 64 + 16, y = 18, ww = 32, hh = 96;
    const path = (gg) => { gg.beginPath(); gg.moveTo(x, y + hh); gg.lineTo(x, y + 16); gg.quadraticCurveTo(x, y, x + ww / 2, y - 6); gg.quadraticCurveTo(x + ww, y, x + ww, y + 16); gg.lineTo(x + ww, y + hh); gg.closePath(); };
    g.fillStyle = '#2a2018'; path(g); g.fill();
    for (let py = y - 6; py < y + hh; py += 8) for (let px = x; px < x + ww; px += 8) {
      const col = pick(cols_); g.save(); path(g); g.clip(); g.fillStyle = col; g.fillRect(px + 1, py + 1, 6, 6); g.restore();
      ge.save(); path(ge); ge.clip(); ge.fillStyle = col; ge.fillRect(px + 1, py + 1, 6, 6); ge.restore();
    }
    g.strokeStyle = '#1a140e'; g.lineWidth = 3; path(g); g.stroke(); g.fillStyle = '#1a140e'; g.fillRect(x + ww / 2 - 1.5, y, 3, hh);
    ge.fillStyle = '#000'; ge.fillRect(x + ww / 2 - 1.5, y, 3, hh);
  }
  const t1 = new THREE.CanvasTexture(c), t2 = new THREE.CanvasTexture(e); t1.colorSpace = t2.colorSpace = THREE.SRGBColorSpace;
  return new THREE.MeshStandardMaterial({ map: t1, emissiveMap: t2, emissive: 0xffffff, emissiveIntensity: 1.6, roughness: 0.8 });
}
const rose = new THREE.MeshStandardMaterial({ map: null, roughness: 0.6 });
{ const c = document.createElement('canvas'); c.width = c.height = 256; const g = c.getContext('2d');
  g.fillStyle = '#1a140e'; g.fillRect(0, 0, 256, 256);
  for (let r = 6; r > 0; r--) for (let k = 0; k < 16; k++) { g.fillStyle = pick(['#ff6a3a', '#3a7aff', '#ffd040', '#c04aff', '#ff4a6a', '#40d0a0']); g.beginPath(); g.moveTo(128, 128); g.arc(128, 128, r * 20, k / 16 * 6.283 + 0.03, (k + 1) / 16 * 6.283 - 0.03); g.fill(); }
  g.strokeStyle = '#1a140e'; g.lineWidth = 4; for (let r = 20; r <= 120; r += 20) { g.beginPath(); g.arc(128, 128, r, 0, 7); g.stroke(); }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; rose.map = t; rose.emissiveMap = t; rose.emissive = new THREE.Color(0xffffff); rose.emissiveIntensity = 1.4; }

const ship = new THREE.Group(); scene.add(ship); // bow toward +x
// ---------- HULL ----------
const HL = 40, HW = 11;
{
  const sh = new THREE.Shape(); // top outline (x along length, y = width)
  sh.moveTo(-HL / 2, -HW / 2 + 1); sh.lineTo(HL / 2 - 9, -HW / 2); sh.quadraticCurveTo(HL / 2 - 2, -HW / 2 + 1.5, HL / 2 + 3, 0); sh.quadraticCurveTo(HL / 2 - 2, HW / 2 - 1.5, HL / 2 - 9, HW / 2); sh.lineTo(-HL / 2, HW / 2 - 1); sh.closePath();
  const mk = (depth, sc, y, m) => { const g = new THREE.ExtrudeGeometry(sh, { depth, bevelEnabled: true, bevelSize: 0.3, bevelThickness: 0.3, bevelSegments: 2 }); const me = new THREE.Mesh(g, m); me.rotation.x = Math.PI / 2; me.scale.set(sc[0], sc[1], 1); me.position.y = y; ship.add(me); return me; };
  mk(2.6, [1, 1], 0, iron);          // upper gun-deck hull
  mk(2.2, [0.94, 0.82], -2.6, iron); // lower gun-deck hull
  mk(2.0, [0.82, 0.5], -4.8, stoneD); // stone keel
  // brass rub-rails + plate seams
  for (const [y, sx, sz] of [[-0.05, 1.0, 1.0], [-2.65, 0.94, 0.82], [-4.85, 0.82, 0.5]]) {
    const rail = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.18, bevelEnabled: false }), brass); rail.rotation.x = Math.PI / 2; rail.scale.set(sx * 1.012, sz * 1.04, 1); rail.position.y = y + 0.1; ship.add(rail);
  }
  // keel fin + hanging lanterns
  ship.add(box(HL * 0.7, 2.2, 0.5, stoneD, 0, -7.4, 0));
  for (let x = -14; x <= 14; x += 7) { ship.add(cyl(0.03, 0.03, 1.2, iron, 4, x, -8.9, 0)); ship.add(B.mesh(new THREE.OctahedronGeometry(0.3), B.glowMat(0xffb060, 3), x, -9.6, 0)); }
}
// ---------- BROADSIDE GUNS (two decks, both sides) ----------
const smokeM = new THREE.SpriteMaterial({ map: L.tex.smoke(), color: 0xb0a898, transparent: true, opacity: 0.5, depthWrite: false });
function gunRow(y, n, x0, x1, side, inset, fire) {
  for (let i = 0; i < n; i++) {
    const x = x0 + (x1 - x0) * i / (n - 1);
    const z = side * (HW / 2 * inset);
    ship.add(box(1.0, 0.85, 0.2, new THREE.MeshBasicMaterial({ color: 0x0c0806 }), x, y, z + side * 0.06));
    ship.add(box(1.3, 0.12, 0.25, brass, x, y + 0.5, z + side * 0.08)); // lintel
    for (const dx of [-0.55, 0.55]) ship.add(box(0.1, 1.0, 0.24, brass, x + dx, y, z + side * 0.08));
    const barrel = cyl(0.2, 0.26, 1.8, iron, 12, x, y, z + side * 0.9); barrel.rotation.x = Math.PI / 2; ship.add(barrel);
    const muz = cyl(0.3, 0.3, 0.25, brass, 12, x, y, z + side * 1.8); muz.rotation.x = Math.PI / 2; ship.add(muz);
    if (fire && (i % 2 === (y > -1 ? 0 : 1))) {
      const fl = B.halo(0xffa040, 2.2, 0.8); fl.position.set(x, y, z + side * 2.5); ship.add(fl);
      const cone = cyl(0.0, 0.55, 1.6, B.glowMat(0xffc060, 2.5), 10, x, y, z + side * 2.7); cone.rotation.x = -side * Math.PI / 2; ship.add(cone);
      for (let k = 0; k < 4; k++) { const sp = new THREE.Sprite(smokeM); sp.position.set(x + rr(-0.5, 0.5) - k * 0.6, y + k * 0.4, z + side * (3 + k * 1.2)); const sc = 1.4 + k * 0.9; sp.scale.set(sc, sc, 1); ship.add(sp); }
      // cannon bolt flying out
      ship.add(B.mesh(new THREE.SphereGeometry(0.22, 8, 6), B.glowMat(0xffd080, 5), x - 1, y + 0.3, z + side * 9));
      ship.add(L.beamBetween(new THREE.Vector3(x - 0.2, y + 0.05, z + side * 4), new THREE.Vector3(x - 1, y + 0.3, z + side * 9), 0.06, B.basicGlow(0xffb060, 0.6)));
    }
  }
}
for (const side of [-1, 1]) { gunRow(-1.3, 9, -15, 11, side, 1.0, side === 1); gunRow(-3.7, 8, -13, 9, side, 0.86, side === 1); }
L.pointGlow(scene, -2, -2, 9, 0xffa040, 40, 18);
for (const side of [-1, 1]) for (let x = -14; x <= 10; x += 2) { ship.add(box(0.35, 0.3, 0.1, B.glowMat(0xffc070, 2.2), x + 0.9, -2.5, side * (HW / 2 * 0.93 + 0.05))); }
const under = new THREE.PointLight(0x9fb0d0, 30, 30, 1.5); under.position.set(0, -12, 12); scene.add(under);

// ---------- DECK + CATHEDRAL ----------
ship.add(box(HL - 12, 0.15, HW - 1.4, L.mat('deckW', { map: L.tex.wood([6, 2]), roughness: 0.85 }), -5, 0.42, 0));
// crenellated parapet with little pinnacles
for (const side of [-1, 1]) for (let x = -19; x < 14; x += 1.0) { ship.add(box(0.6, 0.6, 0.35, stone, x, 0.45, side * (HW / 2 - 0.4))); }
const nave = new THREE.Group(); nave.position.set(-3, 0.15, 0); ship.add(nave);
const NL = 22, NW = 5.2, NH = 6.5;
{
  const gf = glassFacade(9, 'n');
  const body = new THREE.Mesh(new THREE.BoxGeometry(NL, NH, NW), [stone, stone, stone, stone, gf, gf]); body.position.y = NH / 2; nave.add(body);
  // aisles (lower side blocks) with their own windows
  const ga = glassFacade(9, 'a'); ga.emissiveIntensity = 1.2;
  for (const s of [-1, 1]) { const ai = new THREE.Mesh(new THREE.BoxGeometry(NL, 3.0, 1.6), [stone, stone, slate, stone, ga, ga]); ai.position.set(0, 1.5, s * (NW / 2 + 0.8)); nave.add(ai); }
  // pitched slate roof with ridge cresting
  const rs = new THREE.Shape(); rs.moveTo(-NW / 2 - 0.3, 0); rs.lineTo(NW / 2 + 0.3, 0); rs.lineTo(0, 3.2); rs.closePath();
  const slateR = slate.clone(); slateR.map = slate.map.clone(); slateR.map.repeat.set(0.35, 0.35); slateR.map.needsUpdate = true;
  const roof = new THREE.Mesh(new THREE.ExtrudeGeometry(rs, { depth: NL, bevelEnabled: false }), slateR); roof.rotation.y = Math.PI / 2; roof.position.set(-NL / 2, NH, 0); nave.add(roof);
  for (let x = -NL / 2 + 0.5; x < NL / 2; x += 0.8) nave.add(cyl(0, 0.08, 0.5, brass, 4, x, NH + 3.4, 0));
  // flying buttresses: pier + pinnacle + arch
  for (let i = 0; i <= 8; i++) {
    const x = -NL / 2 + 0.6 + i * (NL - 1.2) / 8;
    for (const s of [-1, 1]) {
      nave.add(box(0.7, 4.2, 0.8, stone, x, 2.1, s * (NW / 2 + 2.1)));
      nave.add(cyl(0, 0.35, 1.6, stone, 4, x, 5.0, s * (NW / 2 + 2.1)));
      nave.add(B.mesh(new THREE.SphereGeometry(0.1, 6, 4), B.glowMat(0xffc070, 3), x, 5.9, s * (NW / 2 + 2.1)));
      const arch = B.ring(1.6, 0.16, stone, 12, 6, Math.PI / 2); arch.position.set(x, 4.0, s * (NW / 2 + 0.5)); arch.rotation.y = s > 0 ? Math.PI / 2 : -Math.PI / 2; nave.add(arch);
    }
  }
  // crossing tower with spire
  const ct = new THREE.Group(); ct.position.set(2, NH, 0); nave.add(ct);
  const gt = glassFacade(2, 't');
  ct.add(new THREE.Mesh(new THREE.BoxGeometry(3.2, 3.2, 3.2), [gt, gt, stone, stone, gt, gt])); ct.children.at(-1).position.y = 1.6 + 1.0;
  const sp = cyl(0, 2.1, 7.5, slate, 8, 0, 4.2 + 3.75, 0); sp.rotation.y = Math.PI / 8; ct.add(sp);
  for (const [dx, dz] of [[-1.5, -1.5], [1.5, -1.5], [-1.5, 1.5], [1.5, 1.5]]) ct.add(cyl(0, 0.3, 2.4, stone, 4, dx, 5.2, dz));
  ct.add(cyl(0.05, 0.05, 1.6, brass, 4, 0, 12.6, 0)); ct.add(box(0.8, 0.08, 0.08, brass, 0, 12.9, 0));
  // west front (toward the bow): twin towers, rose window, portal
  const wf = new THREE.Group(); wf.position.set(NL / 2 + 0.6, 0, 0); nave.add(wf);
  wf.add(box(1.2, NH + 0.8, NW + 0.6, stone, 0, (NH + 0.8) / 2, 0));
  const rw = new THREE.Mesh(new THREE.CircleGeometry(1.7, 40), rose); rw.rotation.y = Math.PI / 2; rw.position.set(0.62, NH - 2.0, 0); wf.add(rw);
  wf.add(B.ring(1.75, 0.18, stone, 40, 8)); wf.children.at(-1).rotation.y = Math.PI / 2; wf.children.at(-1).position.set(0.65, NH - 2.0, 0);
  wf.add(box(0.2, 2.4, 1.4, L.M.wood(), 0.65, 1.2, 0)); wf.add(B.ring(0.7, 0.12, stone, 16, 6, Math.PI)); wf.children.at(-1).rotation.y = Math.PI / 2; wf.children.at(-1).position.set(0.7, 2.4, 0);
  const gt2 = glassFacade(1, 'w');
  for (const s of [-1, 1]) {
    const tw = new THREE.Group(); tw.position.set(0, 0, s * (NW / 2 + 1.0)); wf.add(tw);
    tw.add(new THREE.Mesh(new THREE.BoxGeometry(2.0, NH + 3.5, 2.0), [gt2, gt2, stone, stone, gt2, gt2])); tw.children.at(-1).position.y = (NH + 3.5) / 2;
    tw.add(box(2.3, 0.3, 2.3, stoneD, 0, NH + 3.6, 0));
    const spr = cyl(0, 1.3, 6.5, slate, 8, 0, NH + 3.75 + 3.25, 0); spr.rotation.y = Math.PI / 8; tw.add(spr);
    for (const [dx, dz] of [[-1, -1], [1, -1], [-1, 1], [1, 1]]) tw.add(cyl(0, 0.2, 1.4, stone, 4, dx, NH + 4.4, dz));
    tw.add(B.mesh(new THREE.SphereGeometry(0.12, 8, 6), B.glowMat(0xffc070, 4), 0, NH + 10.4, 0));
    // clock face on one tower (kept from the original)
    if (s > 0) { const cf = new THREE.Mesh(new THREE.CircleGeometry(0.75, 24), L.mat('clock', { color: 0xf0e0c0, emissive: 0xffd090, emissiveIntensity: 0.6 })); cf.rotation.y = Math.PI / 2; cf.position.set(1.02, NH + 1.8, 0); tw.add(cf); tw.add(box(0.05, 0.6, 0.06, iron, 1.05, NH + 2.0, 0)); }
  }
  // apse (rear) half-drum with windows
  const ap = new THREE.Mesh(new THREE.CylinderGeometry(NW / 2, NW / 2, NH, 16, 1, false, Math.PI, Math.PI), glassFacade(4, 'p')); ap.position.set(-NL / 2, NH / 2, 0); nave.add(ap);
  const apr = new THREE.Mesh(new THREE.SphereGeometry(NW / 2, 16, 8, Math.PI, Math.PI, 0, Math.PI / 2), slate); apr.position.set(-NL / 2, NH, 0); apr.scale.y = 1.1; nave.add(apr);
}
// ---------- ORGAN-PIPE ENGINES at the stern ----------
{
  const eg = new THREE.Group(); eg.position.set(-HL / 2 - 0.5, -2.2, 0); ship.add(eg);
  eg.add(box(1.5, 4.8, HW - 2.5, iron, 0, 0, 0));
  for (let i = 0; i < 9; i++) {
    const z = -3.6 + i * 0.9, len = 3.0 + Math.sin(i / 8 * Math.PI) * 2.2, r = 0.32;
    for (const y of [-1.2, 1.0]) {
      const p = cyl(r, r, len, brass, 14, -len / 2, y, z); p.rotation.z = Math.PI / 2; eg.add(p);
      const mouth = cyl(r * 0.8, r * 0.8, 0.05, B.glowMat(0x8fc8e8, 4), 14, -len - 0.02, y, z); mouth.rotation.z = Math.PI / 2; eg.add(mouth);
      const h = B.halo(0x8fc8e8, 1.6, 0.6); h.position.set(-len - 0.6, y, z); eg.add(h);
    }
  }
}
// bow: brass figurehead (an angel with spread wings) + ram
{
  ship.add(cyl(0.0, 0.7, 4.0, brass, 12, HL / 2 + 4.5, -1.5, 0)); ship.children.at(-1).rotation.z = -Math.PI / 2;
  const fg = new THREE.Group(); fg.position.set(HL / 2 + 2.2, 0.8, 0); ship.add(fg);
  fg.add(B.lathe([[0, -1.4], [0.5, -1.0], [0.35, 0.3], [0.25, 0.9], [0.0, 1.0]], brass, 12)); fg.children.at(-1).rotation.z = -0.5;
  fg.add(B.mesh(new THREE.SphereGeometry(0.28, 10, 8), brass, 0.55, 1.2, 0));
  for (const s of [-1, 1]) { const w = new THREE.Mesh(new THREE.ConeGeometry(0.6, 3.0, 4), brass); w.position.set(-0.4, 1.0, s * 1.2); w.rotation.set(s * 1.1, 0, -0.9); w.scale.z = 0.2; fg.add(w); }
}
L.shadowAll(ship);
ship.traverse(o => { if (o.isSprite || (o.material && o.material.blending === THREE.AdditiveBlending)) o.castShadow = false; });
ship.rotation.y = 0.55;
B.frame(camera, ship, [1.1, 0.75, 0.5], 0.6, [0, 1.5, 0]);
S.render();
L.done();
