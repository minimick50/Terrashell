class_name Solid
extends RefCounted
# where the walls are. a city is only a picture until somebody gets close to it, so the shape is made then, on another core, and kept while you're about
var g
var sp=RID()           # a space of its own: nothing else in the game is in it
var have={}            # mesh -> {b body, s shape, t when it was last asked for}
var shut=false          # the game is closing: start nothing new
var wait_={}           # mesh -> {id the task, s the shape it's filling}
func near(c):
	# somebody is coming down to this city. says whether its walls are known yet
	if shut or c==null or c.mi==null or c.mi.mesh==null or c.lod!=0: return false
	var m=c.mi.mesh
	var now_=Time.get_ticks_msec()*.001
	if have.has(m):
		have[m].t=now_
		return true
	if wait_.has(m):
		if not WorkerThreadPool.is_task_completed(wait_[m].id): return false
		WorkerThreadPool.wait_for_task_completion(wait_[m].id)
		if not sp.is_valid():
			sp=PhysicsServer3D.space_create()
			PhysicsServer3D.space_set_active(sp,true)
		var b=PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(b,PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_add_shape(b,wait_[m].s)
		have[m]={b=b,s=wait_[m].s,t=now_}
		wait_.erase(m)
		# two cities' worth is plenty to carry about
		while have.size()>2:
			var old=null
			for x in have: if old==null or have[x].t<have[old].t: old=x
			drop(old)
		return true
	if wait_.size()>0: return false
	var s=PhysicsServer3D.concave_polygon_shape_create()
	wait_[m]={s=s,id=WorkerThreadPool.add_task(func(): PhysicsServer3D.shape_set_data(s,{faces=m.get_faces(),backface_collision=true}))}
	return false
func drop(m):
	PhysicsServer3D.free_rid(have[m].b)
	PhysicsServer3D.free_rid(have[m].s)
	have.erase(m)
func clear():
	shut=true
	for m in wait_:
		# the other core may be waiting for the picture side to hand it the model, and that only happens when we let it. waiting for it outright, each waits for the other for ever
		while not WorkerThreadPool.is_task_completed(wait_[m].id):
			RenderingServer.force_sync()
			OS.delay_msec(1)
		WorkerThreadPool.wait_for_task_completion(wait_[m].id)
		PhysicsServer3D.free_rid(wait_[m].s)
	wait_={}
	for m in have.keys(): drop(m)
	if sp.is_valid(): PhysicsServer3D.free_rid(sp)
	sp=RID()
func hit(c,a,b)->Variant:
	# the first thing between two points: {position, normal}, or null
	if not have.has(c.mi.mesh): return null
	var body=have[c.mi.mesh].b
	for x in have: PhysicsServer3D.body_set_space(have[x].b,sp if have[x].b==body else RID())
	var T=c.mi.global_transform
	var I=T.affine_inverse()
	var q=PhysicsRayQueryParameters3D.create(I*a,I*b)
	q.hit_back_faces=true
	var r=PhysicsServer3D.space_get_direct_state(sp).intersect_ray(q)
	if r.is_empty(): return null
	return {position=T*r.position,normal=(T.basis*r.normal).normalized()}
func clear_from(c,at_,dir,d):
	# how far you can stand back from something before there's a wall in the way
	var h=hit(c,at_,at_+dir*(d+.2))
	return d if h==null else maxf(0.0,h.position.distance_to(at_)-.2)
func best(c,at_,yaw,pitch,d):
	# somewhere to look at it from: as near as possible to where you are already
	var b=[yaw,pitch]
	var bv=-1e9
	for y in [0.0,.35,-.35,.75,-.75,1.25,-1.25,1.9,-1.9,2.7]:
		for p in [pitch,.30,.55,.85,1.2]:
			var dir=Vector3(sin(yaw+y)*cos(p),sin(p),cos(yaw+y)*cos(p))
			var f=clear_from(c,at_,dir,d)/d
			var v=minf(f,1.0)*3.0-absf(y)*.35-absf(p-pitch)*.5
			if f>=.98: v+=1.0
			if v>bv:
				bv=v
				b=[yaw+y,p]
		if bv>3.6: break
	return b
