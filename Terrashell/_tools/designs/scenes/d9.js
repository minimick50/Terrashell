import { L, THREE, stage, finish, PAL } from './_capital.js';
import { carrier } from './_capital_ships.js';
L.seed(709);
const S = stage({ size: 40, exposure: 0.9, seedN: 209 });
S.scene.add(carrier(PAL.dominion));
S.camera.position.set(-45, 21, 50); S.camera.lookAt(3, 1.5, 2.5);
finish(S);
