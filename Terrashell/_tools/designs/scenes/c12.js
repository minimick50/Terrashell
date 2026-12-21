import { L, THREE, stage, finish, PAL } from './_capital.js';
import { carrier } from './_capital_ships.js';
L.seed(1212);
const S = stage({ size: 40, exposure: 0.85, seedN: 12 });
S.scene.add(carrier(PAL.player));
S.camera.position.set(-45, 21, 50); S.camera.lookAt(3, 1.5, 2.5);
finish(S);
