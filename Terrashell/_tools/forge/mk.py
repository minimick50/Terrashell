# python3 mk.py name[,name] 0,1,2   build models with the home-made kit, at those levels of detail, into out/
import os,sys; os.chdir(os.path.dirname(os.path.abspath(__file__))); os.makedirs('out',exist_ok=True)
import forge,random
from kit import Kit
import home,cities,cities2,ships,parts,place,ships2
place.install(home,cities,cities2)
for n_ in cities2.ALL: setattr(cities,n_,getattr(cities2,n_)); cities.ALL.append(n_)
SP=[-.5,.7,.5, 1.6,1.5,1.45, .34,.35,.40, .10,.10,.13]; WARM=[-.4,.75,.5, 1.0,.85,.7, .42,.36,.3, .22,.16,.1]
def one(n,l):
    k=Kit(l,seed=7)
    if n=='home' or n in cities.ALL: k=place.build(lambda q:Kit(q,seed=7),home.home if n=='home' else getattr(cities,n),n,l)
    if n=='home': return forge.export(k,f'{n}_{l}',[160,96,64][l])
    if n in cities.ALL: return forge.export(k,f'{n}_{l}',[128,96,64][l])
    if n.startswith('ax_'): import annex; annex.build(k,n[3:]); return forge.export(k,f'{n}_{l}',64,SP)
    if n[:2]=='up' and n[2:].isdigit(): import ups; ups.up(k,int(n[2:])); return forge.export(k,f'{n}_{l}',64,SP)
    if n=='jelly': import ups; ups.jelly(k); return forge.export(k,f'{n}_{l}',64,SP)
    if n in('h_core','h_node','h_gun'): s=n[2:]; k.cell=[.7,2.4,7][l]; getattr(ships,'battery' if s=='gun' else s)(k); return forge.export(k,f'{n}_{l}',96,SP,meta=dict(len=ships.LEN[s]))
    if n.startswith('b_') or n.startswith('x_'): f=getattr(ships2,n); L=ships2.BL.get(n,1.2); k.cell=[.5,2,6][l]*max(.12,L/22); k.cut*=L/9; k.cute*=L/16; f(k); return forge.export(k,f'{n}_{l}',96,SP,meta=dict(len=L))
    if n.startswith('h_'): s=n[2:]; k.cell=[.5,2,6][l]; k.cut*=ships.LEN[s]/9; k.cute*=ships.LEN[s]/16; ships.hush(k,s); return forge.export(k,f'{n}_{l}',96,SP,meta=dict(len=ships.LEN[s]))
    if n.startswith('s_') or n.startswith('n_'): s=n[2:]; k.cell=[.5,2,6][l]; k.cut*=ships.LEN[s]/9; k.cute*=ships.LEN[s]/16; (getattr(ships2,s) if hasattr(ships2,s) and not hasattr(ships,s) else getattr(ships,s))(k,1 if n[0]=='n' else 0); return forge.export(k,f'{n}_{l}',96,SP,meta=dict(len=ships.LEN[s]))
    if n in('hulk','berg','monolith','scaffold','halo','shard','isle'): getattr(ships,n)(k); return forge.export(k,f'{n}_{l}',64,SP)
    if n.startswith('dep_'): ships.deposit(k,n[4:]); return forge.export(k,f'{n}_{l}',96,SP)
    if n.startswith('p_'): ships.prop(k,n[2:]); return forge.export(k,f'{n}_{l}',64,WARM)
    if n in('gate','asteroid','portal'): getattr(ships,n)(k); return forge.export(k,f'{n}_{l}',64,SP)
    if n.startswith('w_'): parts.biomech(k,n[2:]); return forge.export(k,f'{n}_{l}',96,WARM)
    if n.startswith('mech'): parts.mech(k,0,0,0,0,int(n[4]),1.); return forge.export(k,f'{n}_{l}',96,WARM)
    if n.startswith('person'): k.rng.seed(int(n[6])); parts.person(k,0,0,0,0,pose='stand'); return forge.export(k,f'{n}_{l}',64,WARM)
    if n.startswith('truck'): parts.truck(k,0,0,0,0,int(n[5]),['rust','teal','cream','hull'][int(n[5])]); return forge.export(k,f'{n}_{l}',64,WARM)
    if n=='xgantry': parts.gantry(k,0,0,0,2.7,1.9,hook=.6,depth=1.3); return forge.export(k,f'{n}_{l}',96,WARM)
    if n.startswith('rock'): import rocks; rocks.rock(k,int(n[4:])); return forge.export(k,f'{n}_{l}',64,SP)
    if n.startswith('o_'): import orbit; k.cell=[.8,2.4,7][l]; getattr(orbit,n)(k); return forge.export(k,f'{n}_{l}',64,SP)
    if n.startswith('v_'): import sights; k.cell=[.8,2.0,6][l]; getattr(sights,n)(k); return forge.export(k,f'{n}_{l}',80,SP)
    if n.startswith('room_'): import rooms; getattr(rooms,n[5:])(k); return forge.export(k,f'{n}_{l}',128,[-.2,.9,.3, .30,.27,.24, .10,.095,.09, .05,.04,.035])
    if n=='hall': import hall; hall.hall(k); return forge.export(k,f'{n}_{l}',160,[-.2,.9,.3, .30,.27,.24, .10,.095,.09, .05,.04,.035])
    if n=='tdoor': # where a line meets the glass: a brass arch with glass doors slid open
        w,h=2.0,1.9
        for sx in (-1,1):
            k.box(sx*(w/2+.15),0,0,.3,h,.5,'brass',.04); k.box(sx*(w/2+.15),.1,.26,.06,h*.85,.02,'lamp',0)
            k.box(sx*(w*.42),.02,.05,w*.3,h-.1,.04,'icel',.01); k.box(sx*(w*.42),h*.5,.08,w*.3,.05,.05,'brass',0)
        k.box(0,h,0,w+.6,.36,.55,'brass',.05); k.box(0,h+.1,.29,w*.55,.16,.02,'tgreen',0); k.box(0,h-.08,0,w+.62,.08,.57,'yellow',.01)
        return forge.export(k,f'{n}_{l}',64,WARM)
    if n=='tram2': # glass-roofed pods with sliding glass doors
        for i in range(2):
            with k.at(0,.12,-1.1+i*2.2):
                k.box(0,-.05,0,1.0,.55,2.0,'hullg',.1); k.box(0,.38,0,.98,.5,1.9,'win',.12); k.box(0,.66,0,.7,.08,1.6,'hulld',.03)
                for sx in (-.5,.5):
                    for zz in (-.6,0,.6): k.box(sx,.38,zz,.03,.5,.04,'brass',0)
                k.box(0,-.38,0,.8,.12,1.8,'black',.02)
        k.box(0,.4,2.14,.62,.2,.04,'lamp',0); k.box(0,.4,-2.14,.62,.14,.04,'redg',0); return forge.export(k,f'{n}_{l}',64,WARM)
    if n=='tram3': # long maglev of the finished capital
        for i in range(3):
            with k.at(0,.18,-2.0+i*2.0):
                k.box(0,0,0,.9,.6,1.9,'hullg',.22,taper=.9); k.box(0,.24,0,.92,.22,1.8,'win',.1); k.box(0,-.12,0,.92,.05,1.85,'cyang',0); k.box(0,-.34,0,.5,.08,1.7,'cyang',0)
                for sx in (-.46,.46): k.box(sx,.0,.3,.02,.5,.45,'win',0)
        k.box(0,.3,3.05,.6,.3,.25,'hullg',.15,taper=.5); k.box(0,.35,3.15,.4,.1,.05,'lamp',0); k.box(0,.35,-3.0,.5,.1,.05,'redg',0); return forge.export(k,f'{n}_{l}',64,WARM)
    if n.startswith('goods_'): # goods trains: an engine and wagons carrying what the line's bubble makes
        kd=n[6:]; cargo={'mining':'rockd','foundry':'plate','farm':'leaf','ice':'ice','energy':'teal','shipyard':'orange'}[kd]
        with k.at(0,.12,2.4): k.box(0,0,0,.9,.7,1.4,'rust' if kd!='energy' else 'yellow',.1); k.box(0,.42,-.2,.7,.3,.7,'dark',.05); k.box(0,.2,.71,.5,.2,.03,'lamp',0); k.cyl(0,.6,.3,.1,.3,'dark',8)
        for i in range(3):
            with k.at(0,.0,1.0-i*1.6):
                k.box(0,-.05,0,.85,.12,1.4,'dark',.02); k.box(0,-.2,0,.6,.1,1.3,'black',.02)
                if kd in('ice','energy'): k.cyl(0,.3,0,.36,1.2,cargo,12,rx=90)
                elif kd=='shipyard': k.box(0,.32,0,.7,.5,1.3,cargo,.06); k.box(0,.32,0,.72,.06,1.32,'dark',0)
                elif kd=='foundry':
                    for j in range(3): k.box(0,.06+j*.09,0,.75,.08,1.2,cargo,.01)
                else: k.box(0,.2,0,.8,.36,1.3,'rust' if kd=='mining' else 'wood',.03); [k.ball(0,.38,z,.3,cargo,8) for z in (-.4,0,.4)]
        return forge.export(k,f'{n}_{l}',64,WARM)
    if n=='tram': # inter-bubble transport
        for i in range(2):
            with k.at(0,.12,-1.1+i*2.2): k.box(0,0,0,.95,.75,2.0,'hullg',.1); k.box(0,.3,0,1.0,.24,1.7,'win',0); k.box(0,.75,0,.7,.14,1.5,'hulld',.04); k.box(0,-.12,0,.8,.14,1.8,'black',.02)
        k.box(0,.4,2.14,.6,.2,.04,'lamp',0); k.box(0,.4,-2.14,.6,.14,.04,'redg',0); return forge.export(k,f'{n}_{l}',64,WARM)
if __name__=='__main__':
    for n in sys.argv[1].split(','):
        for l in [int(x) for x in sys.argv[2].split(',')]: one(n,l)
