import json
J={}; T={}
def ship(name, call, names, rot, L):
    J[name]=dict(mode='fn', mod='_warships.js' if 'kit' in call else '_capital_ships.js' if 'way' not in call else '_capital_wayfarer.js', call=call, names=names)
    T[name]=dict(rot=rot, len=L, env='ship')
W={'fighter':('fighter',3.2),'dart':('interceptor',7.0),'corvette':('corvette',8.0),'lancer':('torpedoBoat',11.0),'frigate':('frigate',14.0),'destroyer':('destroyer',18.0)}
for cls,(fn,L) in W.items():
    for side,pre in (('fleet','s_'),('dom','n_')):
        ship(pre+cls, f"(()=>{{const K=m.kit('{side}'); window.__K=K; return m.{fn}(K)}})()", "window.__K", 90, L)
ship('s_tender', "(()=>{const K=m.kit('fleet'); window.__K=K; return m.tender(K)})()", "window.__K", 90, 16.0)
ship('s_surveyor', "(()=>{const K=m.kit('fleet'); window.__K=K; return m.survey(K)})()", "window.__K", 90, 11.0)
for cls,L in (('monitor',22.0),('cruiser',24.0),('carrier',34.0),('flagship',40.0)):
    for pal,pre in (('player','s_'),('dominion','n_')):
        J[pre+cls]=dict(mode='fn', mod='_capital_ships.js', call=f"m.{cls}(window.__cap.PAL.{pal})", pal=pal, mats='_capital.js')
        T[pre+cls]=dict(rot=180, len=L, env='ship')
for f in (1,2,3):
    J[f's_way{f}']=dict(mode='fn', mod='_capital_wayfarer.js', call=f"m.wayfarer({f})", pal='player', mats='_capital.js')
    T[f's_way{f}']=dict(rot=180, len=[22.0,30.0,42.0][f-1], env='ship')
for nm,sc in (('mining','b12'),('ice','b18'),('ice2','b19'),('farm','b3'),('energy2','b7v'),('nemesis','b20')):
    J[nm]=dict(mode='scene', scene=sc); T[nm]=dict(rot=0, radius=9.7, env='city')
json.dump(J,open('/home/claude/rpw/jobs/b1.json','w')); json.dump(T,open('/home/claude/rpw/jobs/b1t.json','w'))
print(len(J))
