import { L, THREE, stage, finish, PAL } from './_capital.js';
import { cruiser } from './_capital_ships.js';
L.seed(1111);
const S = stage({ size: 26, exposure: 0.85, seedN: 11 });
S.scene.add(cruiser(PAL.player));
S.camera.position.set(...[-44, 27, 39].map(v => v * 0.98)); S.camera.lookAt(...[1.5, -0.5, 0].map((v, i) => v + [0.5, 1, 0][i]));
finish(S);
