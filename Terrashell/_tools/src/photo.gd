class_name Photo
extends CanvasLayer
# the quiet hour: everything off the screen but the world, time as slow as you like, a few lenses, and a picture saved where pictures go
const LENS=[["Wide",62.0],["Normal",38.0],["Portrait",24.0],["Long",12.0]]
const PACE=[["Stopped",0.0],["Slow",.12],["Normal",1.0]]
const LOOK=[["As it is",1.0,1.0,1.0,null],["Lamplight",1.02,1.06,1.05,["1a1208","fff0d2"]],["Cold",1.0,1.08,.85,["060c16","dcecff"]],["Old film",1.04,1.14,.35,["1c140c","fff2dc"]],["Silver",1.0,1.2,0.0,["000000","ffffff"]]]
const SHAPE=[["Whole screen",0.0],["Cinema",2.39],["Square",1.0],["Tall",.8]]
var g
var on=false
var i=[1,0,0,0]          # lens, time, look, shape
var soft=0.0             # how blurred the distance is
var was={}
var bar
var lines
var bands=[]
var row_
var note
var idle=0.0
var flash
func _ready():
	layer=20
	visible=false
	for k in 2:
		var b=ColorRect.new()
		b.color=Color.BLACK
		b.mouse_filter=Control.MOUSE_FILTER_IGNORE
		add_child(b)
		bands.append(b)
	flash=ColorRect.new()
	flash.color=Color(1,1,1,0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(flash)
	bar=VBoxContainer.new()
	bar.theme=g.hud.theme
	bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	note=g.hud.lab("",Color(.95,.9,.8),18)
	note.autowrap_mode=TextServer.AUTOWRAP_OFF
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	bar.add_child(note)
	row_=HBoxContainer.new()
	row_.alignment=BoxContainer.ALIGNMENT_CENTER
	row_.add_theme_constant_override("separation",10)
	bar.add_child(row_)
func fov(): return LENS[i[0]][1]
func open(back=-1.0):
	if on or not g.started or g.bay.on or g.room.on: return
	g.hud.menu(false)
	g.hud.show_panel("")
	was={speed=back if back>=0.0 else g.speed,follow=g.follow,vis=g.hud.visible,cd=g.cd_g,cp=g.cp_g,cy=g.cy_g,ct=g.ct_g}
	on=true
	g.cine={}
	i=[1,0,0,0]
	soft=0.0
	if g.pilot!=null and g.valid(g.pilot):
		g.follow=g.pilot
		g.cd_g=maxf(14.0,g.pilot.size()*4.0)
		g.cd=g.cd_g
	g.hud.visible=false
	visible=true
	idle=0.0
	note.text=""
	apply()
	g.play("click")
func close():
	if not on: return
	on=false
	visible=false
	g.hud.visible=true
	g.speed=was.speed
	g.follow=was.follow if g.valid(was.follow) else null
	if g.pilot==null:
		g.cd_g=was.cd
		g.cp_g=was.cp
		g.cy_g=was.cy
		g.ct_g=was.ct
	g.env.adjustment_enabled=false
	g.env.adjustment_color_correction=null
	g.cam.attributes=null
	g.hud.refresh()
	g.play("click")
func apply():
	g.speed=PACE[i[1]][1]
	var L=LOOK[i[2]]
	g.env.adjustment_enabled=i[2]>0
	g.env.adjustment_brightness=L[1]
	g.env.adjustment_contrast=L[2]
	g.env.adjustment_saturation=L[3]
	g.env.adjustment_color_correction=null
	if L[4]!=null:
		var gr=Gradient.new()
		gr.set_color(0,Color(L[4][0]))
		gr.set_color(1,Color(L[4][1]))
		var t=GradientTexture1D.new()
		t.gradient=gr
		g.env.adjustment_color_correction=t
	for c in row_.get_children(): c.queue_free()
	var B=g.hud
	for q in [["Lens",LENS,0],["Time",PACE,1],["Look",LOOK,2],["Shape",SHAPE,3]]:
		if q[2]==1 and g.pilot!=null: continue
		row_.add_child(B.btn("%s: %s"%[q[0],q[1][i[q[2]]][0]],func(): step(q[2],q[1].size())))
	row_.add_child(B.btn("Background: %s"%["sharp","soft","very soft"][int(soft)],func(): soft=fmod(soft+1.0,3.0); apply()))
	row_.add_child(B.btn("Take it",func(): take()))
	row_.add_child(B.btn("Done",func(): close()))
func step(k,n):
	i[k]=(i[k]+1)%n
	apply()
func tick(dt):
	if not on: return
	idle+=dt
	var vs=g.get_viewport().get_visible_rect().size
	bar.modulate.a=clampf(5.0-idle,0.0,1.0)
	bar.reset_size()
	bar.position=Vector2((vs.x-bar.size.x)*.5,vs.y-bar.size.y-18.0-g.pad.lift())
	if note.text=="" and not g.pad.on: note.text="Drag to turn   wheel closer   WASD move   Enter takes it   Esc when you're done"
	flash.color.a=maxf(0.0,flash.color.a-dt*2.5)
	var a=SHAPE[i[3]][1]
	var w=vs.x
	var h=vs.y
	if a>0.0:
		if a>vs.x/vs.y: h=vs.x/a
		else: w=vs.y*a
	var tall=h>=vs.y-.5
	bands[0].position=Vector2.ZERO
	bands[0].size=Vector2((vs.x-w)*.5,vs.y) if tall else Vector2(vs.x,(vs.y-h)*.5)
	bands[1].size=bands[0].size
	bands[1].position=Vector2(vs.x-bands[1].size.x,0) if tall else Vector2(0,vs.y-bands[1].size.y)
	if soft>0.0:
		var A=g.cam.attributes
		if A==null:
			A=CameraAttributesPractical.new()
			g.cam.attributes=A
		A.dof_blur_far_enabled=true
		A.dof_blur_far_distance=g.cd*1.35
		A.dof_blur_far_transition=g.cd*1.6
		A.dof_blur_amount=.06*soft
	else: g.cam.attributes=null
func input(e):
	# true when it was meant for the camera and nothing else should hear it
	if e is InputEventMouse: idle=0.0
	if e is InputEventKey:
		if not e.pressed or e.echo: return true
		idle=0.0
		match e.keycode:
			KEY_ESCAPE,KEY_O: close()
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: take()
			KEY_F11: return false
			KEY_L: step(0,LENS.size())
			KEY_T: if g.pilot==null: step(1,PACE.size())
			KEY_K: step(2,LOOK.size())
		return true
	# turning and zooming are the game's own. picking things is not wanted here
	if e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
		g.cy_g-=e.relative.x*.006
		g.cp_g=clampf(g.cp_g+e.relative.y*.005,-.5,1.5)
		return true
	return e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
func folder():
	var d=OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if OS.has_environment("TS_OUT"): d=OS.get_environment("TS_OUT")
	elif d=="" or not DirAccess.dir_exists_absolute(d): d=ProjectSettings.globalize_path("user://")
	return d.path_join("Terrashell")
func take():
	if DisplayServer.get_name()=="headless": return ""
	bar.visible=false
	flash.color.a=0.0
	var tr=g.get_tree()
	await tr.process_frame
	await RenderingServer.frame_post_draw
	var im=g.get_viewport().get_texture().get_image()
	bar.visible=true
	var k=float(im.get_width())/g.get_viewport().get_visible_rect().size.x
	var b=bands[0].size*k
	if SHAPE[i[3]][1]>0.0:
		var side=bands[1].position.x>0.0
		var x=int(b.x) if side else 0
		var y=0 if side else int(b.y)
		im=im.get_region(Rect2i(x,y,im.get_width()-2*x,im.get_height()-2*y))
	var d=folder()
	DirAccess.make_dir_recursive_absolute(d)
	var n=1
	while FileAccess.file_exists(d.path_join("Terrashell %03d.png"%n)): n+=1
	var p=d.path_join("Terrashell %03d.png"%n)
	var ok=im.save_png(p)==OK
	flash.color.a=.55
	idle=0.0
	note.text="Saved as %s"%p if ok else "That picture couldn't be saved."
	g.play("click")
	return p if ok else ""
