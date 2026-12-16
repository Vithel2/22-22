extends SceneTree
var g
func _initialize(): run.call_deferred()
func aim(obj,where):
	g.player.position=where
	g.player.rotation.y=0
	g.camera.look_at(obj.position)
	await physics_frame
	g.ray.force_raycast_update()
	assert(g.ray.get_collider()==obj)
	g.interact()
func run():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.story_mode=true
	g.start(1)
	var s=g.shift
	var c=g.campus
	assert(g.page=="film")
	s.skip()
	g.player.position=Vector3(21.1,.01,-3.6)
	g.camera.rotation.x=.15
	assert(s.use(c.school_balls[0]))
	await create_timer(.2).timeout
	s.release_ball(true)
	await create_timer(1.5).timeout
	print("basket ",s.points," position ",c.school_balls[0].position)
	assert(s.points==1)
	g.chapter.advance(6)
	await aim(c.fuse,Vector3(39.8,.01,-.9))
	assert(s.found and g.page=="film")
	s.skip()
	for i in [1,0,2]:
		await aim(c.relays[i],Vector3(18+4*i,-3.39,.45))
	assert(s.sequence==3)
	await aim(c.backup,Vector3(7,-3.39,-1.4))
	assert(c.powered)
	await aim(c.laptop,Vector3(23.5,3.41,-5.75))
	await create_timer(.78).timeout
	assert(g.cctv.seen)
	g.render_page("play")
	await aim(c.keycard,Vector3(38,3.41,-4.75))
	assert(s.diary)
	s.skip()
	g.player.position=Vector3(0,.01,3.65)
	await create_timer(.1).timeout
	assert(g.chapter.stage==7)
	g.messenger.proof=true
	g.chapter.finish(1)
	assert(g.page=="film")
	s.skip()
	assert(g.page=="ending")
	g.render_page("title")
	g.sound.score.stop()
	g.ambient.stop()
	await create_timer(.5).timeout
	print("SHIFT PASS")
	quit()
