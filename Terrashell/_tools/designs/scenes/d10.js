import { L, THREE, stage, finish, PAL } from './_capital.js';
import { flagship } from './_capital_ships.js';
L.seed(713);
const S = stage({ size: 40, exposure: 0.9, seedN: 213 });
const ship = flagship(PAL.dominion); S.scene.add(ship);
S.camera.position.set(...[-66,40,58].map(v => v * 0.88)); S.camera.lookAt(...[2,-1,0].map((v, i) => v + [2, 0, 4][i]));
finish(S);
