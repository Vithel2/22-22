extends SceneTree
func _initialize():
	check.call_deferred()
func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.show_page("level")
	await create_timer(.6).timeout
	assert(g.page=="level" and not g.switching)
	g.start(1.0)
	await create_timer(.8).timeout
	assert(g.page=="play" and not g.switching)
	g.set_physics_process(false)
	g.player.position = Vector3(-1.825,.01,.48)
	await physics_frame
	assert(g.player.test_move(g.player.global_transform,Vector3(0,0,-1)))
	for i in 45:
		var before = g.eye
		g.crouch(true,1.0/120)
		assert(before>=g.eye and before-g.eye<.025)
		assert(g.eye < g.shape.height)
	assert(absf(g.eye-1.01)<.001)
	await physics_frame
	assert(not g.player.test_move(g.player.global_transform,Vector3(0,0,-1)))
	g.player.position.z = 0
	await physics_frame
	g.crouch(false,0.45)
	assert(g.low)
	g.player.position = Vector3(1.825,.01,1.5)
	g.crouch(false,0.45)
	await physics_frame
	g.interact()
	assert(g.opened)
	var e = InputEventMouseMotion.new()
	e.screen_relative = Vector2(100,0)
	g._input(e)
	assert(abs(rad_to_deg(g.player.rotation.y)+6.5)<0.01)
	var mouse = InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	g._input(mouse)
	assert(not g.sight.held)
	mouse.button_index = MOUSE_BUTTON_RIGHT
	for hz in [30,60,144,240]:
		mouse.pressed = true
		g._input(mouse)
		for frame in hz:
			g.sight.update(g.camera,1.0/hz,100,1.85,.7,0)
			assert(g.camera.fov>=62.0 and g.camera.fov<=100.01)
		assert(absf(g.camera.fov-65.58)<.45)
		mouse.pressed = false
		g._input(mouse)
		for frame in hz:
			g.sight.update(g.camera,1.0/hz,100,1.85,.7,0)
		assert(absf(g.camera.fov-100)<.001 and g.camera.rotation.y==0)
	for n in 60:
		mouse.pressed = n%2==0
		g._input(mouse)
		g.sight.update(g.camera,.018,100,1.85,0,0)
		assert(g.camera.fov>=62 and g.camera.fov<=100.1)
		assert(g.camera.h_offset==0 and g.camera.v_offset==0)
	g.set_phone(true)
	mouse.pressed = true
	g._input(mouse)
	assert(not g.sight.held)

	g.phone_screen("mic")
	assert(not g.mic.enabled)
	g.mic.live.stream = g.tone.stream
	g.mic.enable(true)
	g.mic.record()
	await create_timer(.27).timeout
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
	await create_timer(.8).timeout
	assert(g.page=="options")
	g.show_page("title")
	await create_timer(.6).timeout
	g.ambient.stop()
	g.sound.score.stop()
	g.sound.reset()
	assert(not g.mic.enabled)
	await create_timer(.6).timeout
	print("PASS")
	quit()
