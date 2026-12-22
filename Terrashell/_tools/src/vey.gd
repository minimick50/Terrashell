class_name Vey
extends RefCounted
# Castellan Vey: Voss taught her, and then he turned the fleet round. her letters follow his story, and the last one decides how she meets you at the Throne
var g
var s=0              # how many letters have been answered
var w="wait"         # wait, or card
var nt=0.0
var warm=0           # how kindly you've written
var log_=[]          # [heading, what was said back]
var spared=0         # she lost, and stood aside
var ct=0.0
func reset():
	s=0
	w="wait"
	nt=0.0
	warm=0
	log_=[]
	spared=0
	ct=0.0
func dump(): return {s=s,w=w,nt=nt,wm=warm,lg=log_,sp=spared}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	s=int(d.s)
	w=str(d.w)
	nt=float(d.nt)
	warm=int(d.wm)
	log_=d.lg
	spared=int(d.sp)
	if w=="card" and not g.bd.has("veyl"): w="wait"
func heard():
	# how far Voss has got with telling you
	var q=g.sg.crew.get("voss")
	if q==null: return 0
	return 3 if q.w=="end" else int(q.s)
func duel(): return s>=Stories.VEY.size()
func tick(dt):
	ct-=dt
	if ct>0.0: return
	ct=2.0
	if g.rv.over!="" or g.rv.stage<2 or s>=Stories.VEY.size(): return
	if w=="card":
		if not g.bd.has("veyl"):
			w="wait"
			nt=g.T+300.0
		return
	if g.T<nt or heard()<int(Stories.VEY[s].need) or g.bd.items.size()>=5 or g.gt.f!=null: return
	var C=Stories.VEY[s]
	var o=[]
	for i in C.o.size():
		var x=C.o[i].duplicate(true)
		x.vey=[s,i]
		o.append(x)
	g.bd.add("event",{id="veyl",who="vey",h=C.h,t=C.t,o=o},g.seat(),1500.0)
	w="card"
	g.quiet("A letter has come from Castellan Vey. See Missions.","ffb08a",true)
	g.hud.toast("A letter from Castellan Vey.","ffb08a")
	g.play("event")
func choose(a):
	if int(a[0])!=s: return
	var x=Stories.VEY[s].o[int(a[1])]
	warm+=int(x.get("warm",0))
	log_.append([Stories.VEY[s].h,x.r])
	s+=1
	w="wait"
	nt=g.T+240.0
	if duel(): g.quiet("She'll be on the bridge of her own ship when you come. The lamps at the Throne won't be lit.","ffb08a",true)
func stood_aside():
	spared=1
	g.notify("\"%s\" She turns her ship side on, and dips the lamps. The way to the Throne is open."%("Well taught. Tell him so." if warm>=1 else "Enough. You've made your point, and his."),"f2c46d")
	g.play("good")
