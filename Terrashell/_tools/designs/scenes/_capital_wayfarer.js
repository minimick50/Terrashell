// The Wayfarer (player's main ship), forms 1-3. Nose -z, stern +z.
import { L, THREE, M, box, cyl, rr, rand, pick, shadowShip, mats, texMat, loft, zcyl, winPanel, sideWindows, engine, turret, pdGun, antenna, dish, greebles, lightRow, tower, crew, terrashell, textTex, plume, PAL } from './_capital.js';

function stripeMat() {
  return L.mat('wfStripe', { map: L.tex.metal([1, 1], [150, 160, 170]), color: 0x3a86a8, roughness: 0.45, metalness: 0.5 });
}
// brass-caged blue lantern on a bowsprit: the Wayfarer's mark
function lantern(pal, s = 1) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(zcyl(0.08 * s, 0.14 * s, 3 * s, S.trim, 8, 0, 0, 1.5 * s));
  const orb = new THREE.Mesh(new THREE.SphereGeometry(0.35 * s, 16, 12), new THREE.MeshStandardMaterial({ color: 0xbfe6ff, emissive: 0x8fc8e8, emissiveIntensity: 3 })); g.add(orb);
  for (let i = 0; i < 4; i++) { const t = new THREE.Mesh(new THREE.TorusGeometry(0.48 * s, 0.03 * s, 6, 24), S.trim); t.rotation.y = i / 4 * Math.PI; g.add(t); }
  g.add(cyl(0.18 * s, 0.1 * s, 0.25 * s, S.trim, 10, 0, 0.55 * s, 0)); g.add(cyl(0.12 * s, 0.18 * s, 0.2 * s, S.trim, 10, 0, -0.55 * s, 0));
  const pl = new THREE.PointLight(0x8fc8e8, 6 * s, 6 * s, 2); g.add(pl);
  return g;
}
// lighthouse fin at the stern
function sternFin(pal, h, len) {
  const S = mats(pal); const g = new THREE.Group();
  const sh = new THREE.Shape(); sh.moveTo(0, 0); sh.lineTo(len, 0); sh.lineTo(len * 0.95, h); sh.lineTo(len * 0.6, h); sh.closePath();
  const fin = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.5, bevelEnabled: true, bevelSize: 0.08, bevelThickness: 0.08, bevelSegments: 1 }), texMat(S.hull, 0.25, 0.25));
  fin.rotation.y = -Math.PI / 2; fin.position.set(0.25, 0, 0); g.add(fin);
  g.add(box(0.12, 0.12, len * 0.62, S.trim, 0, 0.06, len * 0.31));
  // the lit window column + beacon
  for (const s of [-1, 1]) { const w = winPanel(0.36, h * 0.6, 1, Math.round(h * 1.4), pal, 0.95); w.position.set(s * 0.36, h * 0.52, len * 0.78); w.rotation.y = s * Math.PI / 2; g.add(w); }
  g.add(box(0.7, 0.2, len * 0.45, stripeMat(), 0, h * 0.18, len * 0.72));
  g.add(box(0.62, 0.18, len * 0.38, S.trim, 0, h, len * 0.78));
  const bc = new THREE.Mesh(new THREE.SphereGeometry(0.22, 12, 8), new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xdff4ff, emissiveIntensity: 3 })); bc.position.set(0, h + 0.3, len * 0.78); g.add(bc);
  return g;
}
// glass bridge dome with crew at consoles
function bridgeDome(pal, R) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(cyl(R * 1.08, R * 1.15, R * 0.3, S.trim, 32, 0, R * 0.15 - 0.05, 0));
  g.add(cyl(R, R, 0.05, M.wood(), 32, 0, R * 0.3, 0));
  const glass = new THREE.MeshStandardMaterial({ color: 0xcfe6ff, transparent: true, opacity: 0.18, roughness: 0.05, metalness: 0.2, depthWrite: false, envMapIntensity: 2.5 });
  const d = new THREE.Mesh(new THREE.SphereGeometry(R, 32, 16, 0, Math.PI * 2, 0, Math.PI / 2), glass); d.position.y = R * 0.3; d.scale.y = 0.8; g.add(d);
  for (let i = 0; i < 6; i++) { const t = new THREE.Mesh(new THREE.TorusGeometry(R, R * 0.025, 5, 32, Math.PI), S.trim); t.rotation.y = i / 6 * Math.PI; t.position.y = R * 0.3; t.scale.y = 0.8; g.add(t); }
  // consoles + captain's chair + crew
  for (let i = 0; i < 5; i++) { const a = Math.PI + (i - 2) * 0.45; const c = box(R * 0.35, R * 0.25, R * 0.18, S.dark, Math.sin(a) * R * 0.7, R * 0.42, Math.cos(a) * R * 0.7); c.rotation.y = a; g.add(c); g.add(box(R * 0.3, R * 0.1, 0.02, S.light, Math.sin(a) * R * 0.7, R * 0.58, Math.cos(a) * R * 0.7 + 0.1)); }
  g.add(cyl(R * 0.12, R * 0.15, R * 0.3, S.accent, 10, 0, R * 0.45, R * 0.1));
  const cr = crew(4, -R * 0.5, R * 0.5, -R * 0.5, R * 0.3, R * 0.32, R * 0.34); g.add(cr);
  const pl = new THREE.PointLight(pal.win, 3 * R, R * 2.5, 2); pl.position.y = R * 0.7; g.add(pl);
  return g;
}
// glass-roofed crew promenade along a deck edge (side = -1 port / +1 starboard)
function gallery(pal, side, x, y, z0, z1, n = 6) {
  const S = mats(pal); const g = new THREE.Group(); const len = z1 - z0, zc = (z0 + z1) / 2;
  g.add(box(1.4, 0.1, len, M.wood(), x, y + 0.05, zc));
  const glass = new THREE.MeshStandardMaterial({ color: 0xcfe6ff, transparent: true, opacity: 0.16, roughness: 0.05, metalness: 0.2, depthWrite: false });
  const r2 = new THREE.Mesh(new THREE.CylinderGeometry(0.7, 0.7, len, 16, 1, true, -Math.PI / 2, Math.PI), glass); r2.rotation.x = Math.PI / 2; r2.position.set(x, y + 0.1, zc); g.add(r2);
  for (let z = z0; z <= z1 + 0.01; z += len / Math.round(len / 1.2)) { const t = new THREE.Mesh(new THREE.TorusGeometry(0.7, 0.04, 5, 16, Math.PI), S.trim); t.position.set(x, y + 0.1, z); g.add(t); }
  g.add(box(0.06, 0.06, len, S.trim, x, y + 0.8, zc));
  for (let i = 0; i < n; i++) { const p = L.person({ hat: pick(['cap', 'hair', 'flat']) }); p.scale.multiplyScalar(0.5); p.position.set(x + rr(-0.35, 0.35), y + 0.1, z0 + 0.5 + rand() * (len - 1)); p.rotation.y = rand() * 6; g.add(p); }
  for (let z = z0 + 0.6; z < z1; z += 2.2) { const l = box(0.2, 0.06, 0.2, S.win, x, y + 0.75, z); g.add(l); }
  const pl = new THREE.PointLight(pal.win, 2.5, len * 0.6, 2); pl.position.set(x, y + 0.6, zc); g.add(pl);
  return g;
}
// gyroscope habitat ring
function habRing(pal, R, band = 0.8) {
  const S = mats(pal); const g = new THREE.Group();
  const fm = L.facadeMaps(Math.round(R * 10), 2, [96, 76, 56], 0.75, 'ring' + R);
  fm.map.wrapS = fm.emissiveMap.wrapS = THREE.RepeatWrapping;
  const bm = new THREE.MeshStandardMaterial({ map: fm.map, emissiveMap: fm.emissiveMap, emissive: 0xffffff, emissiveIntensity: 1.4, roughness: 0.7, side: THREE.DoubleSide });
  const b = new THREE.Mesh(new THREE.CylinderGeometry(R, R, band, 96, 1, true), bm); g.add(b);
  g.add(new THREE.Mesh(new THREE.CylinderGeometry(R - 0.35, R - 0.35, band * 0.8, 96, 1, true), new THREE.MeshStandardMaterial({ map: L.tex.metal([24, 1], [80, 70, 60]), roughness: 0.6, metalness: 0.5, side: THREE.DoubleSide })));
  for (const y of [-band / 2, band / 2]) { const t = new THREE.Mesh(new THREE.TorusGeometry(R + 0.02, 0.09, 8, 96), S.trim); t.rotation.x = Math.PI / 2; t.position.y = y; g.add(t); }
  for (let i = 0; i < 24; i++) { const a = i / 24 * Math.PI * 2; const c = box(0.6, band + 0.3, 0.7, S.hull2, Math.cos(a) * (R - 0.1), 0, Math.sin(a) * (R - 0.1)); c.rotation.y = -a; g.add(c); if (i % 2 === 0) { const l = new THREE.Mesh(new THREE.SphereGeometry(0.1, 6, 4), S.light); l.position.set(Math.cos(a) * (R + 0.35), band / 2 + 0.15, Math.sin(a) * (R + 0.35)); g.add(l); } }
  return g;
}

export function wayfarer(form, pal = PAL.player) {
  const S = mats(pal); const g = new THREE.Group(); const stripe = stripeMat();
  const F = [null, { L: 1.0 }, { L: 1.32 }, { L: 1.65 }][form];
  const k = F.L;
  const zb = -16 * k, zs = 13 * k;           // bow / stern
  const W = form === 1 ? 3.3 : form === 2 ? 4.0 : 4.8;
  const HT = form === 1 ? 1.5 : form === 2 ? 1.8 : 2.1, HB = form === 1 ? 1.9 : form === 2 ? 2.3 : 2.7;
  // main hull: pointed clipper bow with a raised forecastle
  g.add(loft([
    { z: zb, w: 0.3, ht: 0.4, hb: 0.5, y: 0.6 },
    { z: zb + 4 * k, w: W * 0.62, ht: HT * 0.95, hb: HB * 0.7, y: 0.2 },
    { z: zb + 9 * k, w: W, ht: HT, hb: HB },
    { z: zs - 4, w: W, ht: HT, hb: HB },
    { z: zs, w: W * 0.88, ht: HT * 0.92, hb: HB * 0.85 },
  ], texMat(S.hull, 1, 1), 6));
  g.add(loft([
    { z: zb + 0.3, w: 0.31, ht: 0.01, hb: 0.45, y: 0.55, bt: 0 },
    { z: zb + 4 * k, w: W * 0.625, ht: 0.01, hb: HB * 0.68, y: -0.2, bt: 0 },
    { z: zb + 9 * k, w: W + 0.02, ht: 0.01, hb: HB * 0.95, y: -0.3, bt: 0 },
    { z: zs - 4, w: W + 0.02, ht: 0.01, hb: HB * 0.95, y: -0.3, bt: 0 },
    { z: zs - 0.2, w: W * 0.88 + 0.02, ht: 0.01, hb: HB * 0.8, y: -0.3, bt: 0 },
  ], texMat(S.hull2, 1, 1), 5));
  // blue livery stripe along both sides
  for (const s of [-1, 1]) { g.add(box(0.06, 0.32, (zs - 4) - (zb + 9 * k) + 2, stripe, s * (W + 0.03), 0.15, ((zs - 4) + (zb + 9 * k)) / 2 + 0.5)); }
  sideWindows(g, pal, W, 0.75, zb + 9.5 * k, zs - 4.5, 1, 0.3, 0.8);
  sideWindows(g, pal, W + 0.02, -0.55, zb + 10 * k, zs - 5, 1, 0.26, 0.6);
  lightRow(g, pal, [-W - 0.06, HT - 0.4, zb + 9 * k], [-W - 0.06, HT - 0.4, zs - 4], Math.round(6 * k), 0.07);
  lightRow(g, pal, [W + 0.06, HT - 0.4, zb + 9 * k], [W + 0.06, HT - 0.4, zs - 4], Math.round(6 * k), 0.07);
  // keel with lights
  g.add(loft([{ z: zb + 5 * k, w: 0.3, ht: 0.3, hb: 0.6, y: -HB + 0.1 }, { z: zs - 3, w: 0.5, ht: 0.3, hb: 1.0 + 0.3 * form, y: -HB + 0.1 }, { z: zs - 1, w: 0.4, ht: 0.3, hb: 0.5, y: -HB + 0.1 }], texMat(S.dark, 1, 1), 3));
  lightRow(g, pal, [0, -HB - 0.6 - 0.3 * form, zb + 9 * k], [0, -HB - 0.9 - 0.3 * form, zs - 4], 6, 0.08);
  // name plate
  { const t = textTex('WAYFARER' + (form > 1 ? ' ' + ['', 'I', 'II', 'III'][form] : ''), { bg: '#1c2a30', fg: '#e8c890' });
    for (const s of [-1, 1]) { const p = new THREE.Mesh(new THREE.PlaneGeometry(3.2, 0.6), new THREE.MeshStandardMaterial({ map: t, roughness: 0.6, emissive: 0xffffff, emissiveMap: t, emissiveIntensity: 0.3 })); p.position.set(s * (W + 0.04), -0.2 + 0.0, zb + 10.5 * k + 1.8); p.rotation.y = s * Math.PI / 2; p.position.y = -1.25; g.add(p); } }
  // bow lantern
  { const ln = lantern(pal, 0.9 + 0.2 * form); ln.position.set(0, 0.9, zb - 1.2); g.add(ln); }
  // dorsal deck
  const dz0 = zb + 8 * k, dz1 = zs - 2.5;
  g.add(loft([{ z: dz0, w: W * 0.5, ht: 0.9, hb: 0, y: HT, bw: 0.35, bt: 0.6, bb: 0 }, { z: dz0 + 2, w: W * 0.72, ht: 1.0, hb: 0, y: HT, bw: 0.2, bt: 0.3, bb: 0 }, { z: dz1, w: W * 0.72, ht: 1.0, hb: 0, y: HT, bw: 0.2, bt: 0.3, bb: 0 }], texMat(S.hull, 1, 1), 5));
  sideWindows(g, pal, W * 0.72, HT + 0.5, dz0 + 2.3, dz1 - 0.4, 1, 0.3, 0.85);
  const DY = HT + 1.0;
  // bridge dome on the forecastle
  { const bd = bridgeDome(pal, 1.1 + 0.2 * form); bd.position.set(0, DY - 0.05, dz0 + 1.8 + 0.4 * form); g.add(bd); }
  // crew gallery along the port deck edge
  g.add(gallery(pal, -1, -W + 0.75, HT, dz0 + 4, dz1 - 1, 4 + form * 2));
  g.add(gallery(pal, 1, W - 0.75, HT, dz0 + 4, dz1 - 1, 3 + form * 2));
  // forward guns
  const tw1 = turret(pal, { size: 0.6 + 0.15 * form, barrels: form === 3 ? 3 : 2, len: 2.8, heavy: form > 1 }); tw1.position.set(0, HT * 0.95, zb + 6.2 * k); g.add(tw1);
  if (form >= 2) { g.add(cyl(1.0 + 0.2 * form, 1.2 + 0.2 * form, 0.8, S.dark, 20, 0, HT + 0.4, zb + 9.5 * k)); const t2 = turret(pal, { size: 0.65 + 0.15 * form, barrels: form === 3 ? 3 : 2, len: 3, heavy: true, elev: 0.1 }); t2.position.set(0, HT + 0.8, zb + 9.5 * k); g.add(t2); }
  // tail: stern fin + engines
  const fin = sternFin(pal, 3.2 + form * 1.1, 3.6 + form * 0.9); fin.position.set(0, DY, zs - 4.2 - form * 0.9); g.add(fin);
  g.add(loft([{ z: zs - 0.5, w: W * 0.85, ht: HT * 0.85, hb: HB * 0.8 }, { z: zs + 0.8, w: W * 0.85, ht: HT * 0.85, hb: HB * 0.8 }], texMat(S.dark, 1, 1), 4));
  const er = form === 1 ? 1.0 : form === 2 ? 1.1 : 1.25;
  const engs = form === 1 ? [[-1.7, -0.4, er], [1.7, -0.4, er], [0, 0.9, er * 0.6]]
    : form === 2 ? [[-2.0, -0.7, er], [2.0, -0.7, er], [0, 1.0, er * 0.7]]
      : [[-2.6, -0.9, er], [2.6, -0.9, er], [0, -1.1, er], [-1.4, 1.2, er * 0.7], [1.4, 1.2, er * 0.7]];
  for (const [x, y, r] of engs) { const e = engine(r, 3, pal); e.position.set(x, y, zs + 1.2); g.add(e); }
  // stub wings with gun pods (form 1), outrigger hulls (form 2+)
  if (form === 1) {
    for (const s of [-1, 1]) {
      const sh = new THREE.Shape(); sh.moveTo(0, 0); sh.lineTo(3.2, 1.6); sh.lineTo(3.2, 3.4); sh.lineTo(0, 5); sh.closePath();
      const wg = new THREE.Mesh(new THREE.ExtrudeGeometry(sh, { depth: 0.25, bevelEnabled: false }), texMat(S.hull2, 0.3, 0.3)); wg.rotation.x = Math.PI / 2; wg.scale.x = s; wg.position.set(s * (W - 0.2), -0.6, zs - 9); g.add(wg);
      const pod = zcyl(0.35, 0.35, 2.6, S.dark, 12, s * (W + 3.1), -0.75, zs - 6.3); g.add(pod);
      g.add(zcyl(0.08, 0.08, 1.4, S.gun, 8, s * (W + 3.1), -0.75, zs - 8.2));
      g.add(new THREE.Mesh(new THREE.SphereGeometry(0.1, 6, 4), S.light)).children.at(-1).position.set(s * (W + 3.25), -0.5, zs - 5.4);
    }
    const ts = terrashell(pal, 3.0, { kind: 'city', height: 0.95 }); ts.position.set(0, DY + 0.75, (dz0 + dz1) / 2 + 1.3); g.add(ts);
    g.add(cyl(3.1, 3.3, 0.8, S.dark, 32, 0, DY + 0.35, (dz0 + dz1) / 2 + 1.3));
    greebles(g, pal, -1.8, 1.8, zs - 4.6 - 0.9, zs - 2.8, DY, 5, 0.7);
  } else {
    const OX = form === 2 ? 7.2 : 9.0, pr = form === 2 ? 1.1 : 1.3;
    const pz0 = form === 2 ? -8 : -10, pz1 = zs - 1;
    for (const s of [-1, 1]) {
      const pod = loft([{ z: pz0 - 3, w: 0.3, ht: 0.3, hb: 0.3 }, { z: pz0, w: pr, ht: pr * 0.9, hb: pr }, { z: pz1 - 1, w: pr, ht: pr * 0.9, hb: pr }, { z: pz1, w: pr * 0.85, ht: pr * 0.8, hb: pr * 0.85 }], texMat(S.hull, 1, 1), 4);
      pod.position.x = s * OX; g.add(pod);
      g.add(box(0.05, 0.25, pz1 - pz0 - 1, stripe, s * (OX + pr + 0.02) * 1, 0, (pz0 + pz1) / 2 - 0.5));
      g.add(box(0.05, 0.25, pz1 - pz0 - 1, stripe, s * (OX - pr - 0.02), 0, (pz0 + pz1) / 2 - 0.5));
      { const wp = winPanel(pz1 - pz0 - 3, 0.24, Math.round((pz1 - pz0) * 2), 1, pal, 0.75); wp.position.set(s * OX + s * (pr + 0.03), -0.4, (pz0 + pz1) / 2 - 0.5); wp.rotation.y = s * Math.PI / 2; g.add(wp); }
      // struts
      for (const z of [pz0 + 3, pz1 - 4]) {
        const st = loft([{ z: z - 1.2, w: (OX - W) / 2 + 0.3, ht: 0.3, hb: 0.3, bw: 0.1 }, { z: z + 1.2, w: (OX - W) / 2 + 0.3, ht: 0.3, hb: 0.3, bw: 0.1 }], texMat(S.hull2, 1, 1), 3);
        st.position.set(s * (W + OX) / 2, 0.1, 0); g.add(st);
        lightRow(g, pal, [s * (W + 0.5), 0.45, z], [s * (OX - pr - 0.3), 0.45, z], 4, 0.06);
      }
      const e = engine(pr * 0.85, 2.5, pal); e.position.set(s * OX, 0, pz1 + 0.6); g.add(e);
      // pod Terrashells: farm (port) and workshop (starboard)
      const tr = form === 2 ? 1.9 : 2.2;
      g.add(cyl(tr + 0.1, pr * 0.9, 0.6, S.dark, 24, s * OX, pr * 0.9 + 0.3, (pz0 + pz1) / 2));
      const pts = terrashell(pal, tr, { kind: s < 0 ? 'farm' : 'works', height: 0.9 }); pts.position.set(s * OX, pr * 0.9 + 0.95, (pz0 + pz1) / 2); g.add(pts);
      const pd = pdGun(pal, 0.6); pd.position.set(s * OX, pr * 0.9, pz0 + 0.5); g.add(pd);
      const an = antenna(pal, 1.8); an.position.set(s * OX, pr * 0.9, pz1 - 1.6); g.add(an);
    }
    // aft gun
    const ta = turret(pal, { size: 0.75 + 0.15 * (form - 2), barrels: 2, len: 2.6, heavy: true }); ta.position.set(0, HT * 0.92, zs - 1.6); ta.rotation.y = Math.PI; if (form === 2) g.add(ta);
    if (form === 2) {
      const ts = terrashell(pal, 3.6, { kind: 'city', height: 0.95 }); ts.position.set(0, DY + 0.8, (dz0 + dz1) / 2 + 2.2); g.add(ts);
      g.add(cyl(3.7, 3.9, 0.8, S.dark, 32, 0, DY + 0.4, (dz0 + dz1) / 2 + 2.2));
      // side hangar with a shuttle peeking out
      const hz = zs - 9;
      g.add(box(0.05, 1.3, 3.2, new THREE.MeshStandardMaterial({ color: 0x1a1410, emissive: pal.win, emissiveIntensity: 0.35 }), -W - 0.02, 0.1, hz));
      g.add(box(0.15, 0.12, 3.4, S.trim, -W - 0.05, 0.8, hz)); g.add(box(0.15, 0.12, 3.4, S.trim, -W - 0.05, -0.6, hz));
      for (const z of [hz - 1.6, hz + 1.6]) g.add(box(0.1, 1.5, 0.2, M.hazard(), -W - 0.06, 0.1, z));
      greebles(g, pal, -2.4, 2.4, zs - 5.4 - 1.8, zs - 4, DY, 6, 0.7);
    }
    if (form === 3) {
      const cz = (dz0 + dz1) / 2 + 1.5, R = 4.4;
      g.add(cyl(R + 0.2, R + 0.4, 1.0, S.dark, 40, 0, DY + 0.4, cz));
      const ts = terrashell(pal, R, { kind: 'city', height: 1.0 }); ts.position.set(0, DY + 0.95, cz); g.add(ts);
      // two crossed gyroscope habitat rings round the great dome, held by pylons
      const ry = DY + 1.6;
      for (const a of [0.62, -0.62]) {
        const rg = habRing(pal, 8.6, 0.8); rg.rotation.order = 'YXZ'; rg.rotation.y = a; rg.rotation.x = Math.PI / 2; rg.position.set(0, ry, cz); g.add(rg);
      }
      for (const s of [-1, 1]) for (const zz of [-1, 1]) {
        const a = zz * 0.62; const px = s * 8.6 * Math.cos(a), pz = cz - s * 8.6 * Math.sin(a);
        g.add(L.beamBetween(new THREE.Vector3(s * (W - 0.5), HT - 0.2, cz - s * zz * 1.5), new THREE.Vector3(px * 0.97, ry, pz), 0.45, S.hull2));
      }
      // forward + aft secondary Terrashells on the dorsal deck
      for (const [z, kind, r] of [[dz0 + 7.8, 'farm', 2.3], [zs - 9.3, 'works', 2.1]]) {
        g.add(cyl(r + 0.1, r + 0.3, 0.6, S.dark, 28, 0, DY + 0.3, z));
        const t2 = terrashell(pal, r, { kind, height: 0.9 }); t2.position.set(0, DY + 0.75, z); g.add(t2);
      }
      // spinal lance through the bow
      const coil = new THREE.MeshStandardMaterial({ color: 0x203040, emissive: 0x8fc8e8, emissiveIntensity: 1.0 });
      g.add(zcyl(0.45, 0.6, 12, S.gun, 20, 0, -1.0, zb + 3));
      for (let i = 0; i < 7; i++) { g.add(zcyl(0.75, 0.75, 0.35, S.trim, 20, 0, -1.0, zb + 7 - i * 1.3)); g.add(zcyl(0.62, 0.62, 0.5, coil, 16, 0, -1.0, zb + 6.3 - i * 1.3)); }
      g.add(box(1.6, 1.6, 1.4, S.dark, 0, -1.0, zb - 3.2)); g.add(zcyl(0.4, 0.4, 1.45, coil, 16, 0, -1.0, zb - 3.2));
      // shield pylons with emitters
      for (const s of [-1, 1]) for (const z of [dz0 + 4, zs - 5]) {
        g.add(cyl(0.12, 0.2, 2.4, S.trim, 8, s * (W - 0.4), HT + 1.2, z));
        const em = new THREE.Mesh(new THREE.IcosahedronGeometry(0.35, 1), new THREE.MeshStandardMaterial({ color: 0xbfe6ff, emissive: 0x8fc8e8, emissiveIntensity: 2.4 })); em.position.set(s * (W - 0.4), HT + 2.5, z); g.add(em);
        for (let r = 0; r < 3; r++) { const t = new THREE.Mesh(new THREE.TorusGeometry(0.5, 0.04, 5, 16), S.trim); t.position.set(s * (W - 0.4), HT + 2.5, z); t.rotation.set(r, r * 0.7, 0); g.add(t); }
      }
      // extra broadside guns
      for (const s of [-1, 1]) for (const z of [-6, 2, 9]) { const tg = turret(pal, { size: 0.45, barrels: 2, len: 2.2 }); tg.position.set(s * (W + 0.3), -1.1, z); tg.rotation.z = s * -0.5; tg.rotation.y = s * -1.1; g.add(tg); }
      greebles(g, pal, -2.5, 2.5, zs - 6, zs - 3.5, DY, 6, 0.7);
    }
  }
  // masts on the dorsal deck
  for (const [x, h] of [[-0.8, 2.6 + form], [0.8, 1.8 + form * 0.6]]) { const a = antenna(pal, h); a.position.set(x, DY, dz0 + 3.3 + form * 0.3); g.add(a); }
  { const d = dish(pal, 0.5 + 0.1 * form); d.position.set(1.2, DY, dz1 - 1.0); g.add(d); }
  greebles(g, pal, -W * 0.6, W * 0.6, zb + 7.5 * k, dz0 - 0.2, HT * 0.9, 4 + form * 2, 0.6);
  shadowShip(g); return g;
}
