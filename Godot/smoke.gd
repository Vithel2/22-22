extends SceneTree
func _initialize():
	check.call_deferred()
func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.show_page("level")
	g.start(1.0)
	g.set_physics_process(false)
	g.player.position = Vector3(-1.825,.01,.48)
	await physics_frame
	assert(g.player.test_move(g.player.global_transform,Vector3(0,0,-1)))
	g.crouch(true)
	await physics_frame
	assert(not g.player.test_move(g.player.global_transform,Vector3(0,0,-1)))
	g.player.position.z = 0
	await physics_frame
	g.crouch(false)
	assert(g.low)
	g.player.position = Vector3(1.825,.01,1.5)
	g.crouch(false)
	await physics_frame
	g.interact()
	assert(g.opened)
	var e = InputEventMouseMotion.new()
	e.screen_relative = Vector2(100,0)
	g._input(e)
	assert(abs(rad_to_deg(g.player.rotation.y)+6.5)<0.01)
	g.set_phone(true)
	g.phone_screen("mic")
	assert(not g.mic.enabled)
	g.mic.live.stream = g.tone.stream
	g.mic.enable(true)
	g.mic.record()
	await create_timer(.35).timeout
	print("peak=",g.mic.peak," hold=",g.mic.hold)
	assert(g.mic.hold>0)
	g.mic.stop_record()
	print("recorded bytes=",g.mic.clip.data.size())
	assert(g.mic.clip.data.size()>1000)
	g.mic.playback.play()
	await create_timer(.04).timeout
	assert(g.mic.playback.playing)
	g.set_phone(false)
	g.show_page("options",2)
	await process_frame
	g.show_page("title")
	assert(not g.mic.enabled)
	await create_timer(.6).timeout
	print("PASS")
	quit()
