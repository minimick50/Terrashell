import { L, THREE, stage, finish } from './_capital.js';
import { wayfarer } from './_capital_wayfarer.js';
L.seed(101);
const S = stage({ size: [0, 22, 28, 34][1], exposure: 0.85, seedN: 1 });
S.scene.add(wayfarer(1));
const D = [0, 1.0, 1.3, 1.62][1];
S.camera.position.set(...[-38 * D, 25 * D, 34 * D].map(v => v * 0.88)); S.camera.lookAt(...[0.5, 0.5, -1].map((v, i) => v + [2, 0, 4][i]));
finish(S);
