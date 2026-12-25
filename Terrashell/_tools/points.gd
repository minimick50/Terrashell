extends SceneTree
# godot --headless --path . --script _tools/points.gd -- OLD NEW [OLD NEW ...] : how much is in each of two files, for quality.sh. a model: points and triangles. a picture: how wide and how tall
func holds(p):
	if p.ends_with(".webp") or p.ends_with(".png"):
		var i=Image.load_from_file(p)
		return [i.get_width(),i.get_height()] if i!=null else [0,0]
	var m=ResourceLoader.load(p,"",ResourceLoader.CACHE_MODE_IGNORE)
	if not m is ArrayMesh: return [0,0]
	var v=0
	var t=0
	for s in m.get_surface_count():
		var a=m.surface_get_arrays(s)
		v+=a[Mesh.ARRAY_VERTEX].size()
		t+=(a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX]!=null else a[Mesh.ARRAY_VERTEX].size())/3
	return [v,t]
func _init():
	var A=OS.get_cmdline_user_args()
	for i in range(0,A.size()-1,2):
		var o=holds(A[i])
		var n=holds(A[i+1])
		print("HOLDS ",A[i+1]," ",o[0]," ",o[1]," ",n[0]," ",n[1])
	quit()
