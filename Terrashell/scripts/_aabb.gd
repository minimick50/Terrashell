extends SceneTree
func _init():
	for n in OS.get_cmdline_user_args():
		var m=load("res://meshes/%s.res"%n)
		if m: print(n," ",m.get_aabb())
	quit()
