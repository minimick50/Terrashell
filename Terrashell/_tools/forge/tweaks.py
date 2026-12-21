# small corrections to design models, applied every time glbx.py bakes one, mostly to stop things blowing out to white
COPY={'b_cbell':'b_bell','b_cvoice':'b_voice'}   # the Cantor's parts are the Choir's, aged and lit amber
AGED={'b_cbell':((1,.82,.55),(1,.55,.2)),'b_cvoice':((1,.85,.6),(1,.6,.25))}
def points(name,P):
    for q in P:
        if name=='dep_crystal' and 's' in q: q['s']*=.4
        if name=='v_market':
            if q['k']=='light': q['i']*=.4
            elif 's' in q: q['s']*=.5
    return P
def mats(name,M):
    for m in M:
        em=list(m['em']); lum=max(em)
        if name in AGED:
            tint,light=AGED[name]
            if m['etex'] or (lum>.01 and m['emk']>0 and not m['tex']):
                m['em']=[c*max(.3,lum) for c in light]
                if not m['tex']: m['col']=[*light,m['col'][3]]; m['emk']=min(m['emk'],2.2)
            if m['tex'] and not m['name'].startswith('GLASS'): m['col']=[m['col'][i]*tint[i] for i in range(3)]+[m['col'][3]]
        if name=='dep_metal' and m['name']=='m_1': m['col']=[.58,.6,.66,1]; m['em']=[0,0,0]
        if name=='dep_crystal' and m['name'] in ('m_1','m_2'): m['emk']=.12; m['blend']='OPAQUE'; m['col'][3]=1
        if lum>.001 or m['etex']:
            if name=='v_market': m['emk']=min(m['emk'],.7 if em==[1,1,1] else 1.6)
            if name in ('tram','tram2'):
                m['emk']=min(m['emk'],1.4 if min(em)>.5 else 1.5)
                if m['emk']>1 and min(em)>.9: m['emk']=1.0
    return M
