class_name Freight
extends RefCounted
# getting what an empire makes to where it's wanted, and what it costs to run one.
# supply lines: each galaxy's can be built up, and everything from further out comes through them too, so the ones near home matter most.
# running costs: the larger the empire and the further off a galaxy is, the more of its money is spent before any gets home. a counting house keeps more
const LINES=8
const HOUSES=5
const LN=["Cart tracks","Barge lines","Long barges","Night trains","Iron lanes","Twin lanes","Standing convoys","The great haul","The unbroken line"]
const HN=["Receipts in a drawer","A counting room","A counting house","A house of ledgers","The clerks' quarter","The exchequer"]
const FREE=60.0        # this many bubbles run themselves
var g
var L={}               # galaxy -> how far its supply lines have been built up
var H={}               # galaxy -> its counting house
var gross=[0.0,0.0,0.0,0.0,0.0]
var spent=[0.0,0.0,0.0,0.0,0.0]
var bk=[]              # where credits came from and went, the last time they were counted: [name, a second]
var pl={}              # how badly home wants each good
var idle={}            # galaxy -> [cities, how many have nowhere to put what they make]
var saving={}          # what's being put by for the next lines, and whose they are
var due=-1
var ck=0
var ct=0.0
var many=0.0         # bubbles, the last time anybody counted
var told=false
func reset():
	L={}
	H={}
	gross=[0.0,0.0,0.0,0.0,0.0]
	spent=[0.0,0.0,0.0,0.0,0.0]
	bk=[]
	pl={}
	idle={}
	saving={}
	due=-1
	ck=0
	ct=0.0
	many=0.0
	told=false
func dump(): return {l=L,h=H,t=told}
func undump(d):
	reset()
	if not d is Dictionary or d.is_empty(): return
	for k in d.get("l",{}): L[int(k)]=int(d.l[k])
	for k in d.get("h",{}): H[int(k)]=int(d.h[k])
	told=d.get("t",false)
func lines(k): return int(L.get(k,0))
func house(k): return int(H.get(k,0))
func held(k): return Data.GAL[k].areas.filter(func(i): return i<g.areas.size() and g.areas[i].won and g.wd.has(i)).size()
func tier(k): return Data.COST[Data.AREAS[Data.GAL[k].areas[0]].t]
# ---- supply lines
func carry(k): return (1.0+.6*lines(k))*(1.0+g.gr.v("haul"))*g.plo.lanes(k)
func neat(v): return int(snappedf(v,10.0 if v<1000.0 else 100.0 if v<20000.0 else 1000.0)) if v>=100.0 else maxi(1,int(v))
func line_cost(k):
	var n=lines(k)
	var t=tier(k)*g.pace
	var o={cr=neat(4000.0*t*pow(2.3,n)),metal=neat(1900.0*t*pow(1.75,n)),parts=neat(60.0*t*pow(1.8,n))}
	if n>=2: o.engine=neat(1.8*t*pow(1.8,n))
	if n>=4: o.instr=neat(7.0*t*pow(1.7,n))
	return o
func why(k):
	if not g.gal_known(k): return "You haven't reached it yet."
	if held(k)<3: return "Hold three places here first."
	return ""
func line_why(k): return "These can't be bettered." if lines(k)>=LINES else why(k)
func build_line(k):
	if line_why(k)!="" or not g.can(line_cost(k)): return false
	g.pay(line_cost(k))
	L[k]=lines(k)+1
	keep_by()
	g.play("build")
	g.notify("%s: %s. Its ships carry %s as much as they first did."%[Data.GAL[k].name,LN[lines(k)].to_lower(),times(1.0+.6*lines(k))],"f2c46d")
	return true
func times(v): return "%.1f times"%v if absf(v-roundf(v))>.05 else "%d times"%int(roundf(v))
# ---- running costs
func share(k,n=-1.0):
	# how much of what a galaxy earns goes on running it
	if n<0.0: n=float(g.total_bubbles())
	return clampf((.45+.06*k)*(1.0-exp(-maxf(0.0,n-FREE)/500.0))*(1.0-.13*house(k))*maxf(.4,1.0+g.gr.v("books")),0.0,.75)
func house_cost(k):
	var n=house(k)
	var t=tier(k)*g.pace
	return {cr=neat(5000.0*t*pow(2.4,n)),glass=neat(300.0*t*pow(1.7,n)),cloth=neat(120.0*t*pow(1.7,n)),instr=neat(10.0*t*pow(1.8,n))}
func house_why(k): return "There's no more to be saved here." if house(k)>=HOUSES else why(k)
func build_house(k):
	if house_why(k)!="" or not g.can(house_cost(k)): return false
	g.pay(house_cost(k))
	H[k]=house(k)+1
	g.play("build")
	g.notify("%s: %s. Running costs there are down to %d%%."%[Data.GAL[k].name,HN[house(k)].to_lower(),int(roundf(share(k)*100.0))],"f2c46d")
	return true
func settle(by):
	# called each time the money is counted, with what every galaxy earned. gives back what running it all came to
	var n=float(g.total_bubbles())
	many=n
	var a=0.0
	for k in 5:
		gross[k]=maxf(0.0,float(by.get(k,0.0)))
		spent[k]=gross[k]*share(k,n)
		a+=spent[k]
	if not told and n>FREE*2.0 and a>5.0:
		told=true
		g.notify("Your empire is big enough to need clerks. Part of what each galaxy earns now goes on running it. See the Books, under Market.","f2c46d")
	return a
func taste(): return 1.0+clampf((many-150.0)/600.0,0.0,1.0)      # people in a big empire have seen what other people have
# ---- what home wants. ships load the dearest things first, and dearest means dearest where they're going
func look():
	for k in Data.K:
		var f=g.res.get(k,0.0)/maxf(1.0,g.ind.room.get(k,1e9))
		pl[k]=.02 if f>.97 else clampf(pow(.3/maxf(f,.02),.8),.3,8.7)
func pull(k): return pl.get(k,1.0)
func tick(dt):
	# one galaxy at a time, so a big empire never counts itself all at once
	ct-=dt
	if ct>0.0: return
	ct=4.0
	ck=(ck+1)%5
	count(ck)
	keep_by()
func count(k):
	var n=0
	var z=0
	for i in Data.GAL[k].areas:
		if i>=g.areas.size() or not g.wd.has(i): continue
		for c in g.sd.cities(i):
			if c.kind=="home": continue
			n+=1
			if g.ind.idle(c,i): z+=1
	idle[k]=[n,z]
func idling():
	var n=0
	var z=0
	for k in idle:
		n+=idle[k][0]
		z+=idle[k][1]
	return [n,z]
func next_line(now):
	# the galaxy whose lines are holding up the most people: where they stand about, and everywhere between there and home. now is only what can be paid for today
	var b=-1
	var bv=0.0
	for k in idle:
		var q=idle[k]
		if q[1]<12 or q[1]<q[0]*.3: continue
		for j in k+1:
			if line_why(j)!="" or now and not g.can(line_cost(j)): continue
			var v=q[1]/pow(1.0+lines(j),1.3)/pow(tier(j),.5)
			if v>bv:
				bv=v
				b=j
	return b
func keep_by():
	# what home puts aside for better lines, while people stand about for want of them
	saving={}
	due=next_line(false)
	if due<0: return
	var c=line_cost(due)
	for k in c: if k!="cr": saving[k]=float(c[k])
func reserve(k):
	# what no ship may take away from home: a little of everything, and whatever's being saved up for
	return maxf(maxf(0.0,g.ind.room.get(k,0.0)-5000.0)*.05,saving.get(k,0.0)*1.2)
func word():
	# something that can be done today about people with nowhere to put what they make
	var b=next_line(true)
	if b<0: return []
	var t=idling()
	return ["Build up the supply lines","%d of your %d cities have nowhere to put what they make. Better lines through %s would carry it off."%[t[1],t[0],Data.GAL[b].name],"books",""]
