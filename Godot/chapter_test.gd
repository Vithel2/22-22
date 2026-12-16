extends SceneTree

func _initialize():
	run.call_deferred()

func click_text(node,caption):
	for child in node.get_children():
		if child is Button and child.text==caption:
			child.pressed.emit()
			return true
	return false

func run():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var c = g.chapter
	g.set_physics_process(false)
	for choice in [0,1]:
		g.story_mode = true
		c.reset(true)
		g.render_page("play")
		g.set_phone(true)
		g.phone_screen("sms")
		assert(click_text(g.phone_area,"Я помню"))
		c.tick(2.3)
		assert(c.stage==c.Part.DARK and not g.room_light.visible)
		g.player.position = Vector3(.9,.01,1.45)
		g.camera.position.y = 1.4
		await physics_frame
		g.interact()
		assert(c.stage==c.Part.SEARCH)
		g.player.position = Vector3(-1.825,.01,.5)
		g.crouch(true,.5)
		await physics_frame
		assert(not g.player.test_move(g.player.global_transform,Vector3(0,0,-1)))
		g.player.position = Vector3(0,.01,-3)
		g.crouch(false,.5)
		g.camera.position.y = 1.64
		await physics_frame
		g.ray.force_raycast_update()
		assert(g.ray.get_collider()==c.board)
		var m = InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_RIGHT
		m.pressed = true
		g._input(m)
		c.tick(.82)
		assert(c.stage==c.Part.LETTER)
		g.set_phone(true)
		g.phone_screen("sms")
		assert(click_text(g.phone_area,"Постучи, как обычно"))
		g.player.position = Vector3(0,.01,3.55)
		g.player.rotation.y = PI
		c.tick(.05)
		assert(c.stage==c.Part.CHOICE)
		await physics_frame
		if choice==0:
			g.interact()
		else:
			g.set_phone(true)
			g.phone_screen("sms")
			assert(click_text(g.phone_area,"Я буду ждать"))
		await create_timer(.9).timeout
		assert(g.page=="ending" and c.ending==choice)
		print("ENDING ",choice," OK")
		g.render_page("title")
		assert(not g.story_mode and c.stage==c.Part.OFF and c.board.collision_layer==0)
	g.ambient.stop()
	g.sound.score.stop()
	g.sound.reset()
	await create_timer(.55).timeout
	print("STORY PASS")
	quit()
