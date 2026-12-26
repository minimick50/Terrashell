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
var room_b
var gbox
var gtitle
var gtext
var gstep
var gshow
var gwhat=""
var gmin=false
var spd_b
var shop=""
var drop=false
var droppan
const RAIL=[["missions","Missions","What wants doing","J"],["build","Build","Add bubbles to the network","B"],["city","Bubble","The bubble you've picked: grow it, build in it, join it up","C"],["fleet","Fleet","Your ships, their parts and the yard","N"],["paths","Empire","The map of places and the gates between them","U"],["site","Beyond","Planets, suns and galaxies",""],["research","Research","What your laboratories are working on","T"],["market","Market","Buy, sell and standing orders","K"],["council","Council","Taxes, neighbours, the Dominion and great works","L"],["crew","People","Your crew and what they've learned","I"],["journal","Journal","Deeds, strange places and what's happened","Y"]]
func top_plate():
	var st=plate(Color(.105,.090,.082,.97),Color(.045,.040,.042,.95),Color(0,0,0,0),6,1).duplicate()
	st.content_margin_left=14
	st.content_margin_right=12
	return st
const LADN=["City","Network","System","Galaxies"]
const ACC=Color("d9a25c")
const INK=Color("ece3d4")
const DIM=Color("9a9288")
func sb(c,b=Color(0,0,0,0),r=3,m=8,bw=1):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.border_color=b
	s.set_border_width_all(bw if b.a>0 else 0)
	s.set_corner_radius_all(r)
	s.set_content_margin_all(m)
	return s
var plates={}
var menu_theme
var rail_off=false
var badge={}
var res_b={}
var pause_b
var mtab="now"
var btab="grow"
var jtab="deeds"
var stab="view"
var picrow
var lused=[]
func knob(c):
	var im=Image.create(20,20,false,Image.FORMAT_RGBA8)
	for y in 20:
		for x in 20:
			var d=Vector2(x-9.5,y-9.5).length()
			im.set_pixel(x,y,Color(c.lightened(clampf((10.0-y)*.03,0.0,.3)) if d<6.8 else Color(.05,.04,.03),clampf(9.3-d,0.0,1.0)))
	return ImageTexture.create_from_image(im)
func plate(top_,bot,edge_,pad=8,rad=5,riv=false,w=48):
	# one piece of the interface, made as a small picture and stretched: lit from above, a brass edge, and rivets on the big ones
	var key="%s%s%s%d%d%s"%[top_,bot,edge_,pad,rad,riv]
	if plates.has(key):
		return plates[key]
	var im=Image.create(w,w,false,Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var dx=maxf(0.0,maxf(rad-x-.5,x+.5-(w-rad)))
			var dy=maxf(0.0,maxf(rad-y-.5,y+.5-(w-rad)))
			var d=rad-Vector2(dx,dy).length() if dx>0.0 and dy>0.0 else minf(minf(x+.5,w-x-.5),minf(y+.5,w-y-.5))
			if d<=0.0:
				im.set_pixel(x,y,Color(edge_,0.0))
				continue
			var c=top_.lerp(bot,float(y)/w)
			if d<1.6 and edge_.a>0.0:
				c=c.blend(edge_)
			elif d<2.7:
				c=c.lightened(.09) if y<w/2 else c.darkened(.22)
			c.a*=clampf(d,0.0,1.0)
			im.set_pixel(x,y,c)
	if riv:
		for q in [Vector2(8,8),Vector2(w-8,8),Vector2(8,w-8),Vector2(w-8,w-8)]:
			for y in range(-3,4):
				for x in range(-3,4):
					var l=Vector2(x,y).length()
					if l<2.7:
						im.set_pixel(int(q.x)+x,int(q.y)+y,Color(.52,.40,.25).lightened(clampf(-(x+y)*.09,0.0,.4)).darkened(clampf((x+y)*.12,0.0,.6)))
					elif l<3.5:
						im.set_pixel(int(q.x)+x,int(q.y)+y,Color(.02,.018,.018,.9))
	var st=StyleBoxTexture.new()
	st.texture=ImageTexture.create_from_image(im)
	st.set_texture_margin_all(14 if riv else rad+4)
	st.set_content_margin_all(pad)
	plates[key]=st
	return st
const EDGE=Color(.36,.28,.19)
func p_panel(pad=14):
	return plate(Color(.092,.080,.074,.96),Color(.044,.040,.042,.96),EDGE,pad,5,true)
func p_card(pad=10,on=false):
	return plate(Color(.150,.122,.092,.97) if on else Color(.130,.113,.103,.97),Color(.105,.085,.064,.97) if on else Color(.088,.077,.071,.97),ACC if on else Color(.25,.20,.155),pad,4)
func p_btn(k,pad=7):
	match k:
		"hover":
			return plate(Color(.36,.27,.17),Color(.22,.165,.11),Color("f0bd78"),pad,4)
		"down":
			return plate(Color(.16,.11,.06),Color(.30,.205,.11),ACC,pad,4)
		"off":
			return plate(Color(.082,.076,.074,.9),Color(.070,.065,.064,.9),Color(.17,.155,.145),pad,4)
		"on":
			return plate(Color(.44,.30,.14),Color(.29,.195,.09),Color("f0bd78"),pad,4)
		"go":
			return plate(Color(.36,.245,.115),Color(.225,.15,.07),ACC,pad,4)
	return plate(Color(.215,.178,.146),Color(.128,.108,.092),Color(.42,.325,.22),pad,4)
func dress_btn(b,kind="",pad=7):
	b.add_theme_stylebox_override("normal",p_btn(kind,pad))
	b.add_theme_stylebox_override("hover",p_btn("hover",pad))
	b.add_theme_stylebox_override("pressed",p_btn("down",pad))
	b.add_theme_stylebox_override("disabled",p_btn("off",pad))
	return b
func ico(k,sz=18,c=INK,tip=""):
	var r=TextureRect.new()
	r.texture=Icons.tex(k)
	r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size=Vector2(sz,sz)
	r.size_flags_vertical=SIZE_SHRINK_CENTER
	r.modulate=c
	r.tooltip_text=tip
	r.mouse_filter=MOUSE_FILTER_PASS if tip!="" else MOUSE_FILTER_IGNORE
	return r
func ico_btn(k,t,f,tip="",sz=20):
	var b=btn(t,f)
	b.icon=Icons.tex(k)
	b.expand_icon=false
	b.add_theme_constant_override("icon_max_width",sz)
	b.add_theme_constant_override("h_separation",7)
	b.tooltip_text=tip
	return b
func nice(n):
	# 12345 reads as 12,345
	var t=str(absi(int(n)))
	var o=""
	while t.length()>3:
		o=","+t.right(3)+o
		t=t.left(t.length()-3)
	return ("-" if n<0 else "")+t+o
func tag(t,x):
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",6)
	var l=lab(t,Color(.55,.52,.47),14)
	l.size_flags_horizontal=SIZE_SHRINK_BEGIN
	l.size_flags_vertical=SIZE_SHRINK_CENTER
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	l.custom_minimum_size.x=38
	h.add_child(l)
	h.add_child(x)
	return h
func chip(k,t,c=INK,tip="",ic=null):
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",sb(Color(.045,.04,.04,.75),Color(0,0,0,0),4,3))
	p.tooltip_text=tip if tip!="" else Data.RNAME.get(k,"")
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",4)
	h.mouse_filter=MOUSE_FILTER_IGNORE
	p.add_child(h)
	h.add_child(ico(k,16,ic if ic!=null else Color(Data.RCOL[k]) if Data.RCOL.has(k) else ACC))
	var l=Label.new()
	l.text=t
	l.add_theme_font_override("font",FB)
	l.add_theme_font_size_override("font_size",16)
	l.add_theme_color_override("font_color",c)
	h.add_child(l)
	return p
func chips(L):
	var h=HFlowContainer.new()
	h.add_theme_constant_override("h_separation",5)
	h.add_theme_constant_override("v_separation",4)
	h.size_flags_horizontal=SIZE_EXPAND_FILL
	for x in L:
		h.add_child(x)
	return h
func cost_chips(c):
	# what it costs, each in its own colour, red where you haven't enough
	var L=[]
	for k in c:
		if c[k]<=0:
			continue
		var ok=g.res.get(k,0.0)>=c[k]
		L.append(chip(k,nice(c[k]),INK if ok else Color("ff8a6a"),Data.RNAME[k]+("" if ok else ": %s short"%nice(ceili(c[k]-g.res.get(k,0.0))))))
	return chips(L)
func rate_chips(out_,use_):
	var L=[]
	for k in out_:
		L.append(chip(k,"+%.2f"%out_[k],Color("9fdc86"),"Makes %s, a second"%Data.RNAME[k].to_lower()))
	for k in use_:
		L.append(chip(k,"-%.2f"%use_[k],Color("e0a888"),"Uses %s, a second"%Data.RNAME[k].to_lower()))
	return L
func photo_(k,sz,rad=3):
	# a photograph in a thin brass frame. nothing at all if there isn't one
	var t=Icons.pic(k)
	if t==null:
		return null
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",sb(Color(.02,.02,.025),Color(.40,.31,.21),rad,2))
	p.size_flags_vertical=SIZE_SHRINK_BEGIN
	p.mouse_filter=MOUSE_FILTER_IGNORE
	var r=TextureRect.new()
	r.texture=t
	r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.custom_minimum_size=sz
	r.mouse_filter=MOUSE_FILTER_IGNORE
	p.add_child(r)
	return p
func banner(k,title,sub,h=128,c=INK):
	# the top of a panel: the thing itself, with its name across the bottom
	var p=photo_(k,Vector2(0,h))
	if p==null:
		body.add_child(lab(sub,ACC,18))
		return
	var o=VBoxContainer.new()
	o.alignment=BoxContainer.ALIGNMENT_END
	o.add_theme_constant_override("separation",-3)
	o.mouse_filter=MOUSE_FILTER_IGNORE
	var sh=TextureRect.new()
	var gt=GradientTexture2D.new()
	var gd=Gradient.new()
	gd.set_color(0,Color(.02,.018,.02,0.0))
	gd.set_color(1,Color(.02,.018,.02,.93))
	gd.set_offset(0,.35)
	gt.gradient=gd
	gt.fill_to=Vector2(0,1)
	sh.texture=gt
	sh.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sh.stretch_mode=TextureRect.STRETCH_SCALE
	sh.mouse_filter=MOUSE_FILTER_IGNORE
	p.add_child(sh)
	var m=MarginContainer.new()
	for q in ["left","right"]:
		m.add_theme_constant_override("margin_"+q,10)
	m.add_theme_constant_override("margin_bottom",5)
	m.mouse_filter=MOUSE_FILTER_IGNORE
	p.add_child(m)
	m.add_child(o)
	if title!="":
		o.add_child(lab(title,c,24,true))
	o.add_child(lab(sub,ACC,17))
	body.add_child(p)
func slim(f,col,h=6,w=0):
	var c=Control.new()
	c.custom_minimum_size=Vector2(w,h)
	c.size_flags_horizontal=SIZE_EXPAND_FILL
	c.size_flags_vertical=SIZE_SHRINK_CENTER
	c.mouse_filter=MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_rect(Rect2(0,0,c.size.x,h),Color(.03,.027,.027))
		c.draw_rect(Rect2(1,1,maxf(0.0,(c.size.x-2)*clampf(f,0.0,1.0)),h-2),col)
		c.draw_rect(Rect2(1,1,maxf(0.0,(c.size.x-2)*clampf(f,0.0,1.0)),1),col.lightened(.35)))
	return c
func good(f):
	return Color("8fd07a") if f>.66 else Color("e8c05a") if f>.33 else Color("ff7a5c")
func tabs_row(L,cur,f):
	# [key, words, number] along the top of a panel
	var h=HBoxContainer.new()
	h.set_meta("tabs",true)
	h.add_theme_constant_override("separation",4)
	for q in L:
		var b=btn(q[1]+("  %d"%q[2] if q.size()>2 and q[2]>0 else ""),func(): f.call(q[0]); refresh())
		dress_btn(b,"on" if q[0]==cur else "",6)
		if q[0]==cur:
			b.set_meta("tab_on",true)
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",17)
		if q[0]==cur:
			b.add_theme_color_override("font_color",Color("ffe3b0"))
		h.add_child(b)
	body.add_child(h)
	return h
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	size=get_viewport_rect().size
	mouse_filter=MOUSE_FILTER_IGNORE
	F=load("res://tex/BarlowCondensed-Medium.ttf")
	FB=load("res://tex/BarlowCondensed-SemiBold.ttf")
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var ft=Theme.new()
	ft.default_font=F
	ft.default_font_size=18
	ft.set_color("font_color","Label",INK)
	ft.set_stylebox("normal","Button",sb(Color(.13,.11,.10,.95),Color(.36,.28,.2),3,7))
	ft.set_stylebox("hover","Button",sb(Color(.24,.18,.12,.98),ACC,3,7))
	ft.set_stylebox("pressed","Button",sb(Color(.35,.24,.13),ACC,3,7))
	ft.set_stylebox("disabled","Button",sb(Color(.07,.065,.065,.9),Color(.16,.15,.14),3,7))
	ft.set_stylebox("focus","Button",StyleBoxEmpty.new())
	ft.set_color("font_color","Button",INK)
	ft.set_color("font_hover_color","Button",Color.WHITE)
	menu_theme=ft
	var t=Theme.new()
	t.default_font=F
	t.default_font_size=18
	t.set_color("font_color","Label",INK)
	t.set_stylebox("normal","Button",p_btn(""))
	t.set_stylebox("hover","Button",p_btn("hover"))
	t.set_stylebox("pressed","Button",p_btn("down"))
	t.set_stylebox("disabled","Button",p_btn("off"))
	t.set_stylebox("focus","Button",StyleBoxEmpty.new())
	t.set_color("font_color","Button",INK)
	t.set_color("font_hover_color","Button",Color.WHITE)
	t.set_color("font_disabled_color","Button",Color(.42,.4,.38))
	t.set_stylebox("panel","PanelContainer",p_panel())
	t.set_stylebox("panel","TooltipPanel",plate(Color(.12,.10,.09,.98),Color(.07,.062,.058,.98),ACC,8,4))
	t.set_color("font_color","TooltipLabel",INK)
	t.set_font("font","TooltipLabel",F)
	t.set_font_size("font_size","TooltipLabel",17)
	t.set_stylebox("scroll","VScrollBar",sb(Color(.03,.028,.028,.7),Color(0,0,0,0),4,3))
	t.set_stylebox("grabber","VScrollBar",sb(Color(.42,.32,.21),Color(0,0,0,0),4,3))
	t.set_stylebox("grabber_highlight","VScrollBar",sb(ACC,Color(0,0,0,0),4,3))
	t.set_stylebox("grabber_pressed","VScrollBar",sb(ACC,Color(0,0,0,0),4,3))
	t.set_stylebox("normal","LineEdit",sb(Color(.04,.036,.036),Color(.36,.28,.19),4,8))
	t.set_stylebox("focus","LineEdit",sb(Color(.05,.045,.042),ACC,4,8))
	t.set_stylebox("slider","HSlider",sb(Color(.03,.027,.027),Color(.3,.24,.17),4,4))
	t.set_stylebox("grabber_area","HSlider",sb(Color(.55,.39,.2),Color(0,0,0,0),4,4))
	t.set_stylebox("grabber_area_highlight","HSlider",sb(ACC,Color(0,0,0,0),4,4))
	var kb=knob(Color("d9a25c"))
	t.set_icon("grabber","HSlider",kb)
	t.set_icon("grabber_highlight","HSlider",knob(Color("ffdca0")))
	t.set_icon("grabber_disabled","HSlider",kb)
	t.set_font("normal_font","RichTextLabel",F)
	t.set_font("bold_font","RichTextLabel",FB)
	t.set_font_size("normal_font_size","RichTextLabel",18)
	t.set_font_size("bold_font_size","RichTextLabel",18)
	t.set_color("default_color","RichTextLabel",INK)
	theme=t
	topbar=PanelContainer.new()
	topbar.add_theme_stylebox_override("panel",top_plate())
	add_child(topbar)
	topbar.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",14)
	topbar.add_child(h)
	logo=Button.new()
	logo.text="TERRASHELL"
	logo.flat=true
	logo.focus_mode=FOCUS_NONE
	logo.tooltip_text="Hide or show the bar down the side"
	logo.add_theme_font_override("font",FB)
	logo.add_theme_font_size_override("font_size",24)
	for st in ["font_color","font_pressed_color","font_focus_color"]:
		logo.add_theme_color_override(st,ACC)
	logo.add_theme_color_override("font_hover_color",Color("ffdca0"))
	logo.pressed.connect(func(): g.play("click"); rail_off=not rail_off; refresh())
	logo.mouse_entered.connect(func(): g.play("hover"))
	h.add_child(logo)
	for k in Data.BAR:
		var r=HBoxContainer.new()
		r.add_theme_constant_override("separation",5)
		r.mouse_filter=MOUSE_FILTER_STOP
		r.mouse_default_cursor_shape=CURSOR_HELP
		var ri=ico(k,22,Color(Data.RCOL[k]))
		r.add_child(ri)
		var v=VBoxContainer.new()
		v.add_theme_constant_override("separation",-6)
		v.mouse_filter=MOUSE_FILTER_IGNORE
		r.add_child(v)
		var a=Label.new()
		a.add_theme_font_override("font",FB)
		var b=Label.new()
		b.add_theme_font_size_override("font_size",14)
		v.add_child(a)
		v.add_child(b)
		h.add_child(r)
		top[k]=a
		res_b[k]={r=r,rate=b,i=ri}
	var sp=Control.new()
	sp.size_flags_horizontal=SIZE_EXPAND_FILL
	h.add_child(sp)
	ladder=HBoxContainer.new()
	ladder.add_theme_constant_override("separation",0)
	h.add_child(ladder)
	var bb=ico_btn("inside","",func(): g.look_inside(),"Look inside a building",19)
	dress_btn(bb,"",6)
	ladder.add_child(bb)
	for i in 4:
		var b=ico_btn(["city","network","system","galaxy"][i],"",func(): g.jump(i),["Close to the city","The whole network","The star system","All five galaxies"][i]+"   Page Up and Page Down step through these",19)
		dress_btn(b,"",6)
		b.add_theme_font_size_override("font_size",16)
		ladder.add_child(b)
		lad.append(b)
	var sg=HBoxContainer.new()
	sg.add_theme_constant_override("separation",0)
	h.add_child(sg)
	pause_b=ico_btn("pause","",func(): g.speed=0.0 if g.speed>0 else 1.0; refresh(),"Pause, or carry on   P",19)
	dress_btn(pause_b,"",6)
	sg.add_child(pause_b)
	spd_b=ico_btn("play","1x",func(): g.speed=3.0 if g.speed==1.0 else 1.0; refresh(),"How fast time goes",16)
	dress_btn(spd_b,"",6)
	sg.add_child(spd_b)
	var ph_=ico_btn("photo","",func(): g.ph.open(),"Take a picture   O",19)
	dress_btn(ph_,"",6)
	sg.add_child(ph_)
	var mb=ico_btn("menu","",func(): menu(true),"Menu   Esc",19)
	dress_btn(mb,"",6)
	sg.add_child(mb)
	# the bar down the side: every part of the game, always one click away
	droppan=PanelContainer.new()
	droppan.add_theme_stylebox_override("panel",plate(Color(.092,.080,.074,.94),Color(.044,.040,.042,.94),EDGE,5,5))
	add_child(droppan)
	droppan.position=Vector2(8,60)
	tabbar=VBoxContainer.new()
	droppan.add_child(tabbar)
	tabbar.add_theme_constant_override("separation",3)
	for q in RAIL:
		var b=ico_btn(q[0],q[1],func(): show_panel("" if panel==q[0] else q[0]),q[2]+("   "+q[3] if q[3]!="" else ""),24)
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.add_theme_font_size_override("font_size",14)
		b.add_theme_constant_override("h_separation",0)
		dress_btn(b,"",4)
		b.custom_minimum_size=Vector2(68,50)
		tabbar.add_child(b)
		tabs[q[0]]=b
		b.set_meta("w",q[1])
		var bd=Label.new()
		bd.add_theme_font_override("font",FB)
		bd.add_theme_font_size_override("font_size",13)
		bd.add_theme_color_override("font_color",Color(.1,.06,.02))
		bd.add_theme_stylebox_override("normal",sb(Color("f0b45a"),Color(.12,.08,.04),9,0,1))
		bd.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		bd.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		bd.size=Vector2(20,18)
		bd.position=Vector2(46,2)
		bd.mouse_filter=MOUSE_FILTER_IGNORE
		bd.hide()
		b.add_child(bd)
		badge[q[0]]=bd
	side=PanelContainer.new()
	add_child(side)
	side.position=Vector2(94,60)
	side.custom_minimum_size=Vector2(418,0)
	var sv=VBoxContainer.new()
	side.add_child(sv)
	ptitle=Label.new()
	ptitle.add_theme_font_override("font",FB)
	ptitle.add_theme_font_size_override("font_size",28)
	ptitle.add_theme_color_override("font_color",ACC)
	ptitle.size_flags_horizontal=SIZE_EXPAND_FILL
	var th=HBoxContainer.new()
	sv.add_child(th)
	th.add_child(ptitle)
	var cx=ico_btn("close","",func(): show_panel(""),"Close   Esc",15)
	th.add_child(cx)
	var tl_=ColorRect.new()
	tl_.color=Color(ACC,.35)
	tl_.custom_minimum_size=Vector2(0,1)
	sv.add_child(tl_)
	var sc=ScrollContainer.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size=Vector2(418,560)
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
	picrow=HFlowContainer.new()
	picrow.add_theme_constant_override("h_separation",5)
	vb.add_child(picrow)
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
func knows():
	return g.gd.off or g.gd.step>=Guide.STEPS.size()
var slim_=false
func rail_fit():
	# folded to its icons until you point at it, once you know what they are
	var want_=knows() and droppan.visible and not droppan.get_global_rect().grow(4.0).has_point(g.pad.pointer())
	if want_==slim_:
		return
	slim_=want_
	for k in tabs:
		badge[k].position=Vector2(20,-3) if slim_ else Vector2(46,2)
		badge[k].scale=Vector2.ONE*(.82 if slim_ else 1.0)
	droppan.z_index=0 if slim_ else 2
	droppan.modulate.a=.88 if slim_ else 1.0
	droppan.reset_size()
var quiet_=false
var job_t=0.0
var low_={}
func bar_fit():
	# along the top: credits, and whatever is running out. the rest are pictures until you point at them, or open something that costs
	var want_=int(g.op.v.bar)==0 and knows() and panel=="" and not topbar.get_global_rect().grow(6.0).has_point(g.pad.pointer())
	var now_={}
	for k in top:
		var r=g.rate.get(k,0.0)+g.eco.flow.get(k,0.0)
		if k=="cr" or r<-.005 and g.res[k]/-r<(900.0 if low_.has(k) else 600.0):
			now_[k]=true
	if want_==quiet_ and now_.keys()==low_.keys():
		return
	quiet_=want_
	low_=now_
	topbar.add_theme_stylebox_override("panel",top_haze() if quiet_ else top_plate())
	for k in top:
		var show_=not quiet_ or low_.has(k)
		res_b[k].r.get_child(1).visible=show_
		res_b[k].i.modulate.a=1.0 if show_ else .55
var haze_=null
func top_haze():
	# no plate, only enough shade behind it to read by
	if haze_==null:
		var gr=Gradient.new()
		gr.set_color(0,Color(.02,.018,.022,.86))
		gr.set_color(1,Color(.02,.018,.022,0.0))
		var tx=GradientTexture2D.new()
		tx.gradient=gr
		tx.fill_from=Vector2(0,0)
		tx.fill_to=Vector2(0,1)
		tx.width=4
		tx.height=64
		haze_=StyleBoxTexture.new()
		haze_.texture=tx
		haze_.content_margin_left=14
		haze_.content_margin_right=12
		var p_=top_plate()
		haze_.content_margin_top=p_.get_margin(SIDE_TOP)
		haze_.content_margin_bottom=p_.get_margin(SIDE_BOTTOM)
	return haze_
var fitw=0.0
var fitx=100.0
func short(n):
	return "%.2fm"%(n/1e6) if n>=1e6 else "%.1fk"%(n/1e3) if n>=1e4 else "%d"%n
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
	l.text=g.pad.words(t) if g!=null else t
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
		dress_btn(b,"on")
		b.add_theme_color_override("font_color",Color("ffe3b0"))
	return b
func short_of(c):
	# what's missing, in so many words, so a greyed-out button always says why
	var a=[]
	for k in c:
		if g.res.get(k,0.0)<c[k]:
			a.append("%d %s"%[ceili(c[k]-g.res.get(k,0.0)),Data.RNAME[k].to_lower()])
	return "" if a.is_empty() else "Short of "+" and ".join([", ".join(a.slice(0,a.size()-1)),a[-1]] if a.size()>1 else a)+"."
func costs(c):
	var a=[]
	for k in c:
		if c[k]>0:
			a.append("%s %d"%[Data.RNAME[k].to_lower(),c[k]])
	return ", ".join(a)
func card(title,desc,cost,btext,f,dis=false,extra="",pic=null,sel_=false):
	# one thing you can look at or do. cost is a table of goods, or plain words
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",p_card(9,sel_))
	var o=HBoxContainer.new()
	o.add_theme_constant_override("separation",10)
	p.add_child(o)
	if pic is String:
		var ph=photo_(pic,Vector2(96,74))
		if ph!=null:
			o.add_child(ph)
	elif pic is Array:
		# [icon, colour] on a small plate
		var ip=PanelContainer.new()
		ip.add_theme_stylebox_override("panel",sb(Color(.045,.04,.04,.8),Color(.30,.235,.17),4,7))
		ip.size_flags_vertical=SIZE_SHRINK_BEGIN
		ip.add_child(ico(pic[0],26,pic[1]))
		o.add_child(ip)
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",3)
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	o.add_child(v)
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",5)
	v.add_child(h)
	h.add_child(lab(title,INK,20,true))
	if btext!="":
		var b=btn(btext,f,dis)
		dress_btn(b,"go")
		b.size_flags_vertical=SIZE_SHRINK_BEGIN
		h.add_child(b)
	if desc!="":
		v.add_child(lab(desc,Color("aaa195"),16))
	if extra!="":
		v.add_child(lab(extra,Color("8fc8e8"),16))
	if cost is Dictionary:
		if not cost.is_empty():
			v.add_child(tag("Costs",cost_chips(cost)))
	elif cost!="":
		v.add_child(lab(cost,ACC,16))
	p.set_meta("v",v)
	p.set_meta("h",h)
	body.add_child(p)
	return p
func key_panel(k):
	for q in RAIL:
		if q[3]==k and tabs[q[0]].visible:
			g.play("click")
			return show_panel("" if panel==q[0] else q[0])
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
	for k in g.ind.outs(c):
		s+="+%.2f %s  "%[g.ind.outs(c)[k]*m*c.eff,Data.RNAME[k].to_lower()]
	for k in g.ind.uses(c):
		s+="-%.2f %s  "%[g.ind.uses(c)[k]*m*c.eff,Data.RNAME[k].to_lower()]
	return s+"per second"
func guide_box():
	gbox=PanelContainer.new()
	gbox.add_theme_stylebox_override("panel",plate(Color(.125,.105,.088,.96),Color(.060,.052,.050,.96),Color(ACC,.8),12,5))
	add_child(gbox)
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",3)
	gbox.add_child(v)
	var h=HBoxContainer.new()
	v.add_child(h)
	var nl=lab("NEXT",ACC,14,true)
	h.add_child(nl)
	gstep=lab("",DIM,13)
	gstep.size_flags_horizontal=SIZE_EXPAND_FILL
	gstep.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(gstep)
	var mb=Button.new()
	mb.text="–"
	mb.flat=true
	mb.tooltip_text="Fold this card away, or open it again"
	mb.custom_minimum_size=Vector2(26,22)
	mb.pressed.connect(func(): gmin=not gmin; mb.text="+" if gmin else "–"; guide_upd())
	h.add_child(mb)
	gtitle=lab("",INK,20,true)
	gtitle.autowrap_mode=TextServer.AUTOWRAP_OFF
	v.add_child(gtitle)
	gtext=lab("",Color("aaa195"),16)
	gtext.custom_minimum_size.x=330
	v.add_child(gtext)
	var r=HBoxContainer.new()
	v.add_child(r)
	gshow=dress_btn(btn("Show me",func(): g.gd.go(gwhat)),"go")
	r.add_child(gshow)
	r.add_child(btn("Skip the tutorial",func(): g.gd.off=true; guide_upd()))
	r.get_child(1).name="skip"
	var nn=btn("Not now",func(): g.gd.not_now(); guide_upd())
	nn.name="later"
	nn.tooltip_text="Put this aside for twenty minutes and see what else there is"
	r.add_child(nn)
func guide_upd():
	if gbox==null:
		return
	var on=g.started and g.pilot==null and menu_n==null and not g.room.on and not g.bay.on and g.gt.f==null and not card_ev.visible
	var was=gbox.visible
	gbox.visible=on
	if not on:
		return
	gbox.modulate.a=1.0 if was else 0.0
	var n=g.gd.next()
	gtitle.text=n[0]
	var gw_=g.pad.words(n[1])
	gtext.text=gw_
	gtext.custom_minimum_size=Vector2(330,F.get_multiline_string_size(gw_,HORIZONTAL_ALIGNMENT_LEFT,328,16).y+3)
	gwhat=n[2]
	gstep.text=n[3]
	var calm=gmin or (n[3]=="" and not gbox.get_global_rect().grow(6.0).has_point(g.pad.pointer()))
	gshow.visible=n[2]!="" and not calm
	gtext.visible=not calm
	var sk=gbox.get_child(0).get_child(3).get_node_or_null("skip")
	if sk:
		sk.visible=n[3]!="" and not gmin
	var nl=gbox.get_child(0).get_child(3).get_node_or_null("later")
	if nl:
		nl.visible=g.gd.can_wait()
	gbox.get_child(0).get_child(3).visible=not calm
	gbox.get_child(0).get_child(0).visible=gmin or not calm
	if calm and not gmin:
		gtitle.text="Next:  "+n[0]
	gtitle.add_theme_font_size_override("font_size",18 if calm else 20)
	gbox_fit()
func gbox_fit():
	# only as big as what's in it. the words settle a frame late, so this is looked at every frame
	var want_=gbox.get_combined_minimum_size()
	var vs=get_viewport_rect().size
	var at=Vector2(vs.x-want_.x-18,vs.y-want_.y-226)
	if gbox.size.is_equal_approx(want_) and gbox.position.is_equal_approx(at):
		return
	gbox.reset_size()
	gbox.position=at
func refresh():
	if g==null or body==null:
		return
	g.pad.made=Engine.get_process_frames()
	g.sel=g.sel.filter(func(x): return g.valid(x))
	if g.started:
		var nb_=g.total_bubbles()
		var op={market=nb_>=3,paths=nb_>=4 or g.known_nem or g.wd.opened()>1,site=g.unlocked>=2,research=nb_>=3,council=nb_>=5,fleet=nb_>=2}
		for k in op:
			if op[k] or g.stats_.has("tab_"+k):
				tabs[k].show()
				g.stats_["tab_"+k]=1
			else:
				tabs[k].hide()
	for k in tabs:
		dress_btn(tabs[k],"on" if k==panel else "",4)
		tabs[k].add_theme_color_override("font_color",Color("ffe3b0") if k==panel else INK)
	if g.started:
		badges()
	var on=g.started and g.pilot==null and menu_n==null and not g.room.on
	topbar.visible=g.started and not g.room.on
	if room_b==null:
		room_b=btn("Leave",func(): g.room.close())
		add_child(room_b)
		room_b.position=Vector2(24,20)
	room_b.visible=g.room.on
	droppan.visible=on and not rail_off and not g.bay.on
	droppan.reset_size()
	side.position.x=12.0 if rail_off or g.bay.on else 56.0 if knows() else 94.0
	side.visible=on and panel!=""
	ladder.visible=on and not g.bay.on
	card_ev.visible=on and g.ev!=null
	topbar.visible=g.started and not g.room.on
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
	sel_pics()
	if n>0:
		order_row.add_child(dress_btn(btn(g.pad.words("Fly this ship  F"),func(): g.enter_pilot(g.sel[0])),"go"))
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
const BGROUP=[["Make things",["mining","foundry","ice","farm","energy"]],["Wealth, people and ideas",["garden","research"]],["War",["shipyard","military"]]]
func p_build():
	if g.mine().is_empty():
		return p_found(g.view)
	var par=g.home_of(g.sel_city)
	if par==null:
		par=g.seat()
	ptitle.text="Build"
	var sp=g.specialists(par)
	var room_=g.slot_max(par)-g.slots(par)
	if room_>0:
		body.add_child(lab("New bubbles join %s, which has room for %d more. Every different kind beside it adds 2%% to its output."%[par.title,room_],Color("aaa195"),16))
	else:
		card("%s is full"%par.title,"Pick another Home City, or build a new one: nine more bubbles can join it.","","",Callable(),false,"",["home",Color("ffb08a")])
	if g.cur!=0 and not g.wd.supplied(g.cur):
		body.add_child(lab("Supplies aren't getting through. Nothing can be built here until a convoy arrives.",Color("ff9a7a"),17))
	# what the empire is running short of, so the right card is obvious
	var need=g.gd.short_of(240.0)
	if g.res.get("glass",0.0)<24.0 and g.rate.get("glass",0.0)<.25:
		body.add_child(lab("Nearly out of glass, and every bubble needs some. Buy it at the Market, or put a second Foundry on the Glassworks.",Color("ffb08a"),17))
	if need.size()>0:
		body.add_child(lab("Running short of %s. Build %s."%[" and ".join(need.map(func(k): return Data.RNAME[k].to_lower())),", ".join(need.map(func(k): return Guide.FIX[k]))],Color("ffb08a"),16))
	if g.cur!=0:
		body.add_child(lab("Out here you pay the credits now. The rest is brought from home, and the bubble opens when it's all arrived.",Color("8fc8e8"),16))
		great_work(g.cur)
	var allowed=Data.SPECIAL if g.cur==0 else Data.place(g.cur).kinds
	for G in BGROUP:
		var ks=G[1].filter(func(k): return k in allowed)
		if ks.is_empty():
			continue
		head(G[0])
		for k in ks:
			build_card(k,par,sp)
	if g.cur==0:
		head("A new capital")
		var hc=g.build_cost("home")
		card("Home City","A second capital. Nine more bubbles can join it.",hc,"Build",func(): g.build("home",par); refresh(),not g.can_here(hc),"","c_home")
	body.add_child(lab("%d bubbles here, %d in all"%[g.mine().size(),g.total_bubbles()],DIM,15))
func build_card(k,par,sp):
	var c=g.build_cost(k)
	var d=Data.CITY[k]
	var has=sp.filter(func(q): return q.kind==k).size()
	var pay=Data.PAY[g.tier_()]*(1.0+g.gr.v("out"))
	var mk={}
	for q in d.out:
		mk[q]=d.out[q]*pay
	var full=g.slots(par)>=g.slot_max(par)
	var p=card(d.name+("   %d here"%has if has else ""),d.desc,c,"Build",func(): g.build(k,par); refresh(),full or not g.can_here(c),"","c_"+k)
	var v=p.get_meta("v")
	var r=tag("Makes",chips(rate_chips(mk,d.use)))
	v.add_child(r)
	v.move_child(r,v.get_child_count()-2)
func p_found(i):
	ptitle.text="Build"
	body.add_child(lab(Data.AREAS[i].name,INK,24,true))
	body.add_child(lab("Nobody lives here yet. Send a colony ship from home and your empire reaches this far.",DIM,17))
	found_card(i)
func found_card(i):
	var w=g.wd.found_why(i)
	var c=g.wd.found_cost(i)
	var P=Data.place(i)
	var ks=", ".join(P.get("kinds",[]).map(func(k): return Data.CITY[k].name))
	if w=="You're already there.":
		return
	card("Outpost","A colony ship flies there through the gates. Raiders will notice it, so send an escort if the road is rough.",c,"Send",func(): g.wd.found(i); refresh(),w!="" or not g.can(c),w)
	if ks!="":
		body.add_child(lab("What can be built there: %s."%ks,DIM,16))
	if P.get("nm","")!="":
		body.add_child(lab("Its great work: %s. %s"%[P.nm,P.d],Color("8fc8e8"),16))
func great_work(i):
	var P=Data.place(i)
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
	card(P.nm,"Can only be built here. "+P.d,c,"Build",func(): g.wd.work(i); refresh(),why!="" or not g.can(c),why)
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
	banner("c_"+c.kind if c.owner_id!=1 else "","","%s, level %d%s"%[d.name,c.level,{0:"",1:", Crimson Dominion",3:", independent"}.get(c.owner_id,"")],118)
	var r=row([])
	r.add_child(ico("heart",16,good(c.hp/c.maxhp),"Health"))
	r.add_child(slim(c.hp/c.maxhp,good(c.hp/c.maxhp),8))
	var hl=lab("%d of %d"%[c.hp,c.maxhp],INK,16)
	hl.size_flags_horizontal=SIZE_SHRINK_END
	hl.autowrap_mode=TextServer.AUTOWRAP_OFF
	r.add_child(hl)
	if c.owner_id!=0:
		body.add_child(lab(d.desc,Color("aaa195"),17))
		body.add_child(btn("Go to it",func(): g.focus(c)))
		return
	if c.fix>0:
		card("Being rebuilt","About %d seconds to go."%(c.fix/g.mend_rate()),"","",Callable(),false,"",["tools",ACC])
		return
	if c.dead:
		var rc=g.relight_cost(c)
		card("Gone dark","The glass has gone, and nobody lives here now. Rebuilding takes about %d seconds.%s"%[(40+14*c.level)/g.mend_rate(),"" if g.op.v.gov_fix>=10.0 else " %s will see to it as soon as there's enough."%c.gov.get("n","The governor")],rc,"Rebuild",func(): g.relight(c); refresh(),not g.can(rc),"",["warn",Color("ff8a6a")])
		return
	if c.hp<c.maxhp*.995:
		var pc=g.patch_cost(c)
		card("Cracked glass","Damage slows everything inside.%s"%(" Output is at %d%%."%(100*g.health(c))),{} if c.rep else pc,"Crews at work" if c.rep else "Repair",func(): g.patch(c); refresh(),c.rep or not g.can(pc),"Waiting for the shooting to stop." if c.rep and g.T-c.hit_at<8 else "",["warn",Color("ffb08a")])
	var mk={}
	var us={}
	var m=g.mult(c)
	if not c.need.is_empty():
		var nd_={}
		for k in c.need:
			nd_[k]=ceili(c.need[k])
		card("Growing to level %d"%(c.level+1) if c.up else "Being built","Waiting for deliveries, %d%% here. Your haulers and the supply convoys bring them from home."%int(100.0*(1.0-g.ind.left(c))),nd_,"",Callable(),false,"",["fleet",ACC])
		if not c.up:
			return
	var idle_=c.fit>0.0 or g.ind.idle(c,g.cur)
	var ou=g.ind.outs(c)
	var ue=g.ind.uses(c)
	for k in ou:
		mk[k]=0.0 if idle_ else ou[k]*m*c.eff
	for k in ue:
		us[k]=0.0 if idle_ else ue[k]*m*c.eff
	var rl=rate_chips(mk,us)
	rl.append(chip("mood","%d%%"%c.mood,good(c.mood/100.0),"Mood: "+("thriving" if c.mood>75 else "content" if c.mood>50 else "restless" if c.mood>30 else "miserable"),good(c.mood/100.0)))
	body.add_child(chips(rl))
	if c.fit>0.0:
		body.add_child(lab("Changing over. %d seconds to go."%ceili(c.fit),ACC,17))
	elif idle_:
		body.add_child(lab("Stopped. There's nowhere left to put %s."%" or ".join(ou.keys().map(func(k): return Data.RNAME[k].to_lower())),Color("ff9a7a"),17))
	elif c.eff<.95:
		body.add_child(lab("Running at %d%%. It is short of %s."%[c.eff*100," or ".join(ue.keys().map(func(k): return Data.RNAME[k].to_lower()))],Color("ff9a7a"),17))
	var open_=int(g.gr.dist_open(c))
	tabs_row([["grow","Grow",open_],["roads","Roads"],["about","People",int(g.gr.gov_open(c)>0)]],btab,func(k): btab=k)
	match btab:
		"grow":
			city_grow(c)
		"roads":
			p_roads(c)
		"about":
			city_about(c)
func city_work(c):
	# what it works on. one choice, changed whenever you like
	var L=g.ind.lines(c)
	if L.size()<2:
		return
	head("What it works on","tools")
	for j in L.size():
		var l=L[j]
		var nat=l.has("nat")
		var own=g.ind.native(g.wd.area_of(c))
		if nat and own=="":
			continue
		var why=g.ind.line_why(c,j)
		var o=Data.CITY[c.kind].out if j==0 else {own:l.out.nat} if nat else l.out
		var u=Data.CITY[c.kind].use if j==0 else l.use
		var ic_=own if nat else l.ic
		var p=card(Data.RNAME[own] if nat else l.n,l.d,"","" if c.line==j else "Change over",func(): g.ind.set_line(c,j); refresh(),why!="" or not g.can(g.ind.line_cost()),why,[ic_,Color(Data.RCOL[ic_])],c.line==j)
		p.get_meta("v").add_child(chips(rate_chips(o,u)))
	body.add_child(lab("Changing over costs %s and takes under a minute."%costs(g.ind.line_cost()),DIM,15))
func city_wants(c):
	var W=g.ind.wants(c)
	if W.is_empty():
		return
	head("What people want","heart")
	var L=[]
	for i in W.size():
		var ok=c.comf>float(i)+.6
		L.append(chip(W[i][0],Data.RNAME[W[i][0]],Color("8fd07a") if ok else Color("ff9a7a"),"They have it: +4% output and a better mood" if ok else "They want %s"%W[i][2]))
	body.add_child(chips(L))
	var no=g.ind.grow_why(c)
	if no!="":
		body.add_child(lab(no+" It won't grow until they have it.",Color("ffb08a"),16))
func city_grow(c):
	if g.gr.dist_open(c):
		var D=Grow.DIST[c.kind][c.dist.size()]
		pick_card("Room for a new district. Choose one; the choice is permanent." if c.dist.size()<3 else "It has mastered its trade. Choose what it's known for; the choice is permanent.",D,func(i): g.gr.grow(c,i); refresh())
	elif c.level<g.level_max():
		var u=g.up_cost(c)
		card("Upgrade to level %d"%(c.level+1),"+12% output, a stronger shell"+(", and a new district to choose." if (c.level+1)%2==0 and c.level<6 and Grow.DIST.has(c.kind) else ", and a mastery to choose: something the whole empire feels." if c.level==7 and Grow.DIST.has(c.kind) else ". It'll be the finest of its kind, and every other %s will work 2%% better for it."%Data.CITY[c.kind].name if c.level==9 else "."),u,"Upgrade",func(): g.upgrade(c); refresh(),not g.can_here(u) or not c.need.is_empty() or g.ind.grow_why(c)!="","",["up",Color("9fdc86")])
	elif c.level<10:
		body.add_child(lab("Level %d opens when you reach the %s galaxy."%[c.level+1,["second","third","fourth","fifth"][clampi(c.level-6,0,3)]],DIM,16))
	city_wants(c)
	city_work(c)
	blds_section(c)
	if Data.MECHS.has(c.kind):
		var M=Data.MECHS[c.kind]
		var mr=g.mech_room(c)
		head("Mechs  %d of %d"%[c.mechs,mr] if mr>0 else "Mechs","mech")
		if c.mechs<mr:
			var mc=g.mech_cost(c)
			card("Build a %s"%M[0],"A working mech for this bubble. "+M[1]+" Each one adds the same again.",mc,"Build",func(): g.add_mech(c); refresh(),not g.can(mc),"",["mech",ACC])
		elif mr==0:
			body.add_child(lab("%s can work here from level 3. %s"%[Data.An(M[0]),M[1]],DIM,16))
		else:
			body.add_child(lab("%d %s%s at work. %s"%[c.mechs,M[0],"s" if c.mechs>1 else "",M[1]],Color("8fc8e8"),16))
	if c.kind=="shipyard":
		body.add_child(dress_btn(btn("Build ships and parts",func(): ftab="yard"; hship=null; show_panel("fleet")),"go"))
	if Data.FORMS.has(c.kind):
		body.add_child(btn("Rebuild it to the other design",func(): c.reform(); g.play("build"); refresh()))
func city_about(c):
	person_row("g%d"%(abs(hash(c.gov.n))%10),c.gov.n,"Governor, rank %d. %s: %s"%[g.gr.gov_rank(c),People.TRAIT[c.gov.t][0],People.TRAIT[c.gov.t][1]],"Mood %d%%, %s"%[c.mood,"thriving" if c.mood>75 else "content" if c.mood>50 else "restless" if c.mood>30 else "miserable"])
	if g.gr.gov_open(c)>0:
		var n_=c.gov.get("pk",[]).size()
		pick_card("%s has learned something. Which was it?"%c.gov.n,Grow.GOVX[n_],func(i): g.gr.gov_take(c,i); refresh())
	body.add_child(lab(Data.CITY[c.kind].desc,Color("aaa195"),17))
	var got=[]
	for i in c.dist.size():
		got.append(Grow.DIST[c.kind][i][c.dist[i]])
	var gp=c.gov.get("pk",[])
	for i in gp.size():
		got.append(Grow.GOVX[i][int(gp[i])])
	if got.size():
		head("What it has become","star")
	for q in got:
		body.add_child(lab("%s: %s"%[q[0],g.gr.fx_text(q[2])],Color("8fc8e8"),16))
	if c.kind=="home":
		head("Bubbles that belong to it","network")
		for q in g.specialists(c):
			var b=btn("%s, level %d"%[q.title,q.level],func(): g.select(q); g.focus(q))
			b.icon=Icons.pic("c_"+q.kind)
			b.add_theme_constant_override("icon_max_width",54)
			b.alignment=HORIZONTAL_ALIGNMENT_LEFT
			body.add_child(b)
	elif g.home_of(c):
		var h=g.home_of(c)
		body.add_child(btn("Go to "+h.title,func(): g.select(h); g.focus(h)))
	body.add_child(btn("Zoom in",func(): g.focus(c)))
func blds_section(c):
	var B=g.bl
	var L=B.list(c)
	head("Buildings  %d of %d"%[L.size(),Builds.SLOTS],"inside")
	for i in L.size():
		var id=L[i]
		var T_=Builds.T[id]
		var p=card(T_.name,T_.d,"","Look inside",func(): g.room.open(c,id),false,B.text(id),"b_"+id,true)
		p.get_meta("h").add_child(ico_btn("close","",func(): B.pull(c,i),"Pull it down and free the place",13))
	if L.size()>=Builds.SLOTS:
		body.add_child(lab("Every place is taken. Pull one down to build something else.",DIM,15))
		return
	var opts=Builds.T.keys().filter(func(k): return B.known(k) and not k in L)
	for id in opts:
		var T_=Builds.T[id]
		var k_=B.cost(c,id)
		card(T_.name,T_.d,k_,"Build",func(): B.build(c,id),not g.can(k_),B.text(id),"b_"+id)
	var lk=Builds.T.keys().filter(func(k): return not B.known(k) and (not Data.TECH[Builds.T[k].need].has("theme") or g.theme_known(Data.TECH[Builds.T[k].need].theme)))
	if lk.size()>0:
		body.add_child(lab("Still to research: "+", ".join(lk.map(func(k): return Builds.T[k].name))+".",Color(.55,.52,.48),15))
func p_roads(c):
	var R=g.rd2
	var L=R.of(c)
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
		card("New road to "+o.title,"",k,"Build",func(): R.lay(c,o); refresh(),not g.can(k))
func road_card(l,c):
	var R=g.rd2
	R.info(l)
	var o=R.other(l,c)
	if o.owner_id!=0:
		return
	if l.hp<=0:
		var f=R.fix_cost(l)
		card("To "+o.title,"Cut.","" if l.cut>0 else f,"Being mended" if l.cut>0 else "Mend",func(): R.fix(l); refresh(),l.cut>0 or not g.can(f))
		return
	var k=R.cost(l)
	card("To "+o.title,Roads.KIND[l.lv][0]+". "+Roads.KIND[l.lv][1],"" if l.lv>=3 else k,"" if l.lv>=3 else "Make it a "+Roads.KIND[l.lv+1][0].to_lower() if l.lv==1 else "Make it an express",func(): R.upgrade(l); refresh(),l.lv>=3 or not g.can(k))
func sname(h):
	return "The "+h.nm.trim_prefix("The ") if h.nm!="" else h.title
func p_fleet():
	ptitle.text="Fleet"
	var H=g.hg
	if not is_instance_valid(hship) or hship.hp<=0 or not hship in g.all_ships():
		hship=null
	if hship is Mem:
		hship=g.wd.real(hship)
	if hship!=null:
		return p_ship(hship)
	if not g.bay.on:
		var bs_=g.all_ships().filter(func(q): return Hangar.SLOTS.has(q.cls) and q.drone==null)
		if bs_.size()>0:
			bs_.sort_custom(func(a,b): return int(a.title=="Wayfarer")>int(b.title=="Wayfarer"))
			body.add_child(btn("Visit the hangar",func(): g.bay.open(bs_[0])))
	body.add_child(chips([chip("sword","%d of %d"%[g.hulls(),g.hull_max()],INK,"Warships, and how many you can build"),chip("berth","%d of %d"%[g.cap_used(),g.cap_max()],INK if g.cap_used()<=g.cap_max() else Color("ff8a6a"),"Berths taken"),chip("crew","%d"%H.hands,INK,"People who would sign on"),chip("cr","-%.1f"%(g.eco.upkeep()*max(.4,1.0+g.gr.v("upkeep"))),Color("e0a888"),"Wages and fuel, a second")]))
	tabs_row([["fleets","Fleets"],["ships","Ships",H.lost.filter(func(q): return q.has("need")).size()],["shop","Workshop"],["yard","Build"]],ftab,func(k): ftab=k)
	match ftab:
		"fleets":
			p_fleets()
		"ships":
			p_ships()
		"shop":
			p_shop()
		"yard":
			p_yard()
# ---- fleets: who they are, what they're doing, and what you'd like done
var fsel=0
func fl_chips(n,L):
	var c=[chip("fleet",str(L.size()),INK,"Warships in it"),chip("sword",nice(int(g.ad.might(L))),INK,"Strength as it is now")]
	var by={}
	for s in L:
		by[s.cls]=int(by.get(s.cls,0))+1
	var w=[]
	for k in ["flagship","carrier","cruiser","monitor","frigate","destroyer","corvette"]:
		if by.has(k):
			w.append("%d %s"%[by[k],Data.SHIP[k].name.to_lower()+("" if by[k]==1 else "s")])
	return [chips(c),", ".join(w.slice(0,3))]
func p_fleets():
	var A=g.ad
	if fsel>0 and A.F.has(fsel):
		return p_one_fleet(fsel)
	fsel=0
	var lo=A.loose()
	if A.F.is_empty():
		body.add_child(lab("Put warships in a fleet, tell it what you want done, and it sees to the rest: what to go for next, when to mend, and calling the settlers in behind it.",DIM,16))
	for n in A.F:
		var f=A.F[n]
		var L=A.ships(n)
		var c=card(f.nm,f.st if f.st!="" else "Standing by.","","Orders",func(): fsel=n; refresh(),false,"",["star",Color(Admiral.COL[n])],true)
		var v=c.get_meta("v")
		if L.size()>0:
			v.add_child(slim(L.reduce(func(x,s): return x+s.hp,0.0)/maxf(1.0,L.reduce(func(x,s): return x+s.maxhp,0.0)),Color(Admiral.COL[n]),6))
			v.add_child(fl_chips(n,L)[0])
	if A.can_guard():
		card("Leave a guard at home","A few of your smaller ships stay in %s and see to raiders by themselves, wherever they turn up. The rest are free to go."%Data.GAL[0].name,"","Do it",func(): A.home_guard(); refresh(),false,"",["shield",ACC])
	if A.free_()>0:
		var se=g.sel.filter(func(s): return is_instance_valid(s) and g.warship(s))
		if se.size()>0:
			body.add_child(btn("A new fleet from the %d selected"%se.size(),func(): fsel=A.form(se); refresh()))
		if lo.size()>0:
			body.add_child(btn("A new fleet from the %d warships without one"%lo.size(),func(): fsel=A.form(lo); refresh()))
		if lo.size()>=8:
			body.add_child(btn("Two fleets, half each",func(): lo.sort_custom(func(a,b): return a.maxhp>b.maxhp); A.form(lo.filter(func(s): return lo.find(s)%2==0)); A.form(lo.filter(func(s): return lo.find(s)%2==1)); refresh()))
	if lo.is_empty() and A.F.is_empty():
		body.add_child(lab("You have no warships yet. Build some at a Shipyard.",Color("ffb08a"),16))
func p_one_fleet(n):
	var A=g.ad
	var f=A.F[n]
	var L=A.ships(n)
	var k_=Data.gal_of(A.where(n)) if L.size()>0 else 0
	row([btn("All fleets",func(): fsel=0; refresh()),btn("Select them  %d"%n,func(): g.select(null); pick_fleet(n)),btn("Go to them",func(): g.wd.go_look(A.where(n)),L.is_empty())])
	body.add_child(lab(f.nm,Color(Admiral.COL[n]),24,true))
	body.add_child(lab(f.st if f.st!="" else "Standing by.",INK,17))
	if L.size()>0:
		var q=fl_chips(n,L)
		body.add_child(q[0])
		if q[1]!="":
			body.add_child(lab(q[1].left(1).to_upper()+q[1].substr(1)+".",DIM,16))
		body.add_child(slim(L.reduce(func(x,s): return x+s.hp,0.0)/maxf(1.0,L.reduce(func(x,s): return x+s.maxhp,0.0)),Color(Admiral.COL[n]),8))
	head("Orders","fleet")
	for h in g.hs.H:
		fl_order(n,"hunt",h.id,"Meet %s"%h.nm,g.hs.line(h),"warn")
	for h in g.plo.V:
		fl_order(n,"hunt",h.id,"%s %s"%["Walk with" if h.kd=="walk" and g.plo.Q[h.pl].kind else "Stop" if h.kd in ["walk","audit","mother","beast","king"] else "Break up" if h.kd=="moot" else "Go after",h.nm],g.plo.line(h),"warn")
	for r in Data.REG.size():
		var R=Data.REG[r]
		if not g.gal_known(R.k) or not R.areas.any(func(i): return g.wd.has(i)) or not R.areas.any(func(i): return g.fn.wild(i) and not g.areas[i].won):
			continue
		fl_order(n,"region",r,"Take %s's ground"%g.wr.lord(r),"%s. %d of %d places there are yours. %s"%[War.WAY[g.wr.way(r)].n,R.areas.filter(func(i): return g.areas[i].won).size(),R.areas.size(),g.wr.advice(r)],"star")
	for k in 5:
		if not g.gal_known(k) or not Data.big:
			continue
		if Data.GAL[k].areas.any(func(i): return g.wd.has(i) and g.fn.camped(i)):
			fl_order(n,"war",k,"Fight for %s"%Data.GAL[k].name,"Everywhere they hold there, whichever is best to go for next.","sword")
	for k in 5:
		if g.gal_known(k) and Data.big and Data.GAL[k].areas.any(func(i): return i<g.areas.size() and g.areas[i].won):
			fl_order(n,"guard",k,"Guard %s"%Data.GAL[k].name,"Keep to your side of the line, and go wherever there's trouble.","shield")
	fl_order(n,"home",-1,"Go back and mend","To the nearest yard, until every ship is whole.","mech")
	if f.o!="none":
		body.add_child(btn("Stand by where they are",func(): A.order(n,"none"); refresh()))
	head("How they go about it","tools")
	var hr=[]
	for h in Admiral.HOW:
		hr.append(btn(Admiral.HOW[h].n,func(): f.how=h; refresh(),f.how==h))
	row(hr)
	body.add_child(lab(Admiral.HOW[f.how].d,DIM,16))
	body.add_child(btn("Settle what they take: %s"%("yes" if f.set else "no"),func(): f.set=not f.set; refresh()))
	head("Losses","build")
	body.add_child(lab("The yards keep it at %d warships, and build whatever is the biggest you can afford."%f.want if f.want>0 else "Nobody replaces what it loses. Say how many warships it should have and the yards see to it.",DIM,16))
	if A.stuck(n)!="":
		body.add_child(lab(A.stuck(n),Color("ffb08a"),16))
	elif A.coming(n)>0:
		body.add_child(lab("%d on the way from the yards."%A.coming(n),Color("8fd07a"),16))
	row([btn("-1",func(): f.want=maxi(0,f.want-1); refresh(),f.want<=0),btn("+1",func(): f.want+=1; refresh()),btn("+5",func(): f.want+=5; refresh()),btn("As it is now",func(): f.want=L.size(); refresh(),f.want==L.size()),btn("None",func(): f.want=0; refresh(),f.want==0)])
	var lo=A.loose()
	if lo.size()>0:
		body.add_child(btn("Add the %d warships without a fleet"%lo.size(),func(): (func(): for s in lo: A.put(s,n)).call(); refresh()))
	for m in A.F:
		if m!=n:
			body.add_child(btn("Join up with %s"%A.F[m].nm,func(): (func(): for s in L: A.put(s,m)).call(); A.F.erase(n); fsel=m; refresh()))
	body.add_child(btn("Stand the fleet down",func(): A.part(n); fsel=0; refresh()))
func fl_order(n,o,x,t_,d,ic):
	var f=g.ad.F[n]
	var on_=f.o==o and (x<0 or x==(f.r if o=="region" else f.h if o=="hunt" else f.k))
	card(t_,d,"","Under way" if on_ else "Do it",func(): g.ad.order(n,o,x); refresh(),on_,"",[ic,Color(Admiral.COL[n]) if on_ else INK],on_)
func pick_fleet(n):
	for s_ in g.ad.ships(n):
		var s=g.wd.real(s_)
		if s!=null and s.ar==g.view:
			g.sel.append(s)
			s.sel=true
	refresh()
func fleet_btns(i,o,x):
	# send a fleet, from wherever a place or a region is being talked about
	for n in g.ad.F:
		var f=g.ad.F[n]
		if g.ad.ships(n).is_empty():
			continue
		var on_=f.o==o and (f.at if o=="take" else f.r if o=="region" else f.h if o=="hunt" else f.k)==x
		body.add_child(btn("%s are on it"%f.nm if on_ else "Send %s (%s)"%[f.nm,nice(int(g.ad.might(g.ad.ships(n))))],func(): g.ad.order(n,o,x); refresh(),on_))
func fleet_marks(c,at,sc=1.0):
	# a flag for each fleet, and a line to wherever it's bound. at: place -> point on this drawing, or null
	var used={}
	for m in g.ad.marks():
		var p=at.call(m.a)
		if p==null:
			continue
		var k=int(used.get(m.a,0))
		used[m.a]=k+1
		p+=Vector2(-13-13*k,-13)*sc
		if m.to>=0 and m.to!=m.a:
			var q=at.call(m.to)
			if q!=null:
				var d=(q-p).normalized()
				var l=p.distance_to(q)
				var x=fmod(g.T*9.0,12.0)
				while x<l-10.0:
					c.draw_line(p+d*x,p+d*minf(l-8.0,x+6.0),Color(m.col,.85),1.8*sc,true)
					x+=12.0
				c.draw_arc(q,13.0*sc,0,TAU,26,Color(m.col,.9),1.6*sc,true)
		c.draw_line(p+Vector2(0,9)*sc,p+Vector2(0,-7)*sc,Color(.03,.03,.04,.9),3.6*sc,true)
		c.draw_line(p+Vector2(0,9)*sc,p+Vector2(0,-7)*sc,Color(m.col),1.7*sc,true)
		c.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8)*sc,p+Vector2(12,-4)*sc,p+Vector2(0,1)*sc]),Color(m.col))
func p_ships():
	var H=g.hg
	var L=g.all_ships().filter(func(s): return s.drone==null and not s.cls in Data.CIV)
	L.sort_custom(func(a,b): return a.size()>b.size())
	var gn=H.lost.filter(func(q): return q.has("need"))
	if gn.size()>1:
		var some=gn.filter(func(q): return g.can(H.rebuild_cost(q)))
		card("Rebuild every ship you can","%d lost ships are waiting. Each costs half of what she did, and keeps her crew and her parts."%gn.size(),"","Rebuild",func(): H.rebuild_all(); refresh(),some.is_empty(),"",["build",ACC])
	for q in H.lost:
		var nm="The "+q.nm.trim_prefix("The ") if q.nm!="" else q.t
		if q.has("need"):
			var c=H.rebuild_cost(q)
			card(nm,"Lost. What was saved of her is in the yard.",c,"Rebuild",func(): H.rebuild(q); refresh(),not g.can(c))
		else:
			card(nm,"Being towed home." if q.get("tow",0)>0 and g.diff==0 or q.t=="Wayfarer" else "Being rebuilt.","","",Callable(),false,"%d seconds"%q.get("tow",0.0))
	var bh=H.behind()
	if H.keep or bh.size()>0:
		card("Keep every ship fitted: %s"%("yes" if H.keep else "no"),"The yards make whatever is furthest behind, a part at a time, and fit it when a ship is near one. "+("%d parts in the fleet are older than %s, the best you can make."%[bh.size(),"Mark "+Hangar.MARK[H.top_tier()]] if bh.size()>0 else "Everything is the best you can make."),"","Stop" if H.keep else "See to it",func(): H.keep=not H.keep; H.keep_t=0.0; g.play("click"); refresh(),false,"",["tools",ACC])
	var hurt_=L.filter(func(s): return s!=g.pilot and s.hp<s.maxhp*.9 and s.order!="repair")
	if hurt_.size()>0:
		card("Repairs","Hulls don't mend by themselves. Docking takes time and metal.","","Send %d to dock"%hurt_.size(),func(): dock(hurt_,true))
	var cp_=L.filter(func(s): return g.gr.cap_open(s))
	if cp_.size():
		var s=cp_[0]
		pick_card("The crew of %s have made veteran. What are they known for?"%sname(s),Grow.CAPX,func(i): g.gr.cap_take(s,i); refresh())
	for s in L:
		var m=H.manned(s)
		var where_=(". In %s"%Data.AREAS[s.ar].name if g.wd.opened()>1 else "")+(", on the way to %s"%Data.AREAS[s.way[-1]].name if s.way.size() else "")
		var p=card(sname(s),Data.SHIP[s.cls].name+(", "+Yard.RANK[s.rk].to_lower() if s.rk>0 else "")+(". "+Data.CREW[s.officer].name+" aboard" if s.officer!="" else "")+{"repair":". In dock" if s.docked else ". Going for repairs","survey":". Exploring"}.get(s.order,"")+where_,"","Hangar",func(): hship=s; hslot=-1; refresh(),false,"","s_"+s.cls)
		var v=p.get_meta("v")
		var hr=HBoxContainer.new()
		hr.add_theme_constant_override("separation",6)
		hr.add_child(ico("hull",14,good(s.hp/s.maxhp),"Hull"))
		hr.add_child(slim(s.hp/s.maxhp,good(s.hp/s.maxhp),7))
		if s.maxsh>1:
			hr.add_child(ico("shield",14,Color(.5,.75,1),"Shields"))
			hr.add_child(slim(s.sh/s.maxsh,Color(.42,.66,.95),7))
		v.add_child(hr)
		var cl=[chip("sword",nice(s.maxhp+s.maxsh),INK,"Strength")]
		if H.need(s)>0:
			cl.append(chip("crew","%d of %d"%[s.crew,H.need(s)],INK if m>=.95 else Color("ffb08a"),"Crew"))
		v.add_child(chips(cl))
		if m<.95:
			v.add_child(lab("Short of crew. She's slower to fire until you fill her. Bring her near a city.",Color("ffb08a"),15))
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
	if not g.bay.on:
		banner("s_"+h.cls,"","%s%s"%[Data.SHIP[h.cls].name,", %s, %d kills"%[Yard.RANK[h.rk].to_lower(),h.kl] if h.rk>0 else ", %d kills"%h.kl],112)
	else:
		body.add_child(lab("%s%s"%[Data.SHIP[h.cls].name,", %s, %d kills"%[Yard.RANK[h.rk].to_lower(),h.kl] if h.rk>0 else ", %d kills"%h.kl],ACC))
	body.add_child(hbar(h.hp/h.maxhp,"Hull  %d of %d     Shields  %d"%[h.hp,h.maxhp,h.maxsh]))
	var D=Data.SHIP[h.cls]
	body.add_child(chips([chip("sword","%d"%(D.dmg*h.dmgk/D.cd),INK,"Damage a second"),chip("range","%d"%h.rng(),INK,"Range"),chip("speed","%d"%(D.spd*h.spdk),INK,"Speed"),chip("shield","%d"%h.maxsh,INK,"Shields")]))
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
		box.add_theme_stylebox_override("panel",p_card(9,hslot==i))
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
				pc.add_theme_stylebox_override("panel",p_card(9))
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
		card("Grow the Wayfarer",["","A longer hull, three Terrashells, more guns, and she leads the fleet harder. Needs Home City at level 3.","She becomes the heart of the fleet: five Terrashells, a crown of rings, and three of everything. Needs Home City at level 5."][h.stage+1],wc,"Grow her",func(): H.way_up(h); refresh(),ww!="" or not g.can(wc),ww)
	if Hangar.NEXT.has(h.cls):
		head("A new hull")
		body.add_child(lab("She keeps her name, her crew's experience and every part.",DIM,16))
		for n in Hangar.NEXT[h.cls]:
			var c=H.grow_cost(h,n)
			var w=H.grow_why(h,n)
			card(Data.SHIP[n].name,Data.SHIP[n].get("desc",DE_.get(n,"")),c,"Refit",func(): H.grow(h,n); refresh(),w!="" or not g.can(c) or not at,w)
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
		box.add_theme_stylebox_override("panel",p_card(8))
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
	if g.gals_reached()>=2:
		var rc_=g.hg.refit_cost()
		var rw=g.hg.refit_why()
		card("Refit the whole fleet%s"%("" if g.hg.refit==0 else "  %d"%g.hg.refit),"%s. Another 2%% on every warship's hull and guns, for good, and on every one you build from now on.%s"%[Hangar.REFIT[g.hg.refit%Hangar.REFIT.size()]," So far: %d%%."%(g.hg.refit*2) if g.hg.refit>0 else ""],{} if rw!="" else rc_,"Refit",func(): g.hg.refit_all(); refresh(),rw!="" or not g.can(rc_),rw if rw!="" else short_of(rc_),["build",ACC])
	var hc=g.hire_cost()
	card("Raise another crew","One more berth for the fleet, and every second crew can man one more warship. Each costs more than the last.",hc,"Hire",func(): g.hire(); refresh(),not g.can(hc),"%d hired so far"%g.hired,["crew",ACC])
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
		var p=card(d.name+("   x%d"%own if own else ""),d.get("desc",DE_.get(k,"")),d.cost if lock=="" else lock,"Build",func(): g.order_ship(k); refresh(),lock!="" or full_ or (d.cap>0 and g.hulls()>=g.hull_max()) or not g.can(d.cost),"No berth free." if full_ and d.cap>0 and lock=="" else "","s_"+k)
		var v=p.get_meta("v")
		var cl=[chip("crew",str(Hangar.CREW.get(k,4)),INK,"Crew she needs")]
		if d.cap>0:
			cl.push_front(chip("berth",str(d.cap),INK if not full_ else Color("ff8a6a"),"Berths she takes"))
		var tr_=tag("Needs",chips(cl))
		v.add_child(tr_)
		v.move_child(tr_,v.get_child_count()-2)
	body.add_child(lab("Berths come from Citadels, and a little from Shipyards. You can build up to %d warships, and one more for every second crew you hire. Any you rescue come on top of that. One good ship beats three new ones, and you can give any ship a bigger hull later."%g.hull_max(),DIM,16))
var rtab_="projects"
func p_research():
	ptitle.text="Research"
	body.add_child(chips([chip("rp",nice(g.res.rp),INK,"Research saved up"),chip("clock","%+.1f a second"%g.rate.get("rp",0.0),INK,"What the laboratories bring in",ACC)]))
	tabs_row([["projects","Projects"],["choices","Choices"],["studies","Studies"]],rtab_,func(k): rtab_=k)
	if rtab_=="studies":
		body.add_child(lab("Things that can always be a little better. There's no last step, and each costs a third more than the one before.",DIM,16))
		if not g.gr.studies_open():
			body.add_child(lab("They begin when two captains have fallen, or when you reach the second galaxy.",Color("ffb08a"),17))
			return
		card("Pay for more people","%s credits buys %s research."%[nice(g.gr.grant()),nice(g.gr.grant_rp())],{cr=g.gr.grant()},"Pay",func(): g.gr.endow(); refresh(),g.res.cr<g.gr.grant(),short_of({cr=g.gr.grant()}) if g.res.cr<g.gr.grant() else "",["crew",Color("f2c46d")])
		for k in Grow.STUDY:
			var n=int(g.gr.study.get(k[0],0))
			var c=g.gr.scost(k)
			card("%s%s"%[k[1],"  %d"%n if n>0 else ""],"%s: %s a step.%s"%[k[2],g.gr.fx_text(k[3])," So far: %s."%g.gr.fx_text(times(k[3],n)) if n>0 else ""],{rp=c},"Study",func(): g.gr.work_on(k[0]); refresh(),g.res.rp<c,short_of({rp=c}) if g.res.rp<c else "",["research",ACC])
		return
	if rtab_=="choices":
		body.add_child(lab("Small steps. Each one is a choice between two, and choosing one closes the other.",DIM,16))
		for B in Grow.BRANCH:
			var L=Grow.TREE.filter(func(t): return t[0].begins_with(B[0]))
			var done=L.filter(func(t): return g.gr.pick.has(t[0]))
			head("%s  %d of 6"%[B[1],done.size()])
			for t in done:
				var q=t[3+g.gr.pick[t[0]]]
				body.add_child(lab("%s: %s"%[q[0],g.gr.fx_text(q[2])],Color("8fc8e8"),16))
			for t in L:
				if not g.gr.pick.has(t[0]):
					var why=g.gr.locked(t)
					if why!="":
						body.add_child(lab("Next step: "+why.left(1).to_lower()+why.substr(1)+".",Color(.5,.47,.43),16))
						break
					var c=g.gr.tcost(t)
					pick_card("One of these, for %s research"%nice(c),[t[3],t[4]],func(i): g.gr.learn(t[0],i); refresh(),g.res.rp<c)
					break
		p_refine()
		return
	body.add_child(lab("Pick a project and the laboratories save up for it. Every galaxy you reach has its own to learn: its turret, and what its enemy does better than you.",DIM,15))
	if g.rp_target!="":
		var t=Data.TECH[g.rp_target]
		var c=g.tech_cost(g.rp_target)
		var sv_=card("Saving up for: "+t.name,t.desc,"","",Callable(),false,"","b_"+t.bld if t.has("bld") else ["research",ACC],true).get_meta("v")
		sv_.add_child(slim(minf(1.0,g.res.rp/maxf(1.0,c)),Color("b48cff"),8))
		sv_.add_child(lab("%s of %s research"%[nice(mini(int(g.res.rp),c)),nice(c)],INK,15))
		var mt_=t.get("mat",{})
		if not mt_.is_empty():
			sv_.add_child(chips(mt_.keys().map(func(q): return chip(q,nice(mt_[q]),INK if g.res.get(q,0.0)>=mt_[q] else Color("ff9a7a"),"%s: you have %s"%[Data.RNAME[q],nice(g.res.get(q,0.0))]))))
	var sec=[["Buildings for your cities",func(t): return t.has("bld") and not t.has("theme")],["Planet jobs",func(t): return t.has("fac")],["Ships",func(t): return not t.has("bld") and not t.has("fac") and not t.has("theme") and not t.has("late")],["Running an empire",func(t): return t.has("late")]]
	for q in sec:
		proj_section(q[0],Data.TECH.keys().filter(func(k): return q[1].call(Data.TECH[k])))
	var unk=0
	for k in 5:
		var G=Data.GAL[k]
		if not g.gal_known(k):
			unk+=1
			continue
		proj_section("From %s: %s"%[G.name,Data.THEMES[G.theme].who.to_lower()],Data.TECH.keys().filter(func(id): return Data.TECH[id].get("theme","")==G.theme),Color(Data.THEMES[G.theme].col))
	if unk>0:
		body.add_child(lab("%d galaxies you haven't reached have their own to teach."%unk if unk>1 else "One galaxy you haven't reached has its own to teach.",DIM,15))
func times(fx,n):
	var o={}
	for k in fx:
		o[k]=fx[k]*n
	return o
func proj_section(title,ids,col=INK):
	var open_=ids.filter(func(k): return not g.tech.has(k))
	var done=ids.filter(func(k): return g.tech.has(k))
	var l_=lab("%s  %d of %d"%[title,done.size(),ids.size()],col,20,true)
	body.add_child(l_)
	if done.size()>0:
		body.add_child(lab("Done: "+", ".join(done.map(func(k): return Data.TECH[k].name))+".",Color("8fd07a"),15))
	var later=[]
	for k in open_:
		var t=Data.TECH[k]
		var why=g.why_locked(k)
		if why!="":
			later.append("%s (%s)"%[t.name,(why.left(1).to_lower()+why.substr(1)).trim_suffix(".")])
			continue
		var c=g.tech_cost(k)
		if g.rp_target==k:
			continue
		var kc={rp=c}
		kc.merge(t.get("mat",{}))
		card(t.name,t.desc,kc,"Choose",func(): g.rp_target=k; refresh(),false,"","b_"+t.bld if t.has("bld") else ["site" if t.has("fac") else "star" if t.has("theme") else "paths" if t.has("late") else "fleet",ACC])
	if later.size()>0:
		body.add_child(lab("Later: "+"; ".join(later)+".",Color(.55,.52,.48),14))
func pick_card(title,two,f,dis=false):
	# two or three ways to go, side by side in plain words
	var p=PanelContainer.new()
	p.add_theme_stylebox_override("panel",p_card(10,true))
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
func head(t,ic=""):
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",7)
	if ic!="":
		h.add_child(ico(ic,18,ACC))
	var l=lab(t,INK,20,true)
	l.size_flags_horizontal=SIZE_SHRINK_BEGIN
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	h.add_child(l)
	var c=Control.new()
	c.size_flags_horizontal=SIZE_EXPAND_FILL
	c.custom_minimum_size.y=8
	c.mouse_filter=MOUSE_FILTER_IGNORE
	c.draw.connect(func(): c.draw_rect(Rect2(4,c.size.y*.5,maxf(0.0,c.size.x-6),1),Color(ACC,.3)))
	h.add_child(c)
	body.add_child(h)
func sel_pics():
	for c in picrow.get_children():
		picrow.remove_child(c)
		c.queue_free()
	picrow.visible=g.sel.size()>0
	for s in g.sel.slice(0,9):
		var b=Button.new()
		b.focus_mode=FOCUS_NONE
		b.icon=Icons.pic("s_"+s.cls)
		b.expand_icon=true
		b.custom_minimum_size=Vector2(66,46)
		b.tooltip_text="%s, %s"%[sname(s),Data.SHIP[s.cls].name.to_lower()]
		dress_btn(b,"",3)
		b.pressed.connect(func():
			g.play("click")
			for q in g.sel:
				q.sel=false
			g.sel=[s]
			s.sel=true
			refresh())
		b.draw.connect(func():
			if not is_instance_valid(s):
				return
			var f=clampf(s.hp/maxf(1.0,s.maxhp),0.0,1.0)
			b.draw_rect(Rect2(4,b.size.y-8,b.size.x-8,4),Color(0,0,0,.8))
			b.draw_rect(Rect2(4,b.size.y-8,(b.size.x-8)*f,4),good(f))
			if s.maxsh>1:
				b.draw_rect(Rect2(4,b.size.y-11,(b.size.x-8)*clampf(s.sh/s.maxsh,0.0,1.0),2),Color(.5,.75,1)))
		picrow.add_child(b)
	if g.sel.size()>9:
		picrow.add_child(lab("and %d more"%(g.sel.size()-9),DIM,16))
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
		card("%s  %d"%[q[0],n],"%s +%d%% per level, now +%d%%."%[q[1],q[2],q[2]*n],{rp=g.eco.ref_cost(k)},"Refine",func(): g.eco.refine(k); refresh(),g.res.rp<g.eco.ref_cost(k))
func p_market():
	var E=g.eco
	ptitle.text="Market"
	for n in E.news:
		body.add_child(lab(n.s,Color("f2c46d"),16))
	tabs_row([["goods","Goods"],["prices","Trade"],["haulers","Haulers",g.tr.mine_().size()],["books","Books"],["stock","Places"]],ktab,func(k): ktab=k)
	match ktab:
		"goods":
			m_goods()
		"prices":
			m_trade()
		"haulers":
			m_haulers()
		"books":
			m_books()
		"stock":
			m_stock()
const GGROUP=[["Dug up and grown",["food","water","energy","ore","crystal"]],["Made",["metal","glass","circuits","hull","ammo"]],["Finely made",["parts","cloth","brandy","instr","engine"]]]
const GFOR={food="Everybody",water="Everybody, farms, weavers",energy="Nearly every kind of work",ore="Metal and glass",crystal="Laboratories, circuits, big ships",metal="Building, plate, machine parts",glass="Every bubble there is, and fine instruments",circuits="Ships, engines, instruments",hull="Ships",ammo="Ships",parts="City upgrades, bigger ships, engines",cloth="People, from level 3",brandy="People, from level 5",instr="People, from level 7, and city upgrades",engine="The heaviest ships"}
func m_goods():
	# everything you have, how much there's room for, and where it comes from
	var G=GGROUP.duplicate()
	var nv=g.ind.natives().filter(func(k): return g.res.get(k,0.0)>0.0 or range(5).any(func(q): return g.gal_known(q) and Data.NATIVE.get(Data.GAL[q].theme,"")==k))
	if nv.size()>0:
		G.append(["From one galaxy only",nv])
	var gb=btn("The guilds decide who works on what" if g.ind.guilds else "Let the guilds decide who works on what",func(): g.ind.guilds=not g.ind.guilds; g.ind.gt_=1.0; refresh())
	dress_btn(gb,"on" if g.ind.guilds else "",7)
	gb.tooltip_text="They watch what's short, spare a city for it, and let it go when there's plenty. You can still change anything yourself."
	body.add_child(gb)
	for q in G:
		head(q[0])
		for k in q[1]:
			good_row(k)
	body.add_child(lab("Home has room for more as your Home Cities grow and your empire spreads. When it's nearly full, passing traders take what's over, and not at a good price. If they can't keep up, whoever makes it stops.",DIM,16))
func good_row(k):
	var pc=PanelContainer.new()
	pc.add_theme_stylebox_override("panel",p_card(6))
	var r=HBoxContainer.new()
	r.add_theme_constant_override("separation",9)
	pc.add_child(r)
	body.add_child(pc)
	r.add_child(ico(k,26,Color(Data.RCOL[k])))
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",0)
	v.size_flags_horizontal=SIZE_EXPAND_FILL
	r.add_child(v)
	var h=HBoxContainer.new()
	v.add_child(h)
	var a=lab(Data.RNAME[k],INK,17,true)
	h.add_child(a)
	var top_=g.ind.room.get(k,1e9)
	var have=g.res.get(k,0.0)
	var rt=g.rate.get(k,0.0)+g.eco.flow.get(k,0.0)
	var b=lab("%s of %s   %s"%[short(have),short(top_),"%+.2f"%rt if absf(rt)>=.005 else "steady"],Color("ffb08a") if have>=top_*.98 else Color("ff9a7a") if rt<-.005 else INK,15)
	b.size_flags_horizontal=SIZE_SHRINK_END
	b.autowrap_mode=TextServer.AUTOWRAP_OFF
	h.add_child(b)
	v.add_child(slim(clampf(have/maxf(1.0,top_),0.0,1.0),Color("ffb08a") if have>=top_*.98 else Color(Data.RCOL[k]),5))
	var mk=g.ind.makers(k)
	v.add_child(lab("From: %s. For: %s."%[" or ".join(mk.slice(0,2)) if mk.size()>0 else "nobody yet",GFOR.get(k,"people in other galaxies, from level 9, and expeditions").to_lower()],DIM,14))
	pc.tooltip_text="Made by: %s"%", ".join(mk)
	if g.ind.can_make(k):
		var n=g.ind.made_by(k)
		var z=HBoxContainer.new()
		z.add_theme_constant_override("separation",6)
		z.size_flags_vertical=SIZE_SHRINK_CENTER
		r.add_child(z)
		z.add_child(btn("-",func(): g.ind.one_fewer(k); refresh(),n<=0))
		var nl=lab(str(n),INK if n>0 else DIM,18,true)
		nl.autowrap_mode=TextServer.AUTOWRAP_OFF
		nl.size_flags_horizontal=SIZE_SHRINK_CENTER
		nl.tooltip_text="Cities put to making it"
		nl.mouse_filter=MOUSE_FILTER_PASS
		z.add_child(nl)
		z.add_child(btn("+",func(): more_of(k)))
func more_of(k):
	if not g.ind.one_more(k):
		toast("Nobody can be spared for %s. It takes: %s."%[Data.RNAME[k].to_lower()," or ".join(g.ind.makers(k).filter(func(x): return x.contains("(")).slice(0,2))],"ffb08a")
	refresh()
func m_trade():
	var E=g.eco
	body.add_child(lab("A price is what somebody's stock makes it: cheap where there's plenty, dear where it's short. The button on the right is your standing order: what your haulers may sell from home, or should keep you topped up with.",Color("aaa195"),16))
	var lr=row([lab("Buy and sell by the",DIM,16)])
	for q in [20,100,500]:
		lr.add_child(tab(str(q),func(): E.lot=q; refresh(),E.lot==q))
	for k in Data.K:
		if k in g.ind.natives() and g.res.get(k,0.0)<=0.0:
			continue
		var pc=PanelContainer.new()
		pc.add_theme_stylebox_override("panel",p_card(5))
		var vv=VBoxContainer.new()
		vv.add_theme_constant_override("separation",3)
		pc.add_child(vv)
		var r=HBoxContainer.new()
		r.add_theme_constant_override("separation",7)
		vv.add_child(r)
		body.add_child(pc)
		r.add_child(ico(k,22,Color(Data.RCOL[k])))
		var nv=VBoxContainer.new()
		nv.add_theme_constant_override("separation",-4)
		nv.size_flags_horizontal=SIZE_EXPAND_FILL
		nv.add_child(lab(Data.RNAME[k],INK,17,true))
		nv.add_child(lab("You have "+short(g.res[k]),DIM,14))
		r.add_child(nv)
		for f in 2:
			var fp=g.tr.price(f,k)/Data.PRICE[k]
			var fl_=lab("%s %.1f"%[["Combine","Accord"][f],g.tr.price(f,k)],Color("8fd07a") if fp<.85 else Color("ff9a7a") if fp>1.15 else DIM,14)
			fl_.autowrap_mode=TextServer.AUTOWRAP_OFF
			fl_.size_flags_horizontal=SIZE_SHRINK_END
			fl_.custom_minimum_size.x=80
			fl_.tooltip_text="%s has %s, and %s it"%[g.factions[f].name,nice(g.tr.st[f][k]),"makes" if k in Trade.MAKES[f] else "uses"]
			fl_.mouse_filter=MOUSE_FILTER_PASS
			r.add_child(fl_)
		r.add_child(btn("Buy",func(): g.trade(k,E.lot); refresh(),g.res.cr<E.quote(k,true)*E.lot))
		r.add_child(btn("Sell",func(): g.trade(k,-E.lot); refresh(),g.res[k]<1))
		var a=E.auto.get(k,["",0])
		var o=HBoxContainer.new()
		o.add_theme_constant_override("separation",5)
		var ob=btn({"":"No order: only what there's no room for","sell":"Sell what's above %s"%nice(a[1]),"buy":"Keep %s by"%nice(a[1])}[a[0]],func(): E.cycle(k); refresh())
		ob.size_flags_horizontal=SIZE_EXPAND_FILL
		ob.add_theme_font_size_override("font_size",15)
		o.add_child(ob)
		if a[0]!="":
			o.add_child(btn("-",func(): E.nudge(k,.5); refresh()))
			o.add_child(btn("+",func(): E.nudge(k,2.0); refresh()))
		vv.add_child(o)
	# the free ports, one to a galaxy
	var P=g.tr.open_ports()
	head("Free ports")
	if P.is_empty():
		body.add_child(lab("There's one in every galaxy past the first. They pay a great deal for what they can't get at home, and only your haulers can reach them.",DIM,16))
	for p in P:
		var mk=g.tr.port_makes(p)
		var L=Data.K.filter(func(k): return not k in mk and (k in Data.FINE or k in g.ind.natives()))
		L.sort_custom(func(a,b): return g.tr.port_price(p,a)/Data.PRICE[a]>g.tr.port_price(p,b)/Data.PRICE[b])
		var pc=card(Trade.PNAME[p],"In %s, %s. Your haulers trade here on their own, with whatever your standing orders let them take."%[Data.AREAS[g.tr.port_at(p)].name,Data.GAL[p].name],"","Go there",func(): g.wd.go_look(g.tr.port_at(p)),false,"",["market",ACC])
		var v=pc.get_meta("v")
		v.add_child(tag("Sells",chips(mk.map(func(k): return chip(k,"%.1f"%g.tr.port_price(p,k),Color("8fd07a"),"%s, usually %.0f"%[Data.RNAME[k],Data.PRICE[k]])))))
		v.add_child(tag("Pays for",chips(L.slice(0,5).map(func(k): return chip(k,"%.1f"%g.tr.port_price(p,k),Color("f2c46d"),"%s, usually %.0f"%[Data.RNAME[k],Data.PRICE[k]])))))
var ktab="goods"
func keep_row():
	var r=row([lab("Always keep %s"%("as many as there are" if g.ind.keep<=0 else "%d haulers"%g.ind.keep),INK,17)])
	r.add_child(btn("-",func(): g.ind.keep=maxi(0,g.ind.keep-1); refresh(),g.ind.keep<=0))
	r.add_child(btn("+",func(): g.ind.keep=maxi(g.ind.keep,g.tr.mine_().size())+1; refresh()))
	body.add_child(lab("Your Shipyards at home build a new freighter whenever you have fewer.",DIM,15))
func m_haulers():
	var L=g.tr.mine_()
	body.add_child(chips([chip("fleet","%d"%L.size(),INK,"Haulers you own"),chip("cr",nice(g.tr.earned),Color("9fdc86"),"Made by trading so far"),chip("warn",nice(g.tr.lost),Color("ff9a7a") if g.tr.lost>0 else DIM,"Worth of cargo lost to raiders")]))
	if L.is_empty():
		card("No haulers","A freighter buys where goods are cheap, carries them, and sells them where they're dear. She also brings home what your outposts make. Build one at a Shipyard.","","Build one",func(): ftab="yard"; hship=null; show_panel("fleet"),false,"",["fleet",ACC])
		return
	body.add_child(lab("They find their own work: whoever is short of something first, then your standing orders, then whatever pays best. Raiders like a full hold, so keep a warship near.",Color("aaa195"),16))
	keep_row()
	L.sort_custom(func(a,b): return Data.FREIGHT[a.cls]>Data.FREIGHT[b.cls])
	for s in L.slice(0,40):
		var md=float(s.q.get("mde",0.0)) if s is Mem else float(s.get_meta("made",0.0))
		var v=card(sname(s),g.tr.doing(s)+".","","Find",func(): g.focus(s,60.0),s is Mem,"","s_"+s.cls).get_meta("v")
		var cl=[chip("market","%s tons"%nice(g.tr.hold(s)),INK,"What she can carry")]
		if md!=0.0:
			cl.append(chip("cr",nice(md),Color("9fdc86"),"What she has made you"))
		v.add_child(chips(cl))
		if not s is Mem:
			var hj=int(s.get_meta("hj",0))
			var hb=btn("Carries: "+Trade.JOBS[hj][0].to_lower(),func(): s.set_meta("hj",(hj+1)%3); refresh())
			hb.tooltip_text=Trade.JOBS[hj][1]
			hb.add_theme_font_size_override("font_size",15)
			v.add_child(hb)
func ledger_row(nm,v,strong=false):
	# one line of the accounts: what it is, and what it does to the credits every second
	var h=HBoxContainer.new()
	var a=lab(nm,INK if strong else Color("cfc4b2"),18 if strong else 16,strong)
	a.size_flags_horizontal=SIZE_EXPAND_FILL
	h.add_child(a)
	var b=lab(("%+.1f" if absf(v)<100.0 else "%+.0f")%v,ACC if strong else Color("9fdc86") if v>=0.0 else Color("ff9a7a"),18 if strong else 16,strong)
	b.autowrap_mode=TextServer.AUTOWRAP_OFF
	b.size_flags_horizontal=SIZE_SHRINK_END
	h.add_child(b)
	return h
func m_books():
	# where the credits come from and go, and what's stopping goods getting home
	var F=g.fr
	var pc=PanelContainer.new()
	pc.add_theme_stylebox_override("panel",p_card(9))
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",1)
	pc.add_child(v)
	body.add_child(pc)
	var tot=0.0
	var run_=0.0
	for k in 5:
		run_+=F.spent[k]
		tot+=F.gross[k]-F.spent[k]
		if F.gross[k]>.05:
			v.add_child(ledger_row(Data.GAL[k].name,F.gross[k]))
	if run_>.05:
		v.add_child(ledger_row("Running it all",-run_))
	for q in F.bk:
		v.add_child(ledger_row(q[0],q[1]))
		tot+=q[1]
	if absf(g.eco.sold)>.05:
		v.add_child(ledger_row("Buying and selling",g.eco.sold))
		tot+=g.eco.sold
	v.add_child(ledger_row("Credits a second",tot,true))
	body.add_child(lab("An empire under %d bubbles runs itself. After that, the larger it is and the further away a galaxy is, the more of what it earns goes on running it. A counting house brings that down."%int(Freight.FREE),DIM,15))
	var t=F.idling()
	if t[1]>0:
		var bad_=t[1]>t[0]*.3
		body.add_child(lab("%d of your %d cities have nowhere to put what they make, so they've stopped."%[t[1],t[0]] if bad_ else "%d of your %d cities are waiting for room."%[t[1],t[0]],Color("ffb08a") if bad_ else INK,17))
		var fb=btn("Put them onto something else",func():
			toast("They're changing over. Give them a minute." if g.ind.busy_up(-1,40) else "Nobody can be spared. There's either plenty of everything already, or it's better lines they need.","8fd07a")
			for k in 5:
				F.count(k)
			refresh())
		fb.tooltip_text="Every city that has stopped is offered other work: whatever home is shortest of, and there's room for where they are."
		body.add_child(fb)
	for k in 5:
		if g.gal_known(k):
			way_card(k)
func way_card(k):
	# one galaxy: how its goods get home, and how much of its money does
	var F=g.fr
	var q=F.idle.get(k,[0,0])
	head(Data.GAL[k].name,"galaxy")
	var n=F.lines(k)
	var c=F.line_cost(k)
	var w=F.line_why(k)
	var d="Everything made here comes home on these%s. They carry %s what they first did."%[", and so does everything from further out" if range(k+1,5).any(func(j): return g.gal_known(j)) else "",F.times(F.carry(k))] if n>0 else "Everything made here comes home on these%s."%(", and so does everything from further out" if range(k+1,5).any(func(j): return g.gal_known(j)) else "")
	var a=card("%s  %d of %d"%[Freight.LN[n],n,Freight.LINES],d,{} if w!="" else c,"" if n>=Freight.LINES else "Better lines",func(): F.build_line(k); refresh(),w!="" or not g.can(c),w if w!="" else short_of(c),["paths",ACC])
	if q[0]>0:
		a.get_meta("v").add_child(tag("Waiting for room",slim(float(q[1])/q[0],Color("ffb08a") if q[1]>q[0]*.3 else Color("8fd07a"),6)))
	n=F.house(k)
	c=F.house_cost(k)
	w=F.house_why(k)
	card("%s  %d of %d"%[Freight.HN[n],n,Freight.HOUSES],"%d%% of what %s earns goes on running it%s."%[int(roundf(F.share(k)*100.0)),Data.GAL[k].name,", %s credits a second"%nice(F.spent[k]) if F.spent[k]>=1.0 else ""],{} if w!="" else c,"" if n>=Freight.HOUSES else "Build it up",func(): F.build_house(k); refresh(),w!="" or not g.can(c),w if w!="" else short_of(c),["market",ACC])
func m_stock():
	body.add_child(lab("What each place has by it. An outpost keeps what it makes until a ship brings it home, and stops when it's full.",Color("aaa195"),16))
	for i in g.wd.all():
		if i==0 or g.wd.hub(i)==null:
			continue
		var S=g.tr.store(i)
		var top_=g.tr.most(i)
		var L=[]
		for k in Data.K:
			var n=float(S.get(k,0.0))
			var sh_=g.tr.short(i,k)>g.tr.want(i,k)*.5
			if n>30.0 or sh_:
				L.append(chip(k,short(n),Color("ff8a6a") if sh_ else Color("f2c46d") if n>=top_*.95 else INK,"%s: %s%s"%[Data.RNAME[k],nice(n),", running short" if sh_ else ", and there's no room for more" if n>=top_*.95 else ""]))
		var nd_=g.areas[i].get("nd",{})
		card(Data.AREAS[i].name,"Building here is waiting for %s."%costs(nd_) if not nd_.is_empty() else "Asleep, and working." if g.wd.Z.has(i) else "","","Go there",func(): g.wd.go_look(i),false,"",["city",ACC]).get_meta("v").add_child(chips(L))
	if g.wd.opened()<2:
		body.add_child(lab("Only home, so far. Everything you make is already here.",DIM,16))
func mmss(t):
	return "%d:%02d"%[int(t)/60,int(t)%60]
func ring_tab():
	ring=5.0
func badges():
	var N={}
	N.missions=int(g.bj.offer!=null)+g.bd.items.size()+g.signals.filter(func(q): return q.type=="distress" and not q.done).size()
	N.research=0
	for B in Grow.BRANCH:
		for t in Grow.TREE:
			if t[0].begins_with(B[0]) and not g.gr.pick.has(t[0]):
				if g.gr.locked(t)=="" and g.res.rp>=g.gr.tcost(t):
					N.research+=1
				break
	N.paths=g.fn.waiting()+int(g.fn.on!=null)
	N.crew=0
	for k in g.crew:
		N.crew+=maxi(0,g.gr.open_picks(k))
	N.city=g.mine().filter(func(c): return g.gr.dist_open(c) or g.gr.gov_open(c)>0 or (c.dead and c.fix<=0)).size()
	N.fleet=g.all_ships().filter(func(s): return g.gr.cap_open(s)).size()+g.hg.lost.filter(func(q): return q.has("need")).size()
	for k in badge:
		var n=int(N.get(k,0))
		badge[k].text=str(n) if n<100 else "99"
		badge[k].visible=n>0
func p_missions():
	ptitle.text="Missions"
	var J=g.jb
	var C=Jobs.chain(g.cur)
	var st=J.step()
	var ds=g.signals.filter(func(q): return q.type=="distress" and not q.done)
	var sg=g.signals.filter(func(q): return q.seen and not q.done and q.type!="distress" and not q.get("held",false))
	if sel_sig!=null and sel_sig in sg and mshow!=sel_sig:
		mtab="out"
		mshow=sel_sig
	tabs_row([["now","Now",ds.size()+g.bd.items.size()+int(g.bj.offer!=null)],["out","Explore",sg.size()],["deals","Contracts",g.eco.deals.size()],["gates","Gates"]],mtab,func(k): mtab=k)
	match mtab:
		"now":
			m_now(ds,J,C,st)
		"out":
			m_out(sg)
		"deals":
			body.add_child(lab("Deliver what somebody needs. They pay, and they remember.",Color("aaa195"),16))
			p_deals()
		"gates":
			m_gates(J)
var mshow=null
func m_now(ds,J,C,st):
	for s in ds:
		card("Distress call",Say.CALLS.get(str(s.get("nm","")),Say.CALLS.freighter).d+" Any ship will do, if it gets there in time.",mmss(s.get("t",0.0))+" left","Send nearest",func(): g.send_nearest(s); refresh(),g.ships.any(func(h): return h.side==0 and h.sig==s),"On the way." if g.ships.any(func(h): return h.side==0 and h.sig==s) else "")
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
		card("Road cut","Between %s and %s."%[l.a.title,l.b.title],f if l.cut<=0 else "","Being mended" if l.cut>0 else "Mend",func(): g.rd2.fix(l); refresh(),l.cut>0 or not g.can(f))
	var BJ=g.bj
	if BJ.on!=null or BJ.offer!=null:
		head("Big jobs","star")
		if BJ.on!=null:
			card(BJ.title(BJ.on),BJ.words()+".","","Show me",func(): g.bj.show())
		else:
			big_job()
	var Wt=g.sg.wanted()
	if Wt.size()>0:
		head("Wanted","sword")
		for w in Wt:
			card(w.n,w.d,"","Show me" if w.here else "",func(): if g.sg.here!=null and is_instance_valid(g.sg.here.s): g.focus(g.sg.here.s,90.0)
		,false,("Out there now, in %s. "%Data.AREAS[g.sg.here.a].name if w.here else "")+w.s)
	if g.bd.items.size():
		head("Waiting for an answer","letter")
		for q in g.bd.items:
			card(g.fill(q.e.h,g.bd.place(q)),{"event":"%s. "%g.bd.place(q).title,"report":"Your survey team is back. ","crew":"Someone has come to see you. "}[q.k]+first(g.bd.text(q)),"","Hear them out" if q.k!="report" else "Read",func(): g.bd.open(q.id),false,"Waits another "+mmss(q.t))
	head(g.A_().name,"missions")
	if st<C.j.size():
		var q=C.j[st]
		var rw=[]
		for k in q[3]:
			rw.append(chip(k,nice(q[3][k])))
		var p=J.progress()
		var jv=card(q[0],q[1],"","Hand over" if q[2].has("give") else "",func(): J.hand_over(); refresh(),p[0]<p[1],"",["missions",ACC],true).get_meta("v")
		jv.add_child(tag("Pays",chips(rw)))
		jv.add_child(slim(float(p[0])/maxf(1.0,p[1]),ACC,8))
		jv.add_child(lab("%s of %s"%[nice(min(p[0],p[1])),nice(p[1])],INK,15))
		body.add_child(lab("Job %d of %d here. Finish them all and you keep this: %s."%[st+1,C.j.size(),C.perk[2].to_lower()],DIM,16))
	else:
		body.add_child(lab("Every job here is done.",Color("8fd07a"),17))
func big_job():
	var BJ=g.bj
	var O=BJ.offer
	var v=card(BJ.title(O),BJ.text(O),"",Feats.KIND[O.k].btn,func(): g.bj.take(); refresh(),g.gt.f!=null,"",[{convoy="fleet",siege="shield",yard="sword"}[O.k],ACC],true).get_meta("v")
	var L=[]
	var P=BJ.prize(O.k)
	for k in P:
		L.append(chip(k,nice(P[k])))
	L.append(chip("gift","a good part",INK,"Something for the hangar"))
	if BJ.done[O.k]<5:
		L.append(chip("star",g.gr.fx_text(Feats.KIND[O.k].keep),Color("9fd8ff"),"Yours for good, up to five times"))
	v.add_child(tag("Pays",chips(L)))
	var me=str_of(g.wd.fleet().filter(func(s): return not s.cls in Data.CIV and s.drone==null))
	var th=int(snappedf(BJ.budget(),50))
	v.add_child(tag("Fight",chips([chip("sword","them %s"%nice(th),Color("ffb08a"),"About how strong they'll be",Color("ff8a6a")),chip("sword","you %s"%nice(me),Color("9fdc86") if me>th else Color("ffb08a"),"All your warships together",Color("8fc8e8")),chip("clock",mmss(BJ.ot),INK,"How long the offer stands")])))
func versus(a,b,wa="It",wb="Your fleet there"):
	# how strong they are against how strong you are, as two bars on one scale
	var m=maxf(1.0,maxf(a,b))
	for q in [[wa,a,Color("ff8a6a")],[wb,b,Color("9fdc86") if b>=a else Color("e8c05a")]]:
		var h=HBoxContainer.new()
		h.add_theme_constant_override("separation",8)
		var l=lab(q[0],INK,16)
		l.size_flags_horizontal=SIZE_SHRINK_BEGIN
		l.custom_minimum_size.x=112
		h.add_child(l)
		h.add_child(slim(q[1]/m,q[2],9))
		var n=lab(nice(q[1]),q[2],16,true)
		n.size_flags_horizontal=SIZE_SHRINK_END
		n.custom_minimum_size.x=54
		n.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(n)
		body.add_child(h)
func m_out(sg):
	var W=g.sv.wrecks.filter(func(w): return w.parts.size()>0 and g.ships.any(func(h): return h.side==0 and h.position.distance_to(w.pos)<g.sensor()*1.6))
	if W.size()>0:
		head("Wrecks worth a look","wreck")
		for w in W.slice(0,4):
			var on=g.ships.any(func(h): return h.side==0 and h.wk==w)
			card(g.sv.name_of(w),"There's a part aboard.","","On the way" if on else "Send nearest",func(): strip_near(w),on,"Breaks up in "+mmss(w.life) if not w.big else "")
	var o=g.seat().position
	sg.sort_custom(func(a,b): return (a!=sel_sig and b==sel_sig)==false and (a==sel_sig or a.pos.distance_to(o)<b.pos.distance_to(o)))
	if sg.size():
		head("Out there","eye")
		body.add_child(lab("Select ships and right-click a signal to explore it, or send whoever is nearest.",DIM,16))
		for q in sg.slice(0,12):
			var on=g.ships.any(func(h): return h.side==0 and h.sig==q)
			var fight=q.type=="raiders"
			var de={"world":"Nobody has lived here for a long time. Costs 70 credits and 30 metal to wake.","derelict":"A dead ship. Somebody should look inside.","anomaly":"Nobody knows. That's why it's called that.","cache":"A freighter with nobody answering.","raiders":"Raiders live here. Send warships.","ruin":"What's left after the fighting."}[q.type]
			var p=card(g.sig_name(q),de if q==sel_sig or sg.size()<5 else "","","On the way" if on else "Attack" if fight else "Send nearest",func(): go_look(q),on,"%d%% surveyed"%(100*q.prog) if q.get("prog",0.0)>0 else "",[{world="city",derelict="wreck",anomaly="star",cache="gift",raiders="sword",ruin="home"}[q.type],{world=Color("9fe0a8"),derelict=Color("d0b48a"),anomaly=Color("c79bff"),cache=Color("f2c46d"),raiders=Color("ff7a5c"),ruin=Color("c8a890")}[q.type]],q==sel_sig)
			if q==sel_sig:
				p.add_theme_stylebox_override("panel",p_card(9,true))
			p.gui_input.connect(look_at_sig.bind(q))
			p.set_meta("pick",true)
	else:
		body.add_child(lab("Nothing new in sight. Send a ship further out, or look in another place.",DIM,17))
func m_gates(J):
	if g.cur==0:
		head("The Old Gate","gate")
		var oc=g.gt.og_cost()
		if g.gt.og_open():
			body.add_child(lab("Open. Traders are coming through: %d credits a second. It closes in %s."%[g.gt.og_income(),mmss(float(g.gt.og.t)-g.T)],Color("b9a8ff"),16))
		else:
			card("A sealed ancient gate","A hex field seals it. Offer crystals at the toll collar and the glyph dials turn: it opens for ten minutes and traders pay to come through."+(" The first time, it gives up something it has kept." if int(g.gt.og.n)==0 else ""),oc,"Offer",func(): g.gt.og_offer(); refresh(),not g.can(oc))
	var Hd=g.gt.held(g.cur)
	if Hd.size()>0:
		head("Gates you hold","gate")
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
				card("%s: make it a %s"%[nm_,Gates.USE[uu][0].to_lower()],Gates.USE[uu][1],uc,"Build",func(): g.gt.set_use(k,uu); refresh(),not g.can(uc))
	var Gt=g.portals.filter(func(q): return g.gt.for_gate(q.to)!=null)
	if Gt.size()>0:
		head("The gates","gate")
		for q in Gt:
			var I=Gates.INFO[g.gt.holder(g.cur,q.to)]
			card("%s, at the gate to %s"%[I[0],Data.AREAS[q.to].name],I[1],"","Details",func(): sel_area=q.to; show_panel("paths"),false,"Strength about %s. Yours is %s."%[nice(g.gt.rec(g.cur,q.to)),nice(str_of(g.fleet_for("all")))],"g_"+g.gt.holder(g.cur,q.to))
	var dn=[]
	for i in 14:
		if J.done(i):
			dn.append(Data.AREAS[i].name+": "+Jobs.CHAIN[i].perk[2])
	if dn.size():
		head("Kept for good","star")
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
		var sh_=g.res[d.k]<d.q
		var v=card("%s %s"%[nice(d.q),Data.RNAME[d.k].to_lower()],("For %s: %s. %s left."%[d.who,d.why,mmss(d.t)] if d.has("why") else "For %s. %s left."%[d.who,mmss(d.t)]),"","Deliver",func(): E.fill(d); refresh(),sh_,"You have %s."%nice(g.res[d.k]) if sh_ else "",[d.k,Color(Data.RCOL[d.k])]).get_meta("v")
		v.add_child(tag("Pays",chips([chip(d.pk,nice(d.pq)),chip("heart","+%d"%d.rel,INK,"They'll think better of you")])))
func p_rival():
	var R=g.rv
	person_row("vey",Rival.WHO,"Speaks for the Crimson Dominion. Wants what you want.","%s  (%+d)"%[R.mood_().left(1).to_upper()+R.mood_().substr(1),R.rel])
	if R.over!="":
		body.add_child(lab("The Throne is dark." if R.over=="fallen" else "Neighbours, for good.",ACC))
		return
	body.add_child(lab("They hold %d of %d places and about %d bubbles. Fleet strength near %d. Yours is %d in all."%[R.held.size(),Data.AREAS.size(),R.total(),int(R.power()/500)*500,g.power(0)],INK,17))
	if R.line()!="":
		body.add_child(lab(R.line(),Color("ff9a7a"),17))
	for q in [["gift","Send a gift","Costs %d credits. They do remember."%R.gift()],["trade","Trade agreement","Steady income for you, and a little for them."],["truce","Truce","Twenty minutes with no fleets and no outposts."],["peace","One map","Share it. The gate where you met becomes a border nobody guards. This ends the war, and the game's long question, without a last battle."]]:
		var w=R.why(q[0])
		card(q[1],q[2],"","Offer" if q[0]!="gift" else "Send",func(): R.act(q[0]),w!="",w)
	if g.vy.log_.size()>0:
		head("Letters from Vey","letter")
	for x in g.vy.log_:
		card(x[0],x[1],"","",Callable(),false,"",["letter",Color("ff8a6a")])
	if R.log_.size():
		head("What they've done")
		for x in R.log_.slice(0,10):
			body.add_child(lab("%02d:%02d  %s"%[int(x.t)/60,int(x.t)%60,x.s],DIM,16))
func p_council():
	var L=[["policy","Policy"],["diplomacy","Neighbours"]]
	if g.asm.on:
		L.push_front(["assembly","Assembly",int(g.asm.now!="" and g.asm.back<0)])
	elif ctab=="assembly":
		ctab="policy"
	if g.rv.stage>=2:
		L.append(["rival","Dominion"])
	if g.eco.won_n()>=2:
		L.append(["works","Works"])
	tabs_row(L,ctab,func(k): ctab=k)
	call("p_"+ctab)
	ptitle.text="Council"
func up1(t):
	return t.left(1).to_upper()+t.substr(1)
func p_assembly():
	# the house: who sits in it, what's on the table, which way it would go, and what's been settled so far
	var A=g.asm
	var S=A.seats()
	var T_=A.total()
	var c=Control.new()
	c.custom_minimum_size=Vector2(396,176)
	c.draw.connect(func():
		var o=Vector2(198,164)
		var L=[]
		for k in 5:
			if S[k]!=null:
				for l in S[k].by:
					for n in S[k].by[l]:
						L.append([k,l])
		# three rows of benches in a half circle, each galaxy sitting together
		var rows=[clampi(L.size()/6,4,22),clampi(L.size()/3,6,30)]
		rows.append(maxi(0,L.size()-rows[0]-rows[1]))
		var spots=[]
		for r in 3:
			for n in rows[r]:
				spots.append([PI-PI*(n+.5)/maxf(1.0,rows[r]),74.0+34.0*r])
		spots.sort_custom(func(a,b): return a[0]>b[0])
		for n in mini(L.size(),spots.size()):
			var p=o+Vector2(cos(spots[n][0])*spots[n][1]*1.18,-sin(spots[n][0])*spots[n][1])
			var g_=Color(Data.THEMES[Data.GAL[L[n][0]].theme].col)
			c.draw_circle(p,6.2,Color(.03,.03,.035))
			c.draw_circle(p,5.0,Color(Assembly.LEAN[L[n][1]][2]))
			c.draw_arc(p,6.2,0,TAU,18,g_,1.4,true)
		c.draw_string(FB,Vector2(0,150),str(T_),HORIZONTAL_ALIGNMENT_CENTER,396,38,INK)
		c.draw_string(F,Vector2(0,170),"seats",HORIZONTAL_ALIGNMENT_CENTER,396,15,DIM))
	body.add_child(c)
	body.add_child(chips(Assembly.LEAN.keys().map(func(l): return chip("crew",Assembly.LEAN[l][0],Color(Assembly.LEAN[l][2]),Assembly.LEAN[l][1]))))
	if A.now!="":
		var q=Assembly.motion_(A.now)
		head(q[1],"council")
		body.add_child(lab(q[2],INK,17))
		var v=A.tally(A.now)
		for s_ in 2:
			var d=q[3+s_]
			var p=card(d[0],d[1],"","Backing it" if A.back==s_ else "Back this",func(): A.side(s_); refresh(),false,up1(g.gr.fx_text(d[2])),["heart" if s_==0 else "star",ACC],A.back==s_)
			var bx=p.get_meta("v")
			bx.add_child(lab("For it: "+" and ".join(d[3].map(func(l): return Assembly.LEAN[l][0]))+".",DIM,15))
			bx.add_child(tag("%d votes"%v[s_],slim(float(v[s_])/maxf(1.0,v[0]+v[1]),Color("8fd07a") if v[s_]>v[1-s_] else Color("ff9a7a"),8)))
		body.add_child(lab("They'll put their hands up in %s, with or without you.%s"%[mmss(A.t)," Your backing is worth %d."%A.yours()],DIM,15))
		row([btn("Call the vote now",func(): A.settle(); refresh())])
		if A.back>=0:
			var any_=false
			for k in 5:
				if S[k]==null or A.paid.has(k):
					continue
				var w=A.votes(k,A.now)
				if w[1-A.back]<=w[A.back]:
					continue
				if not any_:
					body.add_child(lab("Some of them could be brought round.",INK,16))
				any_=true
				var k_=k
				priced_btn("Promise %s something"%Data.GAL[k].name,A.promise_cost(k),func(): A.promise(k_); refresh())
	else:
		body.add_child(lab("Nothing on the table. They sit again in %s."%mmss(A.t),DIM,16))
	head("How they feel","heart")
	for k in 5:
		if S[k]==null:
			continue
		var k_=k
		var p_=A.P[k]
		var m=card(Data.GAL[k].name,"%s, for %s. %s, mostly. %s."%[Assembly.WHO[k],"one seat" if S[k].n==1 else "%d seats"%S[k].n,Assembly.LEAN[S[k].top][0],A.feel(k)],"","",Callable(),false,"" if A.spirit(k)==1.0 else "Work there %+d%%"%roundi(A.spirit(k)*100-100),["crew",Color(Data.THEMES[Data.GAL[k].theme].col)])
		m.get_meta("v").add_child(slim(.5+p_/200.0,Color("8fd07a") if p_>10.0 else Color("ff9a7a") if p_<-10.0 else Color("c8b890"),7))
		if A.strike.get(k,0.0)>g.T:
			priced_btn("Put it right",A.sorry_cost(k),func(): A.sorry(k_); refresh())
	if A.law.size()>0:
		head("Settled so far  %d"%A.law.size(),"check")
		for id in A.law:
			var q=Assembly.motion_(id)
			var d=q[3+A.law[id]]
			body.add_child(lab("%s. %s."%[d[0],up1(g.gr.fx_text(d[2]))],Color("8fc8e8"),16))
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
		card(w.name,w.desc,"" if fin or lock else "Stage %d of 4: %s"%[st.st+1,costs(c)],"" if fin or lock else "Building" if st.left>0 else "Build",func(): E.start(w); refresh(),st.left>0 or not g.can(c),"Complete. "+w.gain if fin else "Win %d area%s to begin. %s."%[w.need,"" if w.need==1 else "s",w.gain] if lock else w.gain+("  %d s left"%st.left if st.left>0 else ""),"w_"+w.id)
func p_diplomacy():
	ptitle.text="Diplomacy"
	for f in g.factions:
		var fi=g.factions.find(f)
		var jn=f.get("join",false)
		var p=card(f.name,g.nb.seed_(fi),"","",Callable(),false,g.nb.line(fi),["market" if fi==0 else "food",Color(f.col)])
		var v=p.get_meta("v")
		if not jn:
			# how they feel about you, with a mark at each thing it opens
			var c=Control.new()
			c.custom_minimum_size=Vector2(0,24)
			c.size_flags_horizontal=SIZE_EXPAND_FILL
			c.mouse_filter=MOUSE_FILTER_IGNORE
			c.draw.connect(func():
				var w=c.size.x
				c.draw_rect(Rect2(0,0,w,8),Color(.03,.027,.027))
				c.draw_rect(Rect2(1,1,(w-2)*f.rel/100.0,6),Color(f.col))
				for m in [[45,"pact"],[80,"ally"],[95,"join"]]:
					var x=w*m[0]/100.0
					c.draw_rect(Rect2(x-1,-2,2,12),INK if f.rel>=m[0] else Color(.5,.45,.4))
					c.draw_string(F,Vector2(x-(12 if m[0]<95 else 14),22),m[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14,INK if f.rel>=m[0] else DIM))
			v.add_child(c)
		var st=[]
		if jn:
			st.append(chip("check","Part of your network",Color("9fdc86"),"They've joined you"))
		else:
			st.append(chip("heart","%d of 100"%f.rel,INK,"How well they think of you",Color(f.col)))
			if f.pact:
				st.append(chip("cr","Trade pact",Color("9fdc86"),"Pays you every second"))
			if f.ally:
				st.append(chip("shield","Allied",Color("9fdc86"),"They fight beside you"))
		v.add_child(chips(st))
		var g1=GridContainer.new()
		g1.columns=3
		g1.add_theme_constant_override("h_separation",5)
		g1.add_theme_constant_override("v_separation",5)
		v.add_child(g1)
		if not jn:
			g1.add_child(btn("Gift, %d"%g.gift_cost(),func(): g.diplomacy(f,"gift"); refresh(),g.res.cr<g.gift_cost()))
			g1.add_child(btn("Trade pact",func(): g.diplomacy(f,"pact"); refresh(),f.pact))
			g1.add_child(btn("Alliance",func(): g.diplomacy(f,"ally"); refresh(),f.ally))
		g1.add_child(btn("Ask for aid",func(): g.diplomacy(f,"aid"); refresh(),g.T<f.get("aid",0.0)))
		if not jn:
			g1.add_child(btn("Invite to join",func(): g.diplomacy(f,"join"); refresh()))
		g1.add_child(btn("Go and see",func(): if g.cur==0: g.focus(g.city(f.cities[0]),130),g.cur!=0))
		for b in g1.get_children():
			b.size_flags_horizontal=SIZE_EXPAND_FILL
	var met_=range(1,5).filter(func(k): return g.pe.met(k))
	if Data.war:
		head("Further out","galaxy")
		if met_.is_empty():
			body.add_child(lab("There are people in the later galaxies too, with places of their own. You haven't met any yet.",DIM,16))
		for k in met_:
			people_card(k)
	body.add_child(lab("Contracts, under Missions, are the surest way to be liked. A gift to one side is noticed by the other.",DIM,16))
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
		if g.sg.line(k)!="":
			body.add_child(lab(g.sg.line(k),Color("e8d5b0"),16))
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
			pc.add_theme_stylebox_override("panel",p_card(9))
			var hh=HBoxContainer.new()
			pc.add_child(hh)
			hh.add_child(part_lab(it.p))
			hh.add_child(btn("Buy  "+costs(it.c),func(): S.buy(shop,i); refresh(),not g.can(it.c)))
			body.add_child(pc)
		else:
			card("%d %s"%[it.n,Data.RNAME[it.r].to_lower()],"",it.c,"Buy",func(): S.buy(shop,i); refresh(),not g.can(it.c))
func p_journal():
	ptitle.text="Journal"
	var S=g.st
	tabs_row([["deeds","Deeds"],["places","Places"],["log","What's happened"]],jtab,func(k): jtab=k)
	match jtab:
		"deeds":
			body.add_child(lab("%d of %d done. Each pays once."%[g.sg.deeds.size(),Stories.DEEDS.size()],Color("aaa195"),16))
			var L=Stories.DEEDS.duplicate()
			var near_=func(q):
				return -1.0 if g.sg.deeds.has(q[0]) else minf(1.0,float(g.sg.count(q[0]))/q[3])
			L.sort_custom(func(a,b): return near_.call(a)>near_.call(b))
			for q in L:
				var dn=g.sg.deeds.has(q[0])
				var p=card(q[1],q[2],"","",Callable(),false,"",["check" if dn else "star",Color("8fd07a") if dn else Color(.55,.5,.43)])
				if dn:
					continue
				var h=HBoxContainer.new()
				h.add_theme_constant_override("separation",8)
				h.add_child(slim(near_.call(q),ACC,7))
				var l=lab("%s of %s"%[nice(mini(g.sg.count(q[0]),q[3])),nice(q[3])],INK,15)
				l.size_flags_horizontal=SIZE_SHRINK_END
				l.autowrap_mode=TextServer.AUTOWRAP_OFF
				h.add_child(l)
				p.get_meta("v").add_child(h)
		"places":
			var any=false
			for k in Sights.KIND:
				var n=S.count(k)
				if n==0:
					continue
				any=true
				var K=Sights.KIND[k]
				card(K.set,K.did if n>=K.n.size() else "%d of %d found."%[n,K.n.size()],"","",Callable(),false,g.gr.fx_text(K.gift)+("" if n>=K.n.size() else ", when you've found them all"),["eye",ACC])
			if not any:
				body.add_child(lab("There are strange places out there: old trees, broken wheels, trains with nowhere to go. Fly close to one and it's written down here.",DIM,17))
		"log":
			for j in g.journal:
				body.add_child(lab("%02d:%02d  %s"%[int(j.t)/60,int(j.t)%60,j.s],Color(j.c),17))
func toast(t,c="e8d5b0"):
	t=g.pad.words(t)
	toasts=toasts.filter(func(q): return q.t!=t)
	toasts.append({t=t,c=Color(c),l=5.0})
	if toasts.size()>3:
		toasts.pop_front()
func float_text(p,t,c):
	if g.cur!=g.view or floats.any(func(q): return q.p.distance_to(p)<16.0):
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
func closing():
	var r=ColorRect.new()
	r.color=Color(.02,.018,.02)
	r.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	r.z_index=100
	add_child(r)
	var l=lab("Saved. Closing." if g.started else "Closing.",INK,24)
	l.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	r.add_child(l)
func menu(on):
	founder_ui=null
	if menu_n:
		menu_n.queue_free()
		menu_n=null
	if on:
		if g and g.started:
			g.speed=0.0
		menu_n=Control.new()
		menu_n.theme=menu_theme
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
			L.append(["Take a picture",func(): g.ph.open(1.0)])
		L.append(["New game",func(): founder_screen()])
		if FileAccess.file_exists(g.SAVE) if g else false:
			L.append(["Load last save",func(): menu(false); g.load_game(); refresh()])
		L.append(["Late-game sandbox",func(): g.shelve(); menu(false); g.late_game(); help_t=25.0; show_panel("")])
		if FileAccess.file_exists(g.WAR_START):
			L.append(["Long-war sandbox",func(): g.shelve(); menu(false); g.start_war(); show_panel("")])
		if g!=null and g.pad.on:
			L.append(["Buttons",func(): stab="pad"; settings()])
		L.append(["Settings",sound_page])
		L.append(["Quit",func(): g.leave()])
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
	v.add_child(lab("Morning" if g.nt.done else Econ.ENDS.get(E.ending,["The throne is yours",""])[0],ACC,52,true))
	if Econ.ENDS.has(E.ending):
		v.add_child(lab(Econ.ENDS[E.ending][1]+".",Color("8fc8e8"),19))
	v.add_child(lab("%s began with one bubble and a lamp. %d hours and %d minutes later there are %d bubbles across %d areas."%[nm,int(g.T)/3600,(int(g.T)/60)%60,g.total_bubbles(),E.won_n()],INK,20))
	if g.nt.done:
		v.add_child(lab("Then the long night came, and you kept the lamps lit until morning.",Color("b79dff"),19))
	for q in [["Ships destroyed",S.kills],["Ships lost",S.lost],["Signals searched",S.found],["Crews rescued",S.get("saved",0)],["Contracts filled",E.done_n],["Great works standing",Econ.WORKS.filter(func(w): return E.has(w.id)).size()],["Areas with every job done",range(14).filter(func(i): return g.jb.done(i)).size()],["Gatekeepers beaten",g.gt.beaten()],["Dominion fleets broken",g.rv.beaten]]:
		var h=HBoxContainer.new()
		v.add_child(h)
		var a=lab(q[0],DIM,18)
		a.custom_minimum_size.x=300
		h.add_child(a)
		h.add_child(lab(nice(int(q[1])) if q[1] is float or q[1] is int else str(q[1]),INK,20,true))
	# the score: each line, what it's worth, then the danger setting and New game+ round as a multiplier
	var pn=PanelContainer.new()
	pn.add_theme_stylebox_override("panel",sb(Color(.035,.03,.03,.88),Color(ACC,.45),6,18))
	menu_n.add_child(pn)
	pn.position=Vector2(690,160)
	var v2=VBoxContainer.new()
	pn.add_child(v2)
	v2.custom_minimum_size=Vector2(460,0)
	v2.add_theme_constant_override("separation",7)
	var sc=g.score()
	v2.add_child(lab("Score",ACC,26,true))
	for r in sc.rows:
		var h2=HBoxContainer.new()
		v2.add_child(h2)
		var a2=lab(r[0],DIM,17)
		a2.custom_minimum_size.x=300
		h2.add_child(a2)
		var b2=lab(nice(int(r[1])) if r[1] is float or r[1] is int else str(r[1]),INK,17)
		b2.custom_minimum_size.x=80
		h2.add_child(b2)
		h2.add_child(lab("+%d"%int(r[2]),Color("8fd07a"),17))
	v2.add_child(lab("%d, times %.2f for %s%s"%[sc.base,sc.mult,Hangar.DIFF[g.diff][0],", New game+ round %d"%g.ng if g.ng>0 else ""],DIM,17))
	v2.add_child(lab("%d  —  %s"%[sc.total,sc.rank],Color("f2c46d"),30,true))
	var vs=g.yd.best()
	if vs.size():
		v.add_child(lab("Most decorated: %s, with %d kills."%["the "+vs[0].nm.trim_prefix("The ") if vs[0].nm!="" else "a "+vs[0].title.to_lower(),vs[0].kl],Color("f2c46d"),18))
	v.add_child(lab("The network is still yours to run. There are gates nobody has opened, and there is always another job.",DIM,17))
	var hb=HBoxContainer.new()
	hb.add_theme_constant_override("separation",12)
	v.add_child(hb)
	var b=btn("Carry on",func(): menu(false); g.speed=1.0; refresh())
	b.custom_minimum_size=Vector2(180,44)
	hb.add_child(b)
	var b2=btn("New game+",func(): menu(false); g.new_game_plus(); g.speed=1.0; refresh(); show_panel("build"))
	b2.custom_minimum_size=Vector2(180,44)
	b2.tooltip_text="A new map. Your founder, crews and research come with you; every enemy is 25% tougher each round."
	hb.add_child(b2)
const KEYS={
	city=[[["Left click"],"Pick a bubble or a ship. Drag a box round several ships"],[["Right click"],"Give an order: move, attack, guard, explore, mine"],[["Right drag"],"Turn the view"],[["Wheel"],"Zoom towards the cursor"],[["W","A","S","D"],"Move about"],[["Q","E"],"Turn"],[["Page Up","Page Down"],"City, network, system, galaxies"],[["Space"],"Go to the last trouble"],[["H"],"Home"],[["M"],"The whole map"],[["G"],"All your warships"],[["Ctrl","1 to 9"],"Remember these ships as a group. The number alone picks them again"],[["J","B","C","N"],"Missions, Build, Bubble, Fleet"],[["U","T","K","L"],"Empire, Research, Market, Council"],[["I","Y"],"People, Journal"],[["O"],"Photo mode"],[["P"],"Pause"],[["F5"],"Save"],[["F11"],"Fullscreen"]],
	fly=[[["F"],"Fly the ship you've picked, and leave it again"],[["Mouse"],"Look. She turns to follow"],[["W","S"],"Faster, slower"],[["A","D"],"Slide left and right. Tap twice to dodge"],[["Space","C"],"Up and down"],[["Shift"],"Boost"],[["X"],"Stop"],[["Z"],"Drift: keep going one way, look another"],[["Left mouse"],"Fire, or mine the rock you're pointing at"],[["Right mouse"],"Look closer"],[["E"],"Her special"],[["Q"],"Dodge"],[["T"],"Next target"],[["G"],"Autopilot to what you're looking at"],[["V"],"Change the view"],[["R"],"Go aboard, strip a wreck, look around"]]}
func cap(t):
	var l=Label.new()
	l.text=t
	l.add_theme_font_override("font",FB)
	l.add_theme_font_size_override("font_size",16)
	l.add_theme_color_override("font_color",Color("ffe3b0"))
	l.add_theme_stylebox_override("normal",plate(Color(.24,.20,.165),Color(.13,.11,.095),Color(.5,.39,.26),5,4))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size=Vector2(28,26)
	return l
func sound_page():
	if stab=="pad":
		stab="view"
	settings()
func settings():
	g.pad.made=Engine.get_process_frames()
	if menu_n:
		menu_n.queue_free()
	menu_n=Control.new()
	add_child(menu_n)
	menu_n.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var vs=get_viewport_rect().size
	var pn=PanelContainer.new()
	pn.add_theme_stylebox_override("panel",p_panel(22))
	menu_n.add_child(pn)
	pn.position=Vector2(60,clampf(vs.y*.07,16,70))
	pn.custom_minimum_size=Vector2(minf(vs.x-120.0,1120.0) if stab=="pad" else 600.0,0)
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",13)
	pn.add_child(v)
	var O=g.op
	v.add_child(lab("Settings",ACC,44,true))
	var tr_=HBoxContainer.new()
	tr_.add_theme_constant_override("separation",5)
	v.add_child(tr_)
	tr_.set_meta("tabs",true)
	for q in [["view","Sound and picture"],["city","Keys"],["fly","Keys in flight"],["pad","Controller"]]:
		var b=tab(q[1],func(): stab=q[0]; settings(),stab==q[0])
		if stab==q[0]:
			b.set_meta("tab_on",true)
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		tr_.add_child(b)
	if stab=="view":
		for q in [["Music","music",0.0,1.0],["Sounds","sfx",0.0,1.0],["Camera shake","shake",0.0,1.5],["Mouse in flight","mouse",.3,2.5]]:
			var h=HBoxContainer.new()
			h.add_theme_constant_override("separation",12)
			v.add_child(h)
			var l=lab(q[0],INK,20)
			l.size_flags_horizontal=SIZE_SHRINK_BEGIN
			l.custom_minimum_size.x=170
			h.add_child(l)
			var s=HSlider.new()
			s.min_value=q[2]
			s.max_value=q[3]
			s.step=.05
			s.value=O.v[q[1]]
			s.size_flags_horizontal=SIZE_EXPAND_FILL
			s.custom_minimum_size=Vector2(230,28)
			s.focus_mode=FOCUS_NONE
			var n=lab("%d%%"%roundi(s.value*100),ACC,18,true)
			n.size_flags_horizontal=SIZE_SHRINK_END
			n.custom_minimum_size.x=48
			n.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			s.value_changed.connect(func(x): O.put(q[1],x); n.text="%d%%"%roundi(x*100))
			s.drag_ended.connect(func(_c): g.play("order"))
			h.add_child(s)
			h.add_child(n)
		# how much of the empire runs at once
		for q in [["Places kept running","keep_n",0.0,30.0,1.0,func(x): return "%d"%x,"Places with your warships in them that go on running, most recently visited first. More is livelier. Fewer is quicker."],["Others run for","keep_t",.5,30.0,.5,func(x): return "always" if x>=30.0 else "%s min"%(("%.1f" if x<5.0 and fmod(x,1.0)>0.0 else "%d")%x),"How long any other place goes on running after you leave it. After that it sleeps: it still earns, and it wakes if it's attacked or you go back."],["Governors wait","gov_t",1.0,30.0,1.0,func(x): return "for ever" if x>=30.0 else "%d min"%x,"How long a governor waits for you to choose what they've learned. After that they make up their own minds."],["Governors rebuild after","gov_fix",0.0,10.0,1.0,func(x): return "never" if x>=10.0 else "%d min"%x if x>0.0 else "at once","How long a governor waits before mending cracked glass, or rebuilding a city that has gone dark, out of what you have at home."]]:
			var h=HBoxContainer.new()
			h.add_theme_constant_override("separation",12)
			h.tooltip_text=q[6]
			v.add_child(h)
			var l=lab(q[0],INK,20)
			l.size_flags_horizontal=SIZE_SHRINK_BEGIN
			l.custom_minimum_size.x=170
			h.add_child(l)
			var s=HSlider.new()
			s.min_value=q[2]
			s.max_value=q[3]
			s.step=q[4]
			s.value=O.v[q[1]]
			s.size_flags_horizontal=SIZE_EXPAND_FILL
			s.custom_minimum_size=Vector2(230,28)
			s.focus_mode=FOCUS_NONE
			s.tooltip_text=q[6]
			var n=lab(q[5].call(s.value),ACC,18,true)
			n.size_flags_horizontal=SIZE_SHRINK_END
			n.custom_minimum_size.x=62
			n.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			s.value_changed.connect(func(x): O.put(q[1],x); n.text=q[5].call(x))
			h.add_child(s)
			h.add_child(n)
		if g.started:
			v.add_child(lab("Running now: %d of %d places."%[g.wd.W.size(),g.wd.opened()],DIM,16))
		for q in [["Graphics",["Fast","Balanced","High"],g.quality,func(i): set_quality(i); O.put("quality",i)],["Text size",["Small","Normal","Large","Huge"],[.85,1.0,1.2,1.4].find(O.v.ui),func(i): O.put("ui",[.85,1.0,1.2,1.4][i])],["Top bar",["Quiet","Everything"],int(O.v.bar),func(i): O.put("bar",i)],["Up and down in flight",["Normal","Flipped"],1 if O.v.flip else 0,func(i): O.put("flip",i==1)],["Window",["Window","Fullscreen"],1 if get_window().mode==Window.MODE_FULLSCREEN else 0,func(i): O.put("full",i==1); if i==0: get_window().mode=Window.MODE_WINDOWED]]:
			var h=HBoxContainer.new()
			h.add_theme_constant_override("separation",5)
			v.add_child(h)
			var l=lab(q[0],INK,20)
			l.size_flags_horizontal=SIZE_SHRINK_BEGIN
			l.custom_minimum_size.x=177
			h.add_child(l)
			for i in q[1].size():
				var b=tab(q[1][i],func(): q[3].call(i); settings(),i==q[2])
				b.size_flags_horizontal=SIZE_EXPAND_FILL
				h.add_child(b)
	elif stab=="pad":
		pad_page(v)
	else:
		var sc=ScrollContainer.new()
		sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
		sc.custom_minimum_size=Vector2(556,minf(vs.y-290.0,34.0*KEYS[stab].size()))
		v.add_child(sc)
		var kv=VBoxContainer.new()
		kv.size_flags_horizontal=SIZE_EXPAND_FILL
		kv.add_theme_constant_override("separation",6)
		sc.add_child(kv)
		for q in KEYS[stab]:
			var h=HBoxContainer.new()
			h.add_theme_constant_override("separation",10)
			kv.add_child(h)
			var ks=HBoxContainer.new()
			ks.add_theme_constant_override("separation",3)
			ks.custom_minimum_size.x=162
			h.add_child(ks)
			for x in q[0]:
				ks.add_child(cap(x))
			var l=lab(q[1],INK,17)
			l.size_flags_vertical=SIZE_SHRINK_CENTER
			h.add_child(l)
	var b=btn("Back",func(): menu(true))
	b.custom_minimum_size=Vector2(170,42)
	b.size_flags_horizontal=SIZE_SHRINK_BEGIN
	v.add_child(b)
func set_quality(q):
	g.quality=q
	City.bias=[.55,1.0,1.35][q]
	var vp=get_viewport()
	vp.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_4X,Viewport.MSAA_8X][q]
	vp.scaling_3d_scale=[.8,1.0,1.0][q]
func pad_page(v):
	# a drawing of the pad with everything it does, and how it should feel
	var O=g.op
	var c=Control.new()
	c.custom_minimum_size=Vector2(0,minf(get_viewport_rect().size.y-390.0,430.0))
	c.draw.connect(func(): Pad.chart(c,g.pad.maker,F,FB))
	v.add_child(c)
	var grid=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",34)
	grid.add_theme_constant_override("v_separation",8)
	v.add_child(grid)
	var h=HBoxContainer.new()
	h.size_flags_horizontal=SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation",12)
	grid.add_child(h)
	var l=lab("Steering",INK,19)
	l.size_flags_horizontal=SIZE_SHRINK_BEGIN
	l.custom_minimum_size.x=150
	h.add_child(l)
	var s=HSlider.new()
	s.min_value=.4
	s.max_value=2.0
	s.step=.05
	s.value=O.v.stick
	s.size_flags_horizontal=SIZE_EXPAND_FILL
	s.custom_minimum_size=Vector2(170,28)
	s.focus_mode=FOCUS_NONE
	var n=lab("%d%%"%roundi(s.value*100),ACC,18,true)
	n.size_flags_horizontal=SIZE_SHRINK_END
	n.custom_minimum_size.x=48
	n.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	s.value_changed.connect(func(x): O.put("stick",x); n.text="%d%%"%roundi(x*100))
	h.add_child(s)
	h.add_child(n)
	for q in [["Up and down",["Normal","Flipped"],"pad_flip",false],["Rumble",["On","Off"],"rumble",true],["What the buttons do",["Always shown","Hidden"],"prompts",true]]:
		var hb=HBoxContainer.new()
		hb.size_flags_horizontal=SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation",5)
		grid.add_child(hb)
		var lb=lab(q[0],INK,19)
		lb.size_flags_horizontal=SIZE_SHRINK_BEGIN
		lb.custom_minimum_size.x=157
		hb.add_child(lb)
		for i in 2:
			var val=q[3] if i==0 else not q[3]
			var b=tab(q[1][i],func(): O.put(q[2],val); settings(),O.v[q[2]]==val)
			b.size_flags_horizontal=SIZE_EXPAND_FILL
			hb.add_child(b)
var opt_done=false
func _process(dt):
	if g.started and droppan!=null:
		rail_fit()
		bar_fit()
		if gbox!=null and gbox.visible:
			gbox_fit()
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
		if gbox==null:
			guide_box()
		guide_upd()
		for k in top:
			var r=g.rate.get(k,0.0)+g.eco.flow.get(k,0.0)
			var left_=g.res[k]/-r if r<-.005 else 1e9
			top[k].text=short(g.res[k])
			top[k].add_theme_color_override("font_color",Color("ff8a6a") if left_<240.0 else INK)
			res_b[k].rate.text=("%+.1f"%r if absf(r)<100 else "%+d"%r) if absf(r)>=.05 else "steady"
			res_b[k].rate.add_theme_color_override("font_color",Color("ff9a7a") if r<-.005 else Color("8fc878") if absf(r)>=.05 else DIM)
			res_b[k].r.tooltip_text="%s: %s, %+.2f a second%s"%[Data.RNAME[k],nice(g.res[k]),r,". Gone in %s at this rate."%mmss(left_) if left_<3600.0 else ""]
		if side.visible and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			side_refresh()
		var n=g.sel.size()
		selbox.visible=n>0 and g.pilot==null and menu_n==null and not g.bay.on and not g.room.on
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
		hint.visible=not g.pad.on and not g.room.on and (g.pilot!=null or not knows() or help_t>0.0)
		hint.text=("W S throttle   A D slide   Shift boost   Q dodge   E special   T target   G autopilot   V view   F leave" if g.pilot else "Click a marked world to see it   wheel zoom   right drag orbit   Page Up and Page Down change level   H home" if g.cd>9500 else "Left click select   right click order   right drag turn   wheel zoom   WASD move   F fly   J missions   G warships   O photo   Space trouble   Esc for every key" if help_t>0 else "") if menu_n==null and not g.bay.on else ""
	var vr=get_viewport_rect().size
	if size!=vr:
		position=Vector2.ZERO
		size=vr
	if fitw!=vr.x+ladder.size.x:
		# the top line gives up its pictures, then its spaces, before anything falls off the end
		fitw=vr.x+ladder.size.x
		logo.visible=vr.x>=1250.0
		var each_=(vr.x-(190.0 if logo.visible else 24.0)-ladder.size.x-190.0)/top.size()
		fitx=each_
		topbar.get_child(0).add_theme_constant_override("separation",int(clampf(each_-70.0,3.0,20.0)))
		for k in top:
			res_b[k].i.visible=each_>=58.0
			res_b[k].i.custom_minimum_size=Vector2(22,22) if each_>=70.0 else Vector2(17,17)
			top[k].custom_minimum_size.x=clampf(each_-34.0,30.0,46.0)
			top[k].add_theme_font_size_override("font_size",19 if each_>=74.0 else 16)
			res_b[k].rate.add_theme_font_size_override("font_size",14 if each_>=74.0 else 12)
	var th_=33.0 if slim_ else clampf((vr.y-190.0)/tabs.size()-3.0,30.0,52.0)
	for k in tabs:
		if tabs[k].custom_minimum_size.y!=th_:
			tabs[k].custom_minimum_size.y=th_
			tabs[k].add_theme_constant_override("icon_max_width",24 if th_>=52.0 else 20)
			tabs[k].text=tabs[k].get_meta("w") if th_>=52.0 else ""
			tabs[k].custom_minimum_size.x=36.0 if slim_ else 68.0
			tabs[k].size=Vector2(tabs[k].custom_minimum_size.x,th_)
			droppan.reset_size()
	tun.visible=not g.warp.is_empty()
	if tun.visible:
		tun.position=Vector2.ZERO
		tun.size=vr
		tun.material.set_shader_parameter("t",g.warp.t)
		var tc=Color(Data.DCOL[Data.AREAS[g.warp.to].t])
		tun.material.set_shader_parameter("col",Vector3(tc.r*tc.r,tc.g*tc.g,tc.b*tc.b)*1.1+Vector3(.03,.05,.10))
		move_child(tun,-1)
	# only as tall as what's in it
	var sy=roundf(minf(body.get_combined_minimum_size().y+4.0,clampf(vr.y-186.0,340.0,1100.0)))
	var sn=side.get_child(0).get_node("S")
	if sn.custom_minimum_size.y!=sy:
		sn.custom_minimum_size.y=sy
	if side.visible and side.size.y>side.get_combined_minimum_size().y+1.0:
		side.size=side.get_combined_minimum_size()
	bigt.l-=dt
	if spd_b!=null:
		spd_b.text="%dx"%int(g.speed) if g.speed>=1.0 else "1x"
		spd_b.icon=Icons.tex("fast") if g.speed>1.0 else null
		pause_b.icon=Icons.tex("play" if g.speed==0.0 and g.started else "pause")
	if card_ev.visible:
		card_ev.position=Vector2(vr.x-card_ev.size.x-146,vr.y-card_ev.size.y-64)
	if g.started:
		var ti=g.cosmos.tier(g.cd_g)
		for i in 4:
			if lad[i].get_meta("on",-1)!=int(i==ti):
				lad[i].set_meta("on",int(i==ti))
				dress_btn(lad[i],"on" if i==ti else "",6)
				lad[i].text=LADN[i] if i==ti else ""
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
	p.add_theme_stylebox_override("panel",p_card(9))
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
	if e.has("nm"):
		nm=e.nm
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
	if e.has("bld"):
		var ep=photo_("b_"+e.bld,Vector2(390,132))
		if ep!=null:
			v.add_child(ep)
			v.move_child(ep,0)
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
	var n=Data.GAL[Data.gal_of(i)].areas.size()
	return Vector2(180+(a.xi-(n-1)/2.0)*92,318-Data.gal_of(i)*68)
func draw_paths(c):
	var RV=g.rv
	var seen_=RV.stage>=2
	for k in 5:
		var G=Data.GAL[k]
		var kn=g.gal_known(k)
		c.draw_string(F,Vector2(4,318-k*68-20),G.name if kn else "Unknown galaxy",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(Data.THEMES[G.theme].col,.85) if kn else Color(.5,.48,.45))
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
	if Data.big:
		if gsel<0:
			gsel=Data.gal_of(sel_area)
		tabs_row([[0,"I"],[1,"II"],[2,"III"],[3,"IV"],[4,"V"]],gsel,func(k): gsel=k)
		var G_=Data.GAL[gsel]
		var kn=g.gal_known(gsel)
		head("%s: %d of %d places"%[G_.name,g.gal_held(gsel),G_.areas.size()] if kn else "A galaxy you haven't reached","galaxy")
		c.custom_minimum_size=Vector2(404,370)
		c.draw.connect(func(): draw_ground(c,gsel))
		c.gui_input.connect(func(e): ground_click(e,gsel))
		c.set_meta("spots",func(): return Data.GAL[gsel].areas.map(func(i): return spot_(i,gsel)))
	else:
		c.custom_minimum_size=Vector2(360,352)
		c.draw.connect(func(): draw_paths(c))
		c.gui_input.connect(func(e): path_click(e))
		c.set_meta("spots",func(): return range(Data.AREAS.size()).map(node_at))
	body.add_child(c)
	if Data.big:
		crossing(gsel)
	else:
		for kx in g.ind.cx:
			crossing(int(kx))
	if Data.war:
		the_night(gsel)
		the_recall()
		the_plot(gsel)
		the_war(gsel)
	lamp_road(gsel)
	steward_card(gsel)
	if g.gal_known(gsel) and g.fr.held(gsel)>=3:
		body.add_child(btn("Supply lines and running costs",func(): ktab="books"; show_panel("market")))
	if g.fn.on!=null:
		body.add_child(lab("%s: %s."%[Data.AREAS[int(g.fn.on.i)].name,g.fn.line(int(g.fn.on.i)).to_lower()],Color("ff9a7a"),17))
	if g.rv.line()!="":
		body.add_child(lab(g.rv.line(),Color("ff9a7a"),17))
	var a=Data.AREAS[sel_area]
	var st=g.areas[sel_area]
	body.add_child(lab(a.name,INK,24,true))
	body.add_child(lab("Yours" if st.won else "Home of %s"%Peoples.WHO[g.pe.holds(sel_area)].n if g.pe.holds(sel_area)>0 else "Held by the Dominion" if g.rv.held.has(sel_area) and g.rv.stage>=3 else "Theirs, for now" if g.fn.garrison(sel_area)>0.0 else "Nobody's yet",Color("f0d09a") if st.won else Color("ff7a5c") if g.rv.held.has(sel_area) and g.rv.stage>=3 else DIM,18))
	body.add_child(lab(a.rule,DIM,17))
	if Data.big:
		place_front(sel_area)
	else:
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
					bits.append(chip(k,"%+.1f"%rt[k],Color("9fdc86") if rt[k]>0 else Color("e0a888"),Data.RNAME[k]+", a second"))
			body.add_child(lab("%d bubble%s, all of them working."%[st.n,"" if st.n==1 else "s"],Color("8fc8e8"),17))
			if bits.size():
				body.add_child(chips(bits))
			if i!=0:
				body.add_child(lab("Supplies are getting through." if g.wd.supplied(i) else "Cut off. It runs at half pace until a convoy arrives.",Color("8fd07a") if g.wd.supplied(i) else Color("ff7a5c"),16))
			great_work(i) if i!=0 else null
		if int(st.get("foe",0))>0:
			body.add_child(lab("%d enemy ships are attacking it now."%st.foe,Color("ff7a5c"),17))
		if i==g.view:
			body.add_child(lab("You're looking at it.",ACC,16))
		elif g.wd.Z.has(i):
			body.add_child(lab("Asleep. It goes on earning, and wakes if anything happens there.",DIM,16))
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
		head("The gate from %s"%Data.AREAS[o].name,"gate")
		banner("g_"+kd,I[0],I[1],150,Color("e4d8ff"))
		body.add_child(lab(I[2],Color("b9a8ff"),17))
		body.add_child(lab("Good against it: "+I[3].left(1).to_lower()+I[3].substr(1),Color("8fc8e8"),16))
		var nd=g.gt.rec(o,i)
		var fl_=g.all_ships().filter(func(s): return s.ar==o and not s.cls in Data.CIV and s.drone==null)
		var me=str_of(fl_)
		versus(nd,me)
		if not g.exit_ready(o,i) and not g.gt.opened(o,i) and not Data.is_exit(o,i) and i!=13:
			body.add_child(lab(g.wr.why_gate(o,i),Color("ffb08a"),17))
			continue
		if not g.exit_ready(o,i) and not g.gt.opened(o,i):
			var k_=Data.gal_of(o)
			body.add_child(lab("It sleeps until every place in %s is yours: %d of %d so far."%[Data.GAL[k_].name,g.gal_held(k_),Data.GAL[k_].areas.size()],Color("ffb08a"),17))
			continue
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
var gsel=-1
func spot_(i,k):
	# where a place goes on the panel's map: the real sky, seen from above
	var o=Data.off_of(i)
	return Vector2(202,186)+Vector2(o.x,o.z)*(.0205 if Data.war and k>0 else .0222)
func draw_ground(c,k):
	var G=Data.GAL[k]
	var kn=g.gal_known(k)
	c.draw_style_box(sb(Color(.018,.022,.030,.92),Color(ACC,.35),4,0),Rect2(Vector2.ZERO,c.size))
	var rs=RandomNumberGenerator.new()
	rs.seed=k*7+3
	for i in 90:
		c.draw_circle(Vector2(rs.randf()*400+2,rs.randf()*366+2),rs.randf_range(.4,1.1),Color(1,1,1,rs.randf_range(.05,.28)))
	if not kn:
		c.draw_string(FB,Vector2(0,190),"Nobody has come back to draw it",HORIZONTAL_ALIGNMENT_CENTER,404,18,DIM)
		return
	var tc=Color(Data.THEMES[G.theme].col)
	for i in G.areas:
		for o in Data.AREAS[i].to:
			if not o in G.areas:
				continue
			if not (g.wd.has(i) or g.wd.has(o)):
				continue
			var way=g.gt.open(i,o)
			var front_=way and g.areas[i].won!=g.areas[o].won
			c.draw_line(spot_(i,k),spot_(o,k),Color(1,.42,.3,.85) if front_ else Color(ACC,.8) if way else Color(.72,.62,1,.55),2.2 if way else 1.4,true)
			if not way:
				c.draw_circle((spot_(i,k)+spot_(o,k))*.5,3.4,Color(.72,.62,1,.95))
	var names=[]
	for i in G.areas:
		var p=spot_(i,k)
		var st=g.areas[i]
		var kn_=g.wd.has(i) or st.won
		var fr=g.fn.wild(i)
		var r=(6.0+.9*g.fn.rank(i)) if fr else 10.0
		var pw=g.pe.holds(i) if kn_ else -1
		var col=Color("f2c46d") if st.won else Color(Peoples.WHO[pw].col) if pw>0 else tc if kn_ else Color(.58,.56,.54)
		if i==sel_area:
			c.draw_arc(p,r+6,0,TAU,30,Color.WHITE,1.8,true)
		c.draw_circle(p,r+2,Color(.03,.03,.035))
		if st.won:
			c.draw_circle(p,r,col)
		else:
			c.draw_circle(p,r,Color(col,.16 if kn_ else .05))
			c.draw_arc(p,r,0,TAU,26,Color(col,.95 if kn_ else .7),2.0,true)
			if pw>0:
				c.draw_circle(p,r*.55,col)
			elif kn_ and fr:
				c.draw_line(p-Vector2(3,3),p+Vector2(3,3),col,1.6,true)
				c.draw_line(p-Vector2(3,-3),p+Vector2(3,-3),col,1.6,true)
		if i==g.view:
			c.draw_circle(p,3.4,Color(.05,.04,.03) if st.won else Color.WHITE)
		if not st.won and kn_ and g.wr.use(i)!="" and g.wr.stands(i):
			# what they use it for
			var kp=g.wr.use(i)=="keep"
			var sz=18.0 if kp else 13.0
			c.draw_circle(p,(r+5) if kp else (r+3),Color(.03,.03,.035))
			c.draw_arc(p,(r+5) if kp else (r+3),0,TAU,26,Color(col,.95),2.2 if kp else 1.6,true)
			c.draw_texture_rect(Icons.tex(War.USE[g.wr.use(i)].ic),Rect2(p-Vector2(sz,sz)*.5,Vector2(sz,sz)),false,Color("ff9a7a") if kp else col)
		if g.fn.role(i)!="":
			c.draw_texture_rect(Icons.tex(Front.ROLE[g.fn.role(i)].ic),Rect2(p+Vector2(r+2,-r-12),Vector2(18,18)),false,Color("8fc8e8"))
		if (g.fn.on!=null and int(g.fn.on.i)==i) or int(st.get("foe",0))>0:
			c.draw_arc(p,r+4+2.5*absf(sin(g.T*4.0)),0,TAU,26,Color(1,.36,.26),2.4,true)
		elif g.fn.open_role(i):
			c.draw_arc(p,r+4,0,TAU,26,Color("8fc8e8"),1.8,true)
		if kn_ and (not fr or i==sel_area or (g.wr.use(i)=="keep" and not st.won)):
			names.append([p+Vector2(0,r+15),Data.AREAS[i].name.trim_prefix("The "),col])
	fleet_marks(c,func(i): return spot_(i,k) if i in G.areas else null)
	lamp_marks(c,func(i): return spot_(i,k) if i in G.areas else null)
	night_marks(c,func(i): return spot_(i,k) if i in G.areas else null)
	host_marks(c,func(i): return spot_(i,k) if i in G.areas else null)
	plot_marks(c,func(i): return spot_(i,k) if i in G.areas else null)
	for q in names:
		var w=F.get_string_size(q[1],0,-1,14).x
		var x=clampf(q[0].x-w/2,4,400-w)
		c.draw_string_outline(F,Vector2(x,q[0].y),q[1],0,-1,14,4,Color(0,0,0,.8))
		c.draw_string(F,Vector2(x,q[0].y),q[1],0,-1,14,INK)
func ground_click(e,k):
	if not (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
		return
	var b=-1
	var bd=22.0
	for i in Data.GAL[k].areas:
		var d=spot_(i,k).distance_to(e.position)
		if d<bd:
			bd=d
			b=i
	if b>=0:
		sel_area=b
		g.play("click")
		refresh()
func people_card(k):
	# one of the peoples: how they feel, what they'd like, and what's after them
	var p=g.pe.P[k]
	var w=Peoples.WHO[k]
	var c=card(w.n,w.s,"","",Callable(),false,"",[w.ic,Color(w.col)])
	var v=c.get_meta("v")
	var q=g.pe.step(k)
	var br=Control.new()
	br.custom_minimum_size=Vector2(0,24)
	br.size_flags_horizontal=SIZE_EXPAND_FILL
	br.mouse_filter=MOUSE_FILTER_IGNORE
	br.draw.connect(func():
		var W_=br.size.x
		br.draw_rect(Rect2(0,0,W_,8),Color(.03,.027,.027))
		br.draw_rect(Rect2(1,1,(W_-2)*p.rel/100.0,6),Color(w.col))
		for m in [[45,"friend"],[65,"ally"],[85,"sworn"]]:
			var x=W_*m[0]/100.0
			br.draw_rect(Rect2(x-1,-2,2,12),INK if p.rel>=m[0] else Color(.5,.45,.4))
			br.draw_string(F,Vector2(x-16,22),m[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14,INK if p.rel>=m[0] else DIM))
	v.add_child(br)
	v.add_child(lab("%s. %s"%[q[1],q[2]],INK,16))
	v.add_child(lab("%s: %s."%["What they share with you" if g.pe.friend(k) else "What they'd share with a friend",w.g.left(1).to_lower()+w.g.substr(1)],Color("8fc8e8"),15))
	v.add_child(lab("%d places in %s."%[g.pe.places(k).size(),Data.GAL[k].name],DIM,15))
	if p.sg!=null:
		v.add_child(lab("Under attack at %s, strength %s."%[Data.AREAS[int(p.sg.i)].name,nice(int(p.sg.v))] if p.sg.here else "%s will be attacked in %s, strength %s. They're asking for help."%[Data.AREAS[int(p.sg.i)].name,mmss(p.sg.t),nice(int(p.sg.v))],Color("ff9a7a"),16))
	var tl=g.pe.tale(k)
	if tl!=null:
		var tc=g.pe.tale_cost(k)
		v.add_child(lab(tl[1],Color(w.col),19,true))
		v.add_child(lab(tl[2],INK,16))
		v.add_child(tag("It takes",chips(tc.keys().map(func(x): return chip(x,nice(tc[x]),INK if g.res.get(x,0.0)>=tc[x] else Color("ff9a7a"),Data.RNAME[x])))))
		v.add_child(btn("Help them" if g.can(tc) else short_of(tc),func(): g.pe.tell(k); refresh(),not g.can(tc)))
	elif g.pe.part_(k)>=3:
		v.add_child(lab("%s stands beside your home. %s."%[Peoples.KEEP[k].n,Peoples.KEEP[k].g],Color("f0d09a"),15))
	elif g.pe.part_(k)>0:
		v.add_child(lab(Peoples.TALE[k][g.pe.part_(k)-1][4],DIM,15))
	if not p.want.is_empty():
		var why=g.pe.why_send(k)
		v.add_child(lab("They're asking for %s %s, for %s credits."%[nice(p.want.n),Data.RNAME[p.want.k].to_lower(),nice(p.want.cr)],ACC,16))
		v.add_child(btn("Send it" if why=="" else why,func(): g.pe.send(k); refresh(),why!=""))
	return c
func place_front(i):
	# what a frontier place is worth, who has it, and what it has become
	var a=g.areas[i]
	if g.pe.holds(i)>0 and g.pe.met(g.pe.holds(i)):
		people_card(g.pe.holds(i))
		if g.pe.P[g.pe.holds(i)].sg!=null and int(g.pe.P[g.pe.holds(i)].sg.i)==i:
			fleet_btns(i,"guard",Data.gal_of(i))
		if not g.pe.sieged(i):
			return
	if g.pe.can_give(i):
		card("Give it back","This was home to %s. They'd not forget it."%Peoples.WHO[g.pe.theirs(i)].n,"","Give it back",func(): g.pe.give(i); refresh(),false,"",["gift",Color(Peoples.WHO[g.pe.theirs(i)].col)])
	if g.fn.on!=null and int(g.fn.on.i)==i:
		var df=g.all_ships().filter(func(s): return not s.cls in Data.CIV and s.drone==null and s.cls!="scout")
		head("%s want it back"%g.fn.who(i),"sword")
		versus(int(g.fn.on.v),str_of(df),"Attackers","Your warships")
		body.add_child(dress_btn(btn("Send every warship to defend it",func(): g.wd.send(df,i,Vector3(0,6,40)); refresh(),df.is_empty()),"go"))
	if a.won and i!=0:
		if g.wr.use(i)!="":
			body.add_child(lab("It was their %s. %s"%[War.USE[g.wr.use(i)].n.to_lower(),War.USE[g.wr.use(i)].b],Color("8fc8e8"),16))
		var k=g.fn.rank(i)
		head("%s%s"%[Front.RANK[k],", "+Front.ROLE[g.fn.role(i)].n.to_lower() if g.fn.role(i)!="" else ""],"star")
		if k<6:
			var lo=Front.RX[k]
			var hi=Front.RX[k+1]*lerpf(1.0,g.pace,.7)
			body.add_child(slim((float(a.get("rx",0.0))-lo)/maxf(1.0,hi-lo),ACC,8))
			var nb=Front.NB[k+1]
			body.add_child(lab("Next: %s. Needs %d bubbles, and it has %d."%[Front.RANK[k+1],nb,int(a.n)] if int(a.n)<nb else "Next: %s. More bubbles and steady supplies bring it closer."%Front.RANK[k+1],Color("ffb08a") if int(a.n)<nb else DIM,15))
		if g.fn.role(i)!="":
			body.add_child(lab(Front.ROLE[g.fn.role(i)].d,Color("8fc8e8"),16))
		elif g.fn.open_role(i):
			body.add_child(lab("It's big enough to be known for something. Choose what. It's for good.",ACC,17))
			for r in Front.ROLE:
				card(Front.ROLE[r].n,Front.ROLE[r].d,"","Choose",func(): g.fn.set_role(i,r); refresh(),false,"",[Front.ROLE[r].ic,Color("8fc8e8")],true)
		elif k<3:
			body.add_child(lab("At Colony it can take on a role that its neighbours lean on.",DIM,15))
		return
	if not g.fn.wild(i) or not g.wd.has(i):
		return
	var v=g.fn.garrison(i)
	if v<=0.0:
		return
	if g.wr.use(i)!="":
		var U=War.USE[g.wr.use(i)]
		head("Their "+U.n.to_lower() if g.wr.use(i)!="keep" else "%s's keep"%g.wr.lord(g.wr.reg(i)),U.ic)
		body.add_child(lab(U.d,INK,16))
		body.add_child(lab(U.w,Color("ffb08a"),16))
		body.add_child(lab("Once you've settled it: "+U.b.left(1).to_lower()+U.b.substr(1),Color("8fc8e8"),16))
	var ws=g.fn.near(i).filter(func(q): return g.wr.listens(q) and g.wr.stands(q) and g.wr.reg(q)==g.wr.reg(i))
	if ws.size()>0 and not g.wr.broken(g.wr.reg(i)):
		body.add_child(lab("%s will send help here once you attack."%(("The watch post at " if g.wr.use(ws[0])=="watch" else "The garrison at ")+Data.AREAS[ws[0]].name),Color("ff9a7a"),16))
	head("Held by %s"%g.fn.who(i),"sword")
	var al=g.all_ships().filter(func(s): return not s.cls in Data.CIV and s.drone==null and s.cls!="scout")
	versus(int(v),str_of(al),"Garrison","Your warships")
	if str_of(al)>0:
		body.add_child(lab(g.ad.verdict(i,float(str_of(al))),DIM,16))
	fleet_btns(i,"take",i)
	body.add_child(dress_btn(btn("Send every warship to clear it" if g.ad.guards().is_empty() else "Send everybody but the home guard",func(): g.ad.all_out(i); refresh(),al.is_empty()),"go"))
func steward_card(k):
	# who looks after a galaxy for you, what for, and how freely
	if not g.sd.can(k):
		return
	var on_=g.sd.has(k)
	var s=g.sd.S.get(k,{p=0,ch="any"})
	head("Its steward","crew")
	body.add_child(lab(g.sd.line(k) if on_ else "%s will build this galaxy up for you: cities, levels, districts, what goes in all but the Home Cities, supply lines, what each place is for, and settlers for anywhere you clear. You can still do any of it yourself."%Steward.NAMES[k],INK if on_ else DIM,16))
	var r=[]
	for n in 3:
		r.append(btn(Steward.PURSE[n][0],func(): g.sd.hire(k,n); refresh(),s.p==n))
	row(r)
	body.add_child(lab(Steward.PURSE[s.p][1],DIM,15))
	if not on_:
		return
	var gr=GridContainer.new()
	gr.columns=3
	gr.add_theme_constant_override("h_separation",5)
	gr.add_theme_constant_override("v_separation",5)
	body.add_child(gr)
	for c in Steward.CH:
		var b=btn(Steward.CH[c].n,func(): g.sd.charter(k,c); refresh(),s.ch==c)
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size",15)
		gr.add_child(b)
	body.add_child(lab(Steward.CH[s.ch].d,Color("8fc8e8"),16))
func the_night(k):
	var N=g.nt
	if not N.on:
		return
	head("The Long Night","warn")
	body.add_child(lab(N.line(),Color("b79dff"),17))
	if N.heart>=0:
		card("The middle of the night","%s, in %s."%[Data.AREAS[N.heart].name,Data.GAL[Data.gal_of(N.heart)].name],"","Show it",func(): gsel=Data.gal_of(N.heart); sel_area=N.heart; refresh(),false,"",["sword",Color("b79dff")])
		fleet_btns(-1,"take",N.heart)
		return
	if not g.gal_known(k):
		return
	var nm=Data.GAL[k].name
	if N.lit(k):
		body.add_child(lab("The lantern in %s is lit. Nothing more will go dark here."%nm,Color("8fd07a"),16))
		return
	if not N.L.has(str(k)):
		card("A lantern for %s"%nm,"Four stages, made at home out of what every galaxy has, a little at a time. While it's lit the night can't come any further into this galaxy, and half of what's already here can't stay. The rest goes for whichever lantern you're building next, so have a fleet there when you light one.","","Start it",func(): N.begin(k); refresh(),N.why(k)!="",N.why(k),["home",Color("f2c46d")])
		return
	var q=N.L[str(k)]
	var at_=Data.AREAS[int(q.at)].name
	if not g.areas[int(q.at)].won:
		body.add_child(lab("The lantern stands over %s, and it's dark there. Win it back and they can carry on."%at_,Color("ff9a7a"),16))
		return
	body.add_child(lab("The lantern over %s: %d of 4 stages, and the next is %d%% paid for."%[at_,int(q.n),int(100*N.ready(k))],INK,16))
	body.add_child(slim((int(q.n)+N.ready(k))/4.0,Color("f2c46d"),8))
	var L_=[]
	for x in q.all:
		if q.need.has(x):
			L_.append(chip(x,short(int(ceil(float(q.need[x])))),Color("ff9a7a") if g.res.get(x,0.0)<=g.cw.least(x)+1.0 else INK,"%s: %s still to come"%[Data.RNAME[x],nice(int(ceil(float(q.need[x])))) ]))
	body.add_child(chips(L_))
	body.add_child(btn("Stop building for now" if q.on else "Carry on building",func(): q.on=not q.on; refresh()))
func night_marks(c,at,sc=1.0):
	if not g.nt.on:
		return
	for s_ in g.nt.D:
		var i=int(s_)
		var q=at.call(i)
		if q==null:
			continue
		c.draw_circle(q,10.0*sc,Color(.06,.04,.12,.94))
		c.draw_arc(q,10.0*sc,0,TAU,26,Color(.55,.42,1,.95),2.0*sc,true)
		if i==g.nt.heart:
			c.draw_arc(q,(16.0+3.0*absf(sin(g.T*2.0)))*sc,0,TAU,30,Color(.72,.58,1),2.6*sc,true)
	for k in g.nt.L:
		var q=at.call(int(g.nt.L[k].at))
		if q==null:
			continue
		var on_=int(g.nt.L[k].n)>=4
		for a in 8:
			c.draw_line(q+Vector2.from_angle(a*TAU/8)*11.0*sc,q+Vector2.from_angle(a*TAU/8)*(18.0 if on_ else 14.0)*sc,Color(1,.84,.5,.95 if on_ else .5),2.0*sc,true)
func lamp_road(k):
	# where the road comes out in this galaxy, and the way on to the next
	var W=g.cw
	if W.K.has(str(k)):
		head("The Lamp Road","road")
		body.add_child(lab("It comes out at %s."%Data.AREAS[W.head(k)].name,INK,17))
		if W.why_move(sel_area)=="" and Data.gal_of(sel_area)==k:
			body.add_child(btn("Bring it out at %s instead"%Data.AREAS[sel_area].name,func(): W.move(sel_area); refresh()))
			body.add_child(lab("The nearest ring on each side would have to be built again.",DIM,15))
		elif W.head(k)!=sel_area:
			body.add_child(lab("Choose any place of yours on the map to bring it out there instead.",DIM,15))
	if k>3 or not W.can(k):
		return
	var nx=Data.GAL[k+1].name
	if not W.K.has(str(k)):
		head("The Lamp Road","road")
	var n=W.piers(k)
	if not W.P.has(str(k)):
		card("A road to %s"%nx,"Six lit rings, starting at %s. Each one is made out of what you have at home, a little at a time, and lifts everybody's work by 0.6%%. When it's whole, ships step straight across, and it comes out wherever you choose."%Data.AREAS[W.head(k)].name,"","Start it",func(): W.begin(k); refresh(),W.why(k)!="",W.why(k),["road",Color("f2c46d")])
		return
	var c=Control.new()
	c.custom_minimum_size=Vector2(300,34)
	c.draw.connect(func():
		var w=c.size.x-28.0
		c.draw_line(Vector2(14,17),Vector2(14+w,17),Color(1,.7,.35,.25),2.0,true)
		if n>0:
			c.draw_line(Vector2(14,17),Vector2(14+w*(1.0 if n>=6 else (n-.5)/6.0),17),Color(1,.72,.36),3.0,true)
		for i in 6:
			var p=Vector2(14+w*(i+.5)/6.0,17)
			c.draw_circle(p,9.0,Color(.07,.06,.06))
			c.draw_arc(p,8.0,0,TAU,28,Color(1,.76,.42) if i<n else Color(.42,.36,.3),2.4,true)
			if i<n:
				c.draw_circle(p,3.6,Color(1,.86,.6))
			elif i==n:
				c.draw_arc(p,8.0,-PI/2,-PI/2+TAU*W.ready(k),24,Color(1,.76,.42),2.4,true))
	body.add_child(c)
	if not W.held(k):
		body.add_child(lab("Broken. Nothing crosses until both ends are yours again: %s and %s."%[Data.AREAS[W.head(k)].name,Data.AREAS[W.head(k+1)].name],Color("ff9a7a"),16))
		return
	if n>=6:
		body.add_child(lab("Whole. Ships go straight from %s to %s, everybody works 3.6%% harder for it, and there are four more berths."%[Data.AREAS[W.head(k)].name,Data.AREAS[W.head(k+1)].name],Color("8fd07a"),16))
		return
	var q=W.P[str(k)]
	if W.waiting():
		body.add_child(lab("The crews have gone over to the lanterns. They'll be back when those are lit.",Color("b79dff"),16))
	body.add_child(lab("%d of 6 rings lit. The next is %d%% paid for. It loads from home a little at a time, and never takes the last of anything."%[n,int(100*W.ready(k))],INK,16))
	var L=[]
	for x in q.all:
		var short_=q.need.has(x) and g.res.get(x,0.0)<=W.least(x)+1.0
		L.append(chip(x,short(int(ceil(float(q.need.get(x,0.0))))) if q.need.has(x) else "all there",Color("8fd07a") if not q.need.has(x) else Color("ff9a7a") if short_ else INK,"%s: %s"%[Data.RNAME[x],"all there" if not q.need.has(x) else "%s still to come%s"%[nice(int(ceil(float(q.need[x])))),". There's none to spare at home" if short_ else ""]]))
	body.add_child(chips(L))
	body.add_child(btn("Stop building for now" if q.on else "Carry on building",func(): q.on=not q.on; refresh()))
func lamp_marks(c,at,sc=1.0):
	# where the road comes out: a lit ring round the place, with a lamp over it
	for k in 5:
		if k>0 and not g.cw.K.has(str(k)) or k==0 and g.cw.piers(0)==0:
			continue
		var q=at.call(g.cw.head(k))
		if q==null:
			continue
		for i in 12:
			c.draw_arc(q,11.5*sc,i*TAU/12,i*TAU/12+.32,4,Color(1,.78,.42),2.6*sc,true)
		c.draw_circle(q+Vector2(0,-11.5)*sc,3.0*sc,Color(1,.88,.62))
func the_recall():
	# the hosts, where they're bound, and who's going to meet them
	if not g.hs.on():
		return
	head("On the road" if g.hs.H.any(func(h): return h.get("ng",false)) else "The Recall","warn")
	for h in g.hs.H:
		card(h.nm,g.hs.line(h),"","Show it",func(): gsel=int(h.k); sel_area=int(h.to); refresh(),false,"",["sword",Color("ff7a5c")])
		fleet_btns(-1,"hunt",h.id)
func the_plot(k):
	# what the enemy here is up to, and everything that can be done about it
	var P=g.plo
	for x in P.Q:
		var q=P.Q[x]
		if q.a==0 or q.a==9:
			continue
		# it's told on the page of its own galaxy, and of any it has got into
		var here=P.mine_(x).filter(func(h): return int(h.k)==k)
		if x!=k and here.is_empty() and not (q.th=="abyss" and k<g.gals_reached()):
			continue
		var D=Plots.T[q.th] if q.th!="guests" else Guests.G[q.of]
		head(D.n,D.ic)
		body.add_child(lab(P.state(x),INK,17))
		body.add_child(lab(D.how if q.th!="guests" else P.gu.how(q),DIM,15))
		if q.th=="guests":
			guests_card(x,q)
		if q.th=="raiders" and q.a==2 and not q.has("who"):
			var dc=P.debt_cost(x)
			for r in P.captains(x):
				card("Buy %s's debt"%g.wr.lord(r),g.wr.say(r,"His garrisons are over a quarter weaker, and nobody sets out from %s to attack you again."%Data.AREAS[Data.REG[r].keep].name),dc,"Buy it",func(): P.buy_debt(x,r); refresh(),not g.can(dc),short_of(dc),["star",ACC])
			card("Read them out","Every captain in the galaxy hears what the others pay. Every garrison is an eighth weaker, and the Toll King comes at once.","","Read them",func(): P.read_out(x); refresh(),false,"",["warn",ACC])
		if q.th=="raiders" and q.a==4:
			card("Give him the roads","He knows every one of them. %s, for good."%up1(g.gr.fx_text(Plots.END.toll_kept[2])),"","He can start Monday",func(): P.done(x,"toll_kept"); refresh(),false,"",["road",ACC])
			card("Burn the barriers","And send him home without the coat. %s, for good."%up1(g.gr.fx_text(Plots.END.toll_broken[2])),"","Burn them",func(): P.done(x,"toll_broken"); refresh(),false,"",["warn",ACC])
		if q.th=="chair" and q.has("job"):
			var ji=int(q.job.i)
			card("Take %s for %s"%[Data.AREAS[ji].name,g.wr.lord(q.job.r)],g.wr.say(q.job.r,"It belongs to %s, and it's held with %s. Do it in %s and %s sends half his men home, and some money."%[g.wr.lord(g.wr.reg(ji)),nice(int(g.fn.garrison(ji))),mmss(q.job.t),g.wr.lord(q.job.r)]),"","Show it",func(): gsel=x; sel_area=ji; refresh(),false,"",["star",ACC])
		if q.th=="chair" and q.a==2:
			var kc=P.crown_cost(x)
			var busy_=P.mine_(x,"moot").any(func(h): return h.here)
			for r in P.claimants(x):
				card("Back %s"%g.wr.lord(r),g.wr.say(r,("He has no garrisons left to send home, but he'd owe you for it. %s, for good." if g.wr.broken(r) else "He'd owe you for it. His garrisons are nearly a third weaker, and nobody sets out from his ground again. %s, for good.")%up1(g.gr.fx_text(Plots.END.chair_yours[2]))),kc,g.wr.say(r,"Back him"),func(): P.crown(x,r); refresh(),busy_ or not g.can(kc),short_of(kc),["star",ACC])
		if q.th=="undead" and q.a==1:
			row([btn("Walk with them",func(): q.kind=true; refresh(),q.kind),btn("Stop them",func(): q.kind=false; refresh(),not q.kind)])
			body.add_child(lab("Your ships will fall in beside them." if q.kind else "Your ships will open fire.",Color("8fc8e8") if q.kind else Color("ff9a7a"),15))
		if q.has("need"):
			body.add_child(slim(P.ready(q),ACC,8))
			body.add_child(chips(q.need.keys().map(func(y): return chip(y,short(q.need[y]),INK,"%s still to come. They take what you can spare."%Data.RNAME[y]))))
		if q.th=="abyss" and q.a==1:
			var j=k
			if q.posts.has(j):
				body.add_child(lab("There's a listening post in %s%s."%[Data.GAL[j].name,"" if q.posts[j]<=0.0 else ", ready in "+mmss(q.posts[j])],Color("8fd07a"),16))
			else:
				var pc=P.post_cost(x)
				card("A listening post in %s"%Data.GAL[j].name,"It hears the thing below when it feeds on this galaxy.",pc,"Put it out",func(): P.post(x,j); refresh(),not g.can(pc),short_of(pc),["eye",ACC])
		if q.th=="abyss" and q.a==2:
			var bc=P.bait_cost(x)
			var why_=P.bait_why(x,sel_area)
			card("Bait it at %s"%Data.AREAS[sel_area].name,"It comes up five minutes later. Have every ship you can spare there first.",bc,"Send the convoy",func(): P.bait(x,sel_area); refresh(),why_!="" or not g.can(bc),why_ if why_!="" else short_of(bc),["eye",ACC])
		for h in (P.mine_(x) if x==k else here):
			card(h.nm.left(1).to_upper()+h.nm.substr(1),P.line(h),"","Show it",func(): gsel=int(h.k); sel_area=int(h.to); refresh(),false,"",["sword",Color(Data.THEMES[Plots.looks(q.th)].col)])
			if h.kd=="run":
				body.add_child(btn(g.wr.say(int(h.r),"Take his money and let it by: %s credits"%nice(P.hush_cost(h))),func(): P.let_by(h); refresh(),h.here))
			if h.kd=="toll":
				priced_btn("Pay him to go away",P.pay_cost(h),func(): P.pay_off(h); refresh(),h.here)
			if h.kd=="nest":
				priced_btn("Smoke it out",P.smoke_cost(h),func(): P.smoke(h); refresh(),h.here)
			if h.kd=="count":
				priced_btn("Give it the wrong answers",P.lie_cost(h),func(): P.lie(h); refresh(),h.here)
			fleet_btns(-1,"hunt",h.id)
func guests_card(x,q):
	# where they might live and what they'd do there, or what they do for you at the end of it
	var U=g.plo.gu
	if q.has("pick"):
		for i in q.pick:
			var c=card(Data.AREAS[i].name,"In %s. %s, %d bubble%s."%[Data.GAL[Data.gal_of(i)].name,Front.RANK[g.fn.rank(i)] if g.fn.rank(i)>0 else "A place",int(g.areas[i].n),"" if int(g.areas[i].n)==1 else "s"],"","Show it",func(): gsel=Data.gal_of(i); sel_area=i; refresh(),false,"",["home",ACC])
			var r=HBoxContainer.new()
			r.add_theme_constant_override("separation",6)
			for kd in Guests.WORK:
				var b=btn(Guests.WORK[kd].n,func(): U.choose(x,i,kd); refresh())
				b.tooltip_text=Guests.WORK[kd].d+"."
				b.size_flags_horizontal=SIZE_EXPAND_FILL
				r.add_child(b)
			c.get_meta("v").add_child(r)
		for kd in Guests.WORK:
			body.add_child(lab("%s: %s."%[Guests.WORK[kd].n,Guests.WORK[kd].d.left(1).to_lower()+Guests.WORK[kd].d.substr(1)],Color("8fc8e8"),15))
	if q.has("home"):
		var i=int(q.home.i)
		card(Data.AREAS[i].name,"They'll %s here."%Guests.WORK[q.home.kd].n.to_lower(),"","Show it",func(): gsel=Data.gal_of(i); sel_area=i; refresh(),false,"",[Guests.WORK[q.home.kd].ic,ACC])
	if q.a==2:
		for e in ["a","b"]:
			var A=Guests.G[q.of][e]
			card(A[0],"%s %s, for good."%[A[1],up1(g.gr.fx_text(Guests.END["guests_%s_%s"%[q.of,e]][2]))],"","This one",func(): U.finish(x,e); refresh(),false,"",["star",ACC])
	if q.homes.size()>0:
		body.add_child(lab("Homes in "+", ".join(q.homes.map(func(h): return "%s (%s)"%[Data.AREAS[int(h.i)].name,Guests.WORK[h.kd].n.to_lower()])),Color("8fd07a"),15))
func priced_btn(t,c,f,off=false):
	var r=HBoxContainer.new()
	r.add_theme_constant_override("separation",8)
	var b=btn(t,f,off or not g.can(c))
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.tooltip_text=short_of(c)
	r.add_child(b)
	r.add_child(chips(c.keys().map(func(k): return chip(k,short(c[k]),INK if g.res.get(k,0.0)>=c[k] else Color("ff9a7a"),"%s: you have %s"%[Data.RNAME[k],nice(g.res.get(k,0.0))]))))
	body.add_child(r)
func plot_marks(c,at,sc=1.0):
	# whoever has settled in a place of yours, and whoever is on the road to one
	for h in g.plo.V:
		var q=at.call(int(h.to))
		if q==null:
			continue
		var col=Color(Data.THEMES[Plots.looks(g.plo.Q[h.pl].th)].col)
		if h.took==0 and h.at>=0:
			var p=at.call(int(h.at))
			if p!=null:
				var d=(q-p).normalized()
				var l=p.distance_to(q)
				var x=fmod(g.T*10.0,11.0)
				while x<l-8.0:
					c.draw_line(p+d*x,p+d*minf(l-6.0,x+6.0),Color(col,.95),2.2*sc,true)
					x+=11.0
		c.draw_arc(q,(12.0+2.0*absf(sin(g.T*3.0)))*sc,0,TAU,26,col,2.2*sc,true)
		var m=q+Vector2(12,-12)*sc
		c.draw_circle(m,7.5*sc,Color(.03,.03,.035,.95))
		c.draw_arc(m,7.5*sc,0,TAU,22,col,1.8*sc,true)
		c.draw_circle(m,2.8*sc,col)
	for x in g.plo.Q:
		var q=g.plo.Q[x]
		if q.a in [2,3] and q.has("at") and q.th!="abyss":
			var p=at.call(int(q.at))
			if p!=null:
				c.draw_arc(p,14.0*sc,0,TAU,26,Color(Data.THEMES[Plots.looks(q.th)].col),2.4*sc,true)
func host_marks(c,at,sc=1.0):
	# a red banner for each host, and the road it's on
	for h in g.hs.H:
		var q=at.call(int(h.to))
		if q==null:
			continue
		var p=at.call(int(h.at)) if h.at>=0 else null
		if p==null:
			p=q+Vector2(58,-40)*sc
		if not h.here:
			var d=(q-p).normalized()
			var l=p.distance_to(q)
			var x=fmod(g.T*12.0,11.0)
			while x<l-8.0:
				c.draw_line(p+d*x,p+d*minf(l-6.0,x+6.0),Color(1,.34,.24,.95),2.2*sc,true)
				x+=11.0
			p=p.lerp(q,clampf(1.0-h.t/420.0,0.0,.86)) if h.at>=0 else p
		else:
			p=q+Vector2(12,-12)*sc
		c.draw_arc(q,(13.0+2.5*absf(sin(g.T*4.0)))*sc,0,TAU,26,Color(1,.34,.24),2.2*sc,true)
		c.draw_circle(p,8.5*sc,Color(.10,.02,.02,.95))
		c.draw_arc(p,8.5*sc,0,TAU,24,Color(1,.34,.24),1.8*sc,true)
		c.draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-5)*sc,p+Vector2(5,-1)*sc,p+Vector2(-4,4)*sc]),Color(1,.55,.4))
func the_war(k):
	# who holds this galaxy, region by region, and what's holding them up
	if not g.gal_known(k) or g.gal_done(k):
		return
	var L=range(Data.REG.size()).filter(func(r): return Data.REG[r].k==k and Data.REG[r].areas.any(func(i): return g.wd.has(i)))
	if L.is_empty():
		return
	head("Who holds it","sword")
	for r in L:
		var R=Data.REG[r]
		var kp=int(R.keep)
		var won_=R.areas.filter(func(i): return g.areas[i].won).size()
		var c=card(g.wr.lord(r),"%s%s\n%d of its %d places are yours."%["" if g.wr.broken(r) else War.WAY[g.wr.way(r)].n+". "+War.WAY[g.wr.way(r)].d+"\n",g.wr.advice(r),won_,R.areas.size()],"","" if not g.wd.has(kp) else "Show the keep",func(): sel_area=kp; refresh(),false,"",["star" if not g.wr.broken(r) else "check",Color("ff9a7a") if not g.wr.broken(r) else Color("8fd07a")])
		if g.wr.broken(r):
			continue
		var bits=[]
		for u in ["yard","works","store","watch"]:
			if g.wr.left(r,u)>0:
				bits.append(chip(War.USE[u].ic,str(g.wr.left(r,u)),INK,War.USE[u].n+": "+War.USE[u].d,Color("ff9a7a")))
		if bits.size()>0:
			c.get_meta("v").add_child(chips(bits))
		if R.areas.any(func(i): return g.fn.camped(i)):
			fleet_btns(-1,"region",r)
func crossing(k):
	var q=g.ind.cx.get(str(k))
	if q==null:
		return
	head("The expedition to %s"%Data.GAL[k+1].name,"fleet")
	body.add_child(lab("%d%% provisioned. It loads from home, a little at a time, as you make things. When it's all aboard they set off, and the galaxy is open."%int(100*g.ind.ready(k)),INK,16))
	var buys=q.get("buy",false)
	if q.on:
		var say="They're spending %s credits a second. %s so far."%[nice(int(q.get("bill",0.0))),nice(int(q.get("paid",0.0)))] if buys and float(q.get("bill",0.0))>0.0 else "They've stopped until there's more in the bank. They always leave you %s."%nice(int(g.ind.purse())) if buys else "They'll buy whatever home is short of and bring it straight aboard. It costs over half as much again as the Market does, and they never take your last %s credits."%nice(int(g.ind.purse()))
		card("Outfitters",say,{},"Send them away" if buys else "Send for them",func(): q.buy=not buys; g.play("click"); refresh())
	for x in q.all:
		var got=q.all[x]-q.need.get(x,0.0)
		var r=row([ico(x,20,Color(Data.RCOL[x]))])
		var v=VBoxContainer.new()
		v.add_theme_constant_override("separation",1)
		v.size_flags_horizontal=SIZE_EXPAND_FILL
		r.add_child(v)
		var done_=not q.need.has(x)
		v.add_child(lab("%s: %s"%[Data.RNAME[x],"all aboard" if done_ else "%s of %s"%[nice(int(got)),nice(q.all[x])]],Color("8fd07a") if done_ else INK if g.res.get(x,0.0)>5.0 else Color("ff9a7a"),16))
		v.add_child(slim(got/maxf(1.0,q.all[x]),Color("8fd07a") if done_ else Color(Data.RCOL[x]),6))
	body.add_child(btn("Stop loading for now" if q.on else "Start loading again",func(): q.on=not q.on; refresh()))
func path_click(e):
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		for i in Data.AREAS.size():
			if node_at(i).distance_to(e.position)<24:
				sel_area=i
				g.play("click")
				refresh()
var sel_x=""
func tier_now():
	return clampi(g.cosmos.tier(g.cd_g),2,3) if g.cd_g>9500 else 2
func p_site():
	var t=tier_now()
	var R=g.rl
	var far_=g.cd_g>9500
	tabs_row([[2,"Star system"],[3,"Galaxies"]],t if far_ else -1,func(i): g.sel_site=null; sel_x=""; g.sel_gal=-1; g.cinematic=2.5; g.follow=null; g.cd_g=g.view_d(i))
	ptitle.text=Cosmos.NAMES[t]
	if not far_:
		body.add_child(lab("Everything past your bubbles: the planets of this star system, and the galaxies beyond it. Choose one and go and look.",DIM,17))
		summary()
		return
	var s=g.sel_site
	var k=g.cosmos.gal_k
	if t==2 and sel_x=="comet" and R.comet!=null:
		card("The comet","It leaves the system in %s. There's enough ice in the tail for a city."%mmss(R.comet.T-R.comet.t),{energy=int(60*Data.PAY[2])},"Catch it" if not R.comet.got else "Caught",func(): R.catch_(),R.comet.got or not g.can({energy=int(60*Data.PAY[2])}))
		return
	if t==2 and s!=null:
		return p_planet(s)
	if t==3 and sel_x=="gal" and g.sel_gal>=0:
		return p_galaxy(g.sel_gal)
	if t==2:
		var G=Data.GAL[k]
		body.add_child(lab(G.name,Color(Data.THEMES[G.theme].col),22,true))
		body.add_child(lab("%d of %d places here are yours. Click a planet to claim it or give it work."%[g.gal_held(k),G.areas.size()],DIM,16))
		summary()
		if k==0:
			p_sun()
			p_belt()
		if R.comet!=null:
			card("A comet","It leaves in %s."%mmss(R.comet.T-R.comet.t),"","Look",func(): sel_x="comet"; refresh())
		head("Planets")
		for n in R.nodes(k):
			card(n.name,R.line(n),"","Open",func(): g.sel_site=n; refresh(),false,"Claim ship arriving in %s"%mmss(n.left) if n.left>0 else "")
		return
	body.add_child(lab("Five galaxies, each with its own enemy and its own things to learn. Hold every place in one, beat what guards its door, and the next one opens.",DIM,16))
	for q in 5:
		gal_card(q)
func gal_card(k):
	var G=Data.GAL[k]
	var T_=Data.THEMES[G.theme]
	var kn=g.gal_known(k)
	var st_="You are here. " if k==Data.gal_of(g.view) else ""
	st_+=("All %d places are yours."%G.areas.size() if g.gal_done(k) else "%d of %d places are yours."%[g.gal_held(k),G.areas.size()]) if kn else "Nobody has been."
	var p=card(G.name if kn else "An unknown galaxy",T_.who+". "+st_,"","Open",func(): g.sel_gal=k; sel_x="gal"; refresh())
	p.modulate=Color.WHITE if kn else Color(.75,.72,.7)
func p_galaxy(k):
	var G=Data.GAL[k]
	var T_=Data.THEMES[G.theme]
	var kn=g.gal_known(k)
	row([btn("Back",func(): sel_x=""; g.sel_gal=-1; refresh())])
	body.add_child(lab(G.name if kn else "An unknown galaxy",Color(T_.col) if kn else INK,24,true))
	body.add_child(lab(T_.who,Color(T_.col),18,true))
	body.add_child(lab(T_.quirk,DIM,16))
	if not kn:
		var e=Data.GAL[k-1].exit if k>0 else null
		if e!=null:
			body.add_child(lab("The way in is the gate from %s, in %s. %s keeps it."%[Data.AREAS[e[0]].name,Data.GAL[k-1].name,Gates.INFO[Gates.kind(e[0],e[1])][0]],INK,16))
		return
	head("Places %d of %d"%[g.gal_held(k),G.areas.size()])
	for a in G.areas.filter(func(q): return g.wd.has(q) or not g.fn.wild(q)):
		var st_=g.areas[a]
		var w=("yours, %d bubble"+("" if st_.n==1 else "s"))%st_.n if st_.won else "held by the Dominion" if g.rv.held.has(a) and g.rv.stage>=2 else place_word(a)
		var b=btn("%s  —  %s"%[Data.AREAS[a].name,w],func(): sel_area=a; show_panel("paths"))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		body.add_child(b)
	var un_=G.areas.filter(func(q): return not g.wd.has(q) and g.fn.wild(q)).size()
	if un_>0:
		body.add_child(lab("%d more that nobody has seen yet."%un_,DIM,16))
	var e=G.exit
	if e!=null:
		head("The way on")
		var kd=Gates.kind(e[0],e[1])
		var I=Gates.INFO[kd]
		var stt=g.gal_state(k)
		body.add_child(lab("%s keeps the gate from %s to %s."%[I[0],Data.AREAS[e[0]].name,Data.GAL[k+1].name],INK,17))
		body.add_child(lab(["It sleeps until every place in %s is yours."%G.name,"It's awake. Strength about %d. %s"%[g.gt.rec(e[0],e[1]),I[3]],"Beaten. "+("The expedition is being provisioned: %d%%."%int(100*g.ind.ready(k)) if g.ind.cx.has(str(k)) else "The road is open.")][stt],[DIM,Color("ffb08a"),Color("8fd07a")][stt],16))
	head("Goals")
	for q in g.gal_goals(k):
		var dn=q.n>=q.of
		body.add_child(lab("%s  %s  (%d of %d)"%["✓" if dn else "·",q.t,mini(q.n,q.of),q.of],Color("8fd07a") if dn else INK,16))
		body.add_child(lab("   "+q.r.left(1).to_upper()+q.r.substr(1)+("" if dn else ""),DIM,14))
	var GP=Realm.GPROJ[G.theme]
	var gn=int(g.rl.gp.get(k,0))
	head("Great project: %s"%GP[0])
	body.add_child(lab(GP[1],DIM,15))
	if g.rl.gp_t.has(k):
		body.add_child(lab("Stage %d going up: %s left."%[gn+1,mmss(g.rl.gp_t[k])],ACC,16))
	elif gn<5:
		var gc=g.rl.gp_cost(k)
		var gw=g.rl.gp_why(k)
		card("Stage %d of 5"%(gn+1),"",gc,"Build",func(): g.rl.gp_build(k),gw!="" or not g.can(gc),gw if gw!="" else short_of(gc))
	else:
		body.add_child(lab("All five stages stand.",Color("f0d09a"),16))
	var rr=g.route_pay(k)
	head("Trade route")
	if g.routes.has(k):
		body.add_child(lab(("Running: %s +%.1f a second."%[Data.RNAME[rr[0]],rr[1]]) if float(g.routes[k].cut)<=0 else "Cut by raiders. Clear them out, or it reopens in %s."%mmss(g.routes[k].cut),Color("8fd07a") if float(g.routes[k].cut)<=0 else Color("ffb08a"),16))
	else:
		var rc_=g.route_cost(k)
		var rw=g.route_why(k)
		card("Open a trade route","Sends home %s, %.1f a second. When this galaxy flares up, the raid cuts it until you clear it."%[Data.RNAME[rr[0]].to_lower(),rr[1]],rc_,"Open",func(): g.route_open(k); refresh(),rw!="" or not g.can(rc_),rw if rw!="" else short_of(rc_))
	head("What it can teach")
	for id in Data.TECH:
		var t=Data.TECH[id]
		if t.get("theme","")!=G.theme:
			continue
		body.add_child(lab("%s%s: %s"%[t.name,"  (done)" if g.tech.has(id) else "",t.desc],Color("8fd07a") if g.tech.has(id) else INK,15))
	body.add_child(btn("Research",func(): show_panel("research")))
	var here=G.areas.filter(func(a): return g.wd.has(a))
	if here.size()>0 and k!=Data.gal_of(g.view):
		body.add_child(btn("Go there",func(): g.sel_gal=-1; sel_x=""; g.wd.go_look(here[0])))
func summary():
	var R=g.rl
	if R.sum.size()>0:
		body.add_child(lab("From your planets, together: "+g.gr.fx_text(R.sum)+".",Color("8fc8e8"),16))
	if R.flat.size()>0:
		var b=[]
		for k in R.flat:
			if R.flat[k]>.01:
				b.append("+%.1f %s"%[R.flat[k],Data.RNAME[k].to_lower()])
		if b.size()>0:
			body.add_child(lab(", ".join(b)+" a second.",Color("8fc8e8"),16))
func p_sun():
	var R=g.rl
	var n=R.sun
	if n>=5:
		card("The lantern",Realm.SUN[4][1],"","",Callable(),false,"Finished")
		return
	var c=R.sun_cost()
	card("Round the sun: "+Realm.SUN[n][0].to_lower(),Realm.SUN[n][1],c,"" if R.sun_t>0 else "Build",func(): R.build_sun(); refresh(),not g.can(c),"%s left"%mmss(R.sun_t) if R.sun_t>0 else "Stage %d of 5. Energy +9%% everywhere%s"%[n+1,", and every world +5%" if n==4 else ""])
func p_belt():
	var R=g.rl
	var c=R.belt_cost()
	card("The belt works","Robots in the asteroid belt, sending home ore, metal and a little crystal.",c if R.belt<5 else "","Add a line" if R.belt<5 else "",func(): R.build_belt(); refresh(),not g.can(c),"%d of 5 lines running"%R.belt)
func p_planet(s):
	var R=g.rl
	ptitle.text=s.name
	row([btn("Back",func(): g.sel_site=null; refresh())])
	body.add_child(lab(s.name,INK,24,true))
	body.add_child(lab("%s in %s. %s"%[Realm.TYPES[s.ty],Data.GAL[s.k].name,Realm.TYPED[s.ty]],DIM,16))
	if s.left>0:
		body.add_child(lab("The claim ship arrives in %s."%mmss(s.left),Color("7fd0ff"),18))
		return
	if s.o!=0:
		var c=R.cost(s)
		var w=R.why(s)
		card("Claim it","A claim ship, a beacon and a flag. Once it's yours it has room for three jobs.",c,"Claim",func(): R.claim(s),w!="" or not g.can(c),w if w!="" else short_of(c))
		head("What it could be for")
		for id in R.options_native(s):
			card(Realm.FAC[id].name,R.fac_text(id),"","",Callable(),false,"","f_"+id)
		return
	var B=R.built(s)
	head("Jobs  %d of %d"%[B.size(),Realm.SLOTS])
	for j in B.size():
		var f=B[j]
		var F_=Realm.FAC[f.id]
		if int(f.lv)<3:
			var u=R.up_cost(s,j)
			card("%s, level %d"%[F_.name,f.lv],F_.d,u,"Upgrade",func(): R.upgrade(s,j),not g.can(u),"Now: %s. Next: %s."%[R.fac_text(f.id,f.lv),R.fac_text(f.id,f.lv+1)],"f_"+f.id)
		else:
			card("%s, level 3"%F_.name,F_.d,"","",Callable(),false,"Now: %s. As good as it gets."%R.fac_text(f.id,3),"f_"+f.id)
		var id_=f.id
		if Room.JOB.has(id_):
			row([btn("Look inside",func(): g.room.open_job(s,id_))])
	if B.size()>=Realm.SLOTS:
		return
	head("Give it a job")
	for id in R.options(s):
		if B.any(func(f): return f.id==id):
			continue
		var c=R.fac_cost(s,id)
		var w=R.fac_why(s,id)
		var F_=Realm.FAC[id]
		if w.begins_with("Research"):
			body.add_child(lab("%s: %s"%[F_.name,w],Color(.55,.52,.48),15))
			continue
		card(F_.name,F_.d,c,"Build",func(): R.build(s,id),w!="" or not g.can(c),R.fac_text(id)+(". "+w if w!="" else ". "+short_of(c) if not g.can(c) else ""),"f_"+id)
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
	menu_n.theme=theme
	var bgp=ColorRect.new()
	bgp.color=Color(.01,.01,.015,.62)
	menu_n.add_child(bgp)
	bgp.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var root=VBoxContainer.new()
	menu_n.add_child(root)
	var fit_=minf(1.0,minf((size.x-36.0)/1380.0,(size.y-(58.0 if g.pad.on else 24.0))/850.0))
	root.scale=Vector2.ONE*fit_
	root.position=Vector2(size.x/2-690*fit_,54 if fit_>=1.0 else 14)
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
func taken(vs):
	# where the screen's own furniture is, so nobody's name is written behind it
	var o=[Rect2(0,0,vs.x,46)]
	if panel!="" and side!=null and side.visible:
		o.append(side.get_global_rect().grow(4))
	if gbox!=null and gbox.visible:
		o.append(gbox.get_global_rect().grow(6))
	if g.cd<9500:
		o.append(Rect2(vs.x-218,vs.y-218,218,218))
	var y=64.0
	for t in toasts:
		o.append(Rect2(vs.x-470,y,470,30))
		y+=32.0
	return o
func fits(rc):
	for u in lused:
		if u.intersects(rc):
			return false
	return true
func ntxt(p,t,c,sz=15):
	# a name that gives way to any name already there
	var w=F.get_string_size(t,0,-1,sz).x
	var rc=Rect2(p-Vector2(w/2+3,sz-2),Vector2(w+6,sz+3))
	for u in lused:
		if u.intersects(rc):
			return
	lused.append(rc)
	txt(p,t,c,sz)
func txt(p,t,c,sz=17,center=true,f=null):
	t=g.pad.words(t)
	f=f if f else F
	var w=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var q=p-Vector2(w/2 if center else 0,0)
	draw_string_outline(f,q,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color(0,0,0,.75*c.a))
	draw_string(f,q,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func plq(r,ac=null,a=1.0):
	# a small plate behind words drawn over the world
	var st=plate(Color(.105,.090,.082,.93),Color(.045,.040,.042,.93),Color(.36,.28,.19) if ac==null else Color(ac.r,ac.g,ac.b,1.0),4,4)
	st.modulate_color=Color(1,1,1,a)
	draw_style_box(st,r)
func bar(p,w,f,c):
	draw_rect(Rect2(p-Vector2(w/2,0),Vector2(w,4)),Color(0,0,0,.65))
	draw_rect(Rect2(p-Vector2(w/2,0),Vector2(w*clampf(f,0,1),4)),c)
func _draw():
	if g==null or not g.started or menu_n!=null:
		return
	if g.room.on:
		g.room.draw(self,F,FB)
		draw_toasts(size)
		return
	if not g.cine.is_empty():
		cine_draw(size)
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
	if not far and g.pilot==null and g.cd>170.0:
		traffic(cam)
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
		if c.hp<c.maxhp*.98 and (r>17.0 or c.owner_id!=0 or (r>6.0 and (c.hp<c.maxhp*.35 or g.T-c.hit_at<12.0))):
			bar(p+Vector2(0,r+24),max(40,r),c.hp/c.maxhp,Color("ff7a5c") if c.owner_id!=0 else Color("8fd07a"))
		if c.dead:
			txt(p,"DARK",Color("ff7a5c"),18)
	names.sort_custom(func(a,b): return a[0]<b[0])
	var used=taken(vs)
	lused=used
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
		if g.cd<150*Data.SP or s.type=="distress" or s==sel_sig or p.distance_to(g.pad.pointer())<60:
			ntxt(p+Vector2(0,24),g.sig_name(s)+("  "+mmss(s.get("t",0)) if s.type=="distress" else ""),col,15)
	if not far and g.cd<1300*Data.SP:
		for w in g.sv.wrecks:
			if not cam.is_position_behind(w.pos) and (w.parts.size()>0 or g.sel.any(func(h): return h.cls=="salvager") or g.pilot):
				var p=cam.unproject_position(w.pos)
				var d=cp.distance_to(w.pos)
				if d<420 and Rect2(Vector2.ZERO,vs).has_point(p):
					draw_arc(p,6,0,TAU,6,Color("d0b48a") if w.parts.is_empty() else Color("f2c46d"),1.8,true)
					if w.parts.size()>0 and d<260 and not g.pilot:
						ntxt(p+Vector2(0,20),g.sv.name_of(w),Color("f2c46d"),14)
	if g.gt.f!=null and g.valid(g.gt.f.s):
		boss_bar(vs,cam)
	var many=g.sel.size()>8
	# with a crowd about, a name is only for whoever you've picked or are pointing at
	var crowd_=0 if far else g.ships.reduce(func(x,s): return x+int(s.side==0 and s.nm!=""),0)
	# the same with bars: against a handful you see everybody's, in a big fight only those of ships that are hurt, that you're after or that you point at
	var mob_=0 if far else g.ships.reduce(func(x,s): return x+int(s.side in [1,2] and s.hp>0),0)
	var after={}
	for s in g.sel:
		if g.valid(s) and s is Ship and g.valid(s.tgt):
			after[s.tgt]=1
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
		var whole=s.hp>s.maxhp*.97 and s.sh>s.maxsh*.97
		if (s.sel and not many) or s.side in [1,2] and (mob_<=14 or not whole or after.has(s) or p.distance_to(g.pad.pointer())<r+14.0) or s.hp<s.maxhp*.97:
			if r>6 or s.sel:
				bar(p+Vector2(0,-r-9),clampf(r*1.2,18,70),s.hp/s.maxhp,col)
				if s.sh>1:
					bar(p+Vector2(0,-r-14),clampf(r*1.2,18,70),s.sh/s.maxsh,Color(.5,.7,1,.8))
		if s.sel and not many and s.side==0 and r>6:
			txt(p+Vector2(0,-r-20),"%d  /  %d"%[s.hp,s.sh],INK,13)
		if s.side==0 and s.drone==null and ((s.title=="Wayfarer" and d>25) or (s.nm!="" and d>18 and d<170 and (crowd_<=16 or s.sel or p.distance_to(g.pad.pointer())<60.0))):
			ntxt(p+Vector2(0,r+16),"Wayfarer" if s.title=="Wayfarer" else s.nm,col,14)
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
		var bp=Vector2(vs.x/2-bw/2,vs.y*(.66 if g.gt.f!=null else .30))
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
			if p.distance_to(g.pad.pointer())<70 or (g.pilot and cp.distance_to(q.pos)<90) or g.sel.any(func(s): return s.cls=="miner"):
				ntxt(p+Vector2(0,r+15),"%s  %d"%[Data.DEP[q.k],q.left],Color(c,.85),14)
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
			var pn_=Rect2(p+Vector2(-FB.get_string_size(a.name,0,-1,17).x*.5-8,r),Vector2(FB.get_string_size(a.name,0,-1,17).x+16,38))
			if r<260 and fits(pn_):
				lused.append(pn_)
				txt(p+Vector2(0,r+16),a.name,c,17,true,FB)
				txt(p+Vector2(0,r+34),(("Home of "+Peoples.WHO[g.pe.holds(q.to)].n if g.wd.has(q.to) and g.pe.holds(q.to)>0 else ("Their "+g.wr.word(q.to) if g.wr.word(q.to)!="" else "Held by "+g.fn.who(q.to)) if g.wd.has(q.to) and g.fn.garrison(q.to)>0.0 else "Nobody has been there" if not g.wd.has(q.to) else "Open") if q.k>.5 else "The expedition is loading" if g.ind.barred(g.cur,q.to) else Gates.INFO[g.gt.holder(g.cur,q.to)][0]+" is here"),Color(c,.85),15)
	if g.fa.near():
		txt(Vector2(vs.x/2,vs.y-128-g.pad.lift()),"R  Drift with the herd",Color("8fe0d4"),22)
	if not far and menu_n==null and g.started:
		var q=g.jb.job()
		var yb=vs.y-74.0
		var xb=12.0 if rail_off else 56.0 if knows() else 94.0
		if g.areas[g.view].won and q and g.pilot==null and not side.visible and (g.gd.off or g.gd.step>=Guide.STEPS.size()):
			var p=g.jb.progress()
			var f=clampf(float(p[0])/max(1,p[1]),0,1)
			var tw=FB.get_string_size(q[0],0,-1,18).x
			if Rect2(xb,yb-26,maxf(372.0,tw+70.0),72).has_point(g.pad.pointer()):
				job_t=.35
			job_t-=get_process_delta_time()
			if job_t<=0.0:
				# one line until you point at it
				plq(Rect2(xb,yb+4,tw+52,32))
				draw_texture_rect(Icons.tex("missions"),Rect2(xb+10,yb+10,20,20),false,ACC)
				txt(Vector2(xb+38,yb+24),q[0],INK,18,false,FB)
				draw_rect(Rect2(xb+38,yb+30,tw,2),Color(.03,.027,.027))
				draw_rect(Rect2(xb+38,yb+30,tw*f,2),ACC)
			else:
				plq(Rect2(xb,yb-26,372,62))
				draw_texture_rect(Icons.tex("missions"),Rect2(xb+12,yb-15,26,26),false,ACC)
				txt(Vector2(xb+48,yb-4),q[0],ACC,19,false,FB)
				txt(Vector2(xb+48,yb+15),q[1] if q[1].length()<52 else q[1].left(49)+"...",INK,15,false)
				draw_rect(Rect2(xb+48,yb+22,312,5),Color(.03,.027,.027))
				draw_rect(Rect2(xb+49,yb+23,310*f,3),ACC)
		var R=g.rad.now
		if not R.is_empty():
			var t=(R.w+":  " if R.w!="" else "")+R.t
			var a=clampf(min(R.l,R.get("of",3.2)-R.l)*5.0,0,1)
			var w=F.get_string_size(t,0,-1,18).x
			var ry=134.0 if g.gt.f!=null else 0.0
			plq(Rect2(vs.x/2-w/2-14,62+ry,w+28,29),null,a)
			txt(Vector2(vs.x/2,82+ry),t,Color(.78,.9,1,a),18)
	if menu_n==null and g.started and g.pilot==null and not far and not g.orbit and g.drag0==null and not over_ui():
		g.hov_t-=get_process_delta_time()
		var mp=g.pad.pointer()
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
				ln.append([g.pad.words(W.a),ACC,15])
			var w=0.0
			for q in ln:
				w=max(w,F.get_string_size(q[0],0,-1,q[2]).x)
			var o=mp+Vector2(20,14)
			o.x=min(o.x,vs.x-w-24)
			o.y=min(o.y,vs.y-22.0*ln.size()-14)
			plq(Rect2(o-Vector2(2,1),Vector2(w+24,20.0*ln.size()+14)),W.c.darkened(.35))
			for i in ln.size():
				txt(o+Vector2(9,20+20*i),ln[i][0],ln[i][1],ln[i][2],false)
	if g.alert_p!=null and g.gt.f==null and g.T-g.alert_t<14 and g.pilot==null and not far and menu_n==null and g.alert_p.distance_to(g.ct)>90:
		txt(Vector2(vs.x/2,140),"Space  Go to the trouble",Color(1,.62,.48,.6+.4*sin(g.T*5)),18)
	var nw=g.near_wreck() if g.pilot and g.near_signal()==null else null
	if nw!=null:
		txt(Vector2(vs.x/2,vs.y-128-g.pad.lift()),"R  Strip the wreck%s"%(", there's a part aboard" if nw.parts.size()>0 else ""),ACC,22,true,FB)
	var ns=g.near_signal() if g.pilot or (g.cd<260 and g.cd>75) else null
	if ns and not g.pilot and ns.type!="distress":
		ns=null
	var py=(205.0 if selbox.visible else 160.0)+(g.pad.lift() if g.pilot else 0.0)
	if ns:
		var t=g.pad.words({"world":"R  Restore this world (credits 70, metal 30)","derelict":"R  Go aboard","anomaly":"R  Take a closer look","cache":"R  Go aboard","distress":"R  Take the crew aboard","ruin":"R  Land and look around"}[ns.type])
		var w=FB.get_string_size(t,0,-1,22).x
		plq(Rect2(vs.x/2-w/2-18,vs.y-py,w+36,43),ACC)
		txt(Vector2(vs.x/2,vs.y-py+29),t,INK,22,true,FB)
	draw_toasts(vs)
	var pz=112.0 if g.gt.f!=null else 0.0
	if g.speed==0:
		plq(Rect2(vs.x/2-70,82+pz,140,42),ACC)
		txt(Vector2(vs.x/2,113+pz),"PAUSED",ACC,28,true,FB)
	if g.pilot or (g.cd<9500 and not card_ev.visible):
		radar(vs)
func cine_draw(vs):
	# letterbox bars and the city's name, while the camera swings round it
	var q=g.cine
	var u=q.t/q.T
	var a=clampf(minf(q.t*1.8,(q.T-q.t)*1.5),0.0,1.0)
	var bar=vs.y*.075*a
	draw_rect(Rect2(0,0,vs.x,bar),Color(0,0,0,.9))
	draw_rect(Rect2(0,vs.y-bar,vs.x,bar),Color(0,0,0,.9))
	var c=q.c
	if not is_instance_valid(c):
		return
	var d=Data.CITY[c.kind]
	var at=g.wd.area_of(c)
	var tc=clampf((q.t-.5)*1.4,0.0,1.0)*a
	txt(Vector2(vs.x/2,vs.y-bar-74),c.title,Color(Color("d9a25c"),tc),40,true,FB)
	txt(Vector2(vs.x/2,vs.y-bar-44),"%s, level %d  ·  %s"%[d.name,c.level,Data.AREAS[at].name],Color(INK,tc*.9),18)
	var B=g.bl.list(c)
	if B.size()>0:
		txt(Vector2(vs.x/2,vs.y-bar-20),"  ·  ".join(B.map(func(b): return Builds.T[b].name)),Color(Color("8fc8e8"),tc*.85),16)
func draw_toasts(vs):
	var wt=g.sg.words()
	if wt!="" and g.gt.f==null and g.cd<9000.0:
		var ww=F.get_string_size(wt,0,-1,18).x
		plq(Rect2(vs.x/2-ww/2-14,94,ww+28,29),Color("5a9a92"))
		txt(Vector2(vs.x/2,114),wt,Color("8fe0d4"),18)
	# long messages go on to a second line instead of under the side panel
	var y=84.0+24
	for i in range(toasts.size()-1,-1,-1):
		var t=toasts[i]
		var a=clampf(t.l*1.5,0,1)
		var L=[""]
		for q in str(t.t).split(" "):
			if L[-1]!="" and F.get_string_size(L[-1]+" "+q,0,-1,19).x>vs.x*.5:
				L.append(q)
			else:
				L[-1]=(L[-1]+" "+q).strip_edges()
		var w=0.0
		for q in L:
			w=maxf(w,F.get_string_size(q,0,-1,19).x)
		var h=30.0+24.0*(L.size()-1)
		plq(Rect2(vs.x-w-46,y-22,w+32,h+3),Color(t.c).darkened(.25),a)
		for j in L.size():
			txt(Vector2(vs.x-w-32,y+24*j),L[j],Color(t.c,a),19,false)
		y+=h+5.0
func boss_bar(vs,cam):
	var b=g.gt.f
	var w=560.0
	var o=Vector2(vs.x/2-w/2,74)
	var red_=b.kind in ["throne","post","fort"]
	var op=b.get("open",0.0)>0.0
	var cc=Color("f2c46d") if op else Color("ff6a50") if red_ else Color("a58cff")
	plq(Rect2(o-Vector2(16,12),Vector2(w+32,88)),cc.darkened(.3))
	txt(Vector2(vs.x/2,o.y+10),Gates.INFO[b.kind][0],Color("e8deff") if not red_ else Color("ffc4b8"),26,true,FB)
	if b.has("final"):
		txt(Vector2(vs.x/2,o.y-14),"Keeper of the way out of %s"%Data.GAL[int(b.final)].name,Color(Data.THEMES[Data.GAL[int(b.final)].theme].col),15)
	txt(Vector2(o.x+w-60,o.y+48),"%d / %d"%[b.s.hp,b.s.maxhp],INK,15,true)
	draw_rect(Rect2(o+Vector2(0,20),Vector2(w,11)),Color(.16,.14,.18))
	draw_rect(Rect2(o+Vector2(0,20),Vector2(w*clampf(b.s.hp/b.s.maxhp,0,1),11)),cc)
	for q in {lock=[.5],reed=[.6,.28],choir=[.45],rib=[.35],unheard=[.5],cathedral=[.3],throne=[.3]}.get(b.kind,[]):
		draw_rect(Rect2(o+Vector2(w*q-1,18),Vector2(2,15)),Color(.9,.85,.8,.7))
	if b.s.maxsh>0 and b.s.sh>0:
		draw_rect(Rect2(o+Vector2(0,33),Vector2(w*b.s.sh/b.s.maxsh,4)),Color(.5,.7,1))
	txt(Vector2(vs.x/2,o.y+(66 if g.gt.hint(b)!="" and not op else 48)),"OPEN  %.0f"%ceil(b.open) if op else g.gt.hint(b) if g.gt.hint(b)!="" else "It can't be hurt yet" if b.s.res<=0.0 else "Hardly a scratch" if b.s.res<.6 else "",Color("f2c46d") if op else Color("ffd27a") if g.gt.hint(b)!="" else Color("9a9288"),17 if g.gt.hint(b)!="" else 15,true,FB)
	var K_=g.gt.key_parts(b) if g.gt.hint(b)!="" else []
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
		if not out_ and s in K_:
			var pu=3.0*absf(sin(g.T*5.0))
			draw_arc(p,19+pu,0,TAU,32,Color("ffd27a"),2.6,true)
			txt(p+Vector2(0,-26),"BREAK FIRST",Color("ffd27a"),14,true,FB)
	# phase, and what is coming at you right now
	var NP={lock=3,throne=3,reed=3,rib=3}.get(b.kind,2)
	txt(Vector2(o.x+40,o.y+48),"Phase %d of %d"%[mini(NP,int(b.get("ph",0))+1),NP],Color("9a9288"),14,true)
	var inc=""
	var soon=99.0
	for m in g.gt.marks:
		if m.t>0.0 and m.t<soon:
			soon=m.t
			inc={ball="Something is landing: get out of the circle",line="A beam is coming: get off the line",cone="A blast is coming: get out of the cone",wave="A wave is coming: get behind a rock or out of reach"}.get(m.k,"")
	if inc!="":
		var fl=.6+.4*absf(sin(g.T*8.0))
		draw_rect(Rect2(Vector2(vs.x/2-250,o.y+80),Vector2(500,26)),Color(.25,.04,.02,.75*fl))
		txt(Vector2(vs.x/2,o.y+99),"%s  %.1f"%[inc,soon],Color(1,.7,.55,fl),17,true,FB)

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
func place_word(i):
	# what a place you don't hold is to you
	if g.pe.holds(i)>0 and g.wd.has(i):
		return "home of "+Peoples.WHO[g.pe.holds(i)].n
	if g.fn.garrison(i)>0.0 and g.wd.has(i):
		return ("their %s"%g.wr.word(i) if g.wr.word(i)!="" else "held by "+g.fn.who(i))
	if g.wd.has(i):
		return "open to settle"
	return "nobody has been there" if g.fn.wild(i) else "behind a gate"
func plain(i,q):
	# from far off only what matters is named: the strongholds, wherever there's trouble, and whatever the mouse is on
	if not g.fn.wild(i):
		return false
	if int(g.areas[i].get("foe",0))>0 or (g.fn.on!=null and int(g.fn.on.i)==i) or i==g.view:
		return false
	if g.wr.use(i)=="keep" and g.wd.has(i) and g.wr.stands(i):
		return false
	return q.distance_to(g.pad.pointer())>26.0
func place_mark(p,i,f=1.0,off=Vector2(0,28),show=true):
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
	if not show:
		return
	txt(p+off,Data.AREAS[i].name,Color(c,f),17,true,FB)
	var sub="under attack" if trouble else "cut off" if st.won and not g.wd.supplied(i) else "%d bubble%s"%[st.n,"" if int(st.n)==1 else "s"] if st.n>0 else "home of "+Peoples.WHO[g.pe.holds(i)].n if g.pe.holds(i)>0 else ("their "+g.wr.word(i) if g.wr.word(i)!="" else "held by "+g.fn.who(i)) if g.fn.garrison(i)>0.0 else "not settled"
	txt(p+off+Vector2(0,17),sub,Color(INK,.8*f),14)
func lane_line(a,b,ok,red=false,n=3):
	var c=Color(1,.4,.3) if red else Color(ACC) if ok else Color(.6,.5,.45)
	draw_line(a,b,Color(c,.35),1.6,true)
	var L=a.distance_to(b)
	if not ok or L<8:
		return
	for i in n:
		var t=fmod(g.T*.035+i/float(n),1.0)
		draw_circle(a.lerp(b,t),2.4,Color(c.lightened(.35),.95))
		draw_circle(b.lerp(a,fmod(t+.17,1.0)),1.7,Color(c,.8))
func busy_on(a,b):
	# how much goes along a lane: the more places depend on it, the more
	if not g.areas[a].won or not g.areas[b].won:
		return 1
	return clampi(2+int(mini(int(g.tr.behind.get(a,1)),int(g.tr.behind.get(b,1)))),2,12)
func traffic(cam):
	# what's on the roads, once you're too far off to see the trams themselves: two ways, and more of it near a big city
	var f=clampf((g.cd-170.0)/160.0,0.0,1.0)*clampf((5200.0-g.cd)/1500.0,0.0,1.0)
	if f<=.01:
		return
	var cp=cam.global_position
	var big_=clampf(g.cd/900.0,0.0,1.0)
	for l in g.links:
		if l.a.owner_id!=0 or l.pts.size()<4 or l.a.dead or l.b.dead or float(l.get("cut",0.0))>0.0:
			continue
		var m=l.pts.size()
		if cam.is_position_behind(l.pts[m/2]) or cp.distance_to(l.pts[m/2])>4200.0:
			continue
		var n=clampi(int(m/22.0*(1.0+.12*minf(l.a.level,l.b.level))),2,9)
		var sd=(l.a.id*37+l.b.id*11)%100*.01
		for k in n:
			var out_=k%2==0
			var t=fposmod((g.T*(9.0+3.0*sd)/m)*(1.0 if out_ else -1.0)+float(k)/n+sd,1.0)
			var x=t*(m-1.001)
			var i=int(x)
			var w=l.pts[i].lerp(l.pts[i+1],x-i)
			var p=cam.unproject_position(w)
			var c=Color(1.0,.84,.52) if out_ else Color(.62,.86,1.0)
			var e=f*minf(1.0,minf(t,1.0-t)*14.0)
			draw_circle(p,2.6-1.0*big_,Color(c,.22*e))
			draw_circle(p,1.25-.35*big_,Color(c.lightened(.3),.95*e))
func draw_empire(cam):
	# the places near this one, as you pull back from it
	var P={}
	var f=clampf((g.cd-700.0)/500.0,0,1)
	for i in g.wd.all():
		if g.wd.near(i,g.view):
			var w=g.wd.off(i)-g.wd.off(g.view)
			if not cam.is_position_behind(w):
				P[i]=cam.unproject_position(w)
	for e in Gates.edges():
		if P.has(e[0]) and P.has(e[1]):
			lane_line(P[e[0]],P[e[1]],g.gt.open(e[0],e[1]),false,busy_on(e[0],e[1]))
	for i in P:
		if i!=g.view or g.cd>1500:
			place_mark(P[i],i,f,Vector2(0,28),not plain(i,P[i]) or g.cd<2600)
	if g.cd>1500:
		fleet_marks(self,func(i): return P.get(i),1.15)
		host_marks(self,func(i): return P.get(i),1.15)
		plot_marks(self,func(i): return P.get(i),1.15)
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
		if P.has(e[0]) and P.has(e[1]) and g.gt.opened(e[0],e[1]) and (g.wd.has(e[0]) or g.wd.has(e[1])):
			var red=g.rv.stage>=2 and (g.rv.held.has(e[0]) or g.rv.held.has(e[1]))
			lane_line(P[e[0]],P[e[1]],g.gt.open(e[0],e[1]) or red,red,busy_on(e[0],e[1]))
	# places that sit close together on screen move their names out of each other's way
	var LB=[]
	var order=P.keys()
	order.sort_custom(func(a,b): return int(g.wd.has(a))>int(g.wd.has(b)) if g.wd.has(a)!=g.wd.has(b) else P[a].y<P[b].y)
	for i in order:
		if plain(i,P[i]):
			# a frontier place is a small light until you point at it
			var pc=Color("f0d09a") if g.areas[i].won else Color(Peoples.WHO[g.pe.holds(i)].col) if g.pe.holds(i)>0 and g.wd.has(i) else Color(Data.THEMES[Data.GAL[Data.gal_of(i)].theme].col) if g.wd.has(i) else Color(.6,.58,.55)
			draw_circle(P[i],7,Color(pc,.10))
			if g.areas[i].won or (g.pe.holds(i)>0 and g.wd.has(i)):
				draw_circle(P[i],3.6,Color(pc,.95))
			elif g.wd.has(i) and g.wr.use(i)!="" and g.wr.stands(i):
				draw_texture_rect(Icons.tex(War.USE[g.wr.use(i)].ic),Rect2(P[i]-Vector2(7,7),Vector2(14,14)),false,Color(pc,.95))
			else:
				draw_arc(P[i],3.8,0,TAU,20,Color(pc,.9 if g.wd.has(i) else .45),1.5,true)
			continue
		var q=P[i]
		var nm=Data.AREAS[i].name
		var w_=F.get_string_size(nm,0,-1,17).x+10
		var off=Vector2(0,26)
		var ok=false
		for o in [Vector2(0,26),Vector2(0,-34),Vector2(w_/2+16,-8),Vector2(-w_/2-16,-8),Vector2(0,62)]:
			var rc=Rect2(q.x+o.x-w_/2,q.y+o.y-15,w_,36)
			if not LB.any(func(u): return u.intersects(rc)):
				LB.append(rc)
				off=o
				ok=true
				break
		if g.wd.has(i):
			place_mark(q,i,1.0,off,ok)
		elif not (g.rv.held.has(i) and g.rv.stage>=2):
			var c_=Color(.66,.63,.58)
			draw_arc(q,8,0,TAU,30,Color(c_,.75),1.4,true)
			draw_circle(q,2.0,Color(c_,.8))
			if ok:
				txt(q+off,nm,Color(c_,.95),16,true,FB)
				txt(q+off+Vector2(0,17),place_word(i),Color(c_,.7),13)
		elif g.rv.held.has(i) and g.rv.stage>=2:
			draw_circle(q,24,Color(1,.15,.08,.08))
			draw_arc(q,9,0,TAU,36,Color(1,.4,.3,.9),2,true)
			if ok:
				txt(q+off+Vector2(0,2),nm,Color("ff7a5c"),16,true,FB)
				txt(q+off+Vector2(0,19),"the Dominion",Color("ff9a7a"),14)
	fleet_marks(self,func(i): return P.get(i),1.15)
	night_marks(self,func(i): return P.get(i),1.15)
	host_marks(self,func(i): return P.get(i),1.15)
	plot_marks(self,func(i): return P.get(i),1.15)
func draw_far_(cam,vs):
	var co=g.cosmos
	var t=co.tier(g.cd)
	var R=g.rl
	if t<2:
		return
	var mp=g.pad.pointer()
	if t==3:
		draw_gals(cam,vs,mp)
		return
	var f=clampf(.5+(log(Cosmos.VIEW[2]*2.6)-log(g.cd))*1.2,0,1)
	var P={}
	var N=R.nodes(co.gal_k)
	var hv=null
	var hd=26.0
	var w0=co.world(1,co.h0[1])
	if not cam.is_position_behind(w0):
		P[-1]=cam.unproject_position(w0)
	for s in N:
		var w=co.world(1,s.p)
		if not cam.is_position_behind(w):
			P[s.i]=cam.unproject_position(w)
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
	if R.sun_t>0 and co.gal_k==0 and not cam.is_position_behind(sw):
		txt(cam.unproject_position(sw)+Vector2(0,90),"%s  %s"%[Realm.SUN[mini(4,R.sun)][0],mmss(R.sun_t)],Color("ffd9a0"),16)
	var used=[]
	for s in N:
		if not P.has(s.i):
			continue
		var p=P[s.i]
		if not Rect2(Vector2.ZERO,vs).has_point(p):
			continue
		var own=s.o==0
		var c=Color(ACC) if own else Color(.74,.71,.66)
		var r=maxf(14.0,cam.unproject_position(co.world(1,s.p)+cam.global_basis.x*s.r*co.big_*40.0*co.P/g.cd).distance_to(p)+6)
		var d=p.distance_to(mp)-(r-9.0)
		if d<hd:
			hd=d
			hv=s
		draw_arc(p,r,0,TAU,44,Color(c,f*(.95 if own else .40)),2.0 if own else 1.1,true)
		if s==g.sel_site:
			draw_arc(p,r+6,0,TAU,44,Color(1,1,1,.9),1.6,true)
		if s.left>0:
			draw_arc(p,r+4,-PI/2,-PI/2+TAU*(1.0-s.left/maxf(1.0,R.time(s))),40,Color("7fd0ff"),3,true)
		if own:
			var B=R.built(s)
			for k in Realm.SLOTS:
				var q=p+Vector2.from_angle(-PI/2+(k-1)*.34)*(r+8)
				if k<B.size():
					var fc=Realm.FAC[B[k].id].c
					draw_circle(q,5.0,Color(fc[0],fc[1],fc[2],f))
					draw_arc(q,6.5,0,TAU,16,Color(0,0,0,.6*f),1.4,true)
				else:
					draw_arc(q,4.6,0,TAU,14,Color(c,.7*f),1.2,true)
		var tw=F.get_string_size(s.name,0,-1,15).x
		var rc=Rect2(p.x-tw/2-3,p.y+r+3,tw+6,18)
		if used.any(func(u): return u.intersects(rc)):
			continue
		used.append(rc)
		txt(p+Vector2(0,r+17),s.name,Color(c,f),15)
		if own and s.left<=0:
			# one chip per job: its name in its colour, and a dim chip for each one still free
			var B2=R.built(s)
			var ch=[]
			for k in Realm.SLOTS:
				ch.append([Realm.FAC[B2[k].id].name+(" %d"%B2[k].lv if B2[k].lv>1 else ""),Color(Realm.FAC[B2[k].id].c[0],Realm.FAC[B2[k].id].c[1],Realm.FAC[B2[k].id].c[2])] if k<B2.size() else ["free",Color(.6,.58,.55)])
			var W_=0.0
			for q in ch:
				q.append(F.get_string_size(q[0],0,-1,12).x+12)
				W_+=q[2]+4
			var x_=p.x-W_/2
			var y_=p.y+r+24
			var rc2=Rect2(x_,y_,W_,17)
			if not used.any(func(u): return u.intersects(rc2)):
				used.append(rc2)
				for q in ch:
					draw_rect(Rect2(x_,y_,q[2],17),Color(q[1].darkened(.75),.85*f))
					draw_rect(Rect2(x_,y_,q[2],17),Color(q[1],.9*f),false,1.0)
					txt(Vector2(x_+q[2]/2,y_+13),q[0],Color(q[1].lightened(.25),f),12)
					x_+=q[2]+4
		else:
			txt(p+Vector2(0,r+33),R.line(s),Color(INK,.65*f),13)
	if hv!=null and not over_ui():
		var L_=[[hv.name,INK,18],[Realm.TYPES[hv.ty]+(", yours" if hv.o==0 else ""),ACC if hv.o==0 else DIM,15],[R.line(hv),Color("8fc8e8"),14],["Click for more",ACC,14]]
		var wd_=0.0
		for q in L_:
			wd_=maxf(wd_,F.get_string_size(q[0],0,-1,q[2]).x)
		var o=mp+Vector2(20,14)
		o.x=minf(o.x,vs.x-wd_-24)
		o.y=minf(o.y,vs.y-22.0*L_.size()-14)
		draw_rect(Rect2(o,Vector2(wd_+18,20.0*L_.size()+10)),Color(.03,.028,.03,.86))
		for k in L_.size():
			txt(o+Vector2(9,20+20*k),L_[k][0],L_[k][1],L_[k][2],false)
	var G=Data.GAL[co.gal_k]
	txt(Vector2(vs.x/2,vs.y-58),"%s: %d of %d places, %d of 6 planets yours"%[G.name,g.gal_held(co.gal_k),G.areas.size(),R.owned_in(co.gal_k)]+(". The sun: stage %d of 5. The belt: %d lines"%[R.sun,R.belt] if co.gal_k==0 else ""),Color("e8d5b0"),18,true)
func gal_places(cam,k,r):
	# your empire, seen from outside the galaxy: a light for every place, in the colour of whoever holds it
	if r<54.0:
		return
	var P={}
	var tc=Color(Data.THEMES[Data.GAL[k].theme].col)
	for i in Data.GAL[k].areas:
		if not (g.wd.has(i) or g.safe(i)):
			continue
		var w=g.cosmos.gal_at(k,i)
		if not cam.is_position_behind(w):
			P[i]=cam.unproject_position(w)
	for i in P:
		for o in Data.AREAS[i].to:
			if P.has(o) and g.areas[i].won and g.areas[o].won:
				draw_line(P[i],P[o],Color(1.0,.82,.5,.42),1.1,true)
	for i in P:
		var mine_=g.areas[i].won
		var pw=g.pe.holds(i)
		var c=Color(1.0,.86,.55) if mine_ else Color(Peoples.WHO[pw].col) if pw>0 else tc
		var z=2.7 if not g.fn.wild(i) else 1.9
		if g.wr.use(i)=="keep" and g.wr.stands(i):
			draw_arc(P[i],5.0,0,TAU,18,Color(c,.95),1.4,true)
		draw_circle(P[i],z*2.6,Color(c,.16 if mine_ or pw>0 else .10))
		draw_circle(P[i],z if mine_ or pw>0 else 1.4,Color(c.lightened(.25),.98 if mine_ or pw>0 else .8))
		if (g.fn.on!=null and int(g.fn.on.i)==i) or int(g.areas[i].get("foe",0))>0:
			draw_arc(P[i],6.0+2.0*absf(sin(g.T*4.0)),0,TAU,20,Color(1,.36,.26),1.8,true)
	fleet_marks(self,func(i): return P.get(i),.8)
	night_marks(self,func(i): return P.get(i),.8)
	host_marks(self,func(i): return P.get(i),.8)
	plot_marks(self,func(i): return P.get(i),.8)
func rim_of(cam,k,p):
	# the box on screen that the bright part of a galaxy takes up
	var R=Rect2(p-Vector2(20,14),Vector2(40,28))
	for n in 14:
		var w=g.cosmos.gal_edge(k,TAU*n/14.0)
		if not cam.is_position_behind(w):
			R=R.expand(cam.unproject_position(w))
	return R
func draw_gals(cam,vs,mp):
	# the five galaxies, what lives in each, and how far you've got
	var co=g.cosmos
	var hv=-1
	var hd=80.0
	var me=Data.gal_of(g.view)
	var names=[]
	lused=taken(vs)
	for k in 5:
		var w=co.gal_centre(k)
		if cam.is_position_behind(w):
			continue
		var p=cam.unproject_position(w)
		var G=Data.GAL[k]
		var T_=Data.THEMES[G.theme]
		var kn=g.gal_known(k)
		var r=clampf(cam.unproject_position(co.world(2,Cosmos.GPOS[k]+cam.global_basis.x*Cosmos.GR*.7)).distance_to(p),26.0,260.0)
		var c=Color(T_.col) if kn else Color(.6,.57,.54)
		if p.distance_to(mp)<maxf(r,40.0) and p.distance_to(mp)<hd:
			hd=p.distance_to(mp)
			hv=k
		if kn:
			gal_places(cam,k,r)
		if hv==k:
			draw_arc(p,r,0,TAU,64,Color(c,.35),1.2,true)
		if k==g.sel_gal:
			draw_arc(p,r+6,0,TAU,64,Color(1,1,1,.7),1.6,true)
		var L=[[G.name if kn else "An unknown galaxy",c,20 if kn else 17,FB]]
		L.append([T_.who+(", all %d places yours"%G.areas.size() if g.gal_done(k) else ", %d of %d places yours"%[g.gal_held(k),G.areas.size()] if kn else ""),Color(INK,.8),15,F])
		if G.exit!=null and g.gal_state(k)==1:
			L.append(["%s waits at the gate"%Gates.INFO[Gates.kind(G.exit[0],G.exit[1])][0],Color("ffb08a"),14,F])
		if k==me:
			var sp=cam.unproject_position(co.gal_spot(k))
			draw_arc(sp,11+2*sin(g.T*4),0,TAU,30,Color(.55,1,.8,.9),2,true)
			L.append(["You are here",Color(.6,1,.8),14,F])
		names.append([p,rim_of(cam,k,p),L])
	# each name sits against the edge of its own galaxy, however it's tilted, and gives way to its neighbours
	names.sort_custom(func(a,b): return a[0].y>b[0].y)
	for q in names:
		var wd=0.0
		for l in q[2]:
			wd=maxf(wd,l[3].get_string_size(l[0],0,-1,l[2]).x)
		var ht=19.0*q[2].size()+4.0
		var p=q[0]
		var R=q[1]
		var at=null
		for o in [Vector2(-wd*.5,R.end.y-p.y+6),Vector2(-wd*.5,R.position.y-p.y-ht-6),Vector2(R.end.x-p.x+12,-ht*.5),Vector2(R.position.x-p.x-wd-12,-ht*.5),Vector2(-wd*.5,R.end.y-p.y+44)]:
			var rc=Rect2(p+o,Vector2(wd,ht))
			if rc.position.x>4 and rc.end.x<vs.x-4 and rc.position.y>100 and rc.end.y<vs.y-20 and fits(rc):
				at=rc
				break
		if at==null:
			at=Rect2(p+Vector2(-wd*.5,R.end.y-p.y+6),Vector2(wd,ht))
		lused.append(at)
		for n in q[2].size():
			txt(at.position+Vector2(wd*.5,17+19*n),q[2][n][0],q[2][n][1],q[2][n][2],true,q[2][n][3])
	if hv>=0 and not over_ui():
		var G=Data.GAL[hv]
		var T_=Data.THEMES[G.theme]
		var kn=g.gal_known(hv)
		var L_=[[G.name if kn else "An unknown galaxy",INK,18],[T_.who,Color(T_.col),15],[T_.quirk if kn else "Nobody has been.",DIM,14],["Click for more",ACC,14]]
		var wd_=0.0
		for q in L_:
			wd_=maxf(wd_,F.get_string_size(q[0],0,-1,q[2]).x)
		var o=mp+Vector2(20,14)
		o.x=minf(o.x,vs.x-wd_-24)
		o.y=minf(o.y,vs.y-22.0*L_.size()-14)
		draw_rect(Rect2(o,Vector2(wd_+18,20.0*L_.size()+10)),Color(.03,.028,.03,.86))
		for k in L_.size():
			txt(o+Vector2(9,20+20*k),L_[k][0],L_[k][1],L_[k][2],false)
	var n=0
	for k in 5:
		if g.gal_known(k):
			n+=1
	txt(Vector2(vs.x/2,86),"The Long Night. "+g.nt.line() if g.nt.on else "It's morning in all five galaxies" if g.nt.done else "%d of 5 galaxies reached. Hold every place in one and beat what keeps its door"%n if n<5 else "Five galaxies reached. The Throne is in the last of them" if not g.won else "Five galaxies, and the war is over",Color("cbb6ff") if g.nt.on else Color("e8d5b0"),18,true)

func radar_face(c,R):
	# a brass instrument: a heavy rim, a tick for every direction, faint rings to judge distance by
	draw_circle(c,R+9,Color(.03,.026,.026,.96))
	draw_arc(c,R+6,0,TAU,72,Color(.30,.225,.14),6.0,true)
	draw_arc(c,R+9,0,TAU,72,Color(.62,.47,.29,.9),1.2,true)
	draw_arc(c,R+2.5,0,TAU,72,Color(.10,.08,.06),1.6,true)
	for i in 24:
		var d=Vector2.RIGHT.rotated(TAU*i/24.0)
		draw_line(c+d*(R+(3.6 if i%6==0 else 4.8)),c+d*(R+8),Color(.95,.78,.5,.9 if i%6==0 else .45),2.0 if i%6==0 else 1.0,true)
	draw_circle(c,R,Color(.018,.022,.030,.97))
	for k in [.34,.67]:
		draw_arc(c,R*k,0,TAU,48,Color(.45,.6,.7,.13),1.0,true)
	draw_line(c-Vector2(R,0),c+Vector2(R,0),Color(.45,.6,.7,.09),1.0)
	draw_line(c-Vector2(0,R),c+Vector2(0,R),Color(.45,.6,.7,.09),1.0)
	draw_colored_polygon(PackedVector2Array([c,c+Vector2(-R*.42,-R*.89),c+Vector2(0,-R*.985),c+Vector2(R*.42,-R*.89)]),Color(.9,.75,.5,.055))
func radar(vs):
	var c=Vector2(vs.x-112,vs.y-112)
	var R=92.0
	radar_face(c,R)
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
	var b=Vector2(vs.x/2,vs.y-62-g.pad.lift())
	draw_style_box(sb(Color(.03,.028,.032,.82),Color(.3,.24,.18,.8),4,4),Rect2(b-Vector2(270,34),Vector2(540,84)))
	txt(b-Vector2(252,9),sname(p),INK,21,false,FB)
	var sp="%d m/s"%(p.vel.length()*10)
	txt(b+Vector2(252,0)-Vector2(F.get_string_size(sp,0,-1,20).x,9),sp,Color("9fd8ff"),20,false)
	for q in [["Hull",p.hp/p.maxhp,Color("f0b070") if p.hp>p.maxhp*.3 else Color("ff6a4a"),-202],["Shield",p.sh/maxf(1.0,p.maxsh),Color("7fb0ff"),-67],["Throttle",abs(g.throttle),Color("7fe0c0"),67],["Boost",f.tank/100.0,Color("ff8a6a") if f.hot else Color("9fd8ff"),202]]:
		bar(b+Vector2(q[3],10),118,q[1],q[2])
		txt(b+Vector2(q[3],32),q[0]+({"Hull":"  %d/%d"%[p.hp,p.maxhp],"Shield":"  %d/%d"%[p.sh,p.maxsh]}.get(q[0],"")),DIM if q[0] in ["Throttle","Boost"] else INK,15)
	txt(Vector2(vs.x/2,vs.y-104-g.pad.lift()),"E  "+f.SPEC[p.cls][0]+("" if f.spec_t<=0 else "  %d"%ceil(f.spec_t)),Color(1,.82,.5,1.0 if f.spec_t<=0 else .45),16)
	if f.goal!=null:
		txt(Vector2(vs.x/2,104),"Autopilot: "+f.goal.n,Color("9fd8ff"),18)
	if g.T-p.hitT<.5 and p.sh<=0:
		draw_rect(Rect2(Vector2.ZERO,vs),Color(1,.2,.1,.10*(1.0-(g.T-p.hitT)*2.0)))

