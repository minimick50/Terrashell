class_name Sound extends Node
# music that follows the situation, one soundscape for the nearest city, and loops for engines, mining and wormholes
const SFX={t_battery=-21,t_lantern=-21,t_arc=-23,t_flak=-22,t_prism=-22,t_depth=-19,t_spire=-17,s_raiders=-12,s_undead=-11,s_machines=-12,s_swarm=-12,s_shard=-13,s_abyss=-11,s_dominion=-10,laser=-27,boom=-17,click=-18,build=-13,alert=-12,cannon=-19,bigboom=-10,shield=-22,warp=-8,salvage=-14,event=-13,good=-14,research=-11,victory=-7,radio=-24,hush=-9,sonar=-15,trade=-15,hover=-31,hit=-24,attack=-19,work=-8,select=-20,order=-19}
var g
var snd={}
var mus=[]
var cur_m=0
var track=""
var left=0.0
var battle=0.0
var space
var city_p
var city_k=""
var eng
var mine
var gate
var music_on=true
var sfx_on=true
var last={}
var calm=0
var gal_p
var gal_k=""
var room_p
var room_k=""
func stream(n):
	var p="res://audio/"+n+(".ogg" if ResourceLoader.exists("res://audio/"+n+".ogg") else ".wav")
	return load(p)
func pl(n,v,lp=false):
	var p=AudioStreamPlayer.new()
	if n!="":
		p.stream=stream(n)
		if lp:
			p.stream.loop=true
	p.bus="Sfx"
	p.volume_db=v
	add_child(p)
	return p
func _ready():
	for n in SFX:
		snd[n]=pl(n,SFX[n])
		snd[n].max_polyphony=4
	mus=[pl("",-60),pl("",-60)]
	for p in mus:
		p.bus="Music"
	space=pl("a_space",-26,true)
	space.play()
	city_p=pl("",-60)
	gal_p=pl("",-60)
	room_p=pl("",-60)
	eng=pl("l_engine",-60,true)
	mine=pl("l_mine",-60,true)
	gate=pl("l_gate",-60,true)
	for p in [eng,mine,gate]:
		p.play()
func play(n):
	if not sfx_on or not snd.has(n):
		return
	var t=Time.get_ticks_msec()
	if t-last.get(n,-999)<({"hit":110,"hover":40,"laser":45,"shield":90,"cannon":80}.get(n,160 if n.begins_with("t_") else 30)):
		return
	last[n]=t
	snd[n].pitch_scale=randf_range(.92,1.08) if (n in ["hit","laser","boom","cannon","shield","bigboom","salvage"] or n.begins_with("t_")) else 1.0
	snd[n].play()
func want():
	if not g.started:
		return "m_theme"
	if (g.gt.f!=null):
		return "m_hush"
	if battle>0:
		return "m_battle"
	if g.cd>9500 and g.pilot==null:
		return "m_vast"
	return ""
func music(n):
	if n==track and mus[cur_m].playing:
		return
	track=n
	cur_m=1-cur_m
	mus[cur_m].stream=stream(n)
	mus[cur_m].stream.loop=false
	mus[cur_m].volume_db=-50
	mus[cur_m].play()
func tick(dt):
	battle=max(0.0,battle-dt)
	if g.bolts.size()>5:
		battle=max(battle,9.0)
	var w=want()
	if w!="":
		music(w)
	elif track in ["m_battle","m_hush","m_vast","m_theme",""] or not mus[cur_m].playing:
		left-=dt
		if track!="" and not mus[cur_m].playing and left<=0:
			left=randf_range(6,16)
			track="-"
		elif track!="-" or left<=0:
			calm+=1
			var L=["m_home","m_drift","m_theme"] if g.tier_()<3 else ["m_deep","m_drift","m_home"] if g.tier_()<5 else ["m_deep","m_vast","m_drift"]
			music(L[calm%3])
	for i in 2:
		var v=(-11.0 if track!="m_battle" else -9.0) if i==cur_m and music_on else -60.0
		mus[i].volume_db=move_toward(mus[i].volume_db,v,dt*(16.0 if i==cur_m else 22.0))
		if i!=cur_m and mus[i].volume_db<-55 and mus[i].playing:
			mus[i].stop()
	var on=sfx_on and g.started
	var k=""
	var lv=0.0
	var cp=g.cam.global_position
	if g.cd<9000:
		for c in g.cities:
			var d=cp.distance_to(c.global_position)-c.radius()
			var l=clampf(1.0-d/46.0,0,1)
			if l>lv and not c.dead:
				lv=l
				k="a_"+c.kind
	if k!=city_k and city_p.volume_db<-48:
		city_k=k
		if k!="":
			city_p.stream=stream(k)
			city_p.stream.loop=true
			city_p.play()
	# each galaxy has its own air, louder the further out you are; a building's room has its own sound and hushes the rest
	var rm=g.room.on
	var gk="g_"+(Data.GAL[Data.gal_of(g.view)].theme if g.view>=0 and g.view<Data.AREAS.size() else "raiders")
	if not ResourceLoader.exists("res://audio/"+gk+".ogg"):
		gk="g_raiders"
	if gk!=gal_k and gal_p.volume_db<-48:
		gal_k=gk
		gal_p.stream=stream(gk)
		gal_p.stream.loop=true
		gal_p.play()
	fade(gal_p,(lerpf(-30,-17,clampf((g.cd-200.0)/9000.0,0,1)) if gk==gal_k else -60.0) if on and not rm else -60.0,dt)
	var rk=""
	if rm and Builds.T.has(g.room.kind):
		rk="r_"+str(Builds.T[g.room.kind].get("room","workshop"))
	if rk!=room_k and room_p.volume_db<-48:
		room_k=rk
		if rk!="":
			room_p.stream=stream(rk)
			room_p.stream.loop=true
			room_p.play()
	fade(room_p,-13.0 if on and rm and rk==room_k and rk!="" else -60.0,dt)
	fade(city_p,lerpf(-34,-15,lv) if on and not rm and k==city_k and k!="" else -60.0,dt)
	fade(space,(-25.0 if not rm else -40.0) if sfx_on else -60.0,dt)
	var p=g.pilot
	var th=p.thrust if p and is_instance_valid(p) else 0.0
	fade(eng,lerpf(-32,-19,clampf(th,0,1)) if on and p else -60.0,dt*2)
	eng.pitch_scale=.7+.6*clampf(th,0,1.6)
	var m=0.0
	for s in g.ships:
		if s.cls=="miner" and s.beam!=null:
			m=max(m,1.0-cp.distance_to(s.global_position)/70.0)
	fade(mine,lerpf(-36,-22,m) if on and m>0 else -60.0,dt*2)
	var q=0.0
	for x in g.portals:
		if x.k>.5:
			q=max(q,1.0-cp.distance_to(x.pos)/75.0)
	fade(gate,lerpf(-36,-17,q) if on and q>0 else -60.0,dt*2)
func fade(p,v,dt):
	p.volume_db=move_toward(p.volume_db,v,dt*34.0)

