// Ship builders for the capital group. Nose -z, stern +z.
import { L, THREE, M, box, cyl, rr, rand, pick, shadowShip, mats, texMat, loft, zcyl, winPanel, sideWindows, engine, turret, pdGun, antenna, dish, greebles, lightRow, tower, crew, terrashell, fighter, plume, textTex } from './_capital.js';

// ---------- C13 / D10 Flagship ----------
export function flagship(pal) {
  const S = mats(pal); const g = new THREE.Group();
  const hullM = texMat(S.hull, 1, 1);
  // main hull: long armoured wedge with a ram prow
  g.add(loft([
    { z: -31, w: 0.5, ht: 0.5, hb: 0.9, y: -0.4 },
    { z: -27, w: 3.0, ht: 1.5, hb: 1.9 },
    { z: -19, w: 5.4, ht: 2.2, hb: 2.7 },
    { z: -8, w: 6.6, ht: 2.4, hb: 3.1 },
    { z: 15, w: 6.6, ht: 2.4, hb: 3.1 },
    { z: 22, w: 6.0, ht: 2.2, hb: 2.7 },
    { z: 24.5, w: 5.6, ht: 2.0, hb: 2.3 },
  ], hullM, 6));
  // armour belt (accent colour) and lower keel
  g.add(loft([{ z: -22, w: 4.8, ht: 0.5, hb: 0.5, y: -0.9, bw: 0.1, bt: 0.3, bb: 0.3 }, { z: -12, w: 6.75, ht: 0.55, hb: 0.55, y: -0.9, bw: 0.06, bt: 0.3, bb: 0.3 }, { z: 17, w: 6.75, ht: 0.55, hb: 0.55, y: -0.9, bw: 0.06 }, { z: 22, w: 6.15, ht: 0.5, hb: 0.5, y: -0.9, bw: 0.06 }], texMat(S.hull2, 1, 1), 4));
  g.add(loft([{ z: -26, w: 0.4, ht: 0.3, hb: 0.6, y: -2.4 }, { z: -18, w: 1.2, ht: 0.5, hb: 1.8, y: -2.6 }, { z: 18, w: 1.2, ht: 0.5, hb: 1.6, y: -2.8 }, { z: 23, w: 0.9, ht: 0.5, hb: 0.6, y: -2.8 }], texMat(S.dark, 1, 1), 4));
  lightRow(g, pal, [0, -5.3, -16], [0, -5.0, 16], 9, 0.1);
  // upper superstructure deck
  g.add(loft([{ z: -17, w: 2.6, ht: 1.2, hb: 0, y: 2.4, bw: 0.4, bt: 0.6, bb: 0 }, { z: -13, w: 4.3, ht: 1.5, hb: 0, y: 2.4, bw: 0.2, bt: 0.3, bb: 0 }, { z: 15, w: 4.3, ht: 1.5, hb: 0, y: 2.4, bw: 0.2, bt: 0.3, bb: 0 }, { z: 17, w: 3.6, ht: 1.1, hb: 0, y: 2.4, bw: 0.3, bt: 0.4, bb: 0 }], texMat(S.hull, 1, 1), 5));
  sideWindows(g, pal, 4.3, 3.1, -11, 14, 1, 0.42, 0.8);
  sideWindows(g, pal, 6.6, 0.75, -8, 14.5, 2, 0.32, 0.7);
  sideWindows(g, pal, 6.67, -2.0, 0.5, 13, 1, 0.3, 0.6);
  // trim rails on deck edges
  for (const s of [-1, 1]) { g.add(box(0.12, 0.12, 30, S.trim, s * 4.3, 3.95, -0.5)); g.add(box(0.1, 0.1, 22, S.trim, s * 6.4, 2.45, 3.5)); }
  // bow: name plate + ram blade + bow lights
  { const t = textTex(pal.key === 'dm' ? 'DOMINATOR' : 'RESOLUTE', { bg: pal.key === 'dm' ? '#1a0a0a' : '#2a2016', fg: pal.key === 'dm' ? '#d83020' : '#e8c890' });
    for (const s of [-1, 1]) { const p = new THREE.Mesh(new THREE.PlaneGeometry(5, 0.9), new THREE.MeshStandardMaterial({ map: t, roughness: 0.6, emissive: 0xffffff, emissiveMap: t, emissiveIntensity: 0.3 })); p.position.set(s * 6.63, -2.0, -3.2); p.rotation.y = s * Math.PI / 2; g.add(p); } }
  // darker lower hull below the armour belt
  g.add(loft([{ z: -26.5, w: 2.9, ht: 0.01, hb: 1.6, y: -0.45, bw: 0.15, bt: 0, bb: 0.45 }, { z: -19, w: 5.45, ht: 0.01, hb: 2.35, y: -0.45, bw: 0.1, bt: 0, bb: 0.45 }, { z: -8, w: 6.65, ht: 0.01, hb: 2.7, y: -0.45, bw: 0.1, bt: 0, bb: 0.45 }, { z: 15, w: 6.65, ht: 0.01, hb: 2.7, y: -0.45, bw: 0.1, bt: 0, bb: 0.45 }, { z: 22, w: 6.05, ht: 0.01, hb: 2.3, y: -0.45, bw: 0.1, bt: 0, bb: 0.45 }], texMat(S.dark, 1, 1), 5));
  g.add(loft([{ z: -34, w: 0.05, ht: 0.05, hb: 0.05, y: -0.8 }, { z: -29, w: 0.35, ht: 0.45, hb: 0.45, y: -0.8 }, { z: -26, w: 0.6, ht: 0.6, hb: 0.6, y: -0.8 }], S.gun, 2));
  lightRow(g, pal, [-2.9, 1.3, -26.8], [-5.3, 2.0, -19.2], 5, 0.09);
  lightRow(g, pal, [2.9, 1.3, -26.8], [5.3, 2.0, -19.2], 5, 0.09);
  // main battery: two forward superfiring triples, one forward on bow deck, two aft
  const t1 = turret(pal, { size: 1.45, barrels: 3, len: 4.2, heavy: true }); t1.position.set(0, 2.25, -21.5); g.add(t1);
  const bar = cyl(2.1, 2.3, 1.5, S.dark, 24, 0, 4.5, -10.5); g.add(bar);
  const t2 = turret(pal, { size: 1.6, barrels: 3, len: 4.6, heavy: true, elev: 0.1 }); t2.position.set(0, 5.25, -10.5); g.add(t2);
  const t2b = turret(pal, { size: 1.3, barrels: 3, len: 3.8, heavy: true, elev: 0.05 }); t2b.position.set(0, 3.85, -15.3); g.add(t2b);
  const t3 = turret(pal, { size: 1.4, barrels: 3, len: 4, heavy: true }); t3.position.set(0, 2.35, 19.5); t3.rotation.y = Math.PI; g.add(t3);
  // broadside sponsons with twin guns
  for (const s of [-1, 1]) for (const z of [-4, 2, 8]) {
    g.add(loft([{ z: z - 1.8, w: 0.8, ht: 0.5, hb: 0.6, y: 0, bw: 0.3 }, { z: z + 1.8, w: 0.8, ht: 0.5, hb: 0.6, y: 0 }], S.dark, 3)).children.at(-1).position.x = s * 7.1;
    const tg = turret(pal, { size: 0.55, barrels: 2, len: 3.2 }); tg.position.set(s * 7.2, 0.5, z); tg.rotation.y = s * -Math.PI / 2 * 0.75; g.add(tg);
  }
  for (const [x, z] of [[-3.4, -14.5], [3.4, -14.5], [-3.6, 15.5], [3.6, 15.5], [-5.6, -18.5], [5.6, -18.5]]) { const p = pdGun(pal, 0.7); p.position.set(x, x > 4 || x < -4 ? 2.3 : 3.9, z); p.rotation.y = x < 0 ? 0.6 : -0.6; g.add(p); }
  // command tower
  const tw = tower(pal, { tiers: 4, w: 6.2, d: 6.5, h: 1.35, shrink: 0.82, mast: 5 }); tw.position.set(0, 3.9, -2.8); g.add(tw);
  // bridge wings across the tower + armoured front glacis
  g.add(box(10.5, 0.55, 1.5, S.hull2, 0, 8.6, -3.6));
  for (const s of [-1, 1]) { const wp = winPanel(1.3, 0.3, 4, 1, pal, 0.95); wp.position.set(s * 5.27, 8.6, -3.6); wp.rotation.y = s * Math.PI / 2; g.add(wp); g.add(box(0.4, 0.4, 0.4, S.light, s * 5.2, 8.95, -3.6)); }
  { const wp = winPanel(10, 0.28, 30, 1, pal, 0.9); wp.position.set(0, 8.6, -4.37); wp.rotation.y = Math.PI; g.add(wp); const wp2 = winPanel(10, 0.28, 30, 1, pal, 0.9); wp2.position.set(0, 8.6, -4.37); g.add(wp2); }
  g.add(loft([{ z: -7.2, w: 3.4, ht: 0.2, hb: 0, y: 3.9, bw: 0.1, bt: 0.5, bb: 0 }, { z: -5.9, w: 3.3, ht: 2.2, hb: 0, y: 3.9, bw: 0.1, bt: 0.2, bb: 0 }], texMat(S.hull2, 1, 1), 4));
  // big Terrashell city on the aft superstructure, on a raised plinth
  g.add(cyl(4.4, 4.9, 0.8, S.dark, 40, 0, 4.3, 8.8));
  g.add(cyl(4.95, 4.95, 0.2, S.trim, 40, 0, 4.0, 8.8));
  const ts = terrashell(pal, 4.3, { kind: 'city', height: 0.95 }); ts.position.set(0, 5.75, 8.8); g.add(ts);
  // deck detail
  greebles(g, pal, -3.6, 3.6, 12.6, 15.5, 3.9, 10, 0.9);
  greebles(g, pal, -5.6, 5.6, 16.5, 23, 2.4, 14, 1.0);
  greebles(g, pal, -3.4, 3.4, -26, -24.5, 1.6, 4, 0.7);
  for (const s of [-1, 1]) greebles(g, pal, s * 5.6, s * 4.5, -12, 14, 2.4, 10, 0.8);
  // stern: engine block, 6 main + 2 outrigger nacelles
  g.add(loft([{ z: 23.5, w: 5.9, ht: 2.3, hb: 2.6, y: -0.3 }, { z: 25.5, w: 5.9, ht: 2.3, hb: 2.6, y: -0.3 }], texMat(S.dark, 1, 1), 4));
  for (const x of [-3.7, 0, 3.7]) for (const y of [0.9, -1.6]) { const e = engine(1.15, 3.5, pal, { bell: 1.25 }); e.position.set(x, y - 0.2, 26.5); g.add(e); }
  for (const s of [-1, 1]) {
    const n = engine(1.9, 13, pal, { bell: 1.3, fins: 10 }); n.position.set(s * 10.2, -0.8, 23.5); g.add(n);
    // pylons
    for (const z of [12, 18.5]) { const py = loft([{ z: z - 1.6, w: 1.8, ht: 0.35, hb: 0.35, bw: 0.2 }, { z: z + 1.6, w: 1.8, ht: 0.35, hb: 0.35, bw: 0.2 }], S.hull2, 3); py.position.set(s * 8.2, -0.7, 0); g.add(py); }
    g.add(box(0.25, 2.4, 3.2, S.accent, s * 10.2, 1.6, 17)); // nacelle fin
    lightRow(g, pal, [s * 10.2, 2.9, 15.6], [s * 10.2, 2.9, 18.4], 3, 0.09);
    const a = antenna(pal, 2.4); a.position.set(s * 10.2, 1.9, 10.7); a.rotation.x = -1.3; g.add(a);
  }
  shadowShip(g); return g;
}

// ---------- C11 / D8 Cruiser: short, broad, armour-plated brick with side blisters ----------
export function cruiser(pal) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(loft([
    { z: -19, w: 2.6, ht: 1.3, hb: 1.6, bw: 0.35 },
    { z: -16, w: 4.4, ht: 2.0, hb: 2.4, bw: 0.3 },
    { z: -11, w: 5.4, ht: 2.3, hb: 2.8, bw: 0.22 },
    { z: 12, w: 5.4, ht: 2.3, hb: 2.8, bw: 0.22 },
    { z: 16.5, w: 4.9, ht: 2.1, hb: 2.4, bw: 0.25 },
  ], texMat(S.hull, 1, 1), 6));
  // lower hull dark
  g.add(loft([{ z: -18.6, w: 2.62, ht: 0.01, hb: 1.5, y: -0.3, bw: 0.3, bt: 0, bb: 0.42 }, { z: -15.8, w: 4.42, ht: 0.01, hb: 2.2, y: -0.3, bw: 0.3, bt: 0, bb: 0.42 }, { z: -11, w: 5.42, ht: 0.01, hb: 2.55, y: -0.3, bw: 0.2, bt: 0, bb: 0.42 }, { z: 12, w: 5.42, ht: 0.01, hb: 2.55, y: -0.3, bw: 0.2, bt: 0, bb: 0.42 }, { z: 16.3, w: 4.92, ht: 0.01, hb: 2.2, y: -0.3, bw: 0.2, bt: 0, bb: 0.42 }], texMat(S.dark, 1, 1), 5));
  // armoured bow ram cap
  g.add(loft([{ z: -19.6, w: 2.2, ht: 1.0, hb: 1.3, bw: 0.4 }, { z: -17.5, w: 3.5, ht: 1.7, hb: 2.0, bw: 0.35 }], texMat(S.hull2, 1, 1), 3));
  // side armour blisters with casemate guns
  for (const s of [-1, 1]) {
    const bl = loft([{ z: -10.5, w: 0.3, ht: 0.6, hb: 0.8, bw: 0.5 }, { z: -8.5, w: 1.1, ht: 1.2, hb: 1.6, bw: 0.4 }, { z: 9, w: 1.1, ht: 1.2, hb: 1.6, bw: 0.4 }, { z: 11, w: 0.3, ht: 0.6, hb: 0.8, bw: 0.5 }], texMat(S.hull2, 1, 1), 4);
    bl.position.set(s * 5.4, -0.6, 0); g.add(bl);
    for (const z of [-6, -2, 2, 6]) {
      g.add(box(0.5, 0.9, 1.4, S.dark, s * 6.55, -0.4, z));
      for (const dz of [-0.25, 0.25]) { const b = zcyl(0.13, 0.15, 2.2, S.gun, 10, s * 6.9, -0.35, z + dz - 1.0); g.add(b); g.add(box(0.36, 0.36, 0.3, S.dark, s * 6.9, -0.35, z + dz - 2.1)); }
    }
    // bolted armour slabs above the blister
    for (let z = -10; z < 11; z += 2.35) {
      g.add(box(0.18, 1.25, 2.2, texMat(S.hull, 0.4, 0.3), s * 5.5, 1.05, z + 1.1));
      for (const dy of [-0.5, 0.5]) for (const dz of [0.2, 1.1, 2.0]) g.add(cyl(0.06, 0.06, 0.08, S.trim, 6, s * 5.62, 1.05 + dy, z + dz)).children.at(-1).rotation.z = Math.PI / 2;
    }
    if (s < 0) sideWindows(g, pal, 5.6, 1.95, -9, 10, 1, 0.22, 0.6);
    lightRow(g, pal, [s * 6.55, 0.65, -9], [s * 6.55, 0.65, 10], 6, 0.07);
  }
  // citadel
  g.add(loft([{ z: -5, w: 3.0, ht: 1.6, hb: 0, y: 2.3, bw: 0.3, bt: 0.5, bb: 0 }, { z: -3.5, w: 3.7, ht: 1.9, hb: 0, y: 2.3, bw: 0.2, bt: 0.3, bb: 0 }, { z: 9, w: 3.7, ht: 1.9, hb: 0, y: 2.3, bw: 0.2, bt: 0.3, bb: 0 }, { z: 10.5, w: 3.0, ht: 1.4, hb: 0, y: 2.3, bw: 0.3, bt: 0.4, bb: 0 }], texMat(S.hull, 1, 1), 5));
  sideWindows(g, pal, 3.7, 3.25, -3, 8.5, 2, 0.28, 0.75);
  const tw = tower(pal, { tiers: 3, w: 4.6, d: 4.4, h: 1.1, shrink: 0.78, mast: 3.6 }); tw.position.set(0, 4.2, -0.6); g.add(tw);
  // heat radiator stacks
  for (const s of [-1, 1]) { g.add(box(0.25, 2.2, 2.6, S.dark, s * 2.4, 5.3, 3.6)); for (let k = 0; k < 6; k++) g.add(box(0.5, 2.0, 0.06, S.trim, s * 2.4, 5.3, 2.5 + k * 0.45)); g.add(box(0.3, 0.1, 2.6, S.dark, s * 2.4, 6.45, 3.6)); g.add(new THREE.Mesh(new THREE.SphereGeometry(0.08, 6, 4), S.light)).children.at(-1).position.set(s * 2.4, 6.55, 2.4); }
  const ts = terrashell(pal, 2.5, { kind: 'city', height: 0.9 }); ts.position.set(0, 4.75, 7.0); g.add(ts);
  g.add(cyl(2.6, 2.8, 0.55, S.dark, 32, 0, 4.4, 7.0));
  // heavy twin turrets: A, B (superfiring), C aft
  const tA = turret(pal, { size: 1.5, barrels: 2, len: 4.4, heavy: true }); tA.position.set(0, 2.25, -12.5); g.add(tA);
  g.add(cyl(1.9, 2.1, 1.6, S.dark, 24, 0, 3.0, -7.4));
  const tB = turret(pal, { size: 1.55, barrels: 2, len: 4.6, heavy: true, elev: 0.1 }); tB.position.set(0, 3.8, -7.4); g.add(tB);
  const tC = turret(pal, { size: 1.5, barrels: 2, len: 4.4, heavy: true }); tC.position.set(0, 2.25, 13.2); tC.rotation.y = Math.PI; g.add(tC);
  for (const [x, z] of [[-3.8, -9.5], [3.8, -9.5], [-3.8, 15], [3.8, 15]]) { const p = pdGun(pal, 0.65); p.position.set(x, 2.3, z); g.add(p); }
  greebles(g, pal, -4.6, 4.6, -16.5, -14.8, 2.0, 6, 0.8);
  greebles(g, pal, -4.8, -3.9, -10, 12, 2.3, 10, 0.8);
  greebles(g, pal, 3.9, 4.8, -10, 12, 2.3, 10, 0.8);
  // stern + engines
  g.add(loft([{ z: 16, w: 4.6, ht: 2.0, hb: 2.2 }, { z: 17.6, w: 4.6, ht: 2.0, hb: 2.2 }], texMat(S.dark, 1, 1), 4));
  for (const x of [-2.5, 2.5]) { const e = engine(1.55, 4, pal); e.position.set(x, -0.3, 18.4); g.add(e); }
  for (const x of [-3.9, 0, 3.9]) { const e = engine(0.65, 2, pal, { fins: 6 }); e.position.set(x, x === 0 ? -0.3 : 1.4, 18.0); if (x === 0) e.position.y = 1.4; g.add(e); }
  shadowShip(g); return g;
}

// ---------- C10 / D7 Monitor: one enormous gun on a squat armoured barge ----------
export function bigGun(pal, s = 1) {
  const S = mats(pal); const g = new THREE.Group();
  const coilM = new THREE.MeshStandardMaterial({ color: 0x302820, emissive: pal.glow, emissiveIntensity: 0.55, roughness: 0.5 });
  // barbette + housing
  g.add(cyl(3.2 * s, 3.6 * s, 1.2 * s, S.dark, 36, 0, 0.6 * s, 0));
  g.add(cyl(3.3 * s, 3.3 * s, 0.2 * s, S.trim, 36, 0, 1.25 * s, 0));
  g.add(loft([{ z: -3.2 * s, w: 2.2 * s, ht: 1.4 * s, hb: 0, y: 1.3 * s, bw: 0.3, bt: 0.6, bb: 0 }, { z: -1.8 * s, w: 2.8 * s, ht: 2.3 * s, hb: 0, y: 1.3 * s, bw: 0.22, bt: 0.35, bb: 0 }, { z: 2.6 * s, w: 2.8 * s, ht: 2.4 * s, hb: 0, y: 1.3 * s, bw: 0.2, bt: 0.3, bb: 0 }, { z: 3.4 * s, w: 2.3 * s, ht: 1.9 * s, hb: 0, y: 1.3 * s, bw: 0.3, bt: 0.4, bb: 0 }], texMat(S.hull, 1, 1), 4));
  // armour panel lines on housing sides
  for (const x of [-1, 1]) { for (let z = -1.6; z < 2.6; z += 1.05) g.add(box(0.08 * s, 1.6 * s, 0.9 * s, S.hull2, x * 2.83 * s, 2.3 * s, z * s + 0.45 * s)); g.add(box(0.05, 0.14 * s, 3.8 * s, S.light, x * 2.86 * s, 3.3 * s, 0.4 * s)); }
  // roof: hatches, sight periscopes, ammo hoist, vents
  g.add(box(1.0 * s, 0.4 * s, 1.0 * s, S.dark, -1.2 * s, 3.9 * s, 1.4 * s)); g.add(cyl(0.3 * s, 0.3 * s, 0.6 * s, S.dark, 10, 1.3 * s, 4.0 * s, 1.6 * s));
  g.add(box(0.5 * s, 0.25 * s, 0.05, S.win, -1.2 * s, 3.95 * s, 0.89 * s));
  for (let i = 0; i < 5; i++) g.add(box(1.8 * s, 0.05 * s, 0.12 * s, S.black, 0.4 * s, 3.72 * s, (-0.4 + i * 0.3) * s));
  // the barrel: stepped, with recoil cylinders, copper cooling rings glowing between, huge muzzle brake
  const B = new THREE.Group(); B.position.set(0, 2.6 * s, -2.6 * s); B.rotation.x = 0.08; g.add(B);
  B.add(box(2.6 * s, 2.0 * s, 1.0 * s, S.dark, 0, 0, 0));
  B.add(zcyl(0.95 * s, 1.1 * s, 3.0 * s, S.gun, 28, 0, 0, -1.8 * s));
  for (const [x, y] of [[-0.9, 0.7], [0.9, 0.7], [0, -1.0]]) B.add(zcyl(0.22 * s, 0.22 * s, 3.6 * s, S.trim, 12, x * s, y * s, -2.0 * s));
  B.add(zcyl(0.75 * s, 0.85 * s, 11 * s, S.gun, 28, 0, 0, -8.5 * s));
  for (let i = 0; i < 9; i++) {
    const z = (-4.2 - i * 1.0) * s;
    B.add(zcyl(0.98 * s, 0.98 * s, 0.32 * s, i % 3 === 0 ? S.trim : S.accent, 28, 0, 0, z));
    B.add(zcyl(0.86 * s, 0.86 * s, 0.6 * s, coilM, 24, 0, 0, z - 0.5 * s)); for (let f = 0; f < 8; f++) { const a = f / 8 * Math.PI * 2; B.add(box(0.06 * s, 0.06 * s, 0.6 * s, S.dark, Math.cos(a) * 0.9 * s, Math.sin(a) * 0.9 * s, z - 0.5 * s)); }
  }
  B.add(zcyl(0.9 * s, 0.8 * s, 1.6 * s, S.gun, 28, 0, 0, -14.6 * s));
  // muzzle brake
  const mb = new THREE.Group(); mb.position.z = -16.2 * s; B.add(mb);
  mb.add(box(2.3 * s, 1.5 * s, 2.2 * s, S.dark, 0, 0, 0));
  for (const x of [-1, 1]) for (const z of [-0.6, 0, 0.6]) mb.add(box(0.1, 1.0 * s, 0.35 * s, S.black, x * 1.16 * s, 0, z * s));
  mb.add(zcyl(0.62 * s, 0.62 * s, 2.25 * s, S.black, 20, 0, 0, 0.01));
  mb.add(box(2.4 * s, 0.12 * s, 2.3 * s, S.hull2, 0, 0.78 * s, 0));
  // power cables down to the deck
  for (const x of [-1.6, 1.6]) g.add(L.beamBetween(new THREE.Vector3(x * s, 1.4 * s, 3.4 * s), new THREE.Vector3(x * 0.6 * s, 2.5 * s, -2.4 * s), 0.22 * s, S.accent));
  shadowShip(g); return g;
}
export function monitor(pal) {
  const S = mats(pal); const g = new THREE.Group();
  g.add(loft([
    { z: -14, w: 3.4, ht: 1.1, hb: 1.6, bw: 0.4 },
    { z: -11, w: 5.4, ht: 1.7, hb: 2.4, bw: 0.3 },
    { z: 8, w: 5.6, ht: 1.7, hb: 2.6, bw: 0.25 },
    { z: 13, w: 4.8, ht: 1.6, hb: 2.3, bw: 0.3 },
  ], texMat(S.hull, 1, 1), 6));
  g.add(loft([{ z: -13.8, w: 3.42, ht: 0.01, hb: 1.5, y: -0.25, bw: 0.4, bt: 0, bb: 0.45 }, { z: -11, w: 5.42, ht: 0.01, hb: 2.2, y: -0.25, bw: 0.3, bt: 0, bb: 0.45 }, { z: 8, w: 5.62, ht: 0.01, hb: 2.4, y: -0.25, bw: 0.25, bt: 0, bb: 0.45 }, { z: 12.8, w: 4.82, ht: 0.01, hb: 2.1, y: -0.25, bw: 0.3, bt: 0, bb: 0.45 }], texMat(S.dark, 1, 1), 5));
  // outrigger stabiliser booms (take the recoil)
  for (const s of [-1, 1]) {
    const bo = loft([{ z: -12, w: 0.6, ht: 0.5, hb: 0.7, bw: 0.4 }, { z: -9, w: 0.9, ht: 0.7, hb: 0.9 }, { z: 6, w: 0.9, ht: 0.7, hb: 0.9 }, { z: 9, w: 0.7, ht: 0.5, hb: 0.6 }], texMat(S.hull2, 1, 1), 3);
    bo.position.set(s * 7.6, -1.0, 0); g.add(bo);
    g.add(box(1.2, 0.12, 13, texMat(S.hull, 0.3, 2), s * 7.6, -0.25, -1.5));
    const eb = engine(0.55, 1.6, pal, { fins: 6 }); eb.position.set(s * 7.6, -1.1, 10.0); g.add(eb);
    for (const z of [-9, -5, -1, 3]) g.add(box(0.05, 0.35, 1.6, S.dark, s * 8.52, -1.0, z));
    for (const z of [-7, 0, 5]) g.add(box(2.4, 0.5, 1.0, S.dark, s * 6.3, -0.9, z));
    lightRow(g, pal, [s * 8.5, -0.3, -10], [s * 8.5, -0.3, 7], 5, 0.08);
    const pd = pdGun(pal, 0.6); pd.position.set(s * 7.6, -0.3, -4); g.add(pd);
    if (s < 0) sideWindows(g, pal, 5.6, 0.55, -8, 7.5, 1, 0.3, 0.7);
  }
  for (const s of [-1, 1]) for (let z = -10; z < 8; z += 2.2) g.add(box(0.15, 1.0, 2.05, texMat(S.hull2, 0.3, 0.3), s * 5.66, -0.5, z + 1.05));
  // hazard stripes at the barbette
  g.add(cyl(4.0, 4.0, 0.05, M.hazard(), 40, 0, 1.72, -3.5));
  const gun = bigGun(pal, 1); gun.position.set(0, 1.7, -3.5); g.add(gun);
  // aft bridge + small Terrashell
  g.add(loft([{ z: 3.5, w: 3.4, ht: 1.3, hb: 0, y: 1.7, bw: 0.25, bt: 0.4, bb: 0 }, { z: 12, w: 3.4, ht: 1.3, hb: 0, y: 1.7, bw: 0.25, bt: 0.4, bb: 0 }], texMat(S.hull, 1, 1), 4));
  sideWindows(g, pal, 3.4, 2.4, 4.5, 11.5, 1, 0.3, 0.8);
  const tw = tower(pal, { tiers: 2, w: 3.4, d: 3.2, h: 1.0, shrink: 0.8, mast: 3 }); tw.position.set(-0.4, 3.0, 5.6); g.add(tw);
  const ts = terrashell(pal, 2.1, { kind: 'city', height: 0.9 }); ts.position.set(0, 3.45, 10.0); g.add(ts);
  g.add(cyl(2.2, 2.4, 0.4, S.dark, 28, 0, 3.2, 10.0));
  greebles(g, pal, -4.8, 4.8, -12.5, -8.5, 1.7, 9, 0.8);
  greebles(g, pal, -4.8, -3.6, 3, 12, 1.7, 6, 0.8);
  greebles(g, pal, 3.6, 4.8, 3, 12, 1.7, 6, 0.8);
  // stern + engines
  g.add(loft([{ z: 12.5, w: 4.5, ht: 1.5, hb: 2.2 }, { z: 14, w: 4.5, ht: 1.5, hb: 2.2 }], texMat(S.dark, 1, 1), 4));
  for (const x of [-2.4, 2.4]) { const e = engine(1.6, 4.5, pal); e.position.set(x, -0.4, 14.8); g.add(e); }
  { const e = engine(0.8, 2, pal); e.position.set(0, 1.0, 14.4); g.add(e); }
  shadowShip(g); return g;
}

// ---------- C12 / D9 Carrier ----------
function flightDeckTex(pal) {
  const c = document.createElement('canvas'); c.width = 512; c.height = 1792; const g = c.getContext('2d');
  const W = c.width, H = c.height;
  const img = g.createImageData(W, H); const b = pal.deck;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const n = L.fbm(x * 0.02, y * 0.02, 3) - 0.5, i = (y * W + x) * 4; img.data[i] = b[0] + n * 26; img.data[i + 1] = b[1] + n * 26; img.data[i + 2] = b[2] + n * 26; img.data[i + 3] = 255; }
  g.putImageData(img, 0, 0);
  g.strokeStyle = 'rgba(0,0,0,0.35)'; g.lineWidth = 2;
  for (let x = 0; x <= W; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, H); g.stroke(); }
  for (let y = 0; y <= H; y += 96) { g.beginPath(); g.moveTo(0, y); g.lineTo(W, y); g.stroke(); }
  for (let i = 0; i < 160; i++) { g.fillStyle = `rgba(0,0,0,${rr(0.05, 0.25)})`; g.fillRect(rr(80, 430), rand() * H, rr(2, 6), rr(40, 200)); }
  const line = pal.key === 'dm' ? '#d84030' : '#f0e0b0', yel = pal.key === 'dm' ? '#c02a20' : '#e8b030';
  g.fillStyle = line; g.fillRect(14, 0, 6, H); g.fillRect(W - 20, 0, 6, H);
  for (let y = 40; y < H - 40; y += 70) g.fillRect(W / 2 - 4, y, 8, 40);
  // angled landing lane
  g.save(); g.translate(W * 0.5, H * 0.62); g.rotate(-0.12); g.strokeStyle = yel; g.lineWidth = 5; g.setLineDash([30, 20]); g.strokeRect(-110, -560, 220, 1150); g.restore();
  // landing circles + numbers
  g.font = 'bold 54px sans-serif'; g.textAlign = 'center';
  for (const [i, y] of [[1, 1350], [2, 1530], [3, 1170]]) { g.strokeStyle = line; g.lineWidth = 5; g.setLineDash([]); g.beginPath(); g.arc(W * 0.3, y, 52, 0, 7); g.stroke(); g.fillStyle = line; g.fillText(String(i), W * 0.3, y + 18); }
  // catapults
  for (const x of [W * 0.38, W * 0.62]) { g.fillStyle = 'rgba(10,10,10,0.8)'; g.fillRect(x - 4, 40, 8, 520); g.fillStyle = yel; for (let y = 40; y < 560; y += 40) g.fillRect(x - 14, y, 28, 4); }
  // hazard bands at the bow and stern
  for (const y0 of [0, H - 40]) for (let x = -40; x < W; x += 40) { g.fillStyle = yel; g.beginPath(); g.moveTo(x, y0 + 40); g.lineTo(x + 20, y0 + 40); g.lineTo(x + 40, y0); g.lineTo(x + 20, y0); g.fill(); }
  g.font = 'bold 120px sans-serif'; g.fillStyle = line; g.globalAlpha = 0.8; g.fillText(pal.key === 'dm' ? 'XIII' : '12', W * 0.72, H - 120); g.globalAlpha = 1;
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 8; t.wrapS = THREE.RepeatWrapping; t.repeat.x = -1; return t;
}
export function carrier(pal) {
  const S = mats(pal); const g = new THREE.Group();
  const DW = 14, DL = 50, DY = 4.6, HF = 2.3;   // deck height, hangar floor height
  const dm = pal.key === 'dm';
  // hull under the hangar level
  g.add(loft([{ z: -25, w: 2.0, ht: 1.6, hb: 1.6, y: 0.8, bw: 0.4 }, { z: -20, w: 4.8, ht: 2.2, hb: 2.6 }, { z: 18, w: 5.2, ht: 2.2, hb: 2.8 }, { z: 23, w: 4.6, ht: 2.0, hb: 2.4 }], texMat(S.hull, 1, 1), 6));
  g.add(loft([{ z: -19.8, w: 4.82, ht: 0.01, hb: 2.4, y: -0.3, bw: 0.3, bt: 0, bb: 0.42 }, { z: 18, w: 5.22, ht: 0.01, hb: 2.5, y: -0.3, bw: 0.3, bt: 0, bb: 0.42 }, { z: 22.8, w: 4.62, ht: 0.01, hb: 2.1, y: -0.3, bw: 0.3, bt: 0, bb: 0.42 }], texMat(S.dark, 1, 1), 5));
  sideWindows(g, pal, 5.2, 0.6, -16, 16, 2, 0.3, 0.6);
  // hull-side pipes, vents and armour plates
  for (const s of [-1, 1]) {
    for (const y of [-0.4, -0.65]) g.add(zcyl(0.09, 0.09, 34, y < -0.5 ? S.accent : S.trim, 8, s * 5.27, y, 0));
    for (let z = -16; z < 17; z += 4) { g.add(box(0.12, 0.6, 1.4, S.dark, s * 5.28, -1.4, z)); for (let k = 0; k < 4; k++) g.add(box(0.14, 0.04, 1.2, S.black, s * 5.3, -1.6 + k * 0.13, z)); }
    for (let z = -17; z < 18; z += 2.6) g.add(box(0.16, 0.5, 0.5, S.hull2, s * 5.27, -2.2, z));
    lightRow(g, pal, [s * 5.3, 1.9, -18], [s * 5.3, 1.9, 18], 10, 0.07);
  }
  // ---- hangar level: open side bays with lit interiors and parked fighters ----
  const HW = DW - 1.0, HH = DY - 0.22 - HF;
  g.add(box(HW, 0.3, DL - 5, texMat(S.dark, 2, 6), 0, HF - 0.15, 0));                 // hangar floor slab
  g.add(box(HW + 0.1, 0.1, DL - 5, M.hazard(), 0, HF - 0.32, 0));
  const backM = new THREE.MeshStandardMaterial({ map: L.tex.metal([12, 1], [70, 62, 56]), color: 0xc8b8a0, emissive: pal.win, emissiveIntensity: 0.12, roughness: 0.8 });
  g.add(box(0.2, HH, DL - 6, backM, 0, HF + HH / 2, 0));                               // centre wall
  const bayL = 3.6, nb = 12, z0 = -(nb * bayL) / 2;
  for (const s of [-1, 1]) {
    for (let i = 0; i <= nb; i++) {
      const z = z0 + i * bayL;
      g.add(box(0.45, HH, 0.45, S.hull2, s * (HW / 2 - 0.2), HF + HH / 2, z));          // pillars
      g.add(box(0.5, 0.5, 0.12, M.hazard(), s * (HW / 2 - 0.15), HF + 0.25, z + 0.24));
      g.add(L.beamBetween(new THREE.Vector3(s * 4.9, 0.4, z), new THREE.Vector3(s * (HW / 2 - 0.2), HF - 0.3, z), 0.3, S.hull2)); // braces
      g.add(box(0.35, HH * 0.8, 0.08, S.dark, s * 0.3, HF + HH * 0.45, z));             // ribs on centre wall
    }
    for (let i = 0; i < nb; i++) {
      const zc = z0 + (i + 0.5) * bayL;
      // lit bay interior
      g.add(box(3.0, 0.08, 0.3, S.win, s * 3.8, HF + HH - 0.12, zc)); g.add(box(0.3, 0.08, 2.4, S.win, s * 1.2, HF + HH - 0.12, zc));
      const wp = winPanel(2.4, 0.5, 6, 1, pal, 0.85); wp.position.set(s * 0.12, HF + HH * 0.62, zc); wp.rotation.y = s * Math.PI / 2; g.add(wp);
      if (s < 0) { const l = new THREE.PointLight(pal.win, 5, 6, 2); l.position.set(-4.5, HF + HH - 0.5, zc); g.add(l); }
      g.add(box(0.06, 0.02, bayL - 0.6, S.light, s * (HW / 2 - 0.1), HF + 0.02, zc));
      if (i % 4 !== 2) { const f = fighter(pal, { glow: false }); f.scale.setScalar(1.55); f.position.set(s * 4.6, HF + 0.45, zc); f.rotation.y = s * Math.PI / 2; g.add(f); }
      else { g.add(box(1.0, 0.7, 1.4, M.yellow(), s * 4.2, HF + 0.35, zc)); g.add(box(0.5, 1.2, 0.5, S.accent, s * 2.4, HF + 0.6, zc + 0.8)); }
      // racks of spares / fuel tanks at the back of each bay
      g.add(cyl(0.25, 0.25, 0.9, S.trim, 10, s * 1.0, HF + 0.45, zc - 1.0));
      g.add(box(0.8, 0.5, 0.6, S.dark, s * 1.0, HF + 0.25, zc + 1.0));
    }
    const cr = crew(14, s * 5.8, s * 1.5, z0 + 1, -z0 - 1, HF, 0.5); g.add(cr);
  }
  // ---- flight deck ----
  const dt = flightDeckTex(pal);
  const deckTop = new THREE.MeshStandardMaterial({ map: dt, roughness: 0.75, metalness: 0.2 });
  const deck = new THREE.Mesh(new THREE.BoxGeometry(DW, 0.45, DL), [S.dark, S.dark, deckTop, S.dark, S.dark, S.dark]);
  deck.position.set(0, DY, 0); g.add(deck);
  g.add(box(DW - 0.2, 0.25, DL - 0.5, texMat(S.hull, 2, 6), 0, DY - 0.32, 0));
  for (const s of [-1, 1]) {
    g.add(box(0.15, 0.25, DL, S.trim, s * DW / 2, DY + 0.1, 0));
    lightRow(g, pal, [s * (DW / 2 + 0.05), DY + 0.25, -DL / 2 + 0.5], [s * (DW / 2 + 0.05), DY + 0.25, DL / 2 - 0.5], 22, 0.08);
    // catwalk with railing, pipes under the deck edge
    g.add(box(0.8, 0.06, DL - 6, S.dark, s * (DW / 2 + 0.4), DY - 0.5, 0));
    g.add(box(0.04, 0.04, DL - 6, S.trim, s * (DW / 2 + 0.78), DY - 0.05, 0));
    for (let z = -22; z <= 22; z += 2) g.add(box(0.04, 0.45, 0.04, S.trim, s * (DW / 2 + 0.78), DY - 0.27, z));
    for (const y of [-0.75, -0.95]) g.add(zcyl(0.08, 0.08, DL - 4, y < -0.8 ? S.accent : S.trim, 8, s * (DW / 2 - 0.1), DY + y, 0));
    // point-defence guns all along the deck edge
    for (const z of [-21, -13, -5, 3, 11, 20]) {
      if (s > 0 && z > -2 && z < 12) continue; // island side
      g.add(box(1.4, 0.35, 1.8, S.dark, s * (DW / 2 + 1.0), DY - 0.35, z));
      g.add(L.beamBetween(new THREE.Vector3(s * (DW / 2 + 1.4), DY - 0.5, z), new THREE.Vector3(s * (DW / 2 - 0.2), DY - 1.6, z), 0.18, S.hull2));
      const p = pdGun(pal, 0.85); p.position.set(s * (DW / 2 + 1.1), DY - 0.17, z); p.rotation.y = s * -0.9; g.add(p);
    }
  }
  lightRow(g, pal, [-5, DY + 0.25, DL / 2 - 0.2], [5, DY + 0.25, DL / 2 - 0.2], 9, 0.1, 'glowHot');
  // elevator lowered into the hangar with a fighter on it
  g.add(box(4, 0.08, 4, S.black, -3.6, DY + 0.24, 6));
  g.add(box(3.8, 0.2, 3.8, S.dark, -3.6, DY - 1.0, 6));
  { const f = fighter(pal, { glow: false }); f.scale.setScalar(1.5); f.position.set(-3.6, DY - 0.62, 6); f.rotation.y = 0.4; g.add(f); }
  g.add(box(3.6, 0.06, 3.6, S.dark, 2.5, DY + 0.25, -6)); g.add(box(3.7, 0.07, 0.12, M.hazard(), 2.5, DY + 0.26, -7.8)); g.add(box(3.7, 0.07, 0.12, M.hazard(), 2.5, DY + 0.26, -4.2));
  // parked fighters on deck, aft, with deck crew and tractors
  for (let i = 0; i < 4; i++) { const f = fighter(pal); f.scale.setScalar(2.0); f.position.set(-5.0 + i * 2.9, DY + 0.7, 20); f.rotation.y = 0.7; g.add(f); }
  for (let i = 0; i < 3; i++) { const f = fighter(pal); f.scale.setScalar(2.0); f.position.set(-5.0 + i * 2.9, DY + 0.7, 15.2); f.rotation.y = 0.7; g.add(f); }
  { const suit = crew(10, -5.5, 2, 12, 22, DY + 0.23, 0.42); suit.traverse(o => { if (o.isMesh && o.position.y > 0.4 && o.position.y < 0.9) o.material = M.cloth(dm ? 0x8a2020 : 0xd8c8a0); }); g.add(suit); }
  g.add(box(0.9, 0.4, 1.2, M.yellow(), 1.6, DY + 0.42, 17)); g.add(box(0.7, 0.55, 1.1, S.accent, 2.8, DY + 0.5, 17.8));
  g.add(cyl(0.3, 0.3, 1.2, S.trim, 10, 3.2, DY + 0.6, 12.5)).children.at(-1).rotation.z = Math.PI / 2;
  // bow catapults: one fighter waiting behind a blast shield, one launching with a long streak
  { const f = fighter(pal); f.scale.setScalar(2.0); f.position.set(-1.25, DY + 0.7, -15); g.add(f); const bs = box(1.6, 0.9, 0.12, S.dark, -1.25, DY + 0.65, -12.9); bs.rotation.x = -0.5; g.add(bs); }
  {
    const f = fighter(pal); f.scale.setScalar(2.0); f.position.set(1.25, DY + 1.0, -27.5); f.rotation.x = -0.06; g.add(f);
    const p = plume(pal, 9, 2.2); p.position.set(1.25, DY + 1.0, -26.0); g.add(p);
    // launch streak along the catapult track
    const sm = new THREE.MeshBasicMaterial({ color: dm ? 0xff7040 : 0xbfe6ff, transparent: true, opacity: 0.85, blending: THREE.AdditiveBlending, depthWrite: false });
    const st = new THREE.Mesh(new THREE.PlaneGeometry(0.6, 16), sm); st.rotation.x = -Math.PI / 2; st.position.set(1.25, DY + 0.3, -19); g.add(st);
    const st2 = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 10), new THREE.MeshBasicMaterial({ color: dm ? 0xff5a28 : 0x8fc8e8, transparent: true, opacity: 0.18, blending: THREE.AdditiveBlending, depthWrite: false })); st2.rotation.x = -Math.PI / 2; st2.position.set(1.25, DY + 0.32, -21); g.add(st2);
    g.add(L.smokePuffs(1.25, DY + 0.3, -19, 5, 0.5));
    g.add(box(0.5, 0.25, 0.6, S.trim, 1.25, DY + 0.35, -24.6));
  }
  // launched fighters ahead in formation
  for (const [x, y, z, r] of [[4, DY + 3.0, -36, 0.15], [-2, DY + 5.0, -43, -0.1], [8, DY + 4.2, -41, 0.2]]) { const f = fighter(pal); f.scale.setScalar(2.0); f.position.set(x, y, z); f.rotation.z = r; g.add(f); const p = plume(pal, 5, 1.4); p.position.set(x, y, z + 1.6); g.add(p); }
  // one coming in to land, close to the camera, gear lights on
  { const f = fighter(pal); f.scale.setScalar(2.6); f.position.set(-12, DY + 2.5, 30); f.rotation.set(0.1, -0.3, 0.12); g.add(f); const p = plume(pal, 3, 1.4); p.position.set(-11.4, DY + 2.4, 32.0); g.add(p);
    for (const dx of [-0.4, 0.4]) g.add(new THREE.Mesh(new THREE.SphereGeometry(0.09, 6, 4), S.glowHot)).children.at(-1).position.set(-12 + dx, DY + 2.15, 29.4); }
  // island (starboard) + Terrashell sponson
  const isl = tower(pal, { tiers: 3, w: 3.0, d: 7.0, h: 1.4, shrink: 0.82, mast: 4 }); isl.position.set(5.2, DY + 0.22, 1); g.add(isl);
  { const d = dish(pal, 0.9); d.position.set(5.2, DY + 4.8, 4.2); g.add(d); }
  greebles(g, pal, 4.0, 6.4, -3.6, -2.6, DY + 0.22, 4, 0.6);
  g.add(box(6.5, 0.4, 7, S.hull2, DW / 2 + 2.6, DY - 0.4, 7));
  const ts = terrashell(pal, 2.6, { kind: 'city', height: 0.9 }); ts.position.set(DW / 2 + 2.9, DY + 0.5, 7); g.add(ts);
  g.add(cyl(2.7, 2.9, 0.6, S.dark, 28, DW / 2 + 2.9, DY + 0.0, 7));
  for (const s of [-1, 1]) { const t = turret(pal, { size: 0.7, barrels: 2, len: 2.5 }); t.position.set(s * 3.2, 1.6, -21); g.add(t); }
  // engines
  g.add(loft([{ z: 22.5, w: 4.5, ht: 1.9, hb: 2.3 }, { z: 24, w: 4.5, ht: 1.9, hb: 2.3 }], texMat(S.dark, 1, 1), 4));
  for (const x of [-2.6, 2.6]) for (const y of [0.7, -1.5]) { const e = engine(1.05, 3, pal); e.position.set(x, y, 24.6); g.add(e); }
  shadowShip(g); return g;
}
