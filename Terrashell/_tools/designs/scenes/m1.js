// M1-M8 People: lineup of ten townsfolk with shaped heads, faces, hair, layered clothes, tools and roles
import { L, THREE, M, rr, rand, pick, studio, B, C, S, glow, shadow, figure, fabricM } from './_industry.js';

L.seed(801);
const St = studio({ exposure: 0.74, bloom: [0.18, 0.4, 0.98], key: 2.0, size: 12, fov: 24, amb: 0.22, fillI: 0.6 });
const { scene, camera } = St;
// paving floor strip with a brass edge (a street inside a Terrashell)
const floor = L.box(15, 0.2, 3.2, L.mat('paveM1', { map: L.tex.paving([10, 2]), bumpMap: L.tex.paving([10, 2]), bumpScale: 0.6, roughness: 0.9 }), 0, -0.1, 0.1); floor.receiveShadow = true; scene.add(floor);
scene.add(L.box(15.2, 0.12, 0.12, M.brass(), 0, -0.04, 1.75));
for (let x = -7; x <= 7; x += 1) { const l = L.cyl(0.03, 0.03, 0.03, L.M.lampGlow(0xffc070), 8, x, 0.0, 1.82); scene.add(l); }

const people = [
  // miner
  { role: 'Miner', o: { skin: 0xc08a60, hair: { style: 'short', color: 0x2a1a10 }, hat: 'hard', top: { type: 'overall', color: 0x3a4a5a, pattern: 'denim', under: 0x8a3a26, underPattern: 'plaid' }, legs: { color: 0x3a4a5a, pattern: 'denim' }, sleeve: 'rolled', poseR: 'shoulder', extras: ['pick', 'hivis'], gloves: 0x6a4a2a, beard: true, build: 1.12 } },
  // farmer
  { role: 'Farmer', o: { skin: 0xe0b090, hair: { style: 'pony', color: 0x9a5a2a }, hat: 'wide', top: { type: 'overall', color: 0x5a6a3a, under: 0xd8c8a0, underPattern: 'plaid' }, legs: { color: 0x5a6a3a }, sleeve: 'rolled', poseR: 'hold', extras: ['fork'], boots: 0x3a2a1a } },
  // engineer
  { role: 'Engineer', o: { skin: 0x8a5a3a, hair: { style: 'curly', color: 0x1a1210 }, hat: 'pilot', top: { type: 'jacket', color: 0x8a5a30, pattern: 'leather' }, legs: { color: 0x3a3028 }, poseL: 'relaxed', extras: ['wrench', 'toolbelt'], gloves: 0x3a2a1a } },
  // pilot
  { role: 'Pilot', o: { skin: 0xf0c8a8, hair: { style: 'short', color: 0x6a4a2a }, hat: 'pilot', top: { type: 'jacket', color: 0x5a3a22, pattern: 'leather' }, legs: { color: 0x6a6048 }, poseR: 'hip', extras: ['scarf'], scarfColor: 0xd8c8a8, mustache: true } },
  // trader / cook
  { role: 'Trader', o: { skin: 0xc8946a, hair: { style: 'bun', color: 0x2a1a10 }, top: { type: 'shirt', color: 0x2e5a5a, pattern: 'stripe' }, skirt: 0x7a3a26, skirtPattern: 'plain', legs: { color: 0x2a2a30 }, sleeve: 'rolled', poseL: 'carry', poseR: 'carry', extras: ['apron', 'crate'], apronColor: 0xd8c8a0 } },
  // ice worker in parka
  { role: 'Ice worker', o: { skin: 0xe8c0a0, hair: { style: 'short', color: 0x3a2a20 }, hat: 'hood', top: { type: 'parka', color: 0xc04030 }, legs: { color: 0x2a3a4a }, gloves: 0x2a2a2a, poseL: 'relaxed', extras: ['lantern'], build: 1.12 } },
  // foundry worker
  { role: 'Foundry worker', o: { skin: 0x5a3a24, hair: { style: 'bald', color: 0x1a1210 }, hat: 'beanie', hatColor: 0x3a3a3a, top: { type: 'shirt', color: 0x4a4a48 }, legs: { color: 0x3a3028 }, sleeve: 'rolled', extras: ['apron', 'toolbelt'], apronColor: 0x6a4426, gloves: 0x8a6a3a, beard: true, build: 1.15, poseR: 'hip' } },
  // scientist
  { role: 'Scientist', o: { skin: 0xf0c8a8, hair: { style: 'long', color: 0x1a1a1a }, top: { type: 'coat', color: 0xa8a290 }, legs: { color: 0x3a3a48 }, glasses: true, poseL: 'hold', extras: ['clipboard', 'satchel'] } },
  // child
  { role: 'Child', o: { skin: 0xd8a070, hair: { style: 'curly', color: 0x5a3a1a }, hat: 'beanie', hatColor: 0x3a6a8a, top: { type: 'jacket', color: 0xc89838 }, legs: { color: 0x5a3a2a }, poseL: 'wave', extras: ['satchel'], scale: 0.68 } },
  // elder
  { role: 'Elder', o: { skin: 0xc8946a, hair: { style: 'short', color: 0xc8c0b8 }, hat: 'flat', top: { type: 'coat', color: 0x4a3a30, pattern: 'plaid' }, legs: { color: 0x3a3028 }, poseR: 'cane', extras: ['cane', 'scarf'], scarfColor: 0x8a2a1a, mustache: true, beard: false, scale: 0.94 } },
  // guard / officer
  { role: 'Officer', o: { skin: 0x8a5a3a, hair: { style: 'short', color: 0x1a1210 }, hat: 'officer', top: { type: 'uniform', color: 0x2a3446 }, legs: { color: 0x2a3446 }, poseR: 'hip', poseL: 'relaxed', extras: ['epaulettes', 'medal'], boots: 0x141414 } },
];
const row = +(new URLSearchParams(location.search).get('row') || 0);
const list = row ? people.slice(6) : people.slice(0, 6);
const N = list.length, SP = 1.28;
list.forEach((p, i) => {
  const f = figure({ ...p.o, chunk: 1.38, headScale: 1.35 }); f.position.set((i - (N - 1) / 2) * SP, 0, (i % 2) * 0.25 - 0.1); f.rotation.y = rr(-0.2, 0.2); scene.add(f);
});
camera.position.set(0, 1.45, 7.7);
camera.lookAt(0, 1.2, 0);
St.render();
L.done();
