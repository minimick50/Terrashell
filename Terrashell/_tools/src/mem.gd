class_name Mem
extends RefCounted
# what's left of a city or a ship while its place sleeps: the facts, and no model. it answers the same questions the real one does.
# to give it orders, wake it first: g.wd.real(x)
var q                 # the entry in the place's own record. anything that changes here is written back to it
var city_=false
var ar=0
var id=-1
var uid=0
var title=""
var nm=""
var position=Vector3.ZERO
var home=Vector3.ZERO
var hp=1.0
var maxhp=1.0
var eff=1.0
# a city
var kind=""
var level=1
var owner_id=0
var parent_i=-1
var dead=false
var queue=[]
var gov={n="",t=""}
var mood=62.0:
	set(x):
		mood=x
		if q!=null: q.mood=x
var extra=false
var dist=[]
var blds=[]
var mechs=0
var fix=0.0
var rep=false
var form=0
var mute=0.0
var hit_at=-99.0
var light=1.0
var roadk=1.0
var rad_=10.0
# a ship
var cls=""
var side=0
var sh=0.0
var maxsh=0.0
var group=0
var xp=0.0
var kl=0
var rk=0
var tr=-1
var stage=0
var crew=0
var officer="":
	set(x):
		officer=x
		if q!=null: q.of=x
var parts=[]
var fx={}
var dmgk=1.0
var spdk=1.0
var rngk=1.0
var dk=1.0
var load=0.0
var lk="ore"
var duty={}
var order="idle"
var way=[]
var fin=null
var goal=null
var tgt=null
var guard=null
var sig=null
var wk=null
var boss=null
var drone=null
var docked=false
var local=false
var hush=false
var sel=false
var cloak=false
var piloted=false
var ret=null
var hitT=-99.0
var cacc=0.0
var vel=Vector3.ZERO
var strip=null
var line=0
var need={}
var all={}
var up=false
var comf=0.0
var fit=0.0
var dep=null
var turnk=1.0
var vis=1.0
var res=1.0
var role=""
var thrust=0.0
var basis=Basis()
var rotation=Vector3.ZERO
static func v(a): return Vector3(a[0],a[1],a[2])
static func of_city(e,i):
	var m=Mem.new()
	m.city_=true
	m.ar=i
	m.id=int(e.i)
	m.kind=str(e.k)
	m.level=int(e.l)
	m.owner_id=int(e.o)
	m.parent_i=int(e.par)
	m.title=e.t
	m.position=v(e.p)
	m.hp=float(e.hp)
	m.maxhp=float(e.get("mxh",e.hp))
	m.dead=bool(e.dead)
	m.queue=e.q
	if e.has("gov"): m.gov=e.gov
	m.mood=float(e.mood)
	m.extra=e.get("x",false)
	m.dist=e.get("ds",[]).map(func(x): return int(x))
	m.blds=Array(e.get("bl",[])).map(func(x): return str(x))
	m.mechs=int(e.get("mk",0))
	m.line=int(e.get("ln",0))
	if not e.has("nd"): e.nd={}
	m.need=e.nd
	m.all=e.get("na",{})
	m.up=e.get("nu",false)
	m.comf=float(e.get("cm",0.0))
	m.fix=float(e.get("fx",0.0))
	m.rep=e.get("rp",false)
	m.form=int(e.get("fm",0))
	m.roadk=float(e.get("rok",1.0))
	m.rad_=float(e.get("rad",10.0))
	m.q=e
	return m
static func of_ship(e,i):
	var m=Mem.new()
	m.ar=i
	m.uid=int(e.get("uid",0))
	m.cls=str(e.c)
	m.side=int(e.s)
	m.position=v(e.p)
	m.home=v(e.h)
	m.hp=float(e.hp)
	m.sh=float(e.sh)
	m.maxhp=float(e.mm[0]) if e.has("mm") else m.hp
	m.maxsh=float(e.mm[1]) if e.has("mm") else m.sh
	if e.has("mm"):
		m.dmgk=float(e.mm[2])
		m.spdk=float(e.mm[3])
		m.rngk=float(e.mm[4])
		m.dk=float(e.mm[5])
		m.fx={run=float(e.mm[6])}
	m.group=int(e.g)
	m.title=e.t
	m.nm=e.get("nm","")
	m.xp=float(e.get("xp",0.0))
	m.kl=int(e.get("kl",0))
	m.rk=int(e.get("rk",0))
	m.tr=int(e.get("tr",-1))
	m.stage=int(e.get("sg",0))
	m.crew=int(e.get("cw",0))
	m.officer=str(e.get("of",""))
	e.pt=e.get("pt",[]).map(Hangar.fix)
	m.parts=e.pt
	m.lk=e.get("lk","ore")
	m.load=float(e.get("ld",0.0))
	m.duty=e.get("du",{})
	m.local=e.get("lc",false)
	m.hush=e.get("hu",false)
	m.q=e
	return m
func radius(): return rad_
func length(): return Data.WAY[stage] if cls=="scout" else Data.LEN[cls]
func size(): return length()*Data.SS
func rng(): return Data.SHIP[cls].rng*rngk
