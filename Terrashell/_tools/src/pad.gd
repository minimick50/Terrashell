class_name Pad
extends Control
# a controller, and a Steam Deck most of all. the game itself only knows a mouse and keys, so this keeps a pointer of its own and presses things with it:
# out in the world there's a ring in the middle of the screen, and it takes hold of whatever is nearest. on a page the D-pad steps from one button to the next.
# flying reads the sticks directly. a mouse or a trackpad can be used at any moment, and takes over until a button is pressed again
const DEV=77              # marks what was made here, so that a real mouse can be told from this one
const DEAD=.17
# what each one does, out in the world and then in the pilot's seat. left side of the pad, then right
const DOES=[[["l2","Pull back","Look closer"],["l1","The page before","Down"],["view","Pause. Hold it for three times as fast","Leave the ship"],["ls","Move about","Speed, and slide"],["l3","All your warships","Stop"],["dp","From button to button","Up: view   Left: use or strip   Right: drift"]],
	[["r2","Go closer, and in through a door","Fire, or mine a rock"],["r1","The next page","Up"],["menu","Menu","Menu"],["y","Fly the ship you've picked","Next target"],["x","Give an order: go, attack, guard, look","Her special"],["b","Back. Hold it to go home","Dodge"],["a","Pick. Hold it to pick several, twice to go there","Boost"],["rs","Turn the view","Steer"],["r3","Go to the last trouble","Have her fly herself"]]]
const FAR=9000.0          # further out than this there's nothing to move about in, so the stick moves the pointer
const UP=JOY_BUTTON_DPAD_UP; const DOWN=JOY_BUTTON_DPAD_DOWN; const LEFT=JOY_BUTTON_DPAD_LEFT; const RIGHT=JOY_BUTTON_DPAD_RIGHT
const A=JOY_BUTTON_A; const B=JOY_BUTTON_B; const X=JOY_BUTTON_X; const Y=JOY_BUTTON_Y; const L1=JOY_BUTTON_LEFT_SHOULDER; const R1=JOY_BUTTON_RIGHT_SHOULDER
const L3=JOY_BUTTON_LEFT_STICK; const R3=JOY_BUTTON_RIGHT_STICK; const VIEW=JOY_BUTTON_BACK; const MENU=JOY_BUTTON_START
const WAY={UP:Vector2.UP,DOWN:Vector2.DOWN,LEFT:Vector2.LEFT,RIGHT:Vector2.RIGHT}
var g
var on=false              # a controller was the last thing touched
var dev=0
var maker="xbox"          # whose buttons to draw: deck, xbox or ps
var ax=[0.0,0.0,0.0,0.0,0.0,0.0]
var held={}               # button -> how long
var from={}               # and where we were when it was pressed
var card_=false
var q=[]                  # buttons pressed and let go since the last picture
var keys={}               # keys being held down on the game's behalf
var mp=Vector2.ZERO       # the pointer
var ui=false              # it's on a button, and not out in the world
var at=null               # which one: {n control, i which spot on it, r where}
var was_=null             # where that was, for when the page is made again under it
var there=""              # where we are: menu, pilot, room, bay, photo, far or world
var page=""               # the last page that was open
var wt=0.0                # the wheel
var rt=0.0                # a direction held down
var rd=null
var made=0                # the picture in which a page was last made. nothing on it has its place until the next
var gone=false            # the thing under the pointer went with the old one
var owed=false            # and it was pressed just then
var fresh_=false          # and whether to start again from the top
var reach_t=0.0
var wait_=0               # and for a while longer when it's a question
var stuck=0.0             # nothing is pressed by accident just after the pointer has been moved for you
var ringp=Vector2.ZERO
var got=null              # what the ring has hold of
var look_n=0
var grow=0.0              # the circle that picks up ships
var tap=-9.0
var tapp=Vector2.ZERO
var trig=[false,false]
var nudge=0.0
var frame_=Rect2()
var shook=0.0
var F:Font
var FB:Font
static func deck():
	if OS.get_environment("SteamDeck")=="1": return true
	var f=FileAccess.open("/sys/devices/virtual/dmi/id/board_name",FileAccess.READ) if OS.get_name()=="Linux" else null
	return f!=null and f.get_line().strip_edges() in ["Jupiter","Galileo"]
func _init():
	mouse_filter=MOUSE_FILTER_IGNORE
	z_index=60
func setup():
	F=g.hud.F
	FB=g.hud.FB
	if deck(): maker="deck"
	Input.joy_connection_changed.connect(plugged)
	for d in Input.get_connected_joypads(): plugged(d,true)
func plugged(d,yes):
	# a Deck always has its own in hand. anywhere else it waits until somebody touches one, and if it's unplugged the mouse is all there is
	if yes and maker=="deck": wake(d)
	elif not yes and d==dev:
		ax.fill(0.0)
		if on: rest()
func _notification(n):
	# somebody has opened the Steam menu, or gone to another window. nothing stays held down
	if n==NOTIFICATION_APPLICATION_FOCUS_OUT:
		ax.fill(0.0)
		held={}
		keys={}
		q=[]
		grow=0.0
# ---- what the rest of the game asks
func down(k): return keys.has(k) or Input.is_key_pressed(k)
func pointer(): return mp if on else g.hud.get_local_mouse_position()
func bent(v):
	# nothing near the middle, gentle after that, and all of it at the edge
	var l=v.length()
	return Vector2.ZERO if l<DEAD else v/l*pow(minf(1.0,(l-DEAD)/(.96-DEAD)),1.6)
func ls(): return bent(Vector2(ax[0],ax[1])) if on else Vector2.ZERO
func rs(): return bent(Vector2(ax[2],ax[3])) if on else Vector2.ZERO
func lift(): return 32.0 if on and g.op.v.prompts else 0.0      # how much of the bottom of the screen the row of buttons takes up
func flying(): return on and there=="pilot"
func fire(): return flying() and ax[5]>.35
func aims(): return flying() and ax[4]>.35
# ---- hearing it
func hear(e):
	# true when it was a controller. nothing is done about it until the next picture
	if e is InputEventJoypadMotion:
		if e.axis>5: return true
		ax[e.axis]=e.axis_value
		if absf(e.axis_value)>.45: wake(e.device)
		return true
	if e is InputEventJoypadButton:
		if e.pressed: wake(e.device)
		q.append([e.button_index,e.pressed])
		return true
	if e.device==DEV or not on: return false
	if e is InputEventMouseMotion:
		nudge+=e.relative.length()
		if nudge>9.0: rest()
	elif e is InputEventMouseButton and e.pressed or e is InputEventKey and e.pressed: rest()
	return false
func wake(d=0):
	nudge=0.0
	dev=d
	if on: return
	on=true
	var nm=Input.get_joy_name(d).to_lower()
	if maker!="deck": maker="deck" if "steam deck" in nm else "ps" if "ps4" in nm or "ps5" in nm or "dualsense" in nm or "dualshock" in nm or "sony" in nm else "xbox"
	mp=mid()
	ringp=mp
	ui=false
	at=null
	stuck=.12
	if g.pilot==null: Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	if g.hud.body!=null and g.started: g.hud.refresh()
func rest():
	# somebody has picked up the mouse
	on=false
	keys={}
	held={}
	grow=0.0
	at=null
	ui=false
	if g.pilot==null: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	queue_redraw()
	if g.started: g.hud.refresh()
func mid(): return get_viewport_rect().size*.5
func where():
	if g.hud.menu_n!=null: return "menu"
	if g.ph.on: return "photo"
	if g.room.on: return "room"
	if g.bay.on: return "bay"
	if g.pilot!=null: return "menu" if g.ev!=null and g.hud.card_ev.visible else "pilot"
	if not g.started: return "menu"
	return "far" if g.cd>FAR else "world"
# ---- pressing things for it
func push(e):
	e.device=DEV
	get_viewport().push_input(e,true)
func hover():
	var e=InputEventMouseMotion.new()
	e.position=mp
	e.global_position=mp
	push(e)
func mouse(b,p,twice=false):
	var e=InputEventMouseButton.new()
	e.button_index=b
	e.pressed=p
	e.position=mp
	e.global_position=mp
	e.double_click=twice
	push(e)
func click(b=MOUSE_BUTTON_LEFT,twice=false):
	hover()
	mouse(b,true,twice)
	mouse(b,false)
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	push(e)
	e=e.duplicate()
	e.pressed=false
	push(e)
func hold(k,yes):
	if yes: keys[k]=true
	else: keys.erase(k)
# ---- what there is to press
func roots():
	if g.hud.menu_n!=null: return [g.hud.menu_n]
	if g.ph.on: return [g.ph.bar]
	return [g.hud]
func things():
	# every button, slider, box and marked spot that can be seen, and whatever is further down the page that's open
	var L=[]
	var todo=roots()
	while todo.size()>0:
		var n=todo.pop_back()
		if n is Control and not n.visible or n.is_queued_for_deletion(): continue
		for c in n.get_children(): if c is Control: todo.append(c)
		if n.has_meta("spots"):
			var S=n.get_meta("spots").call()
			for i in S.size(): L.append({n=n,i=i,r=Rect2(n.global_position+S[i]-Vector2(11,11),Vector2(22,22)),s=page_of(n)})
		elif n is BaseButton or n is Slider or n is LineEdit or n.has_meta("pick") or n==g.hud.gbox and not g.hud.gshow.visible:
			if n.modulate.a>.05 and n.size.x>4.0: L.append({n=n,i=-1,r=n.get_global_rect(),s=page_of(n)})
	var vs=get_viewport_rect().size
	return L.filter(func(t): return t.s!=null or Rect2(Vector2.ZERO,vs).has_point(t.r.get_center()))
func page_of(n):
	while n!=null and n is Control:
		if n is ScrollContainer: return n
		n=n.get_parent()
	return null
func shown(t): return t.s==null or t.s.get_global_rect().grow(-2.0).has_point(t.r.get_center())
func alive(t): return t!=null and is_instance_valid(t.n) and not t.n.is_queued_for_deletion() and t.n.is_inside_tree() and t.n.is_visible_in_tree()
func fresh(t):
	# where it is now. pages scroll and grow
	if t.i>=0:
		var S=t.n.get_meta("spots").call()
		if t.i<S.size(): t.r=Rect2(t.n.global_position+S[t.i]-Vector2(11,11),Vector2(22,22))
	else: t.r=t.n.get_global_rect()
	return t
func words_on(t): return str(t.n.text) if t.i<0 and "text" in t.n else ""
func take(t):
	at=t
	ui=t!=null
	if t==null: return
	fresh(t)
	# where it is on the page, before the page is turned
	was_=[t.r.get_center()-(t.s.get_child(0).global_position if t.s!=null and t.s.get_child_count()>0 else Vector2.ZERO),t.s,words_on(t)]
	into_view(t)
	mp=t.r.get_center()
	hover()
func into_view(t):
	# turns the page as far as it has to
	fresh(t)
	if t.s==null: return
	var p=t.s.get_global_rect()
	var by=0.0
	if t.r.end.y>p.end.y-6.0: by=t.r.end.y-p.end.y+14.0
	elif t.r.position.y<p.position.y+6.0: by=t.r.position.y-p.position.y-14.0
	if by==0.0: return
	var y=t.s.scroll_vertical
	t.s.scroll_vertical=y+int(by)
	t.r.position.y-=t.s.scroll_vertical-y
func again():
	# the page has been made again. the same thing is in the same place on it, or near enough. true if it's the very same
	if was_==null:
		take(null)
		return false
	var best=null
	var bd=1e9
	for t in things():
		if was_[1]!=null and t.s!=was_[1]: continue
		var c=t.r.get_center()-(t.s.get_child(0).global_position if t.s!=null and was_[1]!=null and t.s.get_child_count()>0 else Vector2.ZERO)
		var d=c.distance_to(was_[0])+(0.0 if words_on(t)==was_[2] else 30.0)
		if d<bd:
			bd=d
			best=t
	var same=best!=null and words_on(best)==was_[2]
	# another page altogether starts from its own top. or Back would leave you on whatever happens to be under it, and that might be Quit
	if best!=null and bd<220.0 and (same or there!="menu"): take(best)
	elif there=="menu" or g.hud.panel!="": first()
	else: leave_ui()
	return same
func step(d):
	# the nearest thing that way, counting how far off to the side it is, and what's on the same page before anything else
	if not ui: return enter(d)
	if alive(at) and at.n is Slider and d.x!=0.0:
		at.n.value+=at.n.step*d.x*maxf(1.0,roundf((at.n.max_value-at.n.min_value)/at.n.step/20.0))
		g.play("hover")
		return
	if not alive(at): return
	fresh(at)
	var b=beyond(at,d,things())
	if b==null: return
	take(b)
static func beyond(a,d,L):
	var best=null
	var bd=1e9
	var c=a.r.get_center()
	for t in L:
		if t.n==a.n and t.i==a.i: continue
		if t.s!=null and t.s!=a.s and not t.s.get_global_rect().has_point(t.r.get_center()): continue
		var o=t.r.get_center()-c
		# from edge to edge, so that a wide button isn't further off than a narrow one
		var along=(maxf(t.r.position.x-a.r.end.x,0.0) if d.x>0.0 else maxf(a.r.position.x-t.r.end.x,0.0)) if d.x!=0.0 else (maxf(t.r.position.y-a.r.end.y,0.0) if d.y>0.0 else maxf(a.r.position.y-t.r.end.y,0.0))
		if o.dot(d)<=3.0: continue
		if along<=0.0 and absf(o.dot(d))<(minf(a.r.size.x,t.r.size.x) if d.x!=0.0 else minf(a.r.size.y,t.r.size.y))*.5: continue
		var off=maxf(0.0,maxf(t.r.position.y-a.r.end.y,a.r.position.y-t.r.end.y)) if d.x!=0.0 else maxf(0.0,maxf(t.r.position.x-a.r.end.x,a.r.position.x-t.r.end.x))
		var side=absf(o.y) if d.x!=0.0 else absf(o.x)
		var v=along+off*2.6+side*.22+(0.0 if t.s==a.s else 170.0)
		if d.y!=0.0 and a.s!=null and t.s==a.s: v=maxf(along,absf(o.y)-(a.r.size.y+t.r.size.y)*.5)*3.0+side*.3      # down a page it's always the next line, so that nothing is ever stepped over
		if v<bd:
			bd=v
			best=t
	return best
func enter(d):
	# from the world on to whatever is on that side of the screen
	if d==Vector2.LEFT and g.hud.panel!="" and g.hud.side.visible: return first()
	var from_={n=null,i=-1,r=Rect2(mp-Vector2(9,9),Vector2(18,18)),s=null}
	var b=beyond(from_,d,sky()) if there=="far" else null
	if b==null: b=beyond(from_,d,things().filter(shown))
	if b==null: return
	if b.n==null:
		mp=b.r.get_center()
		hover()
	else: take(b)
func sky():
	# the planets, places and galaxies you can see from a long way out
	var L=[]
	var add=func(w): if not g.cam.is_position_behind(w): L.append({n=null,i=L.size(),r=Rect2(g.cam.unproject_position(w)-Vector2(9,9),Vector2(18,18)),s=null})
	var t=g.cosmos.tier(g.cd)
	if t==2: for s in g.rl.nodes(Data.gal_of(g.view)): add.call(g.cosmos.world(1,s.p))
	if t>=3: for k in 5: add.call(g.cosmos.gal_centre(k))
	return L
func first():
	# the top of the page, or of the menu
	var L=things()
	if g.hud.menu_n==null and g.hud.card_ev.visible: L=L.filter(func(t): return g.hud.card_ev.is_ancestor_of(t.n))
	elif g.hud.menu_n==null and there!="photo":
		L=L.filter(func(t): return g.hud.body.is_ancestor_of(t.n))
	if L.is_empty(): return leave_ui()
	var on_=L.filter(func(t): return not t.n is LineEdit)
	if not on_.is_empty(): L=on_
	L.sort_custom(func(a,b): return a.r.position.y+a.r.position.x*.02<b.r.position.y+b.r.position.x*.02)
	take(L[0])
func leave_ui():
	ui=false
	at=null
	gone=false
	fresh_=false
	owed=false
	mp=mid()
	ringp=mp
	hover()
func pages(d):
	# one page of the game after another
	var L=[]
	for r in g.hud.RAIL: if g.hud.tabs[r[0]].visible: L.append(r[0])
	if L.is_empty(): return
	var i=L.find(g.hud.panel)
	var n=page if i<0 and page in L else L[posmod(i+d,L.size())] if i>=0 else L[0 if d>0 else -1]
	g.play("click")
	g.hud.show_panel(n)
	page=n
	settle()
func settle():
	made=Engine.get_process_frames()
	gone=true
	fresh_=true
func find_place():
	# once the page has been laid out
	if not gone or Engine.get_process_frames()<=made: return
	gone=false
	if not fresh_:
		if again() and owed and ui: press()
		owed=false
		return
	fresh_=false
	owed=false
	if there=="menu" or g.hud.panel!="" or card_: first()
func tabs(d):
	# the row of choices along the top of a page
	for row in rows_():
		var i=-1
		for k in row.size(): if row[k].has_meta("tab_on"): i=k
		if i<0: continue
		var n=row[posmod(i+d,row.size())]
		if n.disabled: return true
		n.pressed.emit()
		settle()
		return true
	return false
func rows_():
	var L=[]
	var todo=[g.hud.menu_n if g.hud.menu_n!=null else g.hud.body]
	while todo.size()>0:
		var n=todo.pop_front()
		if n==null or not n.visible: continue
		if n.has_meta("tabs"): L.append(n.get_children().filter(func(c): return c is Button and c.visible))
		else: for c in n.get_children(): if c is Control: todo.append(c)
	return L
func back():
	# out of whatever this is, one step at a time
	if g.hud.menu_n!=null:
		for w in ["Back","Resume","Carry on"]:
			for t in things():
				if words_on(t)==w:
					t.n.pressed.emit()
					return
		return
	if alive(at) and at.n is LineEdit and at.n.has_focus(): return at.n.release_focus()
	if g.hud.panel!="" and there!="bay":
		g.play("click")
		g.hud.show_panel("")
		return leave_ui()
	if ui: return leave_ui()
	if there=="bay": return key(KEY_ESCAPE)
	if not g.sel.is_empty(): g.select(null)
func press():
	if stuck>0.0 or Time.get_ticks_msec()<wait_: return
	if not alive(at):
		owed=gone
		return
	fresh(at)
	mp=at.r.get_center()
	if at.n is Slider: return
	if at.n is LineEdit:
		at.n.grab_focus()
		if maker=="deck": OS.shell_open("steam://open/keyboard")
		return
	if at.n is BaseButton and at.n.disabled:
		if at.n.tooltip_text!="": g.hud.toast(at.n.tooltip_text,"ffb08a")
		return
	var tab_=g.hud.tabbar.is_ancestor_of(at.n)
	click()
	if tab_ and g.hud.panel!="":
		page=g.hud.panel
		settle()
# ---- once a picture
func tick(dt):
	if not on:
		q.clear()
		return
	stuck=maxf(0.0,stuck-dt)
	nudge=maxf(0.0,nudge-dt*12.0)
	var now_=where()
	if now_!=there: moved(now_)
	elif ui and not alive(at) and there!="pilot": gone=true
	find_place()
	if g.hud.card_ev.visible!=card_:
		# somebody wants an answer. the pointer goes to it, and nothing is pressed until you've had time to see it
		card_=g.hud.card_ev.visible
		if card_ and there in ["world","far"]:
			ui=true
			at=null
			settle()
			wait_=Time.get_ticks_msec()+650
		elif not card_ and ui and there in ["world","far"] and g.hud.panel=="": leave_ui()
	for e in q.duplicate():
		if e[1]:
			held[e[0]]=0.0
			from[e[0]]=there
			pressed(e[0])
		elif held.has(e[0]):
			var t=held[e[0]]
			held.erase(e[0])
			if from.get(e[0],"")==there: let_go(e[0],t)
	q.clear()
	for b in held: held[b]+=dt
	if Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and DisplayServer.get_name()!="headless": Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	match there:
		"pilot": fly(dt)
		"room": roam(dt)
		"bay": hangar(dt)
		"photo": picture(dt)
		"menu": paging(dt)
		_: world(dt)
	shake(dt)
	queue_redraw()
func moved(n):
	# somewhere else now
	var o=there
	there=n
	keys={}
	grow=0.0
	rd=null
	if n=="menu":
		stuck=.25
		ui=true
		at=null
		settle()
	elif n in ["photo","room","bay","pilot"] or o in ["menu","photo","room","bay","pilot"]: leave_ui()
	elif not ui and n!=o: leave_ui()
func repeat(dt):
	# the D-pad, or a stick pushed over on a page: once, and then again and again while it's held
	var d=null
	for b in WAY: if held.has(b): d=WAY[b]
	if d==null and ui:
		var s=Vector2(ax[0],ax[1])
		if s.length()>.6: d=Vector2(signf(s.x),0) if absf(s.x)>absf(s.y) else Vector2(0,signf(s.y))
	if d==null:
		rd=null
		return
	if d!=rd:
		rd=d
		rt=.36
		return step(d)
	rt-=dt
	if rt<=0.0:
		rt=.10
		step(d)
func paging(dt):
	repeat(dt)
	if not ui: return
	var s=rs()
	var p=at.s if at!=null and at.s!=null else null
	if p==null and g.hud.menu_n!=null:
		for t in find_scroll(g.hud.menu_n): p=t
	if p!=null and s.y!=0.0:
		p.scroll_vertical+=int(s.y*dt*1500.0)
		if alive(at) and at.s==p and not shown(fresh(at)):
			var near_=null
			for t in things(): if t.s==p and shown(t) and (near_==null or absf(t.r.get_center().y-at.r.get_center().y)<absf(near_.r.get_center().y-at.r.get_center().y)): near_=t
			if near_!=null: take(near_)
	for i in 2:
		var v=ax[4+i]>.5
		if v and not trig[i]: tabs(1 if i else -1)
		trig[i]=v
	if alive(at) and at.n==g.hud.gbox and g.hud.gshow.is_visible_in_tree():
		# the card has opened out, now that it's pointed at
		for t in things(): if t.n==g.hud.gshow: take(t)
	if alive(at):
		var r0=at.r
		if s.y==0.0: into_view(at)
		else: fresh(at)
		if at.r!=r0:
			mp=at.r.get_center()
			hover()
func find_scroll(n):
	var L=[]
	for c in n.get_children():
		if c is ScrollContainer and c.is_visible_in_tree(): L.append(c)
		L.append_array(find_scroll(c))
	return L
func wheel(dt,most=.085):
	# the triggers: the right one goes in, the left one comes out
	var v=ax[5]-ax[4]
	if absf(v)<.12:
		wt=0.0
		return
	wt-=dt
	if wt>0.0: return
	var slow=v>0.0 and there=="world" and g.cd_g<=g.NEAREST*1.02
	wt=.45 if slow else lerpf(.26,most,clampf((absf(v)-.12)/.8,0.0,1.0))
	mouse(MOUSE_BUTTON_WHEEL_UP if v>0.0 else MOUSE_BUTTON_WHEEL_DOWN,true)
	mouse(MOUSE_BUTTON_WHEEL_UP if v>0.0 else MOUSE_BUTTON_WHEEL_DOWN,false)
func world(dt):
	if ui:
		var s=Vector2(ax[0],ax[1])
		if g.hud.panel=="" and s.length()>.55 and not held.keys().any(func(b): return WAY.has(b)): leave_ui()
		else: return paging(dt)
	repeat(dt)
	if ui: return
	var m=ls()
	var r=rs()
	if r!=Vector2.ZERO:
		g.cinematic=0.0
		g.cy_g-=r.x*dt*2.1
		g.cp_g=clampf(g.cp_g+r.y*dt*1.35*(-1.0 if g.op.v.pad_flip else 1.0),-.5,1.5)
	var vs=get_viewport_rect().size
	if there=="far":
		if m!=Vector2.ZERO:
			mp=(mp+m*dt*vs.y*.95).clamp(Vector2(12,12),vs-Vector2(12,12))
			hover()
		ringp=mp
	else:
		if m!=Vector2.ZERO:
			g.follow=null
			g.cinematic=0.0
			g.ct_g+=(Vector3(cos(g.cyaw),0,-sin(g.cyaw))*m.x+Vector3(sin(g.cyaw),0,cos(g.cyaw))*m.y)*g.cd*dt*1.05
			if g.trip_free(): g.wd.drift_view()
		reach(dt)
	wheel(dt)
	if held.has(A) and held[A]>.32 and there=="world": grow=minf(vs.y*.46,(held[A]-.32)*vs.y*.62)
const AROUND=[Vector2(0,-1),Vector2(1,0),Vector2(0,1),Vector2(-1,0),Vector2(.7,-.7),Vector2(.7,.7),Vector2(-.7,.7),Vector2(-.7,-.7)]
func reach(dt=1.0):
	# the ring takes hold of whatever is under it, or failing that of something close by. thirty times a second is often enough to look
	var c=mid()
	reach_t-=dt
	if reach_t>0.0:
		if got!=null and not g.cam.is_position_behind(got): ringp=ringp.lerp(g.cam.unproject_position(got),.35)
		return
	reach_t=.033
	var w=g.what(c)
	var p=c
	if w==null:
		if got!=null:
			# still there, and still near enough
			if not g.cam.is_position_behind(got) and g.cam.unproject_position(got).distance_to(c)<92.0:
				p=g.cam.unproject_position(got)
				if g.what(p)==null: got=null
			else: got=null
		if got==null:
			p=c
			for n in 3:
				look_n=(look_n+1)%24
				var o=AROUND[look_n%8]*(26.0+22.0*(look_n/8))
				var z=g.what(c+o)
				if z==null or g.cam.is_position_behind(z.p): continue
				var s=g.cam.unproject_position(z.p)
				got=z.p if s.distance_to(c)<92.0 else null
				p=s if got!=null and g.what(s)!=null else c+o
				if g.what(p)==null: p=c
				break
	else: got=null
	ringp=ringp.lerp(p,.35)
	if p!=mp:
		mp=p
		hover()
func circle_take():
	var L=[]
	for s in g.ships: if s.side==0 and s.cls!="freighter" and not g.cam.is_position_behind(s.position) and g.cam.unproject_position(s.position).distance_to(mid())<grow: L.append(s)
	g.select(null)
	for s in L:
		s.sel=true
		g.sel.append(s)
	g.play("select")
	g.hud.refresh()
func fly(dt):
	for q_ in [[A,KEY_SHIFT],[L1,KEY_C],[R1,KEY_SPACE],[RIGHT,KEY_Z],[L3,KEY_X]]: hold(q_[1],held.has(q_[0]))
	var r=rs()
	if r!=Vector2.ZERO: g.fl.mouse+=Vector2(r.x,r.y*(-1.0 if g.op.v.pad_flip!=g.op.v.flip else 1.0))*dt*880.0*g.op.v.stick*(.6 if g.lock_on else 1.0)
func roam(dt):
	var r=rs()+ls()
	if r!=Vector2.ZERO:
		g.room.free=true
		g.room.yaw-=r.x*dt*1.7
		g.room.pitch=clampf(g.room.pitch+r.y*dt*1.0,-.3,1.2)
	mp=mid()
	wheel(dt,.14)
func hangar(dt):
	if ui:
		if held.keys().any(func(b): return WAY.has(b)) or rd!=null or rs().y==0.0 or at==null: pass
		if Vector2(ax[0],ax[1]).length()>.6 and g.hud.panel=="": leave_ui()
		return paging(dt)
	repeat(dt)
	if ui: return
	var r=rs()
	var m=ls()
	if r!=Vector2.ZERO:
		g.bay.idle_t=0.0
		g.bay.yaw_g-=r.x*dt*1.8
		g.bay.pitch_g=clampf(g.bay.pitch_g+r.y*dt*1.0,-.12,1.15)
	if m!=Vector2.ZERO:
		mp=(mp+m*dt*620.0).clamp(Vector2(12,12),get_viewport_rect().size-Vector2(12,12))
		hover()
	ringp=mp
	wheel(dt,.11)
func picture(dt):
	if ui: return paging(dt)
	repeat(dt)
	var r=rs()
	var m=ls()
	if r!=Vector2.ZERO or m!=Vector2.ZERO or absf(ax[5]-ax[4])>.12: g.ph.idle=0.0
	g.cy_g-=r.x*dt*1.5
	g.cp_g=clampf(g.cp_g+r.y*dt*1.0,-.5,1.5)
	if m!=Vector2.ZERO and g.pilot==null:
		g.follow=null
		g.ct_g+=(Vector3(cos(g.cyaw),0,-sin(g.cyaw))*m.x+Vector3(sin(g.cyaw),0,cos(g.cyaw))*m.y)*g.cd*dt*.6
	wheel(dt,.12)
func pressed(b):
	if not g.cine.is_empty() and there in ["world","far"]:
		g.cine={}
		return
	if b==MENU:
		if there=="menu": return back()
		if there in ["room","bay","photo"]: return key(KEY_ESCAPE)
		g.play("click")
		return g.hud.menu(true)
	match there:
		"menu":
			if b==A: press()
			elif b==B: back()
			elif b in [L1,R1]: tabs(1 if b==R1 else -1)
		"pilot":
			match b:
				B: g.fl.dodge(1.0 if ax[0]<-.2 else -1.0 if ax[0]>.2 else 1.0 if ax[2]<0.0 else -1.0)
				X: g.fl.special()
				Y: g.fl.next_target()
				R3: g.fl.autopilot()
				UP: g.fl.view=(g.fl.view+1)%3
				DOWN: g.fl.autopilot()
				LEFT: key(KEY_R)
				VIEW: g.leave_pilot()
		"room":
			match b:
				B: g.room.close()
				A: key(KEY_SPACE)
				L1,LEFT: g.room.step(-1)
				R1,RIGHT: g.room.step(1)
		"photo":
			match b:
				A: if ui: press()
					else: g.ph.take()
				B: g.ph.close()
				X: key(KEY_K)
				Y: key(KEY_L)
				L1,R1: key(KEY_T)
		_:
			match b:
				A: if ui: press()
					elif there!="world": click()
				B: if there=="bay" and not ui: key(KEY_ESCAPE)
				X: if not ui and stuck<=0.0: order()
				Y: key(KEY_R if there=="world" and calling() else KEY_F)
				L1: if there=="bay": g.bay.step(-1)
					else: pages(-1)
				R1: if there=="bay": g.bay.step(1)
					else: pages(1)
				L3: key(KEY_G)
				R3: key(KEY_SPACE)
func calling():
	# somebody close by wants picking up, and it says so at the bottom of the screen
	var s=g.near_signal() if g.cd<260.0 and g.cd>75.0 else null
	return s!=null and s.type=="distress"
func order():
	if g.sel.is_empty() and there=="world":
		return g.hud.toast("Pick a ship first with %s, or hold it to pick several."%nm(A),"9fd8ff")
	click(MOUSE_BUTTON_RIGHT)
func let_go(b,t):
	if b==A and there=="world" and not ui:
		if grow>24.0: circle_take()
		elif t<.32 and stuck<=0.0:
			var now_=Time.get_ticks_msec()*.001
			var twice=now_-tap<.36 and tapp.distance_to(mp)<40.0
			tap=now_
			tapp=mp
			click(MOUSE_BUTTON_LEFT,twice)
		grow=0.0
	if b==B and there in ["world","far"]:
		if t>.5 and not ui: key(KEY_H)
		else: back()
	elif b==B and there=="bay" and ui: leave_ui()
	if b==VIEW and there in ["world","far"]:
		if t>.4:
			g.speed=3.0 if g.speed<=1.0 else 1.0
			g.hud.refresh()
			g.hud.toast("Three times as fast." if g.speed>1.0 else "At the usual pace.","9fd8ff")
		else: key(KEY_P)
func shake(dt):
	# what shakes the picture shakes your hands
	var s=g.shake
	if g.op.v.rumble and s>shook+.05 and g.started and there!="menu": Input.start_joy_vibration(dev,clampf(s*.7,.1,1.0),clampf(s*s,0.0,1.0),clampf(.08+s*.3,.08,.4))
	shook=maxf(s,shook-dt*2.0) if s<shook else s
# ---- words
const SAY=[["Right click to ","{X} to "],["Right-click one","Press {X} on one"],["then right click a signal","then press {X} on a signal"],["right-click a signal","press {X} on a signal"],["Click for ","{A} for "],["Click to ","{A} to "],
	["Click Emberhold, then","Press {A} on Emberhold, then"],["Click a planet","Press {A} on a planet"],["Click a bubble","Press {A} on a bubble"],["Scroll out, or press System","Hold {L2} to pull back, or press System"],["Press F and fly","Press {Y} and fly"],
	["Look where you want to go and she follows. F leaves, and Esc shows every key.","Steer with the right stick, and the left one sets her speed. {V} leaves, and {M} shows every button."],["then press G and","then press {R3} and"],["Press G or touch","Press {R3} or touch"],["Space  Go to","{R3}  Go to"],["G  Fly there","{R3}  Fly there"]]
func words(t):
	# the same thing said for whatever is in your hands
	if not on or t=="": return t
	for s in SAY: if s[0] in t: t=t.replace(s[0],s[1])
	if t.begins_with("R  "): t=nm(LEFT if there=="pilot" else Y)+t.substr(1)
	elif t.begins_with("E  "): t=nm(X)+t.substr(1)
	elif t.ends_with("  F"): t=t.trim_suffix("F")+nm(Y)
	if "{" in t: for k in {"{A}":A,"{B}":B,"{X}":X,"{Y}":Y,"{R3}":R3,"{V}":VIEW,"{M}":MENU}: t=t.replace(k,nm({"{A}":A,"{B}":B,"{X}":X,"{Y}":Y,"{R3}":R3,"{V}":VIEW,"{M}":MENU}[k]))
	return t.replace("{L2}","L2" if maker!="xbox" else "LT")
func nm(b):
	match b:
		A: return "Cross" if maker=="ps" else "A"
		B: return "Circle" if maker=="ps" else "B"
		X: return "Square" if maker=="ps" else "X"
		Y: return "Triangle" if maker=="ps" else "Y"
		L1: return "LB" if maker=="xbox" else "L1"
		R1: return "RB" if maker=="xbox" else "R1"
		L3: return "LS" if maker=="xbox" else "L3"
		R3: return "RS" if maker=="xbox" else "R3"
		VIEW: return {deck="View",xbox="View",ps="Create"}[maker]
		MENU: return {deck="Menu",xbox="Menu",ps="Options"}[maker]
		LEFT: return "D-pad left"
	return ""
# ---- drawn over everything
func bar_():
	# what the buttons do just now
	var o=[]
	match there:
		"menu": o=[["a","Choose"],["b","Back"]]+([["lr","Tabs"]] if not rows_().is_empty() else [])
		"pilot": o=[["ls","Speed, slide"],["rs","Steer"],["r2","Fire"],["l2","Aim"],["a","Boost"],["b","Dodge"],["x","Special"],["y","Target"],["r3","Fly herself"],["view","Leave"]]
		"room": o=[["rs","Look round"],["r2l2","Closer"],["lr","The others"],["b","Leave"]]
		"bay": o=[["a","Choose"],["b","Back"],["rs","Scroll"]] if ui else [["ls","Point"],["a","Choose"],["rs","Walk round"],["r2l2","Closer"],["lr","Next ship"],["y","Fly her"],["dp","Parts"],["b","Leave"]]
		"photo": o=[["a","Take it"],["ls","Move"],["rs","Turn"],["r2l2","Closer"],["y","Lens"],["x","Look"],["dp","More"],["b","Done"]]
		_:
			if ui: o=[["a","Choose"],["b","Back"],["lr","Pages"]]+([["r2l2","Tabs"]] if g.hud.panel!="" and not rows_().is_empty() else [])+([["rs","Scroll"]] if at!=null and at.s!=null else [])
			elif there=="far": o=[["ls","Point"],["dp","Next"],["a","Look at it"],["r2l2","Zoom"],["lr","Pages"],["menu","Menu"]]
			else: o=[["ls","Move"],["rs","Turn"],["r2l2","Zoom"],["a","Pick"]]+([["x","Order"]] if not g.sel.is_empty() else [["a","Hold: several"]])+[["y","Fly"],["lr","Pages"],["dp","Buttons"],["view","Pause"],["menu","Menu"]]
	return o
func _draw():
	if not on or F==null or g==null: return
	var vs=get_viewport_rect().size
	var gold=g.hud.ACC
	if there in ["world","far","bay"] and not ui and g.hud.menu_n==null and g.cine.is_empty():
		var p=ringp
		if grow>0.0:
			draw_circle(mid(),grow,Color(.5,.8,1.0,.07))
			draw_arc(mid(),grow,0.0,TAU,72,Color(.6,.85,1.0,.85),2.0,true)
		for i in 4:
			var a=i*PI*.5+PI*.25
			draw_arc(p,20.0,a-.46,a+.46,10,Color(0,0,0,.6),6.0,true)
			draw_arc(p,20.0,a-.46,a+.46,10,Color(1.0,.95,.85),2.8,true)
		draw_circle(p,3.6,Color(0,0,0,.6))
		draw_circle(p,2.2,Color(1.0,.95,.85))
	if ui and (alive(at) or gone and frame_.size!=Vector2.ZERO):
		# a page that's being made again keeps its mark where it was until the new one is laid out
		var r=at.r.grow(4.0) if alive(at) else frame_
		if alive(at) and at.s!=null: r=r.intersection(at.s.get_global_rect().grow(5.0))
		frame_=r if frame_.size==Vector2.ZERO or frame_.get_center().distance_to(r.get_center())>700.0 else Rect2(frame_.position.lerp(r.position,.45),frame_.size.lerp(r.size,.45))
		if r.size.x>1.0 and r.size.y>1.0:
			var s=StyleBoxFlat.new()
			s.bg_color=Color(gold,.10)
			s.border_color=Color(1.0,.84,.55,.80+.2*sin(Time.get_ticks_msec()*.006))
			s.set_border_width_all(3)
			s.set_corner_radius_all(7)
			s.shadow_color=Color(gold,.35)
			s.shadow_size=7
			draw_style_box(s,frame_)
	else: frame_=Rect2()
	if g.op.v.prompts: strip(vs)
func strip(vs):
	var o=bar_()
	if o.is_empty(): return
	var w=0.0
	for k in o: w+=wide(k[0])+F.get_string_size(k[1],0,-1,17).x+25.0
	var x=clampf((vs.x-w)*.5,10.0,vs.x)
	var y=vs.y-19.0
	draw_rect(Rect2(x-12,y-17,w+12,34),Color(.02,.018,.02,.62))
	for k in o:
		glyph(self,k[0],Vector2(x,y),24.0,maker,FB)
		x+=wide(k[0])+6.0
		draw_string(F,Vector2(x,y+6),k[1],HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(.93,.89,.82,.95))
		x+=F.get_string_size(k[1],0,-1,17).x+19.0
func wide(k): return {lr=58.0,r2l2=58.0,l1=30.0,r1=30.0,l2=30.0,r2=30.0}.get(k,24.0)
static func glyph(c,k,p,h,m,f):
	# one button, drawn from its left edge and its middle
	var ink=Color(.98,.93,.84)
	var dark=Color(.13,.11,.10)
	var o=p+Vector2(h*.5,0)
	var say=func(t,at_,sz,col): c.draw_string(f,at_+Vector2(-f.get_string_size(t,0,-1,sz).x*.5,sz*.34),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
	var pill=func(t,at_,w):
		var s=StyleBoxFlat.new()
		s.bg_color=dark
		s.border_color=ink
		s.set_border_width_all(2)
		s.set_corner_radius_all(int(h*.28))
		c.draw_style_box(s,Rect2(at_+Vector2(0,-h*.4),Vector2(w,h*.8)))
		say.call(t,at_+Vector2(w*.5,0),int(h*.58),ink)
	match k:
		"a","b","x","y":
			var col={a=Color("7fc46a"),b=Color("e0604c"),x=Color("5fa0e0"),y=Color("e8bd4a")}[k] if m!="deck" else ink
			c.draw_circle(o,h*.46,dark)
			c.draw_arc(o,h*.46,0.0,TAU,28,col,2.0,true)
			if m!="ps": say.call(k.to_upper(),o,int(h*.66),col)
			else:
				var r=h*.21
				match k:
					"a":
						c.draw_line(o-Vector2(r,r),o+Vector2(r,r),Color("8fb6e8"),2.2,true)
						c.draw_line(o-Vector2(r,-r),o+Vector2(r,-r),Color("8fb6e8"),2.2,true)
					"b": c.draw_arc(o,r*1.1,0.0,TAU,20,Color("e88f8f"),2.2,true)
					"x": c.draw_rect(Rect2(o-Vector2(r,r),Vector2(r,r)*2.0),Color("e0a0d8"),false,2.2)
					"y": c.draw_polyline(PackedVector2Array([o+Vector2(0,-r*1.2),o+Vector2(r*1.15,r*.8),o+Vector2(-r*1.15,r*.8),o+Vector2(0,-r*1.2)]),Color("8fd8b8"),2.2,true)
		"ls","rs","l3","r3":
			c.draw_circle(o,h*.46,dark)
			c.draw_arc(o,h*.46,0.0,TAU,28,ink,1.6,true)
			c.draw_circle(o,h*.30,Color(.36,.31,.27))
			say.call(k[0].to_upper(),o,int(h*.5),ink)
			if k.ends_with("3"):
				for d in [-1.0,1.0]: c.draw_line(o+Vector2(d*h*.18,-h*.62),o+Vector2(0,-h*.48),ink,2.0,true)
		"dp":
			var a=h*.17
			var b=h*.45
			c.draw_colored_polygon(PackedVector2Array([o+Vector2(-a,-b),o+Vector2(a,-b),o+Vector2(a,-a),o+Vector2(b,-a),o+Vector2(b,a),o+Vector2(a,a),o+Vector2(a,b),o+Vector2(-a,b),o+Vector2(-a,a),o+Vector2(-b,a),o+Vector2(-b,-a),o+Vector2(-a,-a)]),ink)
		"l1","r1": pill.call(("LB" if k=="l1" else "RB") if m=="xbox" else k.to_upper(),p,30.0*h/24.0)
		"l2","r2": pill.call(("LT" if k=="l2" else "RT") if m=="xbox" else k.to_upper(),p,30.0*h/24.0)
		"lr":
			pill.call("LB" if m=="xbox" else "L1",p,28.0*h/24.0)
			pill.call("RB" if m=="xbox" else "R1",p+Vector2(30.0*h/24.0,0),28.0*h/24.0)
		"r2l2":
			pill.call("LT" if m=="xbox" else "L2",p,28.0*h/24.0)
			pill.call("RT" if m=="xbox" else "R2",p+Vector2(30.0*h/24.0,0),28.0*h/24.0)
		"menu":
			c.draw_circle(o,h*.46,dark)
			c.draw_arc(o,h*.46,0.0,TAU,28,ink,1.6,true)
			for i in 3: c.draw_line(o+Vector2(-h*.2,(i-1)*h*.16),o+Vector2(h*.2,(i-1)*h*.16),ink,2.0)
		"view":
			c.draw_circle(o,h*.46,dark)
			c.draw_arc(o,h*.46,0.0,TAU,28,ink,1.6,true)
			c.draw_rect(Rect2(o+Vector2(-h*.22,-h*.2),Vector2(h*.27,h*.24)),ink,false,1.8)
			c.draw_rect(Rect2(o+Vector2(-h*.04,-h*.03),Vector2(h*.27,h*.24)),ink,false,1.8)
static func chart(c,m,f,fb):
	# the pad itself, drawn, with what everything does down both sides
	var W=c.size.x
	var ink=Color(.93,.89,.82)
	var sky_=Color("8fc8e8")
	var o=Vector2(W*.5,172.0)
	var body=StyleBoxFlat.new()
	body.bg_color=Color(.075,.068,.066)
	body.border_color=Color(.42,.35,.27)
	body.set_border_width_all(2)
	body.set_corner_radius_all(46)
	body.shadow_color=Color(0,0,0,.5)
	body.shadow_size=9
	c.draw_style_box(body,Rect2(o-Vector2(172,78),Vector2(344,156)))
	c.draw_rect(Rect2(o-Vector2(92,58),Vector2(184,116)),Color(.02,.025,.045))
	c.draw_rect(Rect2(o-Vector2(92,58),Vector2(184,116)),Color(.42,.35,.27),false,1.5)
	c.draw_circle(o+Vector2(0,6),30.0,Color(.85,.60,.32,.16))
	c.draw_arc(o+Vector2(0,6),30.0,0.0,TAU,40,Color(.85,.80,.72,.75),1.6,true)
	c.draw_line(o+Vector2(-30,14),o+Vector2(30,14),Color(.85,.63,.36),3.0,true)
	for i in 7: c.draw_rect(Rect2(o+Vector2(-21+i*6.4,14-[7,13,9,17,11,14,6][i]),Vector2(4.4,[7,13,9,17,11,14,6][i])),Color(.85,.63,.36,.85))
	var AT={l2=Vector2(-150,-98),l1=Vector2(-128,-82),view=Vector2(-104,-46),dp=Vector2(-146,-36),ls=Vector2(-122,-14),l3=Vector2(-122,-14),r2=Vector2(150,-98),r1=Vector2(128,-82),menu=Vector2(104,-46),y=Vector2(147,-52),x=Vector2(133,-38),b=Vector2(161,-38),a=Vector2(147,-24),rs=Vector2(120,-6),r3=Vector2(120,-6)}
	for d in [-1.0,1.0]:
		c.draw_rect(Rect2(o+Vector2(d*132-19,18),Vector2(38,38)),Color(.13,.12,.115))
		c.draw_rect(Rect2(o+Vector2(d*132-19,18),Vector2(38,38)),Color(.34,.29,.24),false,1.4)
	for k in ["l2","l1","r2","r1"]:
		var s=StyleBoxFlat.new()
		s.bg_color=Color(.16,.14,.13)
		s.border_color=Color(.42,.35,.27)
		s.set_border_width_all(1)
		s.set_corner_radius_all(5)
		c.draw_style_box(s,Rect2(o+AT[k]-Vector2(24,7),Vector2(48,13)))
	for k in ["dp","y","x","b","a","view","menu","ls","rs"]: glyph(c,k,o+AT[k]-Vector2({ls=13,rs=13,dp=12}.get(k,7),0),{ls=26.0,rs=26.0,dp=24.0}.get(k,14.0),m,fb)
	for side in 2:
		var L=DOES[side]
		var h=(c.size.y-8.0)/L.size()
		h=minf(h,46.0)
		for i in L.size():
			var y=10.0+h*(i+.5)
			var q=L[i]
			var gw={l1=30.0,r1=30.0,l2=30.0,r2=30.0}.get(q[0],24.0)
			var x=0.0 if side==0 else W*.5+206.0
			glyph(c,q[0],Vector2(x,y),24.0,m,fb)
			c.draw_string(f,Vector2(x+40,y-1),q[1],HORIZONTAL_ALIGNMENT_LEFT,-1,16,ink)
			c.draw_string(f,Vector2(x+40,y+15),q[2],HORIZONTAL_ALIGNMENT_LEFT,-1,14,sky_)
	c.draw_string(f,o+Vector2(-168,104),"Either trackpad can be a mouse, whenever you'd like one",HORIZONTAL_ALIGNMENT_CENTER,336,14,Color(.6,.57,.53))
	c.draw_string(f,o+Vector2(-168,124),"In the pilot's seat, in blue",HORIZONTAL_ALIGNMENT_CENTER,336,14,sky_)
