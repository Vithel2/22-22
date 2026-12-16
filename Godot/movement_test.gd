extends SceneTree

func _initialize():
	check.call_deferred()

func check():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.render_page("play")
	g.set_physics_process(false)
	var s = g.stride
	for hz in [30,60,120,240]:
		s.reset()
		var dt = 1.0/hz
		g.sight.held = true
		var count = 0
		var frames = 0
		for frame in hz*7:
			var last = s.lid
			s.view(dt)
			if last==0 and s.lid>0: count+=1
			if s.lid>0: frames+=1
		assert(count>=1 and count<=3)
		assert(frames*dt<=.54)
		g.opts[19]=0
		s.reset_blink()
		for frame in hz*7:
			s.view(dt)
			assert(s.lid==0)
		g.opts[19]=1
		g.sight.held = false
		for frame in hz*9:
			var speed = s.run_speed(Vector3.FORWARD,true)
			s.walk(dt,Vector3.FORWARD*speed)
		assert(s.tired and s.stamina<20)
		for frame in hz*7: s.walk(dt,Vector3.ZERO)
		assert(not s.tired and s.stamina==100)
		print(hz," Hz OK")
	g.set_phone(true)
	for name in ["tools","school","map","tasks","notes","timer","mic","sms","settings","camera","gallery","calendar","calc"]:
		g.phone_screen(name)
		await process_frame
	for key in "12+5=": g.handset.calculate(key)
	print("result=",g.handset.expression)
	assert(g.handset.expression=="17")
	g.handset.toggle_lock()
	assert(g.handset.locked)
	g.handset.toggle_lock()
	g.set_phone(false)
	g.render_page("pause")
	g.ambient.stop()
	g.sound.score.stop()
	g.sound.reset()
	await create_timer(.7).timeout
	print("MOTION AND PHONE PASS")
	quit()
