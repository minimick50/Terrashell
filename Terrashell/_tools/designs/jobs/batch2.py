import json
J={}; T={}
PARTS=dict(x_phaser='phaser',x_pulse='pulseGuns',x_repeater='repeater',x_cannon='heavyCannon',x_lance='lance',x_siege='siegeBattery',x_rail='railDriver',
  x_bubble='bubbleShield',x_deep='deepShield',x_quick='quickShield',x_layered='layeredPlating',x_heavy='heavyPlating',x_light='lightPlating',
  x_ion='ionDrive',x_burner='burner',x_gyro='gyroDrive',x_twin='twinThrusters',x_torch='fusionTorch',x_computer='targetingComputer',x_drones='repairDrones',
  x_scanner='scanner',x_jammer='jammer',x_quarters='crewQuarters',x_bay='fighterBay',x_relic='relic')
SZ=dict(x_phaser=1.6,x_pulse=1.6,x_repeater=1.7,x_cannon=2.3,x_lance=2.4,x_siege=2.4,x_rail=2.4,x_bubble=1.0,x_deep=1.1,x_quick=1.0,x_layered=1.1,x_heavy=1.2,x_light=1.0,
  x_ion=2.0,x_burner=2.3,x_gyro=2.0,x_twin=2.0,x_torch=2.3,x_computer=1.4,x_drones=1.5,x_scanner=1.5,x_jammer=1.5,x_quarters=1.3,x_bay=1.8,x_relic=1.1)
for k,fn in PARTS.items():
    J[k]=dict(mode='fn',mod='_parts.js',call=f'm.{fn}()'); aim='tip' if k in ('x_phaser','x_pulse','x_repeater','x_cannon','x_lance','x_siege','x_rail') else 'glow' if k in ('x_ion','x_burner','x_gyro','x_twin','x_torch') else 'thinx' if k in ('x_layered','x_heavy','x_light') else None
    T[k]=dict(rot=0,part=SZ[k],env='ship',**({'aim':aim} if aim else {}),**({'post':180} if k=='x_phaser' else {}))
json.dump(J,open('/home/claude/rpw/jobs/b2.json','w')); json.dump(T,open('/home/claude/rpw/jobs/b2t.json','w')); print(len(J))
