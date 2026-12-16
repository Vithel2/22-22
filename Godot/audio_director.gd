extends Node
var g
var pulse = AudioStreamPlayer.new()
var score = AudioStreamPlayer.new()
var tension := 0.0
var surge := false
var previous := 0.0
var wave := 0.0
var knock = AudioStreamPlayer3D.new()
var music_gain := 0.0
var room := AudioEffectReverb.new()
var scare_time := 0.0
var samples := [[],[]]
var last := -1

func setup(game):
	g = game
	for node in [score,pulse,knock]: add_child(node)
	score.stream = preload("res://audio/Darkest.ogg")
	score.volume_db = -80
	score.play()
	pulse.stream = preload("res://audio/heart.wav")
	pulse.max_polyphony = 2
	knock.unit_size = 3.5
	knock.max_distance = 14
	var bus = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,"Hall")
	AudioServer.add_bus_effect(bus,room)
	room.wet = .11
	room.room_size = .61
	knock.bus = "Hall"
	g.stride.foot.bus = "Hall"
	knock.stream = preload("res://audio/wooden_02.ogg")
	for i in 5:
		samples[0].append(load("res://audio/tile%d.ogg"%i))
		samples[1].append(load("res://audio/wood%d.ogg"%i))

func step(player,pace):
	var pos = g.player.position
	var wood = pos.y>2.9 or (pos.x>18 and pos.z<0)
	last = (last+randi_range(1,4))%5
	room.wet = .24 if pos.x>18 and pos.z<0 and pos.y<1 else (.14 if pos.z>0 else .075)
	player.stream = samples[int(wood)][last]
	player.pitch_scale = randf_range(.95,1.04)+pace*.016
	player.volume_db = linear_to_db(g.opts[11]*.01*g.opts[23]*.01*clampf(.12+pace*.079,.16,.64)*(.64 if wood else 1.0))
	player.play()

func reset():
	tension = 0
	surge = false
	g.campus.lighting(0)
	wave = 0
	scare_time = 0
	previous = 0
	pulse.stop()
	knock.stop()

func _process(dt):
	var playing = g.page=="play"
	var master = g.opts[11]*.01
	var cycle = fmod(g.elapsed,47.0)
	var bed = 1.0-smoothstep(18.0,25.0,cycle)+smoothstep(36.0,46.0,cycle)
	var goal = (.26*bed+.22*tension) if playing else .32
	if g.page=="cctv": goal = .09
	elif not playing and g.page!="film": goal=0
	elif playing: goal*=1.46
	if playing and g.chapter.stage==3 and g.chapter.age<5: goal = 0
	music_gain = move_toward(music_gain,goal,dt*.33)
	score.volume_db = linear_to_db(master*g.opts[22]*.01*music_gain)
	pulse.stream_paused = not playing
	knock.stream_paused = not playing
	if not playing: return
	var bpm = g.stride.panel.bpm
	var dark = g.story_mode and g.chapter.stage>=3
	var target = clampf((bpm-83)/49.0 + (.15 if dark and not g.torch.visible else 0.0),0,1)
	if g.messenger.comfort>0: target *= .65
	tension = lerpf(tension,target,1-exp(-2*dt))
	var beat = g.stride.panel.phase
	if previous<.075 and beat>=.075 or (beat<previous and beat>=.075):
		pulse.pitch_scale = clampf(bpm/81.0,.94,1.42)
		pulse.volume_db = linear_to_db(master*g.opts[21]*.01*(.038+.54*tension))
		pulse.play()
		wave = 1
	previous = beat
	wave = maxf(0,wave-dt*4)
	if bpm>111 and not surge:
		surge = true
		scare_time = 3.6
		knock.global_position = g.player.global_position+g.player.basis*Vector3(1.9,1.42,2.35)
		knock.volume_db = linear_to_db(master*.42)
		knock.play()
	elif bpm<91: surge = false
	scare_time = maxf(0,scare_time-dt)
	g.vignette.material.set_shader_parameter("panic",smoothstep(.38,1,tension)*(.37+.39*wave))
	var outage = 1 if dark and not g.campus.powered else 0
	if scare_time>0:
		outage = 2 if scare_time>1.6 else 1
	g.campus.lighting(outage)
	if scare_time>0:
		g.torch.light_energy = 2.0+sin(scare_time*5)*.55
	else: g.torch.light_energy = 2.35 if g.story_mode else 5.0
