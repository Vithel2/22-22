extends SceneTree
func _initialize():
	check.call_deferred()

func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	assert(g.title_cam.current)
	g.render_page("play")
	assert(g.camera.current)
	g.set_physics_process(false)
	# Approach each terminal and hit it through the same interaction ray as E.
	g.player.position = Vector3(7,-3.39,-1.55)
	g.camera.rotation.x = -.2
	await physics_frame
	g.ray.force_raycast_update()
	assert(g.ray.get_collider()==g.campus.backup)
	g.interact()
	assert(g.campus.powered)
	g.player.position = Vector3(23.5,3.41,-5.86)
	g.camera.rotation.x = -.33
	await physics_frame
	g.ray.force_raycast_update()
	assert(g.ray.get_collider()==g.campus.laptop)
	g.interact()
	await create_timer(.7).timeout
	assert(g.page=="cctv" and g.cctv.seen)
	for i in 6:
		g.cctv.select(i)
		assert(g.cctv.display.visible)
		g.cctv.toggle(i)
		assert(not g.cctv.display.visible)
		g.cctv.toggle(i)
	var before = g.cctv.battery
	g.cctv._process(1.0)
	assert(before-g.cctv.battery>.3)
	g.render_page("play")
	g.stride.sprint=true
	for i in 300:
		g.stride.walk(.016,Vector3.FORWARD*5.7)
		g.stride.view(.016)
		g.sound._process(.016)
	assert(g.sound.surge and g.sound.tension>.5)
	assert(g.campus.outage>0 and g.sound.scare_time>0)
	print("BPM ",roundi(g.stride.panel.bpm),"  event ",g.sound.scare_time)
	g.sound.step(g.stride.foot,4)
	assert("wood" in g.stride.foot.stream.resource_path)
	g.player.position = Vector3(6,.01,2.5)
	g.sound.step(g.stride.foot,3)
	assert("tile" in g.stride.foot.stream.resource_path)
	g.set_phone(true)
	var msg = g.messenger
	g.handset.launch("max")
	for j in 3:
		msg.open(j)
		msg.send(1)
		msg.cancel()
		assert(msg.replies[j]==null)
		msg.send(0)
		msg._process(4)
		assert(msg.replies[j]==null and msg.comfort>0)
	g.handset.photos.append(GradientTexture2D.new())
	msg.send(2)
	g.campus.powered=false
	g.chapter.stage=3
	g.elapsed=3
	msg._process(8)
	assert(not msg.online and not msg.evidence)
	g.elapsed=9
	msg._process(8)
	assert(msg.evidence)
	g.render_page("title")
	g.sound.score.stop()
	g.ambient.stop()
	await create_timer(.6).timeout
	print("CAMPUS PASS")
	quit()
