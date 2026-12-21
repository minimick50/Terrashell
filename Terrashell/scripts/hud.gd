extends Control
var g
var panel=""
var top={}
var side:PanelContainer
var body:VBoxContainer
var ptitle:Label
var toasts=[]
var pings=[]
var F:Font
var FB:Font
var menu_n
var tabs={}
var selbox:PanelContainer
var sellab:RichTextLabel
var hint:Label
var tick=0.0
var test_mouse=null
var topbar
var tabbar
var live=[]
var help_t=14.0
var order_row
var ladder
var card_ev
var founder_ui=null
var pickf={}
var bigt={t="",l=0.0}
var lad=[]
var sel_area=-1
var tun
var floats=[]
var sel_sig=null
var ring=0.0
var ctab="policy"
var pickd=1
var hship=null
var hslot=-1
var ftab="ships"
var wslot="guns"
var wtier=1
var rtab=false
var logo
var spd_b
var shop=""
var drop=false
var droppan
const LADN=["City","Network","System","Galaxy","Universe","Multiverse"]
const ACC=Color("d9a25c")
const INK=Color("ece3d4")
const DIM=Color("9a9288")
const BG=Color(.035,.032,.036,.90)
func sb(c,b=Color(0,0,0,0),r=3,m=8,bw=1):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.border_color=b
	s.set_border_width_all(bw if b.a>0 else 0)
	s.set_corner_radius_all(r)
	s.set_content_margin_all(m)
	return s
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	size=get_viewport_rect().size
	mouse_filter=MOUSE_FILTER_IGNORE
	F=load("res://tex/BarlowCondensed-Medium.ttf")
	FB=load("res://tex/BarlowCondensed-SemiBold.ttf")
	var t=Theme.new()
	t.default_font=F
	t.default_font_size=18
	t.set_color("font_color","Label",INK)
	t.set_stylebox("normal","Button",sb(Color(.13,.11,.10,.95),Color(.36,.28,.2),3,7))
	t.set_stylebox("hover","Button",sb(Color(.24,.18,.12,.98),ACC,3,7))
	t.set_stylebox("pressed","Button",sb(Color(.35,.24,.13),ACC,3,7))
	t.set_stylebox("disabled","Button",sb(Color(.07,.065,.065,.9),Color(.16,.15,.14),3,7))
	t.set_stylebox("focus","Button",StyleBoxEmpty.new())
	t.set_color("font_color","Button",INK)
	t.set_color("font_hover_color","Button",Color.WHITE)
	t.set_color("font_disabled_color","Button",Color(.42,.4,.38))
	t.set_stylebox("panel","PanelContainer",sb(BG,Color(.3,.24,.18,.8),4,12))
	t.set_font("normal_font","RichTextLabel",F)
	t.set_font("bold_font","RichTextLabel",FB)
	t.set_font_size("normal_font_size","RichTextLabel",18)
	t.set_font_size("bold_font_size","RichTextLabel",18)
	t.set_color("default_color","RichTextLabel",INK)
	theme=t
	topbar=PanelContainer.new()
	topbar.add_theme_stylebox_override("panel",sb(Color(.03,.028,.03,.86),Color(0,0,0,0),0,8))
	add_child(topbar)
	topbar.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",22)
	topbar.add_child(h)
	logo=Button.new()
	logo.text="TERRASHELL"
	logo.flat=true
	logo.focus_mode=FOCUS_NONE
	logo.add_theme_font_override("font",FB)
	logo.add_theme_font_size_override("font_size",24)
	for st in ["font_color","font_pressed_color","font_focus_color"]:
		logo.add_theme_color_override(st,ACC)
	logo.add_theme_color_override("font_hover_color",Color("ffdca0"))
	logo.pressed.connect(func(): g.play("click"); drop=not drop; refresh())
	logo.mouse_entered.connect(func(): g.play("hover"))
	h.add_child(logo)
	for k in Data.RES:
		var v=VBoxContainer.new()
		v.add_theme_constant_override("separation",-4)
		var a=Label.new()
		a.text=Data.RNAME[k]
		a.add_theme_font_size_override("font_size",14)
		a.add_theme_color_override("font_color",Color(Data.RCOL[k]))
		var b=Label.new()
		b.add_theme_font_override("font",FB)
		b.custom_minimum_size.x=78
		v.add_child(a)
		v.add_child(b)
		h.add_child(v)
		top[k]=b
	var sp=Control.new()
	sp.size_flags_horizontal=SIZE_EXPAND_FILL
	h.add_child(sp)
	ladder=HBoxContainer.new()
	ladder.add_theme_constant_override("separation",2)
	h.add_child(ladder)
	for i in 6:
		var b=btn(LADN[i],func(): g.jump(i))
		b.custom_minimum_size=Vector2(0,30)
		b.add_theme_font_size_override("font_size",14)
		b.add_theme_stylebox_override("normal",sb(Color(.13,.11,.10,.95),Color(.36,.28,.2),3,5))
		ladder.add_child(b)
		lad.append(b)
	for q in [["Pause",func(): g.speed=0.0 if g.speed>0 else 1.0; refresh()],["1x",func(): g.speed=3.0 if g.speed==1.0 else 1.0; refresh()],["Menu",func(): menu(true)]]:
		var b=btn(q[0],q[1])
		h.add_child(b)
		if q[0]=="1x":
			spd_b=b
	droppan=PanelContainer.new()
	droppan.add_theme_stylebox_override("panel",sb(Color(.03,.028,.03,.94),Color(.36,.28,.2),4,8))
	add_child(droppan)
	droppan.position=Vector2(10,52)
	tabbar=VBoxContainer.new()
	droppan.add_child(tabbar)
	tabbar.add_theme_constant_override("separation",4)
	for q in [["missions","Missions"],["build","Build"],["city","Bubble"],["fleet","Fleet"],["paths","Empire"],["site","Beyond"],["research","Research"],["market","Market"],["council","Council"],["crew","People"],["journal","Journal"]]:
		var b=btn(q[1],func(): drop=false; show_panel("" if panel==q[0] else q[0]))
		b.custom_minimum_size=Vector2(150,36)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		tabbar.add_child(b)
		tabs[q[0]]=b
	side=PanelContainer.new()
	add_child(side)
	side.position=Vector2(14,60)
	side.custom_minimum_size=Vector2(372,0)
	var sv=VBoxContainer.new()
	side.add_child(sv)
	ptitle=Label.new()
	ptitle.add_theme_font_override("font",FB)
	ptitle.add_theme_font_size_override("font_size",26)
	ptitle.size_flags_horizontal=SIZE_EXPAND_FILL
	var th=HBoxContainer.new()
	sv.add_child(th)
	th.add_child(ptitle)
	var cx=btn("Close",func(): show_panel(""))
	cx.add_theme_font_size_override("font_size",15)
	th.add_child(cx)
	var sc=ScrollContainer.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size=Vector2(372,560)
	sc.name="S"
	sv.add_child(sc)
	body=VBoxContainer.new()
	body.size_flags_horizontal=SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",7)
	sc.add_child(body)
	side.hide()
	selbox=PanelContainer.new()
	add_child(selbox)
	selbox.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	selbox.grow_horizontal=GROW_DIRECTION_BOTH
	selbox.grow_vertical=GROW_DIRECTION_BEGIN
	selbox.offset_bottom=-44
	selbox.offset_top=-44
	var vb=VBoxContainer.new()
	selbox.add_child(vb)
	sellab=RichTextLabel.new()
	sellab.bbcode_enabled=true
	sellab.fit_content=true
	sellab.autowrap_mode=TextServer.AUTOWRAP_OFF
	sellab.scroll_active=false
	sellab.mouse_filter=MOUSE_FILTER_IGNORE
	vb.add_child(sellab)
	order_row=HBoxContainer.new()
	order_row.add_theme_constant_override("separation",6)
	vb.add_child(order_row)
	selbox.hide()
	hint=Label.new()
	add_child(hint)
	hint.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	hint.grow_vertical=GROW_DIRECTION_BEGIN
	hint.position+=Vector2(16,-14)
	hint.add_theme_color_override("font_color",DIM)
	hint.add_theme_font_size_override("font_size",16)
	card_ev=PanelContainer.new()
	add_child(card_ev)
	card_ev.hide()
	tun=ColorRect.new()
	tun.material=ShaderMaterial.new()
	tun.material.shader=load("res://shaders/tunnel.gdshader")
	tun.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(tun)
	tun.hide()
	menu(true)
	refresh()
var fitw=0.0
var fitx=100.0
func short(n):
	return "%.2fm"%(n/1e6) if n>=1e6 else "%.1fk"%(n/1e3) if n>=(1e5 if fitx>=100 else 1e4) else "%d"%n
func btn(t,f,dis=false):
	var b=Button.new()
	b.mouse_entered.connect(func(): if not b.disabled: g.play("hover"))
	b.text=t
	b.pressed.connect(func(): g.play("click"); f.call())
	b.disabled=dis
	b.focus_mode=FOCUS_NONE
	return b
func lab(t,c=INK,sz=18,bold=false):
	var l=Label.new()
	l.text=t
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color",c)
	l.add_theme_font_size_override("font_size",sz)
	if bold:
		l.add_theme_font_override("font",FB)
	l.size_flags_horizontal=SIZE_EXPAND_FILL
	return l
func typing():
	return menu_n!=null or get_viewport().gui_get_focus_owner() is LineEdit
func over_ui():
	var h=get_viewport().gui_get_hovered_control()
	return h!=null and h!=self
func tab(t,f,on):
	var b=btn(t,f)
	if on:
		b.add_theme_stylebox_override("normal",sb(Color(.30,.21,.11,.98),ACC,3,7))
		b.add_theme_color_override("font_color",Color("ffdca0"))
	return b
func costs(c):
	var a=[]
	for k in c:
		if c[k]>0:
			a.append("%s %d"%[Data.RNAME[k].to_lower(),c[k]])
	return ", ".join(a)
func card(title,desc,cost,btext,f,dis=false,extra=""):
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15),3,9))
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",2)
	p.add_child(v)
	var h=HBoxContainer.new()
	v.add_child(h)
	h.add_child(lab(title,INK,20,true))
	if btext!="":
		h.add_child(btn(btext,f,dis))
	if desc!="":
		v.add_child(lab(desc,DIM,16))
	if cost!="":
		v.add_child(lab(cost,ACC,16))
	if extra!="":
		v.add_child(lab(extra,Color("8fc8e8"),16))
	body.add_child(p)
	return p
func show_panel(n):
	if g!=null and g.bay.on and n!="fleet":
		g.bay.close()
	if n!=panel and n!="":
		side.modulate.a=0.0
		var tw=create_tween()
		tw.tween_property(side,"modulate:a",1.0,.16).set_trans(Tween.TRANS_SINE)
	panel=n
	refresh()
	side.get_child(0).get_node("S").scroll_vertical=0
func flow(c):
	var d=Data.CITY[c.kind]
	var m=g.mult(c)
	var s=""
	for k in d.out:
		s+="+%.2f %s  "%[d.out[k]*m*c.eff,Data.RNAME[k].to_lower()]
	for k in d.use:
		s+="-%.2f %s  "%[d.use[k]*m*c.eff,Data.RNAME[k].to_lower()]
	return s+"per second"
func refresh():
	if g==null or body==null:
		return
	if g.started:
		var nb_=g.total_bubbles()
		var op={market=nb_>=3,paths=nb_>=4 or g.known_nem or g.wd.W.size()>1,site=g.unlocked>=2,research=nb_>=3,council=nb_>=5,fleet=nb_>=2}
		for k in op:
			if op[k] or g.stats_.has("tab_"+k):
				tabs[k].show()
				g.stats_["tab_"+k]=1
			else:
				tabs[k].hide()
	for k in tabs:
		tabs[k].modulate=Color(1.35,1.1,.8) if k==panel else Color.WHITE
	if g.started:
		badges()
	var on=g.started and g.pilot==null and menu_n==null
	droppan.visible=on and drop
	if droppan.visible:
		droppan.move_to_front()
	var nt=0
	for k in tabs:
		if tabs[k].visible:
			var w=tabs[k].text.split("  ")
			if w.size()>1:
				nt+=int(w[1])
	if logo!=null:
		logo.text="TERRASHELL  %s"%("▴" if drop else "▾")+("   %d"%nt if nt>0 and not drop else "")
	side.visible=on and panel!=""
	ladder.visible=on and not g.bay.on
	card_ev.visible=on and g.ev!=null
	topbar.visible=g.started
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	if not g.started:
		return
	if panel!="":
		call("p_"+panel)
	var n=g.sel.size()
	selbox.visible=n>0 and g.pilot==null and menu_n==null and not card_ev.visible and not g.bay.on
	for c in order_row.get_children():
		order_row.remove_child(c)
		c.queue_free()
	if n>0:
		order_row.add_child(btn("Fly this ship  F",func(): g.enter_pilot(g.sel[0])))
		if n==1 and g.sel[0].side==0 and Hangar.SLOTS.has(g.sel[0].cls):
			order_row.add_child(btn("Hangar",func(): g.bay.open(g.sel[0])))
		order_row.add_child(btn("Stop",do_stop))
		pass
		if g.sel.any(func(s): return s.hp<s.maxhp*.98):
			order_row.add_child(btn("Repair",func(): dock(g.sel,false)))
		var open_=g.signals.filter(func(q): return q.seen and not q.done and not q.get("held",false) and q.type!="raiders")
		if open_.size()>0:
			order_row.add_child(btn("Explore nearest",func(): open_.sort_custom(func(a,b): return a.pos.distance_to(g.sel[0].position)<b.pos.distance_to(g.sel[0].position)); g.survey(g.sel,open_[0])))
		order_row.add_child(btn("Return home",do_return))
		order_row.add_child(btn("Find",func(): g.focus(g.sel[0])))
func p_build():
	if g.mine().is_empty():
		return p_found(g.view)
	var par=g.home_of(g.sel_city)
	if par==null:
		par=g.seat()
	ptitle.text="Build"
	var sp=g.specialists(par)
	body.add_child(lab("New specialists attach to %s (%d of %d). Each different kind there adds 2%% to its output."%[par.title,g.slots(par),g.slot_max(par)],DIM,16))
	if g.cur!=0 and not g.wd.supplied(g.cur):
		body.add_child(lab("Supplies aren't getting through. Nothing can be built here until a convoy arrives.",Color("ff9a7a"),17))
	if g.cur!=0:
		great_work(g.cur)
	for k in Data.SPECIAL if g.cur==0 else Data.PLACE[g.cur].kinds:
		var c=g.build_cost(k)
		var d=Data.CITY[k]
		var has=sp.filter(func(q): return q.kind==k).size()
		card(d.name+("  x%d"%has if has else ""),d.desc,costs(c),"Build",func(): g.build(k,par); refresh(),not g.can(c))
	if g.cur!=0:
		return
	var hc=g.build_cost("home")
	card("Home City","Founds a second capital that can anchor nine more specialists.",costs(hc),"Build",func(): g.build("home",par); refresh(),not g.can(hc))
	body.add_child(lab("%d of 150 bubbles here, %d in all"%[g.mine().size(),g.total_bubbles()],DIM,16))
func p_found(i):
	ptitle.text="Build"
	body.add_child(lab(Data.AREAS[i].name,INK,24,true))
	body.add_child(lab("Nobody lives here yet. Send a colony ship from home and your empire reaches this far.",DIM,17))
	found_card(i)
func found_card(i):
	var w=g.wd.found_why(i)
	var c=g.wd.found_cost(i)
	var P=Data.PLACE.get(i,{})
	var ks=", ".join(P.get("kinds",[]).map(func(k): return Data.CITY[k].name))
	if w=="You're already there.":
		return
	card("Outpost","A colony ship flies there through the gates. Raiders will notice it, so send an escort if the road is rough.",costs(c),"Send",func(): g.wd.found(i); refresh(),w!="" or not g.can(c),w)
	if ks!="":
		body.add_child(lab("What can be built there: %s."%ks,DIM,16))
	if P.get("nm","")!="":
		body.add_child(lab("Its great work: %s. %s"%[P.nm,P.d],Color("8fc8e8"),16))
func great_work(i):
	var P=Data.PLACE[i]
	var why=g.wd.work_why(i)
	if why=="no":
		return
	var u=float(g.areas[i].get("uq",0.0))
	if u>=1.0:
		body.add_child(lab("%s stands here. %s"%[P.nm,P.d],Color("f0d09a"),17))
		return
	if u>0:
		card(P.nm,P.d,"","",Callable(),false,"%d%% built"%(u*100))
		return
	var c=g.wd.work_cost(i)
	card(P.nm,"Can only be built here. "+P.d,costs(c),"Build",func(): g.wd.work(i); refresh(),why!="" or not g.can(c),why)
func unveil(i):
	# a gate has fallen: the map just got bigger
	sel_area=i
	big(Data.AREAS[i].name)
	g.notify("%s is open. %s"%[Data.AREAS[i].name,Data.AREAS[i].rule],"f2c46d")
	ring_tab()
	show_panel("paths")
func p_city():
	var c=g.sel_city
	ptitle.text="Bubble"
	if c==null or not is_instance_valid(c):
		body.add_child(lab("Click a bubble to inspect it.",DIM))
		return
	var d=Data.CITY[c.kind]
	ptitle.text=c.title
	body.add_child(lab("%s, level %d%s"%[d.name,c.level,{0:"",1:", Crimson Dominion",3:", independent"}.get(c.owner_id,"")],ACC))
	body.add_child(lab(d.desc,DIM,17))
	body.add_child(hbar(c.hp/c.maxhp,"Health  %d of %d"%[c.hp,c.maxhp]))
	if c.owner_id==0:
		person_row("g%d"%(abs(hash(c.gov.n))%10),c.gov.n,"Governor, rank %d. %s: %s"%[g.gr.gov_rank(c),People.TRAIT[c.gov.t][0],People.TRAIT[c.gov.t][1]],"Mood %d%%, %s"%[c.mood,"thriving" if c.mood>75 else "content" if c.mood>50 else "restless" if c.mood>30 else "miserable"])
	var zr=row([btn("Zoom in",func(): g.focus(c))])
	if c.owner_id==0 and Data.FORMS.has(c.kind) and not c.dead:
		zr.add_child(btn("Rebuild it the other way",func(): c.reform(); g.play("build"); refresh()))
	if c.owner_id!=0:
		return
	if c.fix>0:
		body.add_child(lab("Being rebuilt. About %d seconds to go."%(c.fix/g.mend_rate()),ACC))
		return
	if c.dead:
		var rc=g.relight_cost(c)
		card("Gone dark","The glass held, but nobody lives here now. Rebuilding takes about %d seconds."%((40+14*c.level)/g.mend_rate()),costs(rc),"Rebuild",func(): g.relight(c); refresh(),not g.can(rc))
		return
	if c.hp<c.maxhp*.995:
		var pc=g.patch_cost(c)
		card("Cracked glass","Damage slows everything inside, and it won't mend by itself.%s"%(" Output is at %d%%."%(100*g.health(c))),"" if c.rep else costs(pc),"Crews at work" if c.rep else "Repair",func(): g.patch(c); refresh(),c.rep or not g.can(pc),"Waiting for the shooting to stop." if c.rep and g.T-c.hit_at<8 else "")
	body.add_child(lab(flow(c)))
	if c.eff<.95:
		body.add_child(lab("Running at %d%%. It is short of %s."%[c.eff*100," or ".join(d.use.keys().map(func(k): return Data.RNAME[k].to_lower()))],Color("ff9a7a")))
	if g.gr.dist_open(c):
		var D=Grow.DIST[c.kind][c.dist.size()]
		pick_card("Room for a new district. Choose one; the choice is permanent.",D,func(i): g.gr.grow(c,i); refresh())
	elif c.level<6:
		var u=g.up_cost(c)
		card("Upgrade to level %d"%(c.level+1),"+12% output, a stronger shell"+(", and a new district to choose." if (c.level+1)%2==0 and Grow.DIST.has(c.kind) else "."),costs(u),"Upgrade",func(): g.upgrade(c); refresh(),not g.can(u))
	if Data.MECHS.has(c.kind):
		var M=Data.MECHS[c.kind]
		var mr=g.mech_room(c)
		if c.mechs<mr:
			var mc=g.mech_cost(c)
			card("Build a %s (%d of %d)"%[M[0],c.mechs+1,mr],"A working mech for this bubble. "+M[1]+" Each one adds the same again.",costs(mc),"Build",func(): g.add_mech(c); refresh(),not g.can(mc))
		elif mr==0:
			body.add_child(lab("Mechs: a %s can work here from level 3. %s"%[M[0],M[1]],DIM,16))
		else:
			body.add_child(lab("Mechs: %d %s%s at work. %s"%[c.mechs,M[0],"s" if c.mechs>1 else "",M[1]],Color("8fc8e8"),16))
	if g.gr.gov_open(c)>0:
		var n_=c.gov.get("pk",[]).size()
		pick_card("%s has learned something. Which was it?"%c.gov.n,Grow.GOVX[n_],func(i): g.gr.gov_take(c,i); refresh())
	var got=[]
	for i in c.dist.size():
		got.append(Grow.DIST[c.kind][i][c.dist[i]])
	var gp=c.gov.get("pk",[])
	for i in gp.size():
		got.append(Grow.GOVX[i][int(gp[i])])
	if got.size():
		head("What it has become")
		for q in got:
			body.add_child(lab("%s: %s"%[q[0],g.gr.fx_text(q[2])],Color("8fc8e8"),16))
	p_roads(c)
	if c.kind=="home":
		body.add_child(lab("Specialists",INK,20,true))
		for s in g.specialists(c):
			body.add_child(btn("%s, level %d"%[s.title,s.level],func(): g.select(s); g.focus(s)))
	elif g.home_of(c):
		var h=g.home_of(c)
		body.add_child(btn("Go to "+h.title,func(): g.select(h); g.focus(h)))
	if c.kind=="shipyard":
		body.add_child(btn("Build ships and parts",func(): ftab="yard"; hship=null; show_panel("fleet")))
func p_roads(c):
	var R=g.rd2
	var L=R.of(c)
	head("Roads")
	if not R.joined(c):
		body.add_child(lab("Cut off. With no road home, everything here runs at about two thirds.",Color("ff9a7a"),16))
	elif c.kind!="home":
		body.add_child(lab("Roads add %d%% here. Different kinds of neighbour and better roads add more."%roundi(R.k(c)*100-100),DIM,16))
	if c.kind!="home" or L.size()<5:
		for l in L:
			road_card(l,c)
	else:
		body.add_child(btn("%d roads leave here"%L.size() if not rtab else "Hide the roads",func(): rtab=not rtab; refresh()))
		if rtab:
			for l in L:
				road_card(l,c)
	var N=R.near(c)
	for o in N.slice(0,3):
		var k=R.lay_cost(c,o)
		card("New road to "+o.title,"","%s"%costs(k),"Build",func(): R.lay(c,o); refresh(),not g.can(k))
func road_card(l,c):
	var R=g.rd2
	R.info(l)
	var o=R.other(l,c)
	if o.owner_id!=0:
		return
	if l.hp<=0:
		var f=R.fix_cost(l)
		card("To "+o.title,"Cut.","" if l.cut>0 else costs(f),"Being mended" if l.cut>0 else "Mend",func(): R.fix(l); refresh(),l.cut>0 or not g.can(f))
		return
	var k=R.cost(l)
	card("To "+o.title,Roads.KIND[l.lv][0]+". "+Roads.KIND[l.lv][1],"" if l.lv>=3 else costs(k),"" if l.lv>=3 else "Make it a "+Roads.KIND[l.lv+1][0].to_lower() if l.lv==1 else "Make it an express",func(): R.upgrade(l); refresh(),l.lv>=3 or not g.can(k))
func sname(h):
	return "The "+h.nm.trim_prefix("The ") if h.nm!="" else h.title
func p_fleet():
	ptitle.text="Fleet"
	var H=g.hg
	if hship!=null and (not is_instance_valid(hship) or hship.hp<=0 or not hship in g.all_ships()):
		hship=null
	if hship!=null:
		return p_ship(hship)
	if not g.bay.on:
		var bs_=g.all_ships().filter(func(q): return Hangar.SLOTS.has(q.cls) and q.drone==null)
		if bs_.size()>0:
			bs_.sort_custom(func(a,b): return int(a.title=="Wayfarer")>int(b.title=="Wayfarer"))
			body.add_child(btn("Visit the hangar",func(): g.bay.open(bs_[0])))
	body.add_child(lab("Warships %d, up to 8 built.  Berths %d of %d.  %d people would sign on.  Wages and fuel %.1f a second."%[g.hulls(),g.cap_used(),g.cap_max(),H.hands,g.eco.upkeep()*max(.4,1.0+g.gr.v("upkeep"))],ACC,17))
	var r=row([])
	for q in [["ships","Ships"],["shop","Workshop"],["yard","Build"]]:
		r.add_child(tab(q[1],func(): ftab=q[0]; refresh(),ftab==q[0]))
	match ftab:
		"ships":
			p_ships()
		"shop":
			p_shop()
		"yard":
			p_yard()
func p_ships():
	var H=g.hg
	var L=g.all_ships().filter(func(s): return s.drone==null and not s.cls in Data.CIV)
	L.sort_custom(func(a,b): return a.size()>b.size())
	for q in H.lost:
		var nm="The "+q.nm.trim_prefix("The ") if q.nm!="" else q.t
		if q.has("need"):
			var c=H.rebuild_cost(q)
			card(nm,"Lost. What was saved of her is in the yard.",costs(c),"Rebuild",func(): H.rebuild(q); refresh(),not g.can(c))
		else:
			card(nm,"Being towed home." if q.get("tow",0)>0 and g.diff==0 or q.t=="Wayfarer" else "Being rebuilt.","","",Callable(),false,"%d seconds"%q.get("tow",0.0))
	var hurt_=L.filter(func(s): return s!=g.pilot and s.hp<s.maxhp*.9 and s.order!="repair")
	if hurt_.size()>0:
		card("Repairs","Hulls don't mend by themselves. Docking takes time and metal.","","Send %d to dock"%hurt_.size(),func(): dock(hurt_,true))
	var cp_=L.filter(func(s): return g.gr.cap_open(s))
	if cp_.size():
		var s=cp_[0]
		pick_card("The crew of %s have made veteran. What are they known for?"%sname(s),Grow.CAPX,func(i): g.gr.cap_take(s,i); refresh())
	for s in L:
		var m=H.manned(s)
		var ex="Hull %d%%  Strength %d"%[100*s.hp/s.maxhp,s.maxhp+s.maxsh]
		if H.need(s)>0:
			ex+="  Crew %d of %d"%[s.crew,H.need(s)]
		var p=card(sname(s),Data.SHIP[s.cls].name+(", "+Yard.RANK[s.rk].to_lower() if s.rk>0 else "")+(". "+Data.CREW[s.officer].name+" aboard" if s.officer!="" else "")+{"repair":". In dock" if s.docked else ". Going for repairs","survey":". Exploring"}.get(s.order,"")+(". In %s"%Data.AREAS[s.ar].name if g.wd.W.size()>1 else "")+(", on the way to %s"%Data.AREAS[s.way[-1]].name if s.way.size() else ""),"","Hangar",func(): hship=s; hslot=-1; refresh(),false,ex)
		if m<.95:
			p.get_child(0).add_child(lab("Short of crew. She's slower to fire until you fill her. Bring her near a city.",Color("ffb08a"),15))
	for k in Data.CIV:
		var n=g.all_ships().filter(func(s): return s.cls==k and s.duty.is_empty()).size()
		if n>0:
			body.add_child(lab("%s  x%d"%[Data.SHIP[k].name,n],Color("8fc8e8"),16))
	body.add_child(btn("Select all warships  G",g.select_all))
	body.add_child(btn("Badly damaged ships pull back: %s"%("yes" if g.gr.retreat else "no"),func(): g.gr.retreat=not g.gr.retreat; refresh()))
	head("Fleet colours")
	var gr=GridContainer.new()
	gr.columns=3
	body.add_child(gr)
	for i in Yard.LIV.size():
		var b=btn(Yard.LIV[i][0],func(): g.yd.set_livery(i); refresh(),g.yd.livery==i)
		b.add_theme_font_size_override("font_size",15)
		b.add_theme_color_override("font_color",Yard.LIV[i][1].lightened(.15))
		gr.add_child(b)
	if g.known_nem and g.rv.alive():
		p_intel_()
var icons={}
func icon(k):
	if not icons.has(k):
		icons[k]=load("res://icons/%s.png"%k) if ResourceLoader.exists("res://icons/%s.png"%k) else null
	return icons[k]
func paint_(h,hx,trim=false):
	if trim:
		h.retrim(hx)
		if g.bay.on and g.bay.dis!=null:
			g.bay.dis.retrim(hx)
	else:
		h.repaint(hx)
		if g.bay.on and g.bay.dis!=null:
			g.bay.dis.repaint(hx)
	g.play("click")
	refresh()
func part_lab(p):
	var h=HBoxContainer.new()
	h.size_flags_horizontal=SIZE_EXPAND_FILL
	var t=icon(p.k)
	if t!=null:
		var r=TextureRect.new()
		r.texture=t
		r.custom_minimum_size=Vector2(48,48)
		r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r.size_flags_vertical=SIZE_SHRINK_CENTER
		h.add_child(r)
	var v=VBoxContainer.new()
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",0)
	v.add_child(lab(g.hg.full(p),Color(Hangar.QCOL[p.q]),18,true))
	v.add_child(lab(g.hg.lines(p),DIM,15))
	h.add_child(v)
	return h
func p_ship(h):
	if h==null:
		return
	var H=g.hg
	ptitle.text=sname(h)
	var top_=row([btn("All ships" if not g.bay.on else "Leave",func(): (g.bay.close() if g.bay.on else null); hship=null; refresh()),(btn("Hangar",func(): g.bay.open(h)) if not g.bay.on else btn("Next ship",func(): g.bay.step(1))),btn("Find",func(): g.focus(h)),btn("Fly",func(): g.enter_pilot(h))])
	if h.hp<h.maxhp*.98:
		top_.add_child(btn("Repair",func(): dock([h],true)))
	body.add_child(lab("%s%s"%[Data.SHIP[h.cls].name,", %s, %d kills"%[Yard.RANK[h.rk].to_lower(),h.kl] if h.rk>0 else ", %d kills"%h.kl],ACC))
	body.add_child(hbar(h.hp/h.maxhp,"Hull  %d of %d     Shields  %d"%[h.hp,h.maxhp,h.maxsh]))
	var D=Data.SHIP[h.cls]
	body.add_child(lab("Damage %d a second,  range %d,  speed %d"%[D.dmg*h.dmgk/D.cd,h.rng(),D.spd*h.spdk],Color("8fc8e8"),16))
	if H.need(h)>0:
		body.add_child(hbar(H.manned(h),"Crew  %d of %d"%[h.crew,H.need(h)]))
	var at=g.docked_near(h)
	if not at:
		body.add_child(lab("Parts can be changed near a Shipyard or a Home City.",Color("ffb08a"),16))
		body.add_child(btn("Bring her in",func(): g.send_repair(h)))
	var SL=Hangar.slots(h)
	for i in SL.size():
		var p=h.parts[i] if i<h.parts.size() else null
		var box=PanelContainer.new()
		box.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15) if hslot!=i else ACC,3,9))
		var v=VBoxContainer.new()
		box.add_child(v)
		body.add_child(box)
		var hh=HBoxContainer.new()
		v.add_child(hh)
		var tl=lab(Hangar.SNAME[SL[i]],DIM,15)
		tl.size_flags_horizontal=SIZE_SHRINK_BEGIN
		tl.custom_minimum_size.x=58
		hh.add_child(tl)
		if p!=null:
			hh.add_child(part_lab(p))
		else:
			hh.add_child(lab("Empty",Color(.5,.47,.43),17))
		var sp=H.best_for(h,i)
		var b=btn("Close" if hslot==i else "Change" if sp.size()>0 or (p!=null and SL[i]=="special") else "No spares",func(): hslot=-1 if hslot==i else i; refresh(),sp.is_empty() and not (p!=null and SL[i]=="special"))
		b.size_flags_vertical=SIZE_SHRINK_CENTER
		hh.add_child(b)
		if p!=null and p.get("dm",false):
			v.add_child(btn("Mend it  (%s)"%costs(H.mend_cost(p)),func(): H.mend(p); refresh(),not g.can(H.mend_cost(p))))
		if hslot==i:
			for q in sp.slice(0,6):
				var qh=HBoxContainer.new()
				v.add_child(qh)
				qh.add_child(part_lab(q))
				var qb=btn("Fit",func(): H.fit(h,i,q); hslot=-1; refresh(),not at)
				qb.size_flags_vertical=SIZE_SHRINK_CENTER
				qh.add_child(qb)
			if SL[i]=="special" and p!=null:
				v.add_child(btn("Take it out",func(): H.fit(h,i,null); refresh(),not at))
	head("Colours")
	for tr_ in [false,true]:
		body.add_child(lab("Fittings: guns, engines and modules" if tr_ else "Hull",DIM,15))
		var pr=HBoxContainer.new()
		pr.add_theme_constant_override("separation",4)
		body.add_child(pr)
		for hx in ["","f2ead8","b8c4cc","7a8a6a","2f4a6e","6e2f2f","1c1c22","c08a3e","4f7f86","8a5a9a"]:
			var b_=Button.new()
			b_.custom_minimum_size=Vector2(30,30)
			b_.focus_mode=FOCUS_NONE
			b_.tooltip_text="Her own colours" if hx=="" else "Paint her"
			var on_=h.get_meta("trim" if tr_ else "paint","")==hx
			b_.add_theme_stylebox_override("normal",sb(Color(hx) if hx!="" else Color(.5,.45,.38),ACC if on_ else Color(.3,.25,.2),3,4,3 if on_ else 1))
			b_.add_theme_stylebox_override("hover",sb(Color(hx) if hx!="" else Color(.5,.45,.38),Color.WHITE,3,4,2))
			b_.pressed.connect(func(): paint_(h,hx,tr_))
			pr.add_child(b_)
	head("Officer")
	body.add_child(lab("One of your people can serve aboard."+(" %s: %s."%[Data.CREW[h.officer].name,Hangar.OFF[h.officer].to_lower()] if h.officer!="" else ""),DIM,16))
	var gr=GridContainer.new()
	gr.columns=3
	body.add_child(gr)
	for k in g.crew:
		var b=btn(Data.CREW[k].name,func(): H.post(h,k); refresh(),h.officer==k)
		b.tooltip_text=Hangar.OFF[k]
		gr.add_child(b)
	if h.officer!="":
		gr.add_child(btn("Nobody",func(): h.officer=""; g.apply_ship(h); refresh()))
	if h.cls=="scout":
		head("Terrashells aboard")
		body.add_child(lab("Grow a small bubble on her back, of any kind you already own. Each gives her something of its own. Ships near her fight %d%% better."%int(100*(.04*(h.stage+1)+H.wfx(h,"aura"))),DIM,16))
		var DM=H.domes(h)
		var dc=H.dome_cost(h)
		for i in DM.size():
			if DM[i]!="":
				var W_=Data.WDOME[DM[i]]
				card(W_.n+"  (%s)"%Data.CITY[DM[i]].name,W_.d,"","",Callable())
			else:
				var gb=GridContainer.new()
				gb.columns=3
				var pc=PanelContainer.new()
				pc.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15),3,9))
				var vv=VBoxContainer.new()
				pc.add_child(vv)
				vv.add_child(lab("An empty Terrashell. Grow one:  %s"%costs(dc),ACC,16))
				vv.add_child(gb)
				body.add_child(pc)
				for k in Data.WDOME:
					var why=H.dome_why(h,k)
					var b_=btn(Data.WDOME[k].n,func(): H.plant(h,i,k); refresh(),why!="" or not g.can(dc))
					b_.tooltip_text=Data.WDOME[k].d+("\n"+why if why!="" else "")
					gb.add_child(b_)
	if h.cls=="scout" and h.stage<2:
		var wc=H.way_cost(h)
		var ww=H.way_why(h)
		card("Grow the Wayfarer",["","A longer hull, three Terrashells, more guns, and she leads the fleet harder. Needs Home City at level 3.","She becomes the heart of the fleet: five Terrashells, a crown of rings, and three of everything. Needs Home City at level 5."][h.stage+1],costs(wc),"Grow her",func(): H.way_up(h); refresh(),ww!="" or not g.can(wc),ww)
	if Hangar.NEXT.has(h.cls):
		head("A new hull")
		body.add_child(lab("She keeps her name, her crew's experience and every part.",DIM,16))
		for n in Hangar.NEXT[h.cls]:
			var c=H.grow_cost(h,n)
			var w=H.grow_why(h,n)
			card(Data.SHIP[n].name,Data.SHIP[n].get("desc",DE_.get(n,"")),costs(c),"Refit",func(): H.grow(h,n); refresh(),w!="" or not g.can(c) or not at,w)
	if h.title!="Wayfarer":
		var le=LineEdit.new()
		le.placeholder_text="Give her a new name"
		le.max_length=26
		le.text_submitted.connect(func(t): if t.strip_edges()!="": h.nm=t.strip_edges(); refresh())
		body.add_child(le)
func p_shop():
	var H=g.hg
	for q in H.queue:
		body.add_child(lab("Making a %s, %d seconds"%[H.pname(q.p).to_lower(),q.t],Color("8fc8e8"),16))
	head("Make a part")
	var r=row([])
	for k in Hangar.SNAME:
		var b=tab(Hangar.SNAME[k],func(): wslot=k; refresh(),wslot==k)
		b.add_theme_font_size_override("font_size",15)
		r.add_child(b)
	var tt=H.top_tier()
	wtier=clampi(wtier,1,tt)
	var ml=lab("Mark",DIM,16)
	ml.size_flags_horizontal=SIZE_SHRINK_BEGIN
	ml.custom_minimum_size.x=44
	var r2=row([ml])
	for i in range(1,tt+1):
		r2.add_child(tab(" "+Hangar.MARK[i]+" ",func(): wtier=i; refresh(),wtier==i))
	if tt<5:
		body.add_child(lab("Better marks come from research.",DIM,15))
	var c=H.cost(wslot,wtier)
	body.add_child(lab("Each costs %s."%costs(c),ACC,16))
	var no=not g.yards().any(func(y): return y.kind=="shipyard")
	for k in Hangar.KIND[wslot]:
		var p={s=wslot,k=k,t=wtier,q=1,dm=false}
		card(H.pname(p),Hangar.KIND[wslot][k][1],"","Make",func(): H.craft(wslot,k,wtier); refresh(),no or not g.can(c) or H.queue.size()>=3,H.lines(p))
	if no:
		body.add_child(lab("You need a Shipyard to make parts.",Color("ffb08a"),16))
	head("Spares  %d"%H.stash.size())
	if H.stash.is_empty():
		body.add_child(lab("Nothing on the shelves. Wrecks, raider captains and gatekeepers carry parts.",DIM,16))
	var oc=H.outclassed().size()
	if oc>0:
		body.add_child(lab("%d of these are no better than what your ships already carry. Rare and special parts are never counted."%oc,DIM,15))
		body.add_child(btn("Break down those %d"%oc,func(): H.clear_spares(); refresh()))
	var S=H.stash.duplicate()
	S.sort_custom(func(a,b): return a.s<b.s if a.s!=b.s else H.score(a)>H.score(b))
	for p in S.slice(0,60):
		var box=PanelContainer.new()
		box.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15),3,8))
		var v=VBoxContainer.new()
		box.add_child(v)
		v.add_child(part_lab(p))
		var h=HBoxContainer.new()
		v.add_child(h)
		body.add_child(box)
		if p.get("dm",false):
			h.add_child(btn("Mend",func(): H.mend(p); refresh(),not g.can(H.mend_cost(p))))
		h.add_child(btn("Break down",func(): H.break_down(p); refresh(),p.q==4))
		if p.q<4:
			h.add_child(btn("Sell, %d"%int(H.worth(p)*.45),func(): H.sell(p); refresh()))
	head("For sale")
	body.add_child(lab("New stock in %s."%mmss(H.stock_t),DIM,16))
	for p in H.stock:
		card(H.full(p),H.lines(p),"%d credits"%H.price(p),"Buy",func(): H.buy(p); refresh(),g.res.cr<H.price(p))
const DE_={corvette="Small, quick, cheap to crew. A good ship to grow with.",frigate="Two gun mounts. The backbone of a small fleet.",cruiser="Two gun mounts, two special slots, and opinions.",flagship="Three of everything that matters. You won't need many.",miner="Finds the nearest rock and hauls the load home on its own.",salvager="Finds wrecks, strips them, and brings home the metal. Sometimes a part.",freighter="Runs cargo between your worlds for steady credits."}
func p_yard():
	var q=[]
	for c in g.mine():
		for x in c.queue:
			q.append("%s at %s, %ds"%[Data.SHIP[x.c].name,c.title,x.t])
	if q.size():
		body.add_child(lab("Under construction",INK,20,true))
		for x in q:
			body.add_child(lab(x,Color("8fc8e8"),16))
	for k in ["dart","corvette","lancer","destroyer","frigate","tender","monitor","cruiser","carrier","flagship","miner","quarry","barge","salvager","surveyor","freighter","hauler","bulk"]:
		var d=Data.SHIP[k]
		var own=g.all_ships().filter(func(s): return s.cls==k and s.duty.is_empty()).size()
		var lock=g.why_ship(k)
		var full_=g.cap_used()+d.cap>g.cap_max()
		card(d.name+("  x%d"%own if own else ""),d.get("desc",DE_.get(k,"")),costs(d.cost) if lock=="" else lock,"Build",func(): g.order_ship(k); refresh(),lock!="" or full_ or (d.cap>0 and g.hulls()>=g.HULLS) or not g.can(d.cost),("%d berth%s, crew of %d"%[d.cap,"" if d.cap==1 else "s",Hangar.CREW[k]] if d.cap>0 else "crew of %d"%Hangar.CREW[k])+(". No berth free" if full_ and d.cap>0 else ""))
	body.add_child(lab("Berths come from Citadels, and a little from Shipyards. You can build up to eight warships. Any you rescue come on top of that. One good ship beats three new ones, and you can give any ship a bigger hull later.",DIM,16))
func p_research():
	ptitle.text="Research"
	body.add_child(lab("You have %d research, %+.1f a second. Each step is a choice between two, and choosing one closes the other."%[g.res.rp,g.rate.get("rp",0.0)],DIM,16))
	for B in Grow.BRANCH:
		var L=Grow.TREE.filter(func(t): return t[0].begins_with(B[0]))
		var done=L.filter(func(t): return g.gr.pick.has(t[0]))
		head("%s  %d of 5"%[B[1],done.size()])
		for t in done:
			var q=t[3+g.gr.pick[t[0]]]
			body.add_child(lab("%s: %s"%[q[0],g.gr.fx_text(q[2])],Color("8fc8e8"),16))
		for t in L:
			if not g.gr.pick.has(t[0]):
				var why=g.gr.locked(t)
				if why!="":
					body.add_child(lab("Next step: "+why.to_lower()+".",Color(.5,.47,.43),16))
					break
				var c=g.gr.tcost(t)
				pick_card("%d research"%c,[t[3],t[4]],func(i): g.gr.learn(t[0],i); refresh(),g.res.rp<c)
				break
	head("Seeing further")
	body.add_child(lab("Big projects. The laboratories save up for the one you pick.",DIM,16))
	for k in Data.TECH:
		if g.tech.has(k):
			body.add_child(lab(Data.TECH[k].name+"  done",Color("8fd07a"),16))
			continue
		var t=Data.TECH[k]
		var why=g.why_locked(k)
		var lock=why!=""
		card(t.name,t.desc,"%d research"%g.tech_cost(k),"Saving up" if g.rp_target==k else "Choose",func(): g.rp_target=k; refresh(),lock or g.rp_target==k,why if lock else "%d%%"%min(100,100*g.res.rp/g.tech_cost(k)) if g.rp_target==k else "")
	p_refine()
func pick_card(title,two,f,dis=false):
	# two or three ways to go, side by side in plain words
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",sb(Color(.11,.088,.062,.96),Color(ACC,.55),3,9))
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",6)
	p.add_child(v)
	v.add_child(lab(title,ACC,17))
	for i in two.size():
		var q=two[i]
		var h=HBoxContainer.new()
		h.add_theme_constant_override("separation",8)
		v.add_child(h)
		var c=VBoxContainer.new()
		c.size_flags_horizontal=SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation",0)
		h.add_child(c)
		c.add_child(lab(q[0],INK,19,true))
		c.add_child(lab(q[1],DIM,15))
		c.add_child(lab(g.gr.fx_text(q[2]).capitalize() if false else g.gr.fx_text(q[2]),Color("8fc8e8"),16))
		var b=btn("Choose",func(): f.call(i),dis)
		b.size_flags_vertical=SIZE_SHRINK_CENTER
		h.add_child(b)
	body.add_child(p)
	return p
func hbar(f,t,cl=null):
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",2)
	v.add_child(lab(t,INK,17))
	var c=Control.new()
	c.custom_minimum_size=Vector2(340,7)
	c.mouse_filter=MOUSE_FILTER_IGNORE
	var col=cl if cl!=null else Color("8fd07a") if f>.66 else Color("e8c05a") if f>.33 else Color("ff7a5c")
	c.draw.connect(func(): c.draw_rect(Rect2(0,0,c.size.x,6),Color(.16,.14,.13)); c.draw_rect(Rect2(0,0,c.size.x*clampf(f,0,1),6),col))
	v.add_child(c)
	return v
func row(a):
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",5)
	for x in a:
		h.add_child(x)
	body.add_child(h)
	return h
func head(t):
	body.add_child(lab(t,INK,21,true))
func spark(k):
	var c=Control.new()
	c.custom_minimum_size=Vector2(62,24)
	c.mouse_filter=MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var h=g.eco.hist[k]
		if h.size()<2:
			return
		var lo=h.min()
		var hi=h.max()
		var r=max(.25,hi-lo)
		var p=PackedVector2Array()
		for i in h.size():
			p.append(Vector2(62.0*i/(h.size()-1),21.0-18.0*(h[i]-lo)/r))
		c.draw_polyline(p,Color(Data.RCOL[k],.85),1.5,true))
	return c
func p_refine():
	if not g.tech.has("array2"):
		return
	head("Refinements")
	body.add_child(lab("These never run out. Each level costs half as much again.",DIM,16))
	for k in Econ.REF:
		var q=Econ.REF[k]
		var n=g.eco.refs[k]
		card("%s  %d"%[q[0],n],"%s +%d%% per level, now +%d%%."%[q[1],q[2],q[2]*n],"%d research"%g.eco.ref_cost(k),"Refine",func(): g.eco.refine(k); refresh(),g.res.rp<g.eco.ref_cost(k))
func p_market():
	var E=g.eco
	ptitle.text="Market"
	for n in E.news:
		body.add_child(lab(n.s,Color("f2c46d"),16))
	head("Prices in "+g.A_().name)
	var lr=row([lab("Trade in lots of",DIM,16)])
	for q in [20,100,500]:
		lr.add_child(tab(str(q),func(): E.lot=q; refresh(),E.lot==q))
	for k in Econ.K:
		var up=g.price[k]/Data.PRICE[k]
		var nm=lab(Data.RNAME[k],Color(Data.RCOL[k]),17)
		var p=lab("%.1f"%g.price[k],Color("8fd07a") if up<.85 else Color("ff9a7a") if up>1.2 else INK,18,true)
		p.size_flags_horizontal=SIZE_SHRINK_END
		p.custom_minimum_size.x=38
		row([nm,spark(k),p,btn("Buy",func(): g.trade(k,E.lot); refresh(),g.res.cr<E.quote(k,true)*E.lot),btn("Sell",func(): g.trade(k,-E.lot); refresh(),g.res[k]<1)])
	head("Standing orders")
	body.add_child(lab("Your freighters trade on their own. More freighters move more. Now earning %+.1f credits a second."%E.sold,DIM,16))
	for k in Econ.K:
		var a=E.auto.get(k,["",0])
		var r=row([lab(Data.RNAME[k],Color(Data.RCOL[k]),17)])
		if a[0]!="":
			r.add_child(btn("-",func(): E.nudge(k,.5); refresh()))
			r.add_child(btn("+",func(): E.nudge(k,2.0); refresh()))
		r.add_child(btn({"":"Off","sell":"Sell above %d"%a[1],"buy":"Buy up to %d"%a[1]}[a[0]],func(): E.cycle(k); refresh()))
func mmss(t):
	return "%d:%02d"%[int(t)/60,int(t)%60]
func ring_tab():
	ring=5.0
func badges():
	var n=g.bd.items.size()+g.signals.filter(func(q): return q.type=="distress" and not q.done).size()
	tabs.missions.text="Missions  %d"%n if n else "Missions"
	var ri=0
	for B in Grow.BRANCH:
		for t in Grow.TREE:
			if t[0].begins_with(B[0]) and not g.gr.pick.has(t[0]):
				if g.gr.locked(t)=="" and g.res.rp>=g.gr.tcost(t):
					ri+=1
		break
	tabs.research.text="Research  %d"%ri if ri else "Research"
	var pn=0
	for k in g.crew:
		pn+=maxi(0,g.gr.open_picks(k))
	tabs.crew.text="People  %d"%pn if pn else "People"
	var bn=g.mine().filter(func(c): return g.gr.dist_open(c) or g.gr.gov_open(c)>0 or (c.dead and c.fix<=0)).size()
	tabs.city.text="Bubble  %d"%bn if bn else "Bubble"
	var fn=g.all_ships().filter(func(s): return g.gr.cap_open(s)).size()
	fn+=g.hg.lost.filter(func(q): return q.has("need")).size()
	tabs.fleet.text="Fleet  %d"%fn if fn else "Fleet"
func p_missions():
	ptitle.text="Missions"
	var J=g.jb
	var C=Jobs.CHAIN[g.cur]
	var st=J.step()
	var ds=g.signals.filter(func(q): return q.type=="distress" and not q.done)
	for s in ds:
		card("Distress call","A freighter is burning. Any ship will do, if it gets there in time.",mmss(s.get("t",0.0))+" left","Send nearest",func(): g.send_nearest(s); refresh(),g.ships.any(func(h): return h.side==0 and h.sig==s),"On the way." if g.ships.any(func(h): return h.side==0 and h.sig==s) else "")
	var R=g.rv
	if R.line()!="":
		body.add_child(lab(R.line(),Color("ff9a7a"),17))
	for i in R.posts:
		var po=R.posts[i]
		var hp_=i==g.cur
		card("Dominion outpost in %s"%Data.AREAS[i].name,"Knock out its two generators, then the core."+(" It's finished, and taking a quarter of what you make there." if po.left<=0 else ""),"","Show me" if hp_ else "",func(): var bq=po.get("b"); g.follow=null; g.ct_g=bq.s.position if bq!=null and g.valid(bq.s) else g.ct; g.cd_g=90.0
		,false,"Finished in "+mmss(po.left) if po.left>0 else "")
	var br=g.rd2.broken()
	for l in br.slice(0,3):
		var f=g.rd2.fix_cost(l)
		card("Road cut","Between %s and %s."%[l.a.title,l.b.title],costs(f) if l.cut<=0 else "","Being mended" if l.cut>0 else "Mend",func(): g.rd2.fix(l); refresh(),l.cut>0 or not g.can(f))
	if g.bd.items.size():
		head("Waiting for an answer")
		for q in g.bd.items:
			card(g.fill(q.e.h,g.bd.place(q)),{"event":"%s. "%g.bd.place(q).title,"report":"Your survey team is back. ","crew":"Someone has come to see you. "}[q.k]+first(g.bd.text(q)),"","Hear them out" if q.k!="report" else "Read",func(): g.bd.open(q.id),false,"Waits another "+mmss(q.t))
	head(g.A_().name)
	if st<C.j.size():
		var q=C.j[st]
		var rw=[]
		for k in q[3]:
			rw.append("%d %s"%[q[3][k],Data.RNAME[k].to_lower()])
		var p=J.progress()
		card(q[0],q[1],"Reward: "+", ".join(rw),"Hand over" if q[2].has("give") else "",func(): J.hand_over(); refresh(),p[0]<p[1],"%d of %d"%[min(p[0],p[1]),p[1]])
		body.add_child(lab("Job %d of %d here. Finish them all and you keep this: %s."%[st+1,C.j.size(),C.perk[2].to_lower()],DIM,16))
	else:
		body.add_child(lab("Every job here is done.",Color("8fd07a"),17))
	var W=g.sv.wrecks.filter(func(w): return w.parts.size()>0 and g.ships.any(func(h): return h.side==0 and h.position.distance_to(w.pos)<g.sensor()*1.6))
	if W.size()>0:
		head("Wrecks worth a look")
		for w in W.slice(0,4):
			var on=g.ships.any(func(h): return h.side==0 and h.wk==w)
			card(g.sv.name_of(w),"There's a part aboard.","","On the way" if on else "Send nearest",func(): strip_near(w),on,"Breaks up in "+mmss(w.life) if not w.big else "")
	if g.cur==0:
		head("The Old Gate")
		var oc=g.gt.og_cost()
		if g.gt.og_open():
			body.add_child(lab("Open. Traders are coming through: %d credits a second. It closes in %s."%[g.gt.og_income(),mmss(float(g.gt.og.t)-g.T)],Color("b9a8ff"),16))
		else:
			card("A sealed ancient gate","A hex field seals it. Offer crystals at the toll collar and the glyph dials turn: it opens for ten minutes and traders pay to come through."+(" The first time, it gives up something it has kept." if int(g.gt.og.n)==0 else ""),costs(oc),"Offer",func(): g.gt.og_offer(); refresh(),not g.can(oc))
	var Hd=g.gt.held(g.cur)
	if Hd.size()>0:
		head("Gates you hold")
	for k in Hd:
		var u=g.gt.st[k].get("use","")
		var to_=Array(k.split("-")).map(func(x): return int(x))
		var oth=to_[0] if to_[1]==g.cur else to_[1]
		var nm_="The gate to %s"%Data.AREAS[oth].name
		if u!="":
			card(nm_,Gates.USE[u][0]+". "+Gates.USE[u][1],"","",func(): pass,true)
		else:
			var uc=g.gt.use_cost(k)
			for uu in ["toll","watch"]:
				card("%s: make it a %s"%[nm_,Gates.USE[uu][0].to_lower()],Gates.USE[uu][1],costs(uc),"Build",func(): g.gt.set_use(k,uu); refresh(),not g.can(uc))
	var Gt=g.portals.filter(func(q): return g.gt.for_gate(q.to)!=null)
	if Gt.size()>0:
		head("The gates")
		for q in Gt:
			var I=Gates.INFO[g.gt.holder(g.cur,q.to)]
			card("%s, at the gate to %s"%[I[0],Data.AREAS[q.to].name],I[1],"","Details",func(): sel_area=q.to; show_panel("paths"),false,"Strength about %d. Yours is %d."%[g.gt.rec(g.cur,q.to),str_of(g.fleet_for("all"))])
	var sg=g.signals.filter(func(q): return q.seen and not q.done and q.type!="distress" and not q.get("held",false))
	var o=g.seat().position
	sg.sort_custom(func(a,b): return (a!=sel_sig and b==sel_sig)==false and (a==sel_sig or a.pos.distance_to(o)<b.pos.distance_to(o)))
	if sg.size():
		head("Out there")
		body.add_child(lab("Select ships and right-click a signal to explore it, or send whoever is nearest.",DIM,16))
		for q in sg.slice(0,9):
			var on=g.ships.any(func(h): return h.side==0 and h.sig==q)
			var fight=q.type=="raiders"
			var de={"world":"Nobody has lived here for a long time. Costs 70 credits and 30 metal to wake.","derelict":"A dead ship. Somebody should look inside.","anomaly":"Nobody knows. That's why it's called that.","cache":"A freighter with nobody answering.","raiders":"Raiders live here. Send warships.","ruin":"What's left after the fighting."}[q.type]
			var p=card(g.sig_name(q),de if q==sel_sig or sg.size()<5 else "","","On the way" if on else "Attack" if fight else "Send nearest",func(): go_look(q),on,"%d%% surveyed"%(100*q.prog) if q.get("prog",0.0)>0 else "")
			if q==sel_sig:
				p.add_theme_stylebox_override("panel",sb(Color(.12,.10,.07,.96),ACC,3,9))
			p.gui_input.connect(look_at_sig.bind(q))
	head("Contracts")
	p_deals()
	var dn=[]
	for i in 14:
		if J.done(i):
			dn.append(Data.AREAS[i].name+": "+Jobs.CHAIN[i].perk[2])
	if dn.size():
		head("Kept for good")
		for x in dn:
			body.add_child(lab(x,Color("8fc8e8"),16))
func look_at_sig(e,q):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		g.follow=null
		g.ct_g=q.pos
		g.cd_g=70.0
		sel_sig=q
func first(t):
	var i=t.find(". ")
	return t if i<0 or i>120 else t.left(i+1)
func go_look(q):
	if q.type=="raiders":
		raid_nest(q)
	else:
		g.send_nearest(q)
	refresh()
func dock(l,back):
	for s in l.duplicate():
		if s.hp<s.maxhp*.98:
			g.send_repair(s,back)
	refresh()
func strip_near(w):
	var l=g.ships.filter(func(h): return h.side==0 and h.drone==null and h!=g.pilot and (not h.cls in Data.CIV or h.cls=="salvager") and h.order in ["idle","guard"])
	if l.is_empty():
		return toast("No ship is free to go.","ff9a7a")
	l.sort_custom(func(a,b): return a.position.distance_to(w.pos)*(1.0 if a.cls=="salvager" else 1.6)<b.position.distance_to(w.pos)*(1.0 if b.cls=="salvager" else 1.6))
	var s=l[0]
	s.wk=w
	s.tgt=null
	s.goal=w.pos
	s.order="idle" if s.cls=="salvager" else "survey"
	s.sig=null
	if s.cls!="salvager":
		s.load=0.0
	refresh()
func raid_nest(q):
	var l=g.fleet_for("all").filter(func(s): return s.title!="Wayfarer")
	if l.is_empty():
		return toast("You have no warships to send.","ff9a7a")
	g.survey(l,q)
	toast("%d warships on their way."%l.size(),"9fd8ff")
func p_jobs():
	p_missions()
func p_deals():
	var E=g.eco
	if E.deals.is_empty():
		body.add_child(lab("Nobody is asking for anything just now.",DIM,16))
	for d in E.deals:
		var short=g.res[d.k]<d.q
		card("%d %s"%[d.q,Data.RNAME[d.k].to_lower()],d.who,"Pays %d %s, relations +%d"%[d.pq,Data.RNAME[d.pk].to_lower(),d.rel],"Deliver",func(): E.fill(d); refresh(),short,("You have %d. "%g.res[d.k] if short else "")+mmss(d.t)+" left")
func p_rival():
	var R=g.rv
	person_row("vey",Rival.WHO,"Speaks for the Crimson Dominion. Wants what you want.","%s  (%+d)"%[R.mood_().left(1).to_upper()+R.mood_().substr(1),R.rel])
	if R.over!="":
		body.add_child(lab("The Throne is dark." if R.over=="fallen" else "Neighbours, for good.",ACC))
		return
	body.add_child(lab("They hold %d of 14 areas and about %d bubbles. Fleet strength near %d. Yours is %d in all."%[R.held.size(),R.total(),int(R.power()/500)*500,g.power(0)],INK,17))
	if R.line()!="":
		body.add_child(lab(R.line(),Color("ff9a7a"),17))
	for q in [["gift","Send a gift","Costs %d credits. They do remember."%R.gift()],["trade","Trade agreement","Steady income for you, and a little for them."],["truce","Truce","Twenty minutes with no fleets and no outposts."],["peace","One map","Share it. The gate where you met becomes a border nobody guards. This ends the war, and the game's long question, without a last battle."]]:
		var w=R.why(q[0])
		card(q[1],q[2],"","Offer" if q[0]!="gift" else "Send",func(): R.act(q[0]),w!="",w)
	if R.log_.size():
		head("What they've done")
		for x in R.log_.slice(0,10):
			body.add_child(lab("%02d:%02d  %s"%[int(x.t)/60,int(x.t)%60,x.s],DIM,16))
func p_council():
	var r=row([])
	for q in [["policy","Policy"],["diplomacy","Neighbours"],["rival","Dominion"],["works","Works"]]:
		if (q[0]!="works" or g.eco.won_n()>=2) and (q[0]!="rival" or g.rv.stage>=2):
			r.add_child(tab(q[1],func(): ctab=q[0]; refresh(),ctab==q[0]))
	call("p_"+ctab)
	ptitle.text="Council"
func p_policy():
	var E=g.eco
	ptitle.text="Policy"
	var md=0.0
	for c in g.mine():
		md+=c.mood
	body.add_child(lab("Happy worlds work harder. Average mood here: %d%%."%(md/max(1,g.mine().size())),DIM,16))
	head("Taxes")
	var r=row([])
	for i in 3:
		r.add_child(tab(Econ.TAX[i][0],func(): E.set_tax(i); refresh(),E.tax==i))
	body.add_child(lab(Econ.TAX[E.tax][1]+" World credits %+d%%, mood %+d."%[roundi(Econ.TAX[E.tax][2]*100-100),Econ.TAX[E.tax][3]],Color("8fc8e8"),16))
	head("Plan")
	if E.plan_cd>0:
		body.add_child(lab("The councils need %d seconds before they will change course again."%E.plan_cd,DIM,16))
	for k in Econ.PLAN:
		var q=Econ.PLAN[k]
		card(q.name,q.desc,"","In force" if E.plan==k else "Adopt",func(): E.set_plan(k); refresh(),E.plan==k or E.plan_cd>0)
func p_works():
	var E=g.eco
	ptitle.text="Great works"
	body.add_child(lab("Built beside Emberhold in four stages. Each one is for the whole network, and for good.",DIM,16))
	var n=E.won_n()
	for w in Econ.WORKS:
		var st=E.works.get(w.id,{st=0,left=0.0})
		var lock=n<w.need
		var fin=st.st>=4
		var c=E.stage_cost(w)
		card(w.name,w.desc,"" if fin or lock else "Stage %d of 4: %s"%[st.st+1,costs(c)],"" if fin or lock else "Building" if st.left>0 else "Build",func(): E.start(w); refresh(),st.left>0 or not g.can(c),"Complete. "+w.gain if fin else "Win %d area%s to begin. %s."%[w.need,"" if w.need==1 else "s",w.gain] if lock else w.gain+("  %d s left"%st.left if st.left>0 else ""))
func p_diplomacy():
	ptitle.text="Diplomacy"
	for f in g.factions:
		card(f.name,f.seed,"Part of your network." if f.get("join",false) else "Relations %d of 100%s%s"%[f.rel,", trade pact" if f.pact else "",", allied" if f.ally else ""],"",Callable())
		if not f.get("join",false):
			row([btn("Gift %d"%g.gift_cost(),func(): g.diplomacy(f,"gift"); refresh(),g.res.cr<g.gift_cost()),btn("Trade pact",func(): g.diplomacy(f,"pact"); refresh(),f.pact),btn("Alliance",func(): g.diplomacy(f,"ally"); refresh(),f.ally)])
		row([btn("Ask for aid",func(): g.diplomacy(f,"aid"); refresh(),g.T<f.get("aid",0.0)),btn("Invite to join",func(): g.diplomacy(f,"join"); refresh(),f.get("join",false)),btn("View",func(): if g.cur==0: g.focus(g.city(f.cities[0]),130),g.cur!=0)])
	body.add_child(lab("Contracts in the Market are the surest way to be liked. A gift to one side is noticed by the other.",DIM,16))
	pass
func strength(a):
	var t=0.0
	for s in a:
		t+=s.maxhp+s.maxsh
	return t
func do_stop():
	for s in g.sel:
		s.order="idle"
		s.goal=null
		s.tgt=null
		s.home=s.position
func do_return():
	var h=g.seat()
	for i in g.sel.size():
		var s=g.sel[i]
		s.order="move"
		s.tgt=null
		s.goal=h.position+Vector3(0,3,h.radius()+16)+g.formation(i,g.sel.size(),s)
const HOW={iona="Pilots notice who answers signals. Search three.",mara="An engineer might take an interest once you've built four bubbles.",rusk="Traders find you. Fill a contract, or trade three times.",voss="Win a fight worth watching. Break a raider nest.",nyra="Somebody is getting to the wrecks before you. Search one.",orin="Finish two studies. Somebody will want to argue."}
func p_crew():
	ptitle.text="People"
	var f=g.founder
	if f.has("name"):
		person_row(f.get("look","elias"),f.name,f.get("sum","Founder of Emberhold"),"Debt left: %d credits"%g.debt if g.debt>0 else "Founder")
	body.add_child(lab("Nobody here can be bought. People join because of what you do, and rise by doing what they're good at.",DIM,16))
	for k in Data.CREW:
		var c=Data.CREW[k]
		var X=Grow.CREWX[k]
		if not g.crew.has(k):
			body.add_child(lab("%s. "%c.role+HOW[k],Color(.55,.52,.47),16))
			continue
		var rk=g.crew[k]
		var x=g.gr.xp.get(k,0.0)
		person_row(k,"%s, rank %d"%[c.name,rk],c.role+". "+c.fx,"Learns from: "+X[0].to_lower())
		if rk<5:
			body.add_child(hbar((x-Grow.XPN[rk])/(Grow.XPN[rk+1]-Grow.XPN[rk]),"Experience  %d of %d"%[x,Grow.XPN[rk+1]],ACC))
		var pk=g.gr.perk.get(k,[])
		if g.gr.open_picks(k)>0:
			pick_card("%s has reached rank %d. Which way?"%[c.name,pk.size()+2],X[1][pk.size()],func(i): g.gr.take(k,i); refresh())
		for i in pk.size():
			var q=X[1][i][pk[i]]
			body.add_child(lab("%s: %s"%[q[0],g.gr.fx_text(q[2])],Color("8fc8e8"),16))
func p_intel_():
	head("Rival")
	intel()
func p_intel():
	ptitle.text="Rival"
	intel()
func intel():
	body.add_child(lab("The Crimson Dominion: %d areas, %d bubbles, strength near %d."%[g.rv.held.size(),g.rv.total(),int(g.rv.power()/500)*500],Color("ffb08a"),17))
	body.add_child(lab("Ships destroyed %d, lost %d."%[g.stats_.kills,g.stats_.lost],DIM,16))
	body.add_child(btn("Talk to them",func(): ctab="rival"; show_panel("council")))
func p_market_boats():
	var S=g.st
	ptitle.text="The Moving Market"
	if shop=="":
		return
	body.add_child(lab("Forty boats and a fire. The stock changes every day.",DIM,16))
	var L=S.shop_of(shop).L
	if L.is_empty():
		body.add_child(lab("They've sold out. Come back tomorrow.",ACC,17))
	for i in L.size():
		var it=L[i]
		if it.has("p"):
			var pc=PanelContainer.new()
			pc.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15),3,9))
			var hh=HBoxContainer.new()
			pc.add_child(hh)
			hh.add_child(part_lab(it.p))
			hh.add_child(btn("Buy  "+costs(it.c),func(): S.buy(shop,i); refresh(),not g.can(it.c)))
			body.add_child(pc)
		else:
			card("%d %s"%[it.n,Data.RNAME[it.r].to_lower()],"",costs(it.c),"Buy",func(): S.buy(shop,i); refresh(),not g.can(it.c))
func p_journal():
	ptitle.text="Journal"
	var S=g.st
	var any=false
	for k in Sights.KIND:
		var n=S.count(k)
		if n==0:
			continue
		if not any:
			any=true
			head("Strange places")
		var K=Sights.KIND[k]
		card(K.set,K.did if n>=K.n.size() else "%d of %d found."%[n,K.n.size()],"","",Callable(),false,g.gr.fx_text(K.gift)+("" if n>=K.n.size() else ", when you've found them all"))
	if any:
		head("What's happened")
	for j in g.journal:
		body.add_child(lab("%02d:%02d  %s"%[int(j.t)/60,int(j.t)%60,j.s],Color(j.c),17))
func toast(t,c="e8d5b0"):
	toasts=toasts.filter(func(q): return q.t!=t)
	toasts.append({t=t,c=Color(c),l=5.0})
	if toasts.size()>3:
		toasts.pop_front()
func float_text(p,t,c):
	if g.cur!=g.view:
		return
	floats.append({p=p,t=t,c=c,l=1.6})
	if floats.size()>14:
		floats.pop_front()
func stalk(cam,p,c):
	if cam.is_position_behind(p) or absf(p.y)<4.0:
		return
	var b=Vector3(p.x,0,p.z)
	if cam.is_position_behind(b):
		return
	var a=cam.unproject_position(p)
	var q=cam.unproject_position(b)
	draw_line(a,q,Color(c,.20),1.0,true)
	var e=cam.unproject_position(b+Vector3(2.2,0,0)).distance_to(q)
	draw_arc(q,clampf(e,2,9),0,TAU,16,Color(c,.25),1.0,true)
func ping(p,c):
	if g.cur!=g.view:
		return
	pings.append({p=p,c=c,l=1.0})
func menu(on):
	founder_ui=null
	if menu_n:
		menu_n.queue_free()
		menu_n=null
	if on:
		if g and g.started:
			g.speed=0.0
		menu_n=Control.new()
		add_child(menu_n)
		menu_n.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		var bd_=TextureRect.new()
		var gt=GradientTexture2D.new()
		var gd=Gradient.new()
		gd.set_color(0,Color(.02,.018,.02,.9))
		gd.set_color(1,Color(.02,.018,.02,0))
		gd.set_offset(0,.45)
		gt.gradient=gd
		bd_.texture=gt
		bd_.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		bd_.anchor_right=.52
		bd_.offset_right=0
		bd_.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		bd_.stretch_mode=TextureRect.STRETCH_SCALE
		bd_.mouse_filter=MOUSE_FILTER_IGNORE
		menu_n.add_child(bd_)
		var v=VBoxContainer.new()
		menu_n.add_child(v)
		v.position=Vector2(90,clampf(get_viewport_rect().size.y*.145,40,130))
		v.custom_minimum_size=Vector2(390,0)
		v.add_theme_constant_override("separation",9)
		var t=lab("TERRASHELL",ACC,76,true)
		t.autowrap_mode=TextServer.AUTOWRAP_OFF
		v.add_child(t)
		var s=lab("Miniature civilisations under glass, adrift in the dark. Start with one.",INK,21)
		s.custom_minimum_size.x=390
		v.add_child(s)
		var gap=Control.new()
		gap.custom_minimum_size.y=14
		v.add_child(gap)
		var L=[]
		if g and g.started:
			L.append(["Resume",func(): menu(false); g.speed=1.0; refresh()])
			L.append(["Save",func(): g.save(); toast("Saved.")])
		L.append(["New game",func(): founder_screen()])
		if FileAccess.file_exists(g.SAVE) if g else false:
			L.append(["Load last save",func(): menu(false); g.load_game(); refresh()])
		L.append(["Late-game sandbox, everything open",func(): g.shelve(); menu(false); g.late_game(); help_t=25.0; show_panel("")])
		L.append(["Settings",settings])
		L.append(["Quit",func(): g.save(); get_tree().quit()])
		for q in L:
			var b=btn(q[0],q[1])
			b.custom_minimum_size=Vector2(330,44)
			b.size_flags_horizontal=SIZE_SHRINK_BEGIN
			b.alignment=HORIZONTAL_ALIGNMENT_LEFT
			b.add_theme_font_size_override("font_size",21)
			v.add_child(b)
	refresh()
func epilogue():
	menu(true)
	for c in menu_n.get_children():
		if c is VBoxContainer:
			c.queue_free()
	var v=VBoxContainer.new()
	menu_n.add_child(v)
	v.position=Vector2(90,90)
	v.custom_minimum_size=Vector2(520,0)
	v.add_theme_constant_override("separation",9)
	var E=g.eco
	var S=g.stats_
	var nm=g.founder.get("name","The founder")
	v.add_child(lab(Econ.ENDS.get(E.ending,["The throne is yours",""])[0],ACC,52,true))
	if Econ.ENDS.has(E.ending):
		v.add_child(lab(Econ.ENDS[E.ending][1]+".",Color("8fc8e8"),19))
	v.add_child(lab("%s began with one bubble and a lamp. %d hours and %d minutes later there are %d bubbles across %d areas."%[nm,int(g.T)/3600,(int(g.T)/60)%60,g.total_bubbles(),E.won_n()],INK,20))
	for q in [["Ships destroyed",S.kills],["Ships lost",S.lost],["Signals searched",S.found],["Crews rescued",S.get("saved",0)],["Contracts filled",E.done_n],["Great works standing",Econ.WORKS.filter(func(w): return E.has(w.id)).size()],["Areas with every job done",range(14).filter(func(i): return g.jb.done(i)).size()],["Gatekeepers beaten",S.get("gates",0)],["Dominion fleets broken",g.rv.beaten]]:
		var h=HBoxContainer.new()
		v.add_child(h)
		var a=lab(q[0],DIM,18)
		a.custom_minimum_size.x=300
		h.add_child(a)
		h.add_child(lab(str(q[1]),INK,20,true))
	var vs=g.yd.best()
	if vs.size():
		v.add_child(lab("Most decorated: %s, with %d kills."%["the "+vs[0].nm.trim_prefix("The ") if vs[0].nm!="" else "a "+vs[0].title.to_lower(),vs[0].kl],Color("f2c46d"),18))
	v.add_child(lab("The network is still yours to run. There are gates nobody has opened, and there is always another job.",DIM,17))
	var b=btn("Carry on",func(): menu(false); g.speed=1.0; refresh())
	b.custom_minimum_size=Vector2(180,44)
	b.size_flags_horizontal=SIZE_SHRINK_BEGIN
	v.add_child(b)
func settings():
	if menu_n:
		menu_n.queue_free()
	menu_n=Control.new()
	add_child(menu_n)
	menu_n.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bd_=TextureRect.new()
	var gt=GradientTexture2D.new()
	var gd=Gradient.new()
	gd.set_color(0,Color(.02,.018,.02,.9))
	gd.set_color(1,Color(.02,.018,.02,0))
	gd.set_offset(0,.45)
	gt.gradient=gd
	bd_.texture=gt
	bd_.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bd_.anchor_right=.52
	bd_.offset_right=0
	bd_.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	bd_.stretch_mode=TextureRect.STRETCH_SCALE
	bd_.mouse_filter=MOUSE_FILTER_IGNORE
	menu_n.add_child(bd_)
	var v=VBoxContainer.new()
	menu_n.add_child(v)
	v.position=Vector2(90,clampf(get_viewport_rect().size.y*.145,40,130))
	v.custom_minimum_size=Vector2(430,0)
	v.add_theme_constant_override("separation",12)
	var O=g.op
	var t=lab("Settings",ACC,52,true)
	v.add_child(t)
	for q in [["Music","music",0.0,1.0],["Sounds","sfx",0.0,1.0],["Camera shake","shake",0.0,1.5],["Mouse in flight","mouse",.3,2.5]]:
		var h=HBoxContainer.new()
		v.add_child(h)
		var l=lab(q[0],INK,20)
		l.custom_minimum_size.x=150
		h.add_child(l)
		var s=HSlider.new()
		s.min_value=q[2]
		s.max_value=q[3]
		s.step=.05
		s.value=O.v[q[1]]
		s.custom_minimum_size=Vector2(250,28)
		s.focus_mode=FOCUS_NONE
		s.value_changed.connect(func(x): O.put(q[1],x))
		s.drag_ended.connect(func(_c): g.play("order"))
		h.add_child(s)
	for q in [["Graphics",["Fast","Balanced","High"],g.quality,func(i): set_quality(i); O.put("quality",i)],["Text size",["Small","Normal","Large","Huge"],[.85,1.0,1.2,1.4].find(O.v.ui),func(i): O.put("ui",[.85,1.0,1.2,1.4][i])],["Up and down",["Normal","Flipped"],1 if O.v.flip else 0,func(i): O.put("flip",i==1)],["Window",["Window","Fullscreen"],1 if get_window().mode==Window.MODE_FULLSCREEN else 0,func(i): O.put("full",i==1); if i==0: get_window().mode=Window.MODE_WINDOWED]]:
		var h=HBoxContainer.new()
		v.add_child(h)
		var l=lab(q[0],INK,20)
		l.custom_minimum_size.x=150
		h.add_child(l)
		for i in q[1].size():
			h.add_child(btn(q[1][i],func(): q[3].call(i); settings(),i==q[2]))
	v.add_child(lab("Left click select, right click order, right drag to turn, wheel to zoom towards the cursor.\nSpace goes to the last trouble. F flies a ship. R looks closer. G takes every warship. Ctrl and a number sets a group. P pauses. F5 saves.\nFlying: the mouse looks and she follows. W and S throttle, A and D slide, Space and C up and down, Shift boosts.\nLeft mouse fires, right mouse looks closer, E uses her special, Q or a double tap of A or D dodges, Z drifts,\nT next target, G autopilot, V changes the view, R looks at or strips what is near, F leaves.",DIM,17))
	var b=btn("Back",func(): menu(true))
	b.custom_minimum_size=Vector2(160,42)
	b.size_flags_horizontal=SIZE_SHRINK_BEGIN
	v.add_child(b)
func set_quality(q):
	g.quality=q
	City.bias=[.55,1.0,1.35][q]
	var vp=get_viewport()
	vp.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_4X,Viewport.MSAA_8X][q]
	vp.scaling_3d_scale=[.8,1.0,1.0][q]
var opt_done=false
func _process(dt):
	if not opt_done and g and g.op:
		opt_done=true
		if g.op.v.quality>=0:
			set_quality(int(g.op.v.quality))
	for t in toasts:
		t.l-=dt
	for q in floats:
		q.l-=dt
	floats=floats.filter(func(q): return q.l>0)
	toasts=toasts.filter(func(t): return t.l>0)
	for p in pings:
		p.l-=dt*1.4
	pings=pings.filter(func(p): return p.l>0)
	if g.started and g.speed>0:
		help_t-=dt
	ring=max(0.0,ring-dt)
	if g.started and tabs.missions.visible and panel!="missions":
		tabs.missions.modulate=Color.WHITE.lerp(Color(1.7,1.35,.8),.5+.5*sin(ring*6.0)) if ring>0 else Color.WHITE
	tick-=dt
	if tick<=0 and g.started:
		tick=.25
		if g.ev!=null and g.ev.done=="" and card_ev.visible and Engine.get_process_frames()%40==0:
			show_event()
		for k in top:
			var r=g.rate.get(k,0.0)
			top[k].text=("%s  %s%s" if fitx>=100 else "%s %s%s")%[short(g.res[k]),"+" if r>=0 else "",("%.1f"%r if absf(r)<100 and fitx>=80 else "%d"%r)]
			top[k].tooltip_text="%d, %+.2f a second"%[g.res[k],r]
			top[k].add_theme_color_override("font_color",INK if r>-.005 else Color("ffb08a"))
		if side.visible and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			side_refresh()
		var n=g.sel.size()
		selbox.visible=n>0 and g.pilot==null and menu_n==null and not g.bay.on
		if n>0:
			var by={}
			var hp=0.0
			var mh=0.0
			for s in g.sel:
				by[s.title]=by.get(s.title,0)+1
				hp+=s.hp+s.sh
				mh+=s.maxhp+s.maxsh
			var a=[]
			for k in by:
				a.append(("%d x "%by[k] if by[k]>1 else "")+k)
			if n==1 and g.sel[0].nm!="":
				a=["The %s[/b], %s[b]"%[g.sel[0].nm.trim_prefix("The "),g.sel[0].title.to_lower()]]
			if n==1 and g.sel[0].rk>0:
				a[0]+=", %s, %d kills"%[Yard.RANK[g.sel[0].rk].to_lower(),g.sel[0].kl]
			sellab.text="[b]%s[/b]   strength %d%%   %s"%[", ".join(a),100*hp/max(1,mh),{"idle":"mining" if g.sel[0].cls=="miner" else "holding","move":"moving","attack":"attacking","guard":"guarding","survey":"exploring","repair":"in dock" if g.sel[0].docked else "heading for repairs"}.get(g.sel[0].order,"")]
		hint.text=("W S throttle   A D slide   Shift boost   Q dodge   E special   T target   G autopilot   V view   F leave" if g.pilot else "Click a marked world to see it   wheel zoom   right drag orbit   Page Up and Page Down change level   H home" if g.cd>9500 else "Left click select   right click order   right drag turn   wheel zoom   WASD move   F fly   J missions   G warships   Space trouble" if help_t>0 else "") if menu_n==null and not g.bay.on else ""
	var vr=get_viewport_rect().size
	if size!=vr:
		position=Vector2.ZERO
		size=vr
	if fitw!=vr.x:
		fitw=vr.x
		fitx=(vr.x-470.0-ladder.size.x)/top.size()
		var se=clampf(fitx*.2,4,22)
		topbar.get_child(0).add_theme_constant_override("separation",int(se))
		for k in top:
			top[k].custom_minimum_size.x=clampf(fitx-se,40,78)
			top[k].add_theme_font_size_override("font_size",17 if fitx>=80 else 14)
			top[k].get_parent().get_child(0).clip_text=fitx<80
			top[k].get_parent().get_child(0).add_theme_font_size_override("font_size",14 if fitx>=80 else 12)
	tun.visible=not g.warp.is_empty()
	if tun.visible:
		tun.position=Vector2.ZERO
		tun.size=vr
		tun.material.set_shader_parameter("t",g.warp.t)
		var tc=Color(Data.DCOL[Data.AREAS[g.warp.to].t])
		tun.material.set_shader_parameter("col",Vector3(tc.r*tc.r,tc.g*tc.g,tc.b*tc.b)*1.1+Vector3(.03,.05,.10))
		move_child(tun,-1)
	side.get_child(0).get_node("S").custom_minimum_size.y=clampf(vr.y-250.0,360.0,900.0)
	bigt.l-=dt
	if spd_b!=null:
		spd_b.text="%dx"%int(g.speed) if g.speed>0 else "1x"
	if card_ev.visible:
		card_ev.position=Vector2(vr.x-card_ev.size.x-146,vr.y-card_ev.size.y-64)
	if g.started:
		var ti=g.cosmos.tier(g.cd_g)
		for i in 6:
			lad[i].disabled=i>g.unlocked
			lad[i].text=LADN[i] if i<=g.unlocked+1 else "?"
			lad[i].visible=i<=g.unlocked+1
			lad[i].modulate=Color(1.45,1.15,.75) if i==ti else Color.WHITE
	queue_redraw()
var rf=0.0
func side_refresh():
	rf+=.25
	if rf<1.0 or panel=="journal":
		return
	rf=0
	var s=side.get_child(0).get_node("S")
	var y=s.scroll_vertical
	refresh()
	await get_tree().process_frame
	s.scroll_vertical=y
func face(k,nm,h):
	var t=People.portrait(k)
	if t and t.get_height()*1.35<h:
		# a small picture stays small. blowing it up is what ruins a face
		var p=PanelContainer.new()
		p.add_theme_stylebox_override("panel",sb(Color(.055,.048,.046),Color(ACC,.35),3,6))
		p.custom_minimum_size=Vector2(h*.82,h)
		p.size_flags_vertical=SIZE_SHRINK_BEGIN
		var m=TextureRect.new()
		m.texture=t
		m.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		m.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		m.custom_minimum_size=t.get_size()*1.35
		m.size_flags_horizontal=SIZE_SHRINK_CENTER
		m.size_flags_vertical=SIZE_SHRINK_CENTER
		p.add_child(m)
		return p
	if t:
		var r=TextureRect.new()
		r.texture=t
		r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		r.custom_minimum_size=Vector2(h*.82,h)
		r.size_flags_vertical=SIZE_SHRINK_BEGIN
		r.clip_contents=true
		return r
	return crest(k,nm,h)
const CREST={vey="star",mara="gear",voss="star",nyra="key",orin="atom"}
func crest(k,nm,h):
	# a badge of office for anyone whose portrait has not been painted yet
	var c=Control.new()
	c.custom_minimum_size=Vector2(h*.82,h)
	c.size_flags_vertical=SIZE_SHRINK_BEGIN
	c.mouse_filter=MOUSE_FILTER_IGNORE
	var sd=absi(hash(nm))
	var hue=float(sd%100)/100.0 if k!="vey" else .995
	var sy=CREST.get(k,["lamp","leaf","drop","bolt","hammer","gear","key","star"][(sd/100)%8])
	var div=(sd/800)%3
	c.draw.connect(func(): draw_crest(c,h,hue,div,sy))
	return c
func draw_crest(c,h,hue,div,sy):
	var W=h*.82
	var m=Vector2(W/2,h*.47)
	var a=Color.from_hsv(hue,.5,.30)
	var b=Color.from_hsv(fmod(hue+.06,1.0),.45,.19)
	var gold=Color("e3b063")
	var r=h*.17
	c.draw_rect(Rect2(0,0,W,h),Color(.055,.048,.046))
	c.draw_rect(Rect2(1,1,W-2,h-2),Color(gold,.35),false,2.0)
	var sh=PackedVector2Array()
	for q in [[-.36,-.36],[.36,-.36],[.36,.05],[.30,.22],[.17,.36],[0,.45],[-.17,.36],[-.30,.22],[-.36,.05]]:
		sh.append(m+Vector2(q[0]*W,q[1]*h*.86))
	c.draw_colored_polygon(sh,a)
	var dv=[[[0,-.36],[.36,-.36],[.36,.05],[.30,.22],[.17,.36],[0,.45]],[[-.36,-.36],[.36,-.36],[-.36,.12]],[[-.36,.05],[.36,.05],[.30,.22],[.17,.36],[0,.45],[-.17,.36],[-.30,.22]]][div]
	var dp=PackedVector2Array()
	for q in dv:
		dp.append(m+Vector2(q[0]*W,q[1]*h*.86))
	c.draw_colored_polygon(dp,b)
	sh.append(sh[0])
	c.draw_polyline(sh,gold,max(1.5,h*.022),true)
	var o=m+Vector2(0,-h*.03)
	var w=max(1.5,h*.028)
	if sy=="gear":
		for i in 8:
			var v=Vector2.from_angle(i*TAU/8)
			c.draw_line(o+v*r*.75,o+v*r*1.25,gold,w*2.0,true)
		c.draw_arc(o,r*.75,0,TAU,32,gold,w*1.6,true)
		c.draw_circle(o,r*.22,gold)
	if sy=="star":
		var t5=PackedVector2Array()
		for i in 10:
			t5.append(o+Vector2.from_angle(-PI/2+i*TAU/10)*r*(1.25 if i%2==0 else .52))
		c.draw_colored_polygon(t5,gold)
	if sy=="key":
		c.draw_arc(o+Vector2(0,-r*.6),r*.5,0,TAU,28,gold,w*1.4,true)
		c.draw_line(o+Vector2(0,-r*.1),o+Vector2(0,r*1.3),gold,w*1.4,true)
		c.draw_line(o+Vector2(0,r*.75),o+Vector2(r*.5,r*.75),gold,w*1.4,true)
		c.draw_line(o+Vector2(0,r*1.2),o+Vector2(r*.6,r*1.2),gold,w*1.4,true)
	if sy=="atom":
		for i in 3:
			var e=PackedVector2Array()
			for q in 33:
				e.append(o+Vector2(cos(q*TAU/32)*r*1.3,sin(q*TAU/32)*r*.46).rotated(i*PI/3))
			c.draw_polyline(e,gold,w*.9,true)
		c.draw_circle(o,r*.2,gold)
	if sy=="lamp":
		c.draw_circle(o,r*.62,gold)
		for i in 8:
			var v=Vector2.from_angle(i*TAU/8+.39)
			c.draw_line(o+v*r*.85,o+v*r*1.3,gold,w,true)
	if sy=="leaf":
		var e=PackedVector2Array()
		for q in 13:
			e.append(o+Vector2(sin(q*PI/12)*r*.75,lerpf(-r*1.2,r*.9,q/12.0)))
		for q in 11:
			e.append(o+Vector2(-sin((11-q)*PI/12)*r*.75,lerpf(-r*1.2,r*.9,(11-q)/12.0)))
		c.draw_colored_polygon(e,gold)
		c.draw_line(o+Vector2(0,-r*.7),o+Vector2(0,r*1.35),a,w*.9,true)
	if sy=="drop":
		var e=PackedVector2Array([o+Vector2(0,-r*1.3)])
		for q in 17:
			e.append(o+Vector2(0,r*.35)+Vector2.from_angle(-PI*.18+q*PI*1.36/16)*r*.78)
		c.draw_colored_polygon(e,gold)
	if sy=="bolt":
		for t6 in [[[.3,-1.3],[-.65,.2],[.05,.2]],[[-.3,1.3],[.65,-.2],[-.05,-.2]]]:
			c.draw_colored_polygon(PackedVector2Array(t6.map(func(q): return o+Vector2(q[0],q[1])*r)),gold)
	if sy=="hammer":
		c.draw_line(o+Vector2(0,-r*.5),o+Vector2(0,r*1.3),gold,w*1.5,true)
		c.draw_rect(Rect2(o+Vector2(-r*.85,-r*1.1),Vector2(r*1.7,r*.75)),gold)
func person_row(k,nm,a,b,bt="",f=Callable(),dis=false):
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",sb(Color(.085,.076,.072,.95),Color(.22,.18,.15),3,9))
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",11)
	p.add_child(h)
	h.add_child(face(k,nm,92))
	var v=VBoxContainer.new()
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",1)
	h.add_child(v)
	v.add_child(lab(nm,INK,20,true))
	v.add_child(lab(a,DIM,16))
	v.add_child(lab(b,Color("8fc8e8"),16))
	if bt!="":
		v.add_child(btn(bt,f,dis))
	body.add_child(p)
func wl(t,c=INK,sz=18,bold=false):
	var l=lab(t,c,sz,bold)
	l.custom_minimum_size.x=390
	var f=FB if bold else F
	l.custom_minimum_size.y=f.get_multiline_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,388,sz).y+4
	return l
func show_event():
	for c in card_ev.get_children():
		card_ev.remove_child(c)
		c.queue_free()
	if g.ev==null:
		card_ev.hide()
		return
	var e=g.ev.e
	var c=g.ev.c
	var m=HBoxContainer.new()
	m.add_theme_constant_override("separation",14)
	card_ev.add_child(m)
	var gv=e.get("who","")=="gov"
	var nm=c.gov.n if gv else "Unknown caller"
	if e.get("id","")=="rep":
		nm="Survey team"
	if e.get("who","")=="vey":
		nm=Rival.WHO
	if e.has("face"):
		nm=Data.CREW[e.face].name
		m.add_child(face(e.face,nm,170))
	elif e.get("id","")!="rep":
		m.add_child(face(g.ev.crew,Data.CREW[g.ev.crew].name,170) if g.ev.has("crew") else face("g%d"%(abs(hash(nm))%10) if gv else "vey" if e.get("who","")=="vey" else "stranger",nm if gv else "?",150))
	var v=VBoxContainer.new()
	v.custom_minimum_size.x=390
	v.add_theme_constant_override("separation",7)
	m.add_child(v)
	v.add_child(wl(g.fill(e.h,c),ACC,24,true))
	v.add_child(wl("%s, %s"%[nm,c.title] if gv else c.title,DIM,16))
	if g.ev.done!="":
		v.add_child(wl(g.ev.done,INK,18))
		if g.ev.g!="":
			v.add_child(wl(g.ev.g,Color("8fc8e8"),17))
		v.add_child(btn("Close",g.close_event))
	else:
		v.add_child(wl(g.fill(e.t,c),INK,18))
		for i in e.o.size():
			var o=e.o[i]
			if o.has("crew") and not g.crew.has(o.crew):
				continue
			var t=o.l
			if o.has("c"):
				t+="  (%s)"%costs(o.c)
			if o.has("p"):
				t+="  risky"
			var b=btn(t,func(): g.choose(i),o.has("c") and not g.can(o.c))
			b.alignment=HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.x=390
			b.clip_text=false
			if o.has("crew"):
				b.add_theme_stylebox_override("normal",sb(Color(.26,.18,.08,.98),ACC,3,8))
				b.add_theme_color_override("font_color",Color("ffdca0"))
			v.add_child(b)
		if g.ev.has("id"):
			v.add_child(btn("Decide later",func(): g.ev=null; g.bd.open_id=-1; show_event()))
	card_ev.visible=g.pilot==null and menu_n==null
	card_ev.size=Vector2.ZERO
	card_ev.reset_size.call_deferred()
func node_at(i):
	var a=Data.AREAS[i]
	return Vector2(40+a.x/3.0*278,318-(a.t-1)*57)
func draw_paths(c):
	var RV=g.rv
	var seen_=RV.stage>=2
	for i in Data.AREAS.size():
		for k in Data.AREAS[i].to:
			var on=g.gt.opened(i,k)
			var rd_=seen_ and on and (RV.held.has(i) or RV.held.has(k))
			c.draw_line(node_at(i),node_at(k),Color(1,.36,.26,.8) if rd_ else Color(ACC,.8) if on else Color(.4,.36,.32,.5),2.4 if on else 1.3,true)
			if not on:
				c.draw_circle((node_at(i)+node_at(k))/2,2.6,Color(.72,.62,1,.8) if not (RV.going!=null and seen_ and Gates.key(RV.going.a,RV.going.b)==Gates.key(i,k)) else Color(1,.4,.3,.5+.5*sin(g.T*4.0)))
	for i in Data.AREAS.size():
		var a=Data.AREAS[i]
		var p=node_at(i)
		var st=g.areas[i]
		var dc=Color(Data.DCOL[a.t])
		var op=g.wd.has(i)
		if i==sel_area:
			c.draw_arc(p,19,0,TAU,32,Color.WHITE,1.6,true)
		c.draw_circle(p,13,Color(.05,.045,.045))
		var his=seen_ and RV.held.has(i)
		if his:
			dc=Color("ff5a45")
		c.draw_circle(p,11,Color("f0d09a") if st.won else dc if his else Color(dc,.42) if op else Color(dc,.10))
		c.draw_arc(p,12.5,0,TAU,32,Color(dc,1.0 if op else .4),2,true)
		if st.won:
			c.draw_polyline(PackedVector2Array([p+Vector2(-5,0),p+Vector2(-1,4),p+Vector2(6,-5)]),Color(.06,.05,.04),2.4,true)
		if i==g.view:
			c.draw_circle(p,4.5,Color.WHITE)
		if int(st.get("foe",0))>0:
			c.draw_arc(p,16,0,TAU,24,Color(1,.4,.3,.5+.5*sin(g.T*5.0)),2.2,true)
		elif st.won and not g.wd.supplied(i):
			c.draw_arc(p,16,0,TAU,24,Color(1,.7,.4,.8),1.6,true)
		var n=a.name.trim_prefix("The ")
		var w=F.get_string_size(n,0,-1,13).x
		c.draw_string(F,Vector2(clampf(p.x-w/2,0,360-w),p.y+27),n,0,-1,13,Color(INK,1.0 if op else .5))
func p_paths():
	ptitle.text="Empire"
	if sel_area<0:
		sel_area=g.cur
	var c=Control.new()
	c.custom_minimum_size=Vector2(360,352)
	c.draw.connect(func(): draw_paths(c))
	c.gui_input.connect(func(e): path_click(e))
	body.add_child(c)
	if g.rv.line()!="":
		body.add_child(lab(g.rv.line(),Color("ff9a7a"),17))
	var a=Data.AREAS[sel_area]
	var st=g.areas[sel_area]
	body.add_child(lab(a.name,INK,24,true))
	body.add_child(lab("Yours" if st.won else "Held by the Dominion" if g.rv.held.has(sel_area) and g.rv.stage>=3 else "Nobody's yet",Color("f0d09a") if st.won else Color("ff7a5c") if g.rv.held.has(sel_area) and g.rv.stage>=3 else DIM,18))
	body.add_child(lab(a.rule,DIM,17))
	body.add_child(lab("Raiders here: %s."%a.foe,DIM,16))
	if g.rv.posts.has(sel_area):
		body.add_child(lab("The Dominion has an outpost here.",Color("ff7a5c"),17))
	var live_=g.wd.has(sel_area)
	var i=sel_area
	if live_:
		if st.n>0:
			var rt=st.get("rate",{})
			var bits=[]
			for k in rt:
				if absf(rt[k])>.05:
					bits.append("%+.1f %s"%[rt[k],Data.RNAME[k].to_lower()])
			body.add_child(lab("%d bubble%s, all of them working."%[st.n,"" if st.n==1 else "s"],Color("8fc8e8"),17))
			if bits.size():
				body.add_child(lab(", ".join(bits)+" a second",DIM,16))
			if i!=0:
				body.add_child(lab("Supplies are getting through." if g.wd.supplied(i) else "Cut off. It runs at half pace until a convoy arrives.",Color("8fd07a") if g.wd.supplied(i) else Color("ff7a5c"),16))
			great_work(i) if i!=0 else null
		if int(st.get("foe",0))>0:
			body.add_child(lab("%d enemy ships are attacking it now."%st.foe,Color("ff7a5c"),17))
		if i==g.view:
			body.add_child(lab("You're looking at it.",ACC,16))
		else:
			body.add_child(btn("Go there",func(): g.wd.go_look(i)))
		if st.n==0:
			found_card(i)
		if i!=g.view or g.sel.any(func(s): return is_instance_valid(s) and s.ar!=i):
			var al_=g.all_ships().filter(func(s): return not s.cls in Data.CIV and s.drone==null and s.ar!=i)
			var se_=g.sel.filter(func(s): return is_instance_valid(s) and s.ar!=i)
			if se_.size()>0:
				body.add_child(btn("Send the %d selected here"%se_.size(),func(): g.wd.send(se_,i,null); refresh()))
			if al_.size()>0:
				body.add_child(btn("Send every warship here (%d, strength %d)"%[al_.size(),str_of(al_)],func(): g.wd.send(al_,i,null); refresh()))
		return
	# still behind a gate: who holds it, and from where you can reach it
	var from=[]
	for e in Gates.edges():
		if i in e:
			var o=e[1] if e[0]==i else e[0]
			if g.wd.has(o):
				from.append(o)
	if from.is_empty():
		body.add_child(lab("You can't reach it yet. Open the places before it first.",DIM,17))
		return
	for o in from:
		var kd=g.gt.holder(o,i)
		var I=Gates.INFO[kd]
		head("From %s: %s"%[Data.AREAS[o].name,I[0]])
		body.add_child(lab(I[1],INK,17))
		body.add_child(lab(I[2],Color("b9a8ff"),17))
		body.add_child(lab("Good against it: "+I[3].left(1).to_lower()+I[3].substr(1),Color("8fc8e8"),16))
		var nd=g.gt.rec(o,i)
		var fl_=g.all_ships().filter(func(s): return s.ar==o and not s.cls in Data.CIV and s.drone==null)
		var me=str_of(fl_)
		body.add_child(lab("Strength about %d. Your fleet there is %d."%[nd,me],Color("8fd07a") if me>=nd else Color("ffb08a"),17))
		if o==g.view:
			var bo=g.gt.for_gate(i)
			if bo!=null:
				body.add_child(btn("Go and wake it" if bo.kind!="rib" else "Wake it, and be ready at home",func(): g.gt.challenge(i); refresh(),bo.on))
				body.add_child(btn("Look at it",func(): g.follow=null; g.ct_g=bo.c; g.cd_g=85.0))
		else:
			body.add_child(btn("Go to %s"%Data.AREAS[o].name,func(): g.wd.go_look(o)))
	body.add_child(lab("Beat it and this part of the map is yours to settle.",DIM,16))
func str_of(l):
	return int(strength(l))
func fleet_text(L):
	var o=[]
	var n=["fighters","corvettes","frigates","cruisers","flagships"]
	for i in 5:
		if L[i]>0:
			o.append("%d %s"%[L[i],n[i] if L[i]>1 else n[i].trim_suffix("s")])
	return ", ".join(o)
func path_click(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for i in Data.AREAS.size():
			if node_at(i).distance_to(e.position)<24:
				sel_area=i
				g.play("click")
				refresh()
var sel_x=""
func tier_now():
	return clampi(g.cosmos.tier(g.cd_g),2,5) if g.cd_g>9500 else 2
func p_uni(i):
	var R=g.rc
	body.add_child(lab(R.uname(i),INK,22,true))
	if i==0:
		body.add_child(lab("Your home galaxy and %d more."%R.held.size(),ACC,16))
	else:
		body.add_child(lab(R.law(i),DIM,16))
		if R.uheld.has(i):
			body.add_child(lab("Yours: %d galaxies, settled by their governors."%R.uheld[i].n,ACC,16))
		else:
			var why=R.why_not_rift(i)
			if why=="":
				card("Send a rift ship","Opens a way into this universe. Its governors settle it galaxy by galaxy, paying from your stores.",costs(R.rift_cost()),"Launch",func(): g.rift_to(i))
			else:
				body.add_child(lab(why,DIM,15))
	var inc=R.income_mul()
	var it=[]
	for q in inc:
		it.append("%+.0f %s"%[inc[q]*60.0,Data.RNAME.get(q,q).to_lower()])
	if R.uheld.size()>0:
		body.add_child(lab("All your far universes, each minute: "+", ".join(it)+".",ACC,15))
	body.add_child(btn("Back",func(): sel_x=""; g.sel_uni=-1; refresh()))
func p_gal(i):
	var R=g.rc
	body.add_child(lab(R.name(i),INK,22,true))
	body.add_child(lab("A %s galaxy."%R.kind(i),DIM,16))
	if i==0:
		var S_=g.cosmos.stars
		body.add_child(lab("Yours: %d stars in %d sector%s."%[S_.own.size(),S_.caps.size(),"" if S_.caps.size()==1 else "s"],ACC,16))
	elif R.held.has(i):
		var q=R.held[i]
		body.add_child(lab("Yours: %d stars, settled by its governor."%q.n,ACC,16))
		var fr=row([])
		for f in Reach.FOCUS:
			var b_=btn(Reach.FOCUS[f][0],func(): q.f=f; refresh())
			b_.modulate=Color(1.35,1.1,.8) if q.f==f else Color.WHITE
			fr.add_child(b_)
		body.add_child(lab(Reach.FOCUS[q.f][1],DIM,15))
	else:
		var why=R.why_not_ark(i)
		if why=="":
			card("Send an ark","Settles a foothold here. Its governor takes it from there, star by star, paying from your stores. %d away."%roundi(R.gal[R.from_for(i)].distance_to(R.gal[i])),costs(R.ark_cost()),"Launch",func(): g.ark_to(i))
		else:
			body.add_child(lab(why,DIM,15))
	var inc=R.income()
	var it=[]
	for q in inc:
		it.append("%+.0f %s"%[inc[q]*60.0,Data.RNAME.get(q,q).to_lower()])
	if R.held.size()>0:
		body.add_child(lab("All your far galaxies, each minute: "+", ".join(it)+".",ACC,15))
	body.add_child(btn("Back",func(): sel_x=""; g.sel_gal=-1; refresh()))
func p_star(i):
	var S_=g.cosmos.stars
	var k=Stars.KINDS[S_.K[i]]
	var rc=Stars.REACH[S_.reach(i)]
	var sys=S_.system(i)
	if S_.seen[i]==0:
		body.add_child(lab("An unknown star",INK,22,true))
		body.add_child(lab("Too far to make out. Jump the Wayfarer closer and it will show what's here.",DIM,16))
		body.add_child(lab(S_.why_not(i),DIM,15))
		body.add_child(btn("Back",func(): sel_x=""; g.sel_star=-1; g.cosmos.mark_star(-1); refresh()))
		return
	body.add_child(lab(S_.name(i),INK,22,true))
	body.add_child(lab("%s in %s, %s."%[k[0],rc[0],rc[1]],DIM,16))
	var rg=S_.ring(i)
	body.add_child(lab("Home" if i==S_.home else "%d ring%s out from home"%[rg,"" if rg==1 else "s"] if rg>0 else "Close to home",ACC,16))
	head("%d bodies"%sys.size())
	for b in sys:
		body.add_child(lab("%s  —  %s, %s %s"%[b.name,b.kind.to_lower(),b.rich,Data.RNAME.get(b.res,b.res).to_lower()],INK,16))
	if i==S_.at and S_.trip==null:
		body.add_child(lab("The Wayfarer is here.",Color(.55,1,.8),16))
	if S_.own.has(i):
		var lk=S_.linked().has(i)
		body.add_child(lab(("Yours. " if i!=S_.home else "Home. ")+("" if lk else "Cut off: it is too far from your other stars to send anything home."),Color(1,.7,.35) if lk else Color(1,.4,.35),16))
		if i!=S_.home:
			var fr=row([])
			for f in Stars.FOCUS:
				var b_=btn(Stars.FOCUS[f][0],func(): S_.own[i].f=f; refresh())
				b_.modulate=Color(1.35,1.1,.8) if S_.own[i].f==f else Color.WHITE
				fr.add_child(b_)
			body.add_child(lab(Stars.FOCUS[S_.own[i].f][1],DIM,15))
		# sectors: a capital and its governor look after the stars round it
		var sc=S_.sector_of(i)
		if S_.caps.has(i):
			var M=S_.members(i)
			body.add_child(lab("Sector capital: %d star%s in its sector."%[M.size(),"" if M.size()==1 else "s"],Color(1,.85,.55),16))
			var on=S_.caps[i].auto
			card("Governor","Raises outposts on the richest stars in reach, one at a time, whenever you can pay. Stops when you can't.","","Stop" if on else "Let them",func(): S_.caps[i].auto=not S_.caps[i].auto; refresh(),false,"Working" if on else "Waiting for your word")
		else:
			body.add_child(lab("In the sector of %s."%S_.name(sc),DIM,15))
			var wc=S_.why_not_cap(i)
			if wc=="":
				card("Make it a sector capital","A governor here runs the stars round it and raises new outposts on their own. You can manage 3 more outposts at full strength.",costs(S_.cap_cost()),"Appoint",func(): g.star_capital(i))
	elif S_.raising!=null and S_.raising.i==i:
		body.add_child(lab("Outpost going up: %d seconds."%ceili(S_.raising.left),ACC,16))
	elif i==S_.at and S_.trip==null:
		var wn=S_.why_not_settle()
		var ab=S_.own.size()-1>=S_.admin(g.total_bubbles())
		if wn=="":
			card("Raise an outpost","Claims the space round it and works its bodies. It sends goods home while it's within %d of another of your stars.%s"%[roundi(Stars.SUPPLY)," You already run as many outposts as you can manage, so this one gives half." if ab else ""],costs(S_.outpost_cost()),"Raise",func(): g.star_settle())
		else:
			body.add_child(lab(wn,DIM,15))
	var why=S_.why_not(i)
	if why=="":
		card("Jump here","%d away. The drive reaches %d."%[roundi(S_.dist(S_.at,i)),roundi(S_.range_)],costs({energy=S_.cost(i)}),"Jump",func(): g.star_jump(i))
	elif i!=S_.at:
		body.add_child(lab(why,DIM,15))
	var bb=btn("Back",func(): sel_x=""; g.sel_star=-1; g.cosmos.mark_star(-1); refresh())
	body.add_child(bb)
func p_site():
	var t=tier_now()
	var R=g.rl
	var far_=g.cd_g>9500
	var tb=row([])
	for i in range(2,mini(5,g.unlocked)+1):
		tb.add_child(tab(["","","System","Galaxy","Universe","Multiverse"][i],func(): g.sel_site=null; sel_x=""; g.cinematic=2.5; g.follow=null; g.cd_g=Cosmos.VIEW[i]; refresh(),far_ and i==t))
	ptitle.text=Cosmos.NAMES[t]
	if not far_:
		body.add_child(lab("Everything past your bubbles. Choose a level and go and look at it.",DIM,17))
		summary(2)
		return
	var s=g.sel_site
	if t==2 and sel_x=="comet" and R.comet!=null:
		card("The comet","It leaves the system in %s. There's enough ice in the tail for a city."%mmss(R.comet.T-R.comet.t),costs({energy=int(60*Data.PAY[2])}),"Catch it" if not R.comet.got else "Caught",func(): R.catch_(),R.comet.got or not g.can({energy=int(60*Data.PAY[2])}))
		return
	if s!=null and s.tier==t:
		return p_node(s)
	if t==3 and sel_x=="star" and g.sel_star>=0:
		return p_star(g.sel_star)
	if t==4 and sel_x=="gal" and g.sel_gal>=0:
		return p_gal(g.sel_gal)
	if t==5 and sel_x=="uni" and g.sel_uni>=0:
		return p_uni(g.sel_uni)
	summary(t)
	match t:
		2:
			p_sun()
			p_belt()
			if R.comet!=null:
				card("A comet","It leaves in %s."%mmss(R.comet.T-R.comet.t),"","Look",func(): sel_x="comet"; refresh())
			head("Planets")
			for n in R.nodes(2):
				card(n.name,R.line(n),"","Open",func(): g.sel_site=n; refresh(),false,"%d seconds"%n.left if n.left>0 else "")
		3:
			var S_=g.cosmos.stars
			if S_!=null:
				head("The Wayfarer's drive")
				body.add_child(lab(("Jumping to %s, %d seconds left."%[S_.name(int(S_.trip.b)),ceili(S_.trip.T-S_.trip.t)]) if S_.trip!=null else "At %s. It can jump %d. %d of %d stars seen, %d visited."%[S_.name(S_.at),roundi(S_.range_),S_.seen_n(),S_.P.size(),S_.been.size()],INK,16))
				body.add_child(lab("Click any star to see it. The green ring is how far one jump reaches.",DIM,15))
				for c in S_.caps:
					body.add_child(lab("%s sector: %d stars%s"%[S_.name(c),S_.members(c).size(),", governor raising one" if S_.building.any(func(q): return q.cap==c) else ", governor working" if S_.caps[c].auto else ""],Color(1,.85,.55),15))
				var inc=S_.income(g.total_bubbles())
				var it=[]
				for q in inc:
					it.append("%+.1f %s"%[inc[q]*60.0,Data.RNAME.get(q,q).to_lower()])
				body.add_child(lab("Outposts: %d (you can manage %d). %s"%[S_.own.size()-1,S_.admin(g.total_bubbles()),("Each minute: "+", ".join(it)+".") if it.size()>0 else "Raise one where the Wayfarer stops."],ACC,16))
				body.add_child(btn("Show the Wayfarer",func(): g.sel_star=S_.at; sel_x="star"; g.cosmos.mark_star(S_.at); g.follow=null; g.ct_g=g.cosmos.world(2,S_.P[S_.at]); refresh()))
			if R.siege!=null:
				p_siege()
			head("Who holds what")
			for w in [0,1,2,3]:
				body.add_child(lab("%s: %d stars"%[Realm.WHO[w],R.nodes(3).filter(func(x): return x.o==w and not x.has("area")).size()],Realm.WCOL[w],17))
			body.add_child(lab("You can only claim a star that's one lane from one of yours. Borders move by themselves, so fortify the ones facing the Dominion.",DIM,16))
			head("Within reach")
			var c=R.nodes(3).filter(func(x): return x.o!=0 and not x.has("area") and R.link(3,x.i).any(func(o): return R.mine(3,o)))
			for n in c.slice(0,8):
				card(n.name,R.line(n)+". "+Realm.STAR[R.star(n)][1],"","Open",func(): g.sel_site=n; refresh(),false,g.gr.fx_text(Realm.STAR[R.star(n)][2]))
		4:
			body.add_child(lab("Send arks, light beacons, then build bridges. A galaxy joined to home by bridges is worth twice as much.",DIM,16))
			if R.br_t!=null:
				body.add_child(lab("A bridge is being spun. %s left."%mmss(R.br_t.left),Color("c79bff"),17))
			head("Bridges: %d"%R.joins())
			for m in Realm.MILE:
				card(m[1],m[2],"","",Callable(),false,"Done" if R.joins()>=m[0] else "At %d bridges"%m[0])
			head("Galaxies")
			for n in R.nodes(4):
				if not n.has("area"):
					card(n.name,R.line(n),"","Open",func(): g.sel_site=n; refresh(),false,"%d seconds"%n.left if n.left>0 else "")
		5:
			p_laws()
func summary(t):
	var R=g.rl
	if R.sum.size()>0:
		body.add_child(lab("All of it together: "+g.gr.fx_text(R.sum)+".",Color("8fc8e8"),16))
	if R.flat.size()>0:
		var b=[]
		for k in R.flat:
			b.append("+%.1f %s"%[R.flat[k],Data.RNAME[k].to_lower()])
		body.add_child(lab(", ".join(b)+" a second.",Color("8fc8e8"),16))
func p_sun():
	var R=g.rl
	var n=R.sun
	if n>=5:
		card("The lantern",Realm.SUN[4][1],"","",Callable(),false,"Finished")
		return
	var c=R.sun_cost()
	card("Round the sun: "+Realm.SUN[n][0].to_lower(),Realm.SUN[n][1],costs(c),"" if R.sun_t>0 else "Build",func(): R.build_sun(); refresh(),not g.can(c),"%s left"%mmss(R.sun_t) if R.sun_t>0 else "Stage %d of 5. Energy +9%% everywhere%s"%[n+1,", and every world +5%" if n==4 else ""])
func p_belt():
	var R=g.rl
	var c=R.belt_cost()
	card("The belt works","Robots in the asteroid belt, sending home ore, metal and a little crystal.",costs(c) if R.belt<5 else "","Add a line" if R.belt<5 else "",func(): R.build_belt(); refresh(),not g.can(c),"%d of 5 lines running"%R.belt)
func p_siege():
	var R=g.rl
	var n=R.node(3,int(R.siege.i))
	var c={ammo=int(R.siege.v*.10),energy=int(R.siege.v*.06)}
	var me=g.power(0)
	card("The siege of %s"%n.name,"It falls in %s unless you send help. Needs a fleet strength of %d. Yours is %d."%[mmss(R.siege.left),R.siege.v,me],costs(c),"Send help",func(): R.relieve(); refresh(),me<R.siege.v or not g.can(c))
func p_node(s):
	var R=g.rl
	var q=R.st(s)
	ptitle.text=s.name
	row([btn("Back",func(): g.sel_site=null; refresh())])
	body.add_child(lab(R.line(s),Realm.WCOL[s.o] if s.o>=0 else ACC,19))
	var w=R.why(s)
	var c=R.cost(s)
	if s.left>0:
		body.add_child(lab("Arriving in %s."%mmss(s.left),Color("7fd0ff"),18))
		return
	match s.tier:
		2:
			if s.o==0:
				var U=Realm.USE[s.name][q.use]
				body.add_child(lab(U[1],DIM,17))
				body.add_child(lab("Now: "+g.gr.fx_text(mul_fx(U[2],q.lv)),Color("8fc8e8"),17))
				if q.lv<5:
					var u=R.cost(s,true)
					card("Raise it to a %s"%Realm.LV[q.lv+1].to_lower(),"More people, more lights on the night side, and another station in orbit.",costs(u),"Raise",func(): R.raise(s),not g.can(u),g.gr.fx_text(mul_fx(U[2],q.lv+1)))
				else:
					body.add_child(lab("There's nothing left to add. People move here to retire.",Color("f0d09a"),17))
			else:
				body.add_child(lab("What should it be for? You choose once, and it grows into it.",DIM,17))
				for i in 3:
					var U=Realm.USE[s.name][i]
					card(U[0],U[1],costs(c),"Settle",func(): R.claim(s,i),w!="" or not g.can(c),g.gr.fx_text(U[2])+" for each level"+("" if w=="" else ". "+w))
		3:
			var T_=Realm.STAR[R.star(s)]
			body.add_child(lab(T_[1],DIM,17))
			body.add_child(lab(g.gr.fx_text(T_[2])+", +%.1f credits a second"%T_[3].cr,Color("8fc8e8"),17))
			if R.siege!=null and int(R.siege.i)==s.i:
				p_siege()
			if s.o==0:
				if q.lv<3:
					var u=R.cost(s,true)
					card("Fortify it","Walls, guns and a garrison. It's worth more, and it's harder to take.",costs(u),"Fortify",func(): R.raise(s),not g.can(u),"Level %d of 3"%q.lv)
				else:
					body.add_child(lab("As strong as walls can make it.",Color("f0d09a"),17))
			else:
				if s.o in [2,3]:
					for k in c:
						c[k]=int(c[k]*2.2)
				card({-1:"Claim it",1:"Take it",2:"Buy it",3:"Buy it"}[s.o],{-1:"A survey fleet, a lamp, and a flag nobody can agree on.",1:"Drive the Dominion off it. Needs a fleet strength of %d."%R.guard(s),2:"They'd want rather a lot.",3:"They'd want rather a lot."}[s.o],costs(c),"Go",func(): R.claim(s),w!="" or not g.can(c),w)
		4:
			var N_=Realm.NATURE[R.nat(s)]
			body.add_child(lab(N_[1],DIM,17))
			body.add_child(lab(g.gr.fx_text(N_[2])+", +%.0f credits a second. Twice that once it's joined to home."%N_[3].cr,Color("8fc8e8"),17))
			if s.o!=0:
				card("Send an ark","Ten thousand people, seeds, and a beacon to light when they get there.",costs(c),"Send",func(): R.claim(s),w!="" or not g.can(c),w)
			else:
				var bc=R.bridge_cost()
				head("Bridges from here")
				for o in R.link(4,s.i):
					var nm="Home" if o<0 else R.node(4,o).name
					if R.has_bridge(s.i,o):
						card(nm,"Joined.","","",Callable())
					else:
						card(nm,"" if R.mine(4,o) else "Light its beacon first.",costs(bc),"Build",func(): R.build_bridge(s.i,o); refresh(),R.br_t!=null or not R.mine(4,o) or not g.can(bc),"Another is being built" if R.br_t!=null else "")
		5:
			var L_=Realm.LAWS[s.i%Realm.LAWS.size()]
			if s.o!=0:
				body.add_child(lab("Nobody knows what's different until you've been.",DIM,17))
				card("Open the door","Slowly. With somebody holding the other side.",costs(c),"Open",func(): R.claim(s),w!="" or not g.can(c),w)
			else:
				body.add_child(lab(L_[0]+". "+L_[1],INK,18))
				p_law(s.i%Realm.LAWS.size())
func mul_fx(fx,k):
	var o={}
	for x in fx:
		o[x]=fx[x]*k
	return o
func p_law(i):
	var R=g.rl
	var on=i in R.laws
	card(Realm.LAWS[i][0],Realm.LAWS[i][1],"","Let it go" if on else "Bring it home",func(): R.toggle(i),not on and R.laws.size()>=R.slots(),"It's true at home, for now" if on else "")
func p_laws():
	var R=g.rl
	body.add_child(lab("Every universe has a rule of its own. Visit one and you can make its rule true at home. You can live under %d at a time, and one more for every three universes you open."%R.slots(),DIM,17))
	if R.leak!=null:
		body.add_child(lab("Leaking through for %s: %s."%[mmss(R.leak.t),Realm.LAWS[int(R.leak.i)][0]],Color("c79bff"),17))
	var any=false
	for s in R.nodes(5):
		if s.o==0 and not s.has("area"):
			any=true
			p_law(s.i%Realm.LAWS.size())
	if not any:
		body.add_child(lab("You haven't opened any yet.",Color("ffb08a"),17))
	head("Universes")
	for n in R.nodes(5):
		if not n.has("area"):
			card(n.name,R.line(n),"","Open",func(): g.sel_site=n; refresh(),false,"%d seconds"%n.left if n.left>0 else "")
func big(t):
	bigt={t=t,l=7.0}
# ---- founder creation
func founder_screen(shuffle=false):
	if pickf.is_empty() or shuffle:
		for k in People.ORDER:
			pickf[k]=randi()%People.FOUNDER[k].size() if shuffle else 0
	menu(true)
	for c in menu_n.get_children():
		menu_n.remove_child(c)
		c.queue_free()
	founder_ui=menu_n
	var bgp=ColorRect.new()
	bgp.color=Color(.01,.01,.015,.62)
	menu_n.add_child(bgp)
	bgp.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var root=VBoxContainer.new()
	menu_n.add_child(root)
	root.position=Vector2(size.x/2-690,54)
	root.custom_minimum_size=Vector2(1380,0)
	root.add_theme_constant_override("separation",10)
	root.add_child(lab("Create your founder",ACC,50,true))
	root.add_child(lab("One city, one ship. Choose what you bring with you.",INK,21))
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",22)
	root.add_child(h)
	var L=PanelContainer.new()
	h.add_child(L)
	var lh=HBoxContainer.new()
	lh.add_theme_constant_override("separation",24)
	L.add_child(lh)
	var F_=People.FOUNDER
	var lk=F_.look[pickf.look]
	var pc=VBoxContainer.new()
	pc.add_theme_constant_override("separation",8)
	lh.add_child(pc)
	var pt_=People.portrait(lk[0])
	pc.add_child(face(lk[0],lk[1],350 if pt_==null or pt_.get_height()>=300 else 124))
	pc.add_child(lab(lk[1]+" "+F_.family[pickf.family],INK,30,true))
	pc.add_child(lab(F_.background[pickf.background][0],ACC,20))
	var th=HBoxContainer.new()
	pc.add_child(th)
	for i in F_.look.size():
		var b=TextureButton.new()
		b.texture_normal=People.portrait(F_.look[i][0])
		b.ignore_texture_size=true
		b.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_COVERED
		b.custom_minimum_size=Vector2(66,80)
		b.modulate=Color.WHITE if i==pickf.look else Color(.5,.5,.5)
		b.pressed.connect(func(): pickf.look=i; founder_screen())
		th.add_child(b)
	var rows=VBoxContainer.new()
	rows.add_theme_constant_override("separation",9)
	lh.add_child(rows)
	for k in People.ORDER:
		var r=HBoxContainer.new()
		r.add_theme_constant_override("separation",7)
		rows.add_child(r)
		var a=lab(People.ONAME[k],DIM,20)
		a.custom_minimum_size.x=165
		r.add_child(a)
		var n=F_[k].size()
		var cur=F_[k][pickf[k]]
		var nm=cur if cur is String else cur[1] if k=="look" else cur[0]
		r.add_child(btn("<",func(): pickf[k]=(pickf[k]+n-1)%n; founder_screen()))
		var vl=Label.new()
		vl.text=nm
		vl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		vl.custom_minimum_size=Vector2(210,44)
		vl.add_theme_font_size_override("font_size",20)
		vl.add_theme_stylebox_override("normal",sb(Color(.10,.085,.075,.95),Color(.3,.24,.18),3,8))
		r.add_child(vl)
		r.add_child(btn(">",func(): pickf[k]=(pickf[k]+1)%n; founder_screen()))
	var R=PanelContainer.new()
	R.custom_minimum_size=Vector2(440,0)
	h.add_child(R)
	var rv=VBoxContainer.new()
	rv.add_theme_constant_override("separation",4)
	R.add_child(rv)
	rv.add_child(lab("What that means",ACC,23,true))
	for k in ["background","personality","asset","contact","speciality","complication"]:
		var q=F_[k][pickf[k]]
		rv.add_child(lab(q[0],INK,20,true))
		rv.add_child(lab(q[1],Color("ffb08a") if k=="complication" else DIM,17))
	var pr=HBoxContainer.new()
	pr.add_theme_constant_override("separation",8)
	root.add_child(pr)
	var pl=lab("Pace",DIM,20)
	pl.size_flags_horizontal=SIZE_SHRINK_BEGIN
	pl.custom_minimum_size.x=60
	pr.add_child(pl)
	for q in [["Quick",.55],["Standard",1.0],["Long haul",1.7]]:
		var b=btn(q[0],func(): g.pace=q[1]; founder_screen())
		b.modulate=Color(1.4,1.15,.8) if is_equal_approx(g.pace,q[1]) else Color.WHITE
		pr.add_child(b)
	var dr=HBoxContainer.new()
	dr.add_theme_constant_override("separation",8)
	root.add_child(dr)
	var dl=lab("Danger",DIM,20)
	dl.size_flags_horizontal=SIZE_SHRINK_BEGIN
	dl.custom_minimum_size.x=60
	dr.add_child(dl)
	for i in 4:
		var b=btn(Hangar.DIFF[i][0],func(): pickd=i; founder_screen())
		b.modulate=Color(1.4,1.15,.8) if pickd==i else Color.WHITE
		dr.add_child(b)
	dr.add_child(lab(Hangar.DIFF[pickd][1],DIM,18))
	var br=HBoxContainer.new()
	br.add_theme_constant_override("separation",12)
	root.add_child(br)
	for q in [["Back",func(): menu(true)],["Shuffle",func(): founder_screen(true)],["Begin",begin]]:
		var b=btn(q[0],q[1])
		b.custom_minimum_size=Vector2(180,48)
		b.add_theme_font_size_override("font_size",22)
		br.add_child(b)
func begin():
	var F_=People.FOUNDER
	var f={look=F_.look[pickf.look][0],name=F_.look[pickf.look][1]+" "+F_.family[pickf.family],mods={},gift={},contact=F_.contact[pickf.contact][2]}
	var bits=[]
	for k in ["background","personality","asset","speciality","complication"]:
		var q=F_[k][pickf[k]]
		bits.append(q[0])
		for m in q[2]:
			f.mods[m]=f.mods[m]+q[2][m] if f.mods.has(m) else q[2][m]
		for m in q[3]:
			if m=="ship":
				f.ship=q[3][m]
			else:
				f.gift[m]=f.gift.get(m,0)+q[3][m]
	f.sum=", ".join(bits)
	var pc=g.pace
	g.shelve()
	menu(false)
	g.diff=pickd
	g.new_game(f)
	g.pace=pc
	help_t=40.0
	refresh()
	show_panel("build")
func txt(p,t,c,sz=17,center=true,f=null):
	f=f if f else F
	var w=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var q=p-Vector2(w/2 if center else 0,0)
	draw_string_outline(f,q,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color(0,0,0,.75*c.a))
	draw_string(f,q,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func bar(p,w,f,c):
	draw_rect(Rect2(p-Vector2(w/2,0),Vector2(w,4)),Color(0,0,0,.65))
	draw_rect(Rect2(p-Vector2(w/2,0),Vector2(w*clampf(f,0,1),4)),c)
func _draw():
	if g==null or not g.started or menu_n!=null:
		return
	if g.bay.on:
		g.bay.draw(self,F,FB)
		draw_toasts(size)
		return
	var cam=g.cam
	var cp=cam.global_position
	var vs=size
	var names=[]
	var far=g.cd>9500 and g.pilot==null
	if far:
		draw_far(cam,vs)
	for c in g.cities:
		if far:
			break
		if c.owner_id==1 and not g.known_nem:
			continue
		if cam.is_position_behind(c.position):
			continue
		var p=cam.unproject_position(c.position)
		if p.x<-60 or p.y<-60 or p.x>vs.x+60 or p.y>vs.y+60:
			continue
		var r=cam.unproject_position(c.position+cam.global_basis.y*c.radius()).distance_to(p)
		var col=[Color("f0d09a"),Color("ff6a50"),Color.WHITE,Color("a8dca0")][c.owner_id]
		if c==g.sel_city and panel=="city":
			draw_arc(p,r*1.04+3,0,TAU,64,Color(ACC,.8),2,true)
		if r<5:
			draw_circle(p,4,col)
		if r<150 and (r>26 or c.kind=="home" or c.owner_id!=0):
			names.append([cp.distance_to(c.position)*(.5 if c.kind=="home" or c==g.sel_city else 1.0),p+Vector2(0,r+18),c.title+("  %d"%c.level if c.owner_id==0 else ""),Color(col,clampf((r-3)/12.0,.55,1))])
		if c.hp<c.maxhp*.98:
			bar(p+Vector2(0,r+24),max(40,r),c.hp/c.maxhp,Color("ff7a5c") if c.owner_id!=0 else Color("8fd07a"))
		if c.dead:
			txt(p,"DARK",Color("ff7a5c"),18)
	names.sort_custom(func(a,b): return a[0]<b[0])
	var used=[]
	for q in names:
		var w=F.get_string_size(q[2],0,-1,16).x
		var rc=Rect2(q[1]-Vector2(w/2+4,15),Vector2(w+8,20))
		if used.any(func(u): return u.intersects(rc)):
			continue
		used.append(rc)
		txt(q[1],q[2],q[3],16)
	for s in g.signals:
		if far or g.cd>1300:
			break
		if s.done or not s.seen or cam.is_position_behind(s.pos):
			continue
		var p=cam.unproject_position(s.pos)
		if not Rect2(Vector2.ZERO,vs).has_point(p):
			continue
		if s.get("held",false):
			continue
		var col={"world":Color("9fe0a8"),"derelict":Color("d0b48a"),"anomaly":Color("c79bff"),"cache":Color("f2c46d"),"raiders":Color("ff7a5c"),"distress":Color("ffb08a"),"ruin":Color("c8a890")}[s.type]
		var d=cp.distance_to(s.pos)
		if d<26:
			continue
		var k=7.0
		draw_colored_polygon(PackedVector2Array([p+Vector2(0,-k),p+Vector2(k,0),p+Vector2(0,k),p+Vector2(-k,0)]),Color(0,0,0,.6))
		draw_polyline(PackedVector2Array([p+Vector2(0,-k),p+Vector2(k,0),p+Vector2(0,k),p+Vector2(-k,0),p+Vector2(0,-k)]),col,2,true)
		if s.get("prog",0.0)>0:
			draw_arc(p,12,-PI/2,-PI/2+TAU*s.prog,32,col,2.5,true)
		if g.cd<150*Data.SP or s.type=="distress" or s==sel_sig or p.distance_to(get_local_mouse_position())<60:
			txt(p+Vector2(0,24),g.sig_name(s)+("  "+mmss(s.get("t",0)) if s.type=="distress" else ""),col,15)
	if not far and g.cd<1300*Data.SP:
		for w in g.sv.wrecks:
			if not cam.is_position_behind(w.pos) and (w.parts.size()>0 or g.sel.any(func(h): return h.cls=="salvager") or g.pilot):
				var p=cam.unproject_position(w.pos)
				var d=cp.distance_to(w.pos)
				if d<420 and Rect2(Vector2.ZERO,vs).has_point(p):
					draw_arc(p,6,0,TAU,6,Color("d0b48a") if w.parts.is_empty() else Color("f2c46d"),1.8,true)
					if w.parts.size()>0 and d<260:
						txt(p+Vector2(0,20),g.sv.name_of(w),Color("f2c46d"),14)
	if g.gt.f!=null and g.valid(g.gt.f.s):
		boss_bar(vs,cam)
	var many=g.sel.size()>8
	for s in g.ships:
		if far:
			break
		if cam.is_position_behind(s.position):
			continue
		var d=cp.distance_to(s.position)
		if d>900:
			continue
		if (s.side==1 and not g.known_nem and s.title!="Dominion scout") or s.boss!=null or s.cloak:
			continue
		var p=cam.unproject_position(s.position)
		if not Rect2(Vector2.ZERO,vs).has_point(p):
			continue
		var r=max(5.0,s.size()*.5/d*vs.y*1.45)
		var col=[Color("7fd0ff"),Color("ff5a45"),Color("ff9a5c"),Color("a8dca0"),Color("b9a0ff")][s.side]
		if s==g.pilot:
			continue
		if s.sel and many and s.size()<6:
			draw_circle(p+Vector2(0,-r*.5-6),2.2,Color(.6,.9,1,.75))
		elif s.sel:
			var q=min(r*.55+5,30.0)
			for k in 4:
				draw_arc(p,q,k*PI/2+.35,k*PI/2+PI/2-.35,8,Color(.6,.9,1,.8),1.5,true)
			if s.goal!=null and not cam.is_position_behind(s.goal):
				draw_dashed_line(p,cam.unproject_position(s.goal),Color(.5,.8,1,.35),1.2,7)
		if r<7:
			var q=3.2+s.size()*.16
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-q),p+Vector2(q,q),p+Vector2(-q,q)]),col)
		if (s.sel and not many) or s.side in [1,2] or s.hp<s.maxhp*.97:
			if r>6 or s.sel:
				bar(p+Vector2(0,-r-9),clampf(r*1.2,18,70),s.hp/s.maxhp,col)
				if s.sh>1:
					bar(p+Vector2(0,-r-14),clampf(r*1.2,18,70),s.sh/s.maxsh,Color(.5,.7,1,.8))
		if s.sel and not many and s.side==0 and r>6:
			txt(p+Vector2(0,-r-20),"%d  /  %d"%[s.hp,s.sh],INK,13)
		if s.side==0 and s.drone==null and ((s.title=="Wayfarer" and d>25) or (s.nm!="" and d>18 and d<170)):
			txt(p+Vector2(0,r+16),"Wayfarer" if s.title=="Wayfarer" else s.nm,col,14)
		elif s.title.ends_with("captain"):
			txt(p+Vector2(0,r+16),s.title,Color("ffb08a"),14)
	if cp.y>-1e9 and g.cd>700 and not far and g.pilot==null:
		draw_empire(cam)
	for q in pings:
		if not cam.is_position_behind(q.p):
			draw_arc(cam.unproject_position(q.p),6+26*(1-q.l),0,TAU,40,Color(q.c,q.l),2,true)
	if g.drag0!=null:
		var m=get_viewport().get_mouse_position()
		if m.distance_to(g.drag0)>8:
			var r=Rect2(g.drag0,m-g.drag0).abs()
			draw_rect(r,Color(.5,.8,1,.08))
			draw_rect(r,Color(.6,.85,1,.8),false,1)
	if g.pilot and is_instance_valid(g.pilot):
		draw_pilot(cam,vs)
	draw_talk(cam,vs)
	if bigt.l>0:
		var a=clampf(min(bigt.l,7.0-bigt.l)*1.4,0,1)
		var bt=bigt.t.to_upper()
		var bw=FB.get_string_size(bt,0,-1,86).x
		var bp=Vector2(vs.x/2-bw/2,vs.y*.30)
		draw_rect(Rect2(Vector2(0,bp.y-86),Vector2(vs.x,118)),Color(0,0,0,.42*a))
		draw_string_outline(FB,bp,bt,0,-1,86,14,Color(0,0,0,.9*a))
		draw_string(FB,bp,bt,0,-1,86,Color(1.0,.80,.48,a))
	for q in floats:
		if not cam.is_position_behind(q.p) and not far:
			txt(cam.unproject_position(q.p)-Vector2(0,(1.6-q.l)*34+14),q.t,Color(q.c,clampf(q.l,0,1)),17,true,FB)
	if not far and g.cd<1300*Data.SP:
		var tall=g.pilot==null and g.cd>75
		for q in g.deps:
			if cam.is_position_behind(q.pos) or (cp.distance_to(q.pos)>430*Data.SP and g.cd<700*Data.SP):
				continue
			var p=cam.unproject_position(q.pos)
			if not Rect2(Vector2.ZERO,vs).has_point(p):
				continue
			var c=Color(Data.RCOL[q.k])
			var r=max(6.0,cam.unproject_position(q.pos+cam.global_basis.y*5).distance_to(p))
			if r<11:
				draw_rect(Rect2(p-Vector2(4,4),Vector2(8,8)),Color(0,0,0,.6))
				draw_rect(Rect2(p-Vector2(4,4),Vector2(8,8)),c,false,1.8)
			if p.distance_to(get_local_mouse_position())<70 or (g.pilot and cp.distance_to(q.pos)<90) or g.sel.any(func(s): return s.cls=="miner"):
				txt(p+Vector2(0,r+15),"%s  %d"%[Data.DEP[q.k],q.left],Color(c,.85),14)
		# how far along anything being mined is
		for d in g.worked.duplicate():
			if g.T-d.wk>1.5 or d.left<=0:
				d.erase("wk")
				g.worked.erase(d)
				continue
			var P=g.dep_pos(d)
			if cam.is_position_behind(P) or cp.distance_to(P)>260*Data.SP:
				continue
			var p=cam.unproject_position(P)
			var c=Color(Data.RCOL[d.k])
			var f=d.left/maxf(1.0,d.max if d.has("max") else d.get("mx",d.left))
			draw_arc(p,22,-PI/2,-PI/2+TAU*f,40,Color(c,.9),3,true)
			draw_arc(p,22,-PI/2+TAU*f,PI*1.5,40,Color(0,0,0,.45),3,true)
			txt(p+Vector2(0,40),"%s  %d left"%[Data.DEP[d.k] if not d.has("id") else Data.RNAME[d.k],d.left],Color(c,.95),14)
		for q in g.portals:
			if tall:
				stalk(cam,q.pos,Color(Data.DCOL[Data.AREAS[q.to].t]))
			if cam.is_position_behind(q.pos):
				continue
			var p=cam.unproject_position(q.pos)
			if not Rect2(Vector2.ZERO,vs).has_point(p):
				continue
			var a=Data.AREAS[q.to]
			var r=cam.unproject_position(q.pos+cam.global_basis.y*13).distance_to(p)
			var c=Color(Data.DCOL[a.t]) if not g.areas[q.to].won else Color("9fd8ff")
			if r<9:
				draw_arc(p,7,0,TAU,24,c,2,true)
				r=9
			if r<260:
				txt(p+Vector2(0,r+16),a.name,c,17,true,FB)
				txt(p+Vector2(0,r+34),("Open" if q.k>.5 else Gates.INFO[g.gt.holder(g.cur,q.to)][0]+" is here"),Color(c,.85),15)
	if g.fa.near():
		txt(Vector2(vs.x/2,vs.y-128),"R  Drift with the herd",Color("8fe0d4"),22)
	if not far and menu_n==null and g.started:
		var q=g.jb.job()
		var yb=vs.y-92.0
		if q and g.pilot==null and not side.visible:
			var p=g.jb.progress()
			var f=clampf(float(p[0])/max(1,p[1]),0,1)
			draw_rect(Rect2(14,yb-22,330,50),Color(.03,.028,.03,.72))
			draw_rect(Rect2(14,yb-22,3,50),ACC)
			txt(Vector2(28,yb-3),q[0],ACC,18,false,FB)
			txt(Vector2(28,yb+17),q[1] if q[1].length()<50 else q[1].left(47)+"...",INK,15,false)
			draw_rect(Rect2(14,yb+26,330,3),Color(.2,.17,.14))
			draw_rect(Rect2(14,yb+26,330*f,3),ACC)
		var R=g.rad.now
		if not R.is_empty():
			var t=(R.w+":  " if R.w!="" else "")+R.t
			var a=clampf(min(R.l,3.2-R.l)*5.0,0,1)
			var w=F.get_string_size(t,0,-1,18).x
			var ry=76.0 if g.gt.f!=null else 0.0
			draw_rect(Rect2(vs.x/2-w/2-14,62+ry,w+28,28),Color(.03,.028,.03,.7*a))
			txt(Vector2(vs.x/2,82+ry),t,Color(.78,.9,1,a),18)
	if menu_n==null and g.started and g.pilot==null and not far and not g.orbit and g.drag0==null and not over_ui():
		g.hov_t-=get_process_delta_time()
		var mp=get_local_mouse_position()
		if g.hov_t<=0:
			g.hov_t=.06
			g.hov=g.what(mp)
		var W=g.hov
		if W and not cam.is_position_behind(W.p):
			var c0=cam.unproject_position(W.p)
			var rr=clampf(cam.unproject_position(W.p+cam.global_basis.x*W.r).distance_to(c0)+6,12,520)
			for k in 4:
				draw_arc(c0,rr,k*PI/2+.5,k*PI/2+PI/2-.5,14,Color(W.c,.75),1.6,true)
			var ln=[[W.n,W.c,17]]
			if W.s!="":
				ln.append([W.s,INK,15])
			if W.a!="":
				ln.append([W.a,ACC,15])
			var w=0.0
			for q in ln:
				w=max(w,F.get_string_size(q[0],0,-1,q[2]).x)
			var o=mp+Vector2(20,14)
			o.x=min(o.x,vs.x-w-24)
			o.y=min(o.y,vs.y-22.0*ln.size()-14)
			draw_rect(Rect2(o,Vector2(w+18,20.0*ln.size()+10)),Color(.03,.028,.03,.82))
			for i in ln.size():
				txt(o+Vector2(9,20+20*i),ln[i][0],ln[i][1],ln[i][2],false)
	if g.alert_p!=null and g.gt.f==null and g.T-g.alert_t<14 and g.pilot==null and not far and menu_n==null and g.alert_p.distance_to(g.ct)>90:
		txt(Vector2(vs.x/2,118),"Space  Go to the trouble",Color(1,.62,.48,.6+.4*sin(g.T*5)),18)
	var nw=g.near_wreck() if g.pilot and g.near_signal()==null else null
	if nw!=null:
		txt(Vector2(vs.x/2,vs.y-128),"R  Strip the wreck%s"%(", there's a part aboard" if nw.parts.size()>0 else ""),ACC,22,true,FB)
	var ns=g.near_signal() if g.pilot or (g.cd<260 and g.cd>75) else null
	if ns and not g.pilot and ns.type!="distress":
		ns=null
	var py=205.0 if selbox.visible else 160.0
	if ns:
		var t={"world":"R  Restore this world (credits 70, metal 30)","derelict":"R  Go aboard","anomaly":"R  Take a closer look","cache":"R  Go aboard","distress":"R  Take the crew aboard","ruin":"R  Land and look around"}[ns.type]
		var w=FB.get_string_size(t,0,-1,22).x
		draw_style_box(sb(Color(.05,.045,.045,.92),ACC,4,4),Rect2(vs.x/2-w/2-18,vs.y-py,w+36,42))
		txt(Vector2(vs.x/2,vs.y-py+29),t,INK,22,true,FB)
	draw_toasts(vs)
	if g.speed==0:
		txt(Vector2(vs.x/2,112),"PAUSED",ACC,28,true,FB)
	if g.pilot or (g.cd<9500 and not card_ev.visible):
		radar(vs)
func draw_toasts(vs):
	var y=84.0+24
	for i in range(toasts.size()-1,-1,-1):
		var t=toasts[i]
		var a=clampf(t.l*1.5,0,1)
		var w=F.get_string_size(t.t,0,-1,19).x
		draw_rect(Rect2(vs.x-w-44,y-21,w+28,30),Color(.03,.028,.03,.82*a))
		draw_rect(Rect2(vs.x-w-44,y-21,3,30),Color(t.c,a))
		txt(Vector2(vs.x-w-32,y),t.t,Color(t.c,a),19,false)
		y+=35
func boss_bar(vs,cam):
	var b=g.gt.f
	var w=560.0
	var o=Vector2(vs.x/2-w/2,74)
	var red_=b.kind in ["throne","post","fort"]
	var op=b.get("open",0.0)>0.0
	var cc=Color("f2c46d") if op else Color("ff6a50") if red_ else Color("a58cff")
	draw_rect(Rect2(o-Vector2(12,10),Vector2(w+24,62)),Color(.03,.028,.035,.82))
	txt(Vector2(vs.x/2,o.y+10),Gates.INFO[b.kind][0],Color("e8deff") if not red_ else Color("ffc4b8"),26,true,FB)
	txt(Vector2(o.x+w-60,o.y+48),"%d / %d"%[b.s.hp,b.s.maxhp],INK,15,true)
	draw_rect(Rect2(o+Vector2(0,20),Vector2(w,11)),Color(.16,.14,.18))
	draw_rect(Rect2(o+Vector2(0,20),Vector2(w*clampf(b.s.hp/b.s.maxhp,0,1),11)),cc)
	for q in {lock=[.5],reed=[.6,.28],choir=[.45],rib=[.35],unheard=[.5],cathedral=[.3],throne=[.3]}.get(b.kind,[]):
		draw_rect(Rect2(o+Vector2(w*q-1,18),Vector2(2,15)),Color(.9,.85,.8,.7))
	if b.s.maxsh>0 and b.s.sh>0:
		draw_rect(Rect2(o+Vector2(0,33),Vector2(w*b.s.sh/b.s.maxsh,4)),Color(.5,.7,1))
	txt(Vector2(vs.x/2,o.y+48),"OPEN  %.0f"%ceil(b.open) if op else g.gt.hint(b) if g.gt.hint(b)!="" else "It can't be hurt yet" if b.s.res<=0.0 else "Hardly a scratch" if b.s.res<.6 else "",Color("f2c46d") if op else Color("ffd27a") if g.gt.hint(b)!="" else Color("9a9288"),17 if g.gt.hint(b)!="" else 15,true,FB)
	for s in b.parts:
		if not g.valid(s) or s.role in ["core","ghost"] or cam.is_position_behind(s.position):
			continue
		var p=cam.unproject_position(s.position)
		if not Rect2(Vector2.ZERO,vs).has_point(p):
			continue
		var out_=s.get_meta("out",false)
		var c=Color("f2c46d") if s.role in ["lamp","heart","rose"] else Color("c9b8ff")
		if out_:
			c=Color(.5,.5,.5)
		draw_arc(p,13,0,TAU,28,c,1.8,true)
		if out_:
			draw_arc(p,18,-PI/2,-PI/2+TAU*clampf(float(s.get_meta("t",0.0))/26.0,0,1),28,Color("ff9a7a"),2.2,true)
			txt(p+Vector2(0,38),"relights in %d"%int(s.get_meta("t",0.0)),Color("ff9a7a"),14)
		else:
			bar(p+Vector2(0,18),38,s.hp/s.maxhp,c)
			if s.role!="rib":
				txt(p+Vector2(0,38),s.title,c,14)

func draw_talk(cam,vs):
	if g.cd>70 or g.pilot:
		return
	for c in g.mine():
		if not c.near:
			continue
		for m in c.movers:
			if m.who and m.gov and not cam.is_position_behind(m.node.global_position) and g.cd<46:
				var p=cam.unproject_position(m.node.global_position+Vector3.UP*.95*c.scale.x)
				if vs.y>p.y and p.y>60:
					txt(p-Vector2(0,4),c.gov.n,Color("ffdca0"),14)
	for q in g.said:
		if not is_instance_valid(q.n) or cam.is_position_behind(q.n.global_position) or q.get("d",0.0)>0.0:
			continue
		var p=cam.unproject_position(q.n.global_position+Vector3.UP*1.0*q.n.get_parent().scale.x)-Vector2(0,20)
		var a=clampf(min(q.l,4.2-q.l)*4.0,0,1)
		var w=F.get_string_size(q.t,0,-1,16).x
		p.x=clampf(p.x,w/2+150,vs.x-w/2-150)
		var r=Rect2(p.x-w/2-9,p.y-25,w+18,26)
		draw_style_box(sb(Color(.93,.89,.81,.95*a),Color(0,0,0,0),7,0),r)
		draw_colored_polygon(PackedVector2Array([Vector2(p.x-5,p.y),Vector2(p.x+5,p.y),Vector2(p.x,p.y+8)]),Color(.93,.89,.81,.95*a))
		draw_string(F,Vector2(p.x-w/2,p.y-6),q.t,0,-1,16,Color(.13,.10,.08,a))
func place_mark(p,i,f=1.0):
	# one of your places, seen from far off
	var st=g.areas[i]
	var c=Color("f0d09a") if st.won else Color("9fd8ff")
	var trouble=int(st.get("foe",0))>0
	if trouble:
		c=Color(1,.45,.35)
	draw_circle(p,22,Color(c,.06*f))
	draw_circle(p,13,Color(c,.10*f))
	draw_arc(p,9.0+(3.0*absf(sin(g.T*4.0)) if trouble else 0.0),0,TAU,36,Color(c,.95*f),2,true)
	draw_circle(p,2.6,Color(c,f))
	txt(p+Vector2(0,28),Data.AREAS[i].name,Color(c,f),17,true,FB)
	var sub="under attack" if trouble else "cut off" if st.won and not g.wd.supplied(i) else "%d bubbles"%st.n if st.n>0 else "not settled"
	txt(p+Vector2(0,45),sub,Color(INK,.8*f),14)
func lane_line(a,b,ok,red=false):
	var c=Color(1,.4,.3) if red else Color(ACC) if ok else Color(.6,.5,.45)
	draw_line(a,b,Color(c,.35),1.6,true)
	var L=a.distance_to(b)
	if not ok or L<8:
		return
	for i in 3:
		var t=fmod(g.T*.035+i/3.0,1.0)
		draw_circle(a.lerp(b,t),2.4,Color(c.lightened(.35),.95))
		draw_circle(b.lerp(a,fmod(t+.17,1.0)),1.7,Color(c,.8))
func draw_empire(cam):
	# the places near this one, as you pull back from it
	var P={}
	var f=clampf((g.cd-700.0)/500.0,0,1)
	for i in g.wd.W:
		if g.wd.near(i,g.view):
			var w=g.wd.off(i)-g.wd.off(g.view)
			if not cam.is_position_behind(w):
				P[i]=cam.unproject_position(w)
	for e in Gates.edges():
		if P.has(e[0]) and P.has(e[1]):
			lane_line(P[e[0]],P[e[1]],g.gt.open(e[0],e[1]))
	for i in P:
		if i!=g.view or g.cd>1500:
			place_mark(P[i],i,f)
func draw_far(cam,vs):
	draw_far_(cam,vs)
	var t=g.cosmos.tier(g.cd)
	var P={}
	for i in Data.AREAS.size():
		var w=g.cosmos.spot_of(i,t)
		if w==null or cam.is_position_behind(w):
			continue
		P[i]=cam.unproject_position(w)
	for e in Gates.edges():
		if P.has(e[0]) and P.has(e[1]) and g.gt.opened(e[0],e[1]):
			var red=g.rv.stage>=2 and (g.rv.held.has(e[0]) or g.rv.held.has(e[1]))
			lane_line(P[e[0]],P[e[1]],g.gt.open(e[0],e[1]) or red,red)
	for i in P:
		if g.wd.has(i):
			place_mark(P[i],i)
		elif g.rv.held.has(i) and g.rv.stage>=2:
			draw_circle(P[i],24,Color(1,.15,.08,.08))
			draw_arc(P[i],9,0,TAU,36,Color(1,.4,.3,.9),2,true)
			txt(P[i]+Vector2(0,28),Data.AREAS[i].name,Color("ff7a5c"),16,true,FB)
			txt(P[i]+Vector2(0,45),"the Dominion",Color("ff9a7a"),14)
func draw_far_(cam,vs):
	var co=g.cosmos
	var t=co.tier(g.cd)
	var R=g.rl
	if t<2 or t>5 or g.cd>2.6e10:
		return
	var f=clampf(.5+(log(Cosmos.VIEW[t]*2.6)-log(g.cd))*1.2,0,1)
	var P={}
	var N=R.nodes(t)
	var mp=get_local_mouse_position()
	var hv=null
	var hd=26.0
	var w0=co.world(t-1,co.h0[t-1])
	if not cam.is_position_behind(w0):
		P[-1]=cam.unproject_position(w0)
	for s in N:
		var w=co.world(t-1,s.p)
		if not cam.is_position_behind(w):
			P[s.i]=cam.unproject_position(w)
	if t in [3,4]:
		# borders first, then lanes, then names
		if t==3:
			for s in N:
				if P.has(s.i) and s.o>=0:
					for k in 3:
						draw_circle(P[s.i],(58.0-k*15.0)*clampf(8.6e6/g.cd,.5,1.6),Color(Realm.WCOL[s.o],.035*f))
		for e in R.lanes[t]:
			if not P.has(e[0]) or not P.has(e[1]):
				continue
			var a_=R.node(t,e[0]).o if e[0]>=0 else 0
			var b_=R.node(t,e[1]).o if e[1]>=0 else 0
			var same=a_==b_ and a_>=0
			var c=Realm.WCOL[a_] if same else Color(.5,.47,.43)
			if t==4:
				var br=R.has_bridge(e[0],e[1])
				if br:
					draw_line(P[e[0]],P[e[1]],Color(1,.7,.95,.5*f),3.0,true)
					lane_line(P[e[0]],P[e[1]],true)
				else:
					draw_dashed_line(P[e[0]],P[e[1]],Color(.7,.6,.8,.22*f),1.0,6)
			elif same:
				draw_line(P[e[0]],P[e[1]],Color(c,.55*f),2.0,true)
				if a_==0:
					var q=fmod(g.T*.05+e[0]*.13,1.0)
					draw_circle(P[e[0]].lerp(P[e[1]],q),2.4,Color(1,.9,.7,f))
					draw_circle(P[e[1]].lerp(P[e[0]],fmod(q+.4,1.0)),1.8,Color(1,.8,.5,f))
			else:
				draw_line(P[e[0]],P[e[1]],Color(c,.22*f),1.1,true)
	if t==2:
		# trade between home and everything you've settled
		for s in N:
			if s.o==0 and P.has(s.i) and P.has(-1):
				lane_line(P[-1],P[s.i],true)
		if R.comet!=null:
			var w=co.world(1,R.comet_p())
			if not cam.is_position_behind(w):
				var p=cam.unproject_position(w)
				var w2=co.world(1,R.comet_p()*1.10)
				var q=cam.unproject_position(w2)
				for k in 9:
					draw_line(p,p.lerp(q,1.0-k*.06)+Vector2(k-4,4-k)*2.2,Color(.6,.85,1,.10),3.0,true)
				draw_circle(p,5,Color(.85,.96,1))
				draw_arc(p,13+3*sin(g.T*4),0,TAU,30,Color(.7,.9,1,.8),1.6,true)
				txt(p+Vector2(0,34),"A comet, %s left"%mmss(R.comet.T-R.comet.t),Color("bfe8ff"),16)
		var sw=co.world(1,Vector3.ZERO)
		if R.sun_t>0 and not cam.is_position_behind(sw):
			txt(cam.unproject_position(sw)+Vector2(0,90),"%s  %s"%[Realm.SUN[mini(4,R.sun)][0],mmss(R.sun_t)],Color("ffd9a0"),16)
	var used=[]
	for s in N:
		if s.has("area") or not P.has(s.i):
			continue
		var p=P[s.i]
		if not Rect2(Vector2.ZERO,vs).has_point(p):
			continue
		var own=s.o>=0
		var c=Realm.WCOL[s.o] if own else Color(.74,.71,.66)
		var r=9.0 if t!=2 else maxf(14.0,cam.unproject_position(co.world(1,s.p)+cam.global_basis.x*s.r*40.0*co.P/g.cd).distance_to(p)+6)
		var d=p.distance_to(mp)-(r-9.0)
		if d<hd:
			hd=d
			hv=s
		draw_arc(p,r,0,TAU,44,Color(c,f*(.95 if own else .40)),2.0 if own else 1.1,true)
		if s==g.sel_site:
			draw_arc(p,r+6,0,TAU,44,Color(1,1,1,.9),1.6,true)
		if s.left>0:
			draw_arc(p,r+4,-PI/2,-PI/2+TAU*(1.0-s.left/maxf(1.0,g.site_time(s))),40,Color("7fd0ff"),3,true)
		if s.o==0 and t<=3:
			var lv=int(R.st(s).lv)
			for k in lv:
				var a_=-PI/2+(k-(lv-1)/2.0)*.34
				draw_circle(p+Vector2.from_angle(a_)*(r+8),2.3,Color(c,f))
		if R.siege!=null and t==3 and int(R.siege.i)==s.i:
			draw_arc(p,r+9+3*sin(g.T*6),0,TAU,40,Color(1,.35,.25),2.4,true)
			txt(p-Vector2(0,r+16),"Under siege, %s"%mmss(R.siege.left),Color("ff7a5c"),16)
		if t==3 and not own and s!=hv and g.cd>6e6 and s.left<=0:
			continue
		var tw=F.get_string_size(s.name,0,-1,15).x
		var rc=Rect2(p.x-tw/2-3,p.y+r+3,tw+6,18)
		if used.any(func(u): return u.intersects(rc)):
			continue
		used.append(rc)
		txt(p+Vector2(0,r+17),s.name,Color(c,f),15)
		if t==2 or t==5 and s.o==0:
			txt(p+Vector2(0,r+33),R.line(s),Color(INK,.65*f),13)
	if P.has(-1) and (t!=2 or g.cd>6e4):
		var p=P[-1]
		draw_arc(p,15+sin(Time.get_ticks_msec()*.003)*2,0,TAU,40,Color(ACC,.95),2,true)
		if t>2:
			txt(p+Vector2(0,36),["","","","Home star","Home galaxy","Your universe"][t],Color("ffdca0"),17,true,FB)
	if hv!=null and not over_ui():
		var L_=[[hv.name,INK,18],[R.line(hv),Realm.WCOL[hv.o] if hv.o>=0 else DIM,15],["Click for more",ACC,14]]
		if t==3:
			L_.insert(2,[g.gr.fx_text(Realm.STAR[R.star(hv)][2]),Color("8fc8e8"),15])
		if t==4:
			L_.insert(2,[g.gr.fx_text(Realm.NATURE[R.nat(hv)][2]),Color("8fc8e8"),15])
		var wd_=0.0
		for q in L_:
			wd_=maxf(wd_,F.get_string_size(q[0],0,-1,q[2]).x)
		var o=mp+Vector2(20,14)
		o.x=minf(o.x,vs.x-wd_-24)
		o.y=minf(o.y,vs.y-22.0*L_.size()-14)
		draw_rect(Rect2(o,Vector2(wd_+18,20.0*L_.size()+10)),Color(.03,.028,.03,.86))
		for k in L_.size():
			txt(o+Vector2(9,20+20*k),L_[k][0],L_[k][1],L_[k][2],false)
	var cn=N.filter(func(s): return s.o==0).size()
	txt(Vector2(vs.x/2,vs.y-58),{2:"%d of 6 planets settled. The sun: stage %d of 5. The belt: %d lines"%[cn,R.sun,R.belt],3:"%d stars are yours. The Dominion has %d"%[N.filter(func(s): return s.o==0 and not s.has("area")).size(),N.filter(func(s): return s.o==1).size()],4:"%d galaxies reached, %d bridges"%[N.filter(func(s): return s.o==0 and not s.has("area")).size(),R.joins()],5:"%d universes opened, living under %d of %d rules"%[N.filter(func(s): return s.o==0 and not s.has("area")).size(),R.laws.size(),R.slots()]}[t],Color("e8d5b0"),18,true)

func radar(vs):
	var c=Vector2(vs.x-112,vs.y-112)
	var R=92.0
	draw_circle(c,R,Color(.02,.022,.03,.92))
	draw_arc(c,R,0,TAU,64,Color(.4,.32,.24,.8),1.5,true)
	var o=g.pilot.position if g.pilot else g.ct
	var rng=240.0 if g.pilot else max(160.0,g.cd*1.6)
	var a=g.cyaw if not g.pilot else atan2(g.pcam.z.x,g.pcam.z.z)+PI
	var f=func(p):
		return Vector2(p.x-o.x,p.z-o.z).rotated(a)/rng*R
	for q in g.cities:
		if q.owner_id!=1 or g.known_nem:
			var v=f.call(q.position)
			if v.length()<R-4:
				draw_circle(c+v,3.6 if q.kind=="home" else 2.4,[Color("f0d09a"),Color("ff5a45"),INK,Color("a8dca0")][q.owner_id])
	for q in g.portals:
		var v=f.call(q.pos)
		if v.length()<R-4:
			draw_arc(c+v,4,0,TAU,16,Color(Data.DCOL[Data.AREAS[q.to].t]),1.6,true)
	for q in g.signals:
		if q.seen and not q.done:
			var v=f.call(q.pos)
			if v.length()<R-4:
				draw_rect(Rect2(c+v-Vector2(2,2),Vector2(4,4)),Color("c79bff"))
	for q in g.ships:
		if (q.side!=1 or g.known_nem) and not q.cloak:
			var v=f.call(q.position)
			if v.length()<R-3:
				draw_rect(Rect2(c+v-Vector2(1,1),Vector2(2,2)),[Color("7fd0ff"),Color("ff5a45"),Color("ff9a5c"),Color("a8dca0"),Color("b9a0ff")][q.side])
var test_fire=false
func edge(cam,p,vs):
	var q=cam.unproject_position(p)
	if not cam.is_position_behind(p) and Rect2(Vector2(60,100),vs-Vector2(120,240)).has_point(q):
		return [true,q,Vector2.ZERO]
	var l=cam.global_transform.affine_inverse()*p
	var dr=Vector2(l.x,-l.y).normalized()
	return [false,vs/2+Vector2(dr.x*vs.x*.37,dr.y*vs.y*.33),dr]
func arrow(e,dr,c,t):
	draw_colored_polygon(PackedVector2Array([e+dr*13,e+dr.orthogonal()*7,e-dr.orthogonal()*7]),c)
	txt(e-dr*22,t,c,15)
func draw_pilot(cam,vs):
	var p=g.pilot
	var f=g.fl
	var c=vs/2
	var B=p.global_basis.orthonormalized()
	var T=g.lock if g.lock!=null and is_instance_valid(g.lock) and g.lock.hp>0 else null
	# where she is pointing, and where you are looking
	var nose=p.position+B.z*120.0
	var on=f.guns_on()
	var rc=Color(1,.55,.35) if g.lock_on else Color(.8,.95,1) if on else Color(.6,.62,.66,.6)
	if not cam.is_position_behind(nose):
		var q=cam.unproject_position(nose)
		if q.distance_to(c)>26:
			draw_line(c+(q-c).normalized()*20,q-(q-c).normalized()*12,Color(.6,.8,1,.14),1.2,true)
		draw_arc(q,11,0,TAU,30,Color(.7,.9,1,.55),1.4,true)
	for a in 4:
		var dv=Vector2.from_angle(a*PI/2)
		draw_line(c+dv*8,c+dv*15,rc,1.8,true)
	draw_circle(c,1.8,rc)
	if g.hitm>0:
		for a in 4:
			var dv=Vector2.from_angle(PI/4+a*PI/2)
			draw_line(c+dv*9,c+dv*18,Color(1,.85,.6,g.hitm*5.0),2.4,true)
	# boost and special sit round the crosshair
	draw_arc(c,30,PI*.75,PI*1.25,24,Color(1,1,1,.10),3,true)
	draw_arc(c,30,PI*.75,PI*(.75+.5*f.tank/100.0),24,Color(1,.5,.35,.8) if f.hot else Color(.5,.85,1,.75),3,true)
	var sk=1.0-f.spec_t/f.SPEC[p.cls][1]
	draw_arc(c,30,PI*.25,-PI*.25,24,Color(1,1,1,.10),3,true)
	draw_arc(c,30,PI*.25,PI*(.25-.5*sk),24,Color(1,.8,.45,.85 if sk>=1.0 else .35),3,true)
	if T!=null and not cam.is_position_behind(T.global_position):
		var q=cam.unproject_position(T.global_position)
		var rr=(T.radius() if T is City else T.size()*.6)
		var k=clampf(cam.unproject_position(T.global_position+cam.global_basis.x*rr).distance_to(q)+7,15,190)
		var cc=Color(1,.5,.35,.95) if g.lock_on else Color(1,.72,.55,.5)
		for a in [[-1,-1],[1,-1],[1,1],[-1,1]]:
			var e=q+Vector2(a[0],a[1])*k
			draw_line(e,e-Vector2(a[0]*k*.35,0),cc,2,true)
			draw_line(e,e-Vector2(0,a[1]*k*.35),cc,2,true)
		bar(q+Vector2(0,k+8),clampf(k*1.6,36,120),T.hp/T.maxhp,Color("ff7a5c"))
		txt(q+Vector2(0,k+50),"hull %d   shield %d"%[T.hp,T.sh if T is Ship else 0],Color(1,.8,.7,.85),13)
		if T is Ship and T.sh>1:
			bar(q+Vector2(0,k+14),clampf(k*1.6,36,120),T.sh/T.maxsh,Color(.5,.7,1,.8))
		txt(q+Vector2(0,k+32),"%s  %d m"%[T.title,T.global_position.distance_to(p.position)*10],cc,15)
		if T is Ship and T.vel.length()>1.0:
			var ld=f.lead(T)
			if not cam.is_position_behind(ld):
				var u=cam.unproject_position(ld)
				draw_line(q,u,Color(cc,.25),1,true)
				draw_arc(u,7,0,TAU,20,Color(1,.9,.6,.95),2,true)
				draw_circle(u,1.8,Color(1,.9,.6))
	var L=f.foes(220.0)
	L.sort_custom(func(a,b): return a.position.distance_squared_to(p.position)<b.position.distance_squared_to(p.position))
	for o in L.slice(0,5):
		var e=edge(cam,o.position,vs)
		if not e[0]:
			arrow(e[1],e[2],Color("ff7a5c"),"%d"%(o.position.distance_to(p.position)*10))
		elif o!=T:
			draw_arc(e[1],5,0,TAU,4,Color(1,.45,.35,.8),1.5,true)
	# places
	var look=f.pointed()
	for s in f.places():
		var d=p.position.distance_to(s.p)-s.r
		if d<4.0 and s.r>6.0:
			continue
		var e=edge(cam,s.p,vs)
		var hot=look!=null and look.p==s.p or f.goal!=null and f.goal.p==s.p
		if e[0]:
			var a_=.9 if hot else .38
			draw_set_transform(e[1],PI/4)
			draw_rect(Rect2(-4,-4,8,8),Color(s.c,a_),false,1.5)
			draw_set_transform(Vector2.ZERO)
			if hot or d<60.0:
				txt(e[1]+Vector2(0,22),"%s  %d m"%[s.n,d*10],Color(s.c,maxf(a_,.6)),15)
		elif f.goal!=null and f.goal.p==s.p:
			arrow(e[1],e[2],s.c,"%d"%(d*10))
	if look!=null and f.goal==null and T==null:
		txt(c+Vector2(0,62),"G  Fly there",Color(look.c,.8),15)
	if f.scan>0.0:
		for k in g.rx.near(p.position,150.0):
			if k.find!="" and not cam.is_position_behind(k.p):
				var q=cam.unproject_position(k.p)
				draw_arc(q,9+2*sin(g.T*6),0,TAU,24,Color(1,.85,.4,minf(1.0,f.scan)),2,true)
	if f.run!=null and f.rings.size()>0:
		var n=f.rings[f.run.i%f.rings.size()].position
		var e=edge(cam,n,vs)
		if not e[0]:
			arrow(e[1],e[2],Color("ffc870"),"ring")
		var md=f.medals(f.ring_a)
		txt(Vector2(vs.x/2,150),"%.1f"%f.run.t,Color("ffe0a0"),40,true,FB)
		txt(Vector2(vs.x/2,176),"Ring %d of %d.  Gold %.0f  Silver %.0f  Bronze %.0f%s"%[f.run.i,f.rings.size(),md[0],md[1],md[2],"  Best %.1f"%f.best[str(f.ring_a)] if f.best.has(str(f.ring_a)) else ""],DIM,16)
	# her dashboard
	var b=Vector2(vs.x/2,vs.y-62)
	draw_style_box(sb(Color(.03,.028,.032,.82),Color(.3,.24,.18,.8),4,4),Rect2(b-Vector2(270,34),Vector2(540,84)))
	txt(b-Vector2(252,9),sname(p),INK,21,false,FB)
	var sp="%d m/s"%(p.vel.length()*10)
	txt(b+Vector2(252,0)-Vector2(F.get_string_size(sp,0,-1,20).x,9),sp,Color("9fd8ff"),20,false)
	for q in [["Hull",p.hp/p.maxhp,Color("f0b070") if p.hp>p.maxhp*.3 else Color("ff6a4a"),-202],["Shield",p.sh/maxf(1.0,p.maxsh),Color("7fb0ff"),-67],["Throttle",abs(g.throttle),Color("7fe0c0"),67],["Boost",f.tank/100.0,Color("ff8a6a") if f.hot else Color("9fd8ff"),202]]:
		bar(b+Vector2(q[3],10),118,q[1],q[2])
		txt(b+Vector2(q[3],32),q[0]+({"Hull":"  %d/%d"%[p.hp,p.maxhp],"Shield":"  %d/%d"%[p.sh,p.maxsh]}.get(q[0],"")),DIM if q[0] in ["Throttle","Boost"] else INK,15)
	txt(Vector2(vs.x/2,vs.y-104),"E  "+f.SPEC[p.cls][0]+("" if f.spec_t<=0 else "  %d"%ceil(f.spec_t)),Color(1,.82,.5,1.0 if f.spec_t<=0 else .45),16)
	if f.goal!=null:
		txt(Vector2(vs.x/2,104),"Autopilot: "+f.goal.n,Color("9fd8ff"),18)
	if g.T-p.hitT<.5 and p.sh<=0:
		draw_rect(Rect2(Vector2.ZERO,vs),Color(1,.2,.1,.10*(1.0-(g.T-p.hitT)*2.0)))

