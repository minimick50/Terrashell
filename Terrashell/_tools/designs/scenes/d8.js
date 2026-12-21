import { L, THREE, stage, finish, PAL } from './_capital.js';
import { cruiser } from './_capital_ships.js';
L.seed(711);
const S = stage({ size: 26, exposure: 0.9, seedN: 211 });
const ship = cruiser(PAL.dominion); S.scene.add(ship);
S.camera.position.set(...[-44,27,39].map(v => v * 0.98)); S.camera.lookAt(...[1.5,-0.5,0].map((v, i) => v + [0.5, 1, 0][i]));
finish(S);
