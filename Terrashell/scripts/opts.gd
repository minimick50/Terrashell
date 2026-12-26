class_name Opts
extends RefCounted
# settings that outlive a game
static var PATH="user://test_settings.json" if OS.has_environment("TS_TEST") else "user://settings.json"
var g
var v={music=.8,sfx=.8,shake=1.0,ui=1.0,quality=-1,mouse=1.0,flip=false,full=false,keep_n=5.0,keep_t=5.0,gov_t=6.0,gov_fix=1.0,bar=0,stick=1.0,pad_flip=false,rumble=true,prompts=true}
func load_():
	for b in ["Music","Sfx"]:
		if AudioServer.get_bus_index(b)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,b)
	if FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			for k in v:
				if d.has(k):
					v[k]=d[k]
	elif Pad.deck():
		# a seven-inch screen wants bigger words, and all of itself
		v.ui=1.2
		v.full=true
	apply()
func put(k,x):
	v[k]=x
	apply()
	var f=FileAccess.open(PATH,FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(v))
func apply():
	for q in [["Music","music"],["Sfx","sfx"]]:
		var i=AudioServer.get_bus_index(q[0])
		AudioServer.set_bus_volume_db(i,linear_to_db(max(.0001,v[q[1]]/.8)))
		AudioServer.set_bus_mute(i,v[q[1]]<.01)
	if g and g.is_inside_tree():
		var w=g.get_window()
		w.content_scale_factor=clampf(v.ui,.8,1.6)
		if v.full and w.mode!=Window.MODE_FULLSCREEN and DisplayServer.get_name()!="headless":
			w.mode=Window.MODE_FULLSCREEN

