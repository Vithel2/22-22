extends Node
var stamina := 100.0
var tired := false
var recovery := 0.0
var sprint := false
var pace := 0.0
var phase := 0.0
var lean := 0.0
var push := 0.0
var last_forward := 0.0
var until_blink := 3.0
var blink_time := 0.0
var lid := 0.0
var foot := AudioStreamPlayer.new()
var bars = []
var values = []
var focus_bar
var focus_text
var mic_level
var stance_icon
var panel
var g

func setup(game,bottom,center):
	g = game
	add_child(foot)
	foot.stream = preload("res://floor.wav")
	panel = g.handset.panel(bottom,27,-111,244,87,"07101bcb",16)
	for i in 2:
		var y = 15+32*i
		var ink = Color("ff7774") if not i else Color("83e2ca")
		g.handset.icon(panel,"heart" if not i else "wind",15,y,21).modulate = ink
		g.handset.panel(panel,46,y+8,134,5,"ffffff29",2)
		bars.append(g.handset.panel(panel,46,y+8,134,5,ink,2))
		values.append(g.handset.text(panel,"100",187,y+1,43,14))
	mic_level = g.handset.panel(g.hud,38,49,1,3,"ffc78a",1)
	focus_bar = g.handset.panel(center,-47,19,94,3,"f9e2bf",1)
	focus_text = g.handset.text(center,"", -48,-43,96,13)
	focus_text.add_theme_color_override("font_outline_color",Color.BLACK)
	focus_text.add_theme_constant_override("outline_size",3)
	stance_icon = g.label(bottom,"",42,-142,14)
	stance_icon.add_theme_color_override("font_outline_color",Color.BLACK)
	stance_icon.add_theme_constant_override("outline_size",4)
	reset()

func reset():
	stamina = 100
	tired = false
	recovery = 0
	pace = 0
	phase = 0
	lean = 0
	push = 0
	last_forward = 0
	reset_blink()

func reset_blink():
	until_blink = randf_range(2.7,5.3)
	blink_time = 0
	lid = 0

func run_speed(dir,shift):
	sprint = shift and dir.z<0 and g.stance<.05 and not tired and not g.sight.held
	var base = 5.7 if sprint else (3.13 if dir.z>0 else 3.65)
	return lerpf(base,1.55,smoothstep(0.0,1.0,g.stance))*lerpf(1.0,.64,clampf(g.sight.strength,0,1))

func walk(dt,local_velocity):
	var distance = Vector2(local_velocity.x,local_velocity.z).length()
	if sprint and distance>3.9:
		stamina = maxf(0,stamina-dt*12.5)
		recovery = .9
		if stamina<=0: tired = true
	else:
		recovery = maxf(0,recovery-dt)
		if recovery<=0: stamina = minf(100,stamina+dt*(20 if distance<.3 else 13))
		if stamina>=27: tired = false
	pace = lerpf(pace,distance,1-exp(-dt*12))
	lean = lerpf(lean,local_velocity.x/5.7,1-exp(-dt*8))
	push = push*exp(-dt*9)+(local_velocity.z-last_forward)*.003
	last_forward = local_velocity.z
	var prev = phase
	phase += distance*dt*lerpf(2.05,1.73,clampf(distance/5.7,0,1))
	if int(prev/PI)!=int(phase/PI) and distance>.45 and g.player.is_on_floor():
		foot.pitch_scale = randf_range(.90,1.10)
		foot.volume_db = linear_to_db(g.opts[11]*.01*clampf(distance*.15,.13,.85))
		foot.play()

func view(dt):
	var camera = g.camera
	var sight = g.sight
	var weight = g.opts[18]*.01 if g.opts[2] else 0.0
	var amp = weight*clampf(pace/5.7,0,1)*(1-.63*sight.strength)
	var breath = sin(sight.time*1.74+.26*sin(sight.time*.43))*(1.0+(100-stamina)*.012)
	camera.rotation.z -= .013*lean*weight+.0035*sin(phase)*amp
	camera.h_offset += .017*sin(phase)*amp
	camera.v_offset += (.018*sin(2*phase-.55)+.003*sin(phase))*amp+weight*(push+.0023*breath)
	if not sight.held or not g.opts[19] or g.phone_open:
		if blink_time==0:
			if until_blink<2.7: reset_blink()
		else: blink_time = maxf(.07,blink_time)
	elif blink_time==0:
		until_blink -= dt
		if until_blink<=0: blink_time = .001
	if blink_time>0:
		blink_time += dt
		lid = smoothstep(0,.065,blink_time)*(1-smoothstep(.072,.175,blink_time))
		if blink_time>=.175: reset_blink()
	bars[1].size.x = 134*stamina*.01
	bars[1].modulate = Color("ff9550") if tired else Color.WHITE
	values[1].text = str(ceili(stamina))
	stance_icon.text = "Восстановление" if tired else ("В приседе" if g.low else ("Бег" if sprint and pace>3.9 else ""))
	focus_bar.visible = sight.strength>.03 and not g.phone_open
	focus_bar.size.x = 94*clampf(sight.strength,0,1)
	focus_bar.position.x = -focus_bar.size.x*.5
	focus_text.visible = focus_bar.visible
	focus_text.text = "%.2f×" % (1/sight.ratio)
	mic_level.visible = g.mic.enabled
	mic_level.size.x = clampf(g.mic.peak+80,0,80)*1.85
	panel.visible = bool(g.opts[20])
	stance_icon.visible = panel.visible
	if not panel.visible:
		focus_bar.hide()
		focus_text.hide()
