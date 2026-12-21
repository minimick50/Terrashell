import { L, THREE, stage, finish, PAL } from './_capital.js';
import { monitor } from './_capital_ships.js';
L.seed(710);
const S = stage({ size: 26, exposure: 0.9, seedN: 210 });
const ship = monitor(PAL.dominion); S.scene.add(ship);
S.camera.position.set(...[-40,26,33].map(v => v * 0.98)); S.camera.lookAt(...[0.5,0,-3].map((v, i) => v + [1.5, 1, 2][i]));
finish(S);
