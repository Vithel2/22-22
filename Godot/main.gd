extends Node3D

var player := CharacterBody3D.new()
var hitbox := CollisionShape3D.new()
var shape := CapsuleShape3D.new()
var camera := Camera3D.new()
var torch := SpotLight3D.new()
var ray := RayCast3D.new()
var door: StaticBody3D
var switch: StaticBody3D
var room_light: OmniLight3D
var opened := false
var low := false
var phase := 0.0
var eye := 1.64
var charge := 100.0
var elapsed := 0.0
var drain := 1.0
var page := "title"
var previous := "title"
var ui := CanvasLayer.new()
var menu := Control.new()
var hud := Control.new()
var phone := Panel.new()
var clock: Label
var battery: Label
var prompt: Label
var fps: Label
var opts := [100,65,0,100,0,1,0,100,0,0,34,100,1,0,0]
var caps := [0,30,60,90,120,144,165,240]
var tick := 0.0
var mic = preload("res://microphone.gd").new()
var phone_view := ""
var phone_area := Control.new()
var status: Label
var guide: Label
var meter: ProgressBar
var readout: Label
var record_btn: Button
var play_btn: Button
var mic_btn: Button
var mic_dot: Label
var tab := 0
var toggle_crouch := false
var signal_cooldown := 0.0
var tone := AudioStreamPlayer.new()
var title_font := FontVariation.new()
var font := FontVariation.new()
var default_font = preload("res://Manrope.ttf")
var night := ColorRect.new()
const ICE = Color("f5eae1")
const SOFT = Color("b0abb0")
const RED = Color("ff5247")
const MINIMUM = [75,5,0,50,0,0,0,25,0,0,10,0,0,0,0]
const MAXIMUM = [120,200,1,100,7,1,1,175,1,1,70,100,1,1,1]

func mount(parent, child):
	parent.add_child(child)
	return child

func box(x,y,z,w,h,d,color,solid=true,glow=false):
	var body = StaticBody3D.new() if solid else Node3D.new()
	mount(self,body)
	body.position = Vector3(x,y,z)
	var size = Vector3(w,h,d)
	var mesh = mount(body,MeshInstance3D.new())
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	if glow:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if solid:
		var col = mount(body,CollisionShape3D.new())
		col.shape = BoxShape3D.new()
		col.shape.size = size
	return body

func light(x,z,color):
	var bulb = mount(self,OmniLight3D.new())
	bulb.position = Vector3(x,2.85,z)
	bulb.light_color = Color(color)
	bulb.omni_range = 6.8
	bulb.light_energy = 2.2
	return bulb

func school():
	var world = mount(self,WorldEnvironment.new())
	var env = Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a8bed1")
	env.ambient_light_energy = 0.46
	box(0,-0.1,0,10,0.2,10,"414f59")
	box(0,3.3,0,10,0.2,10,"636f76")
	for side in [-5,5]:
		box(side,1.6,0,0.12,3.2,10,"66737c")
		box(0,1.6,side,10,3.2,0.12,"63717a")
		box(side*.984,1.1,0,0.02,0.06,10,"c9603c",false)
		box(0,1.1,side*.984,10,0.06,0.02,"c9603c",false)
	for i in range(-4,5):
		box(i,0.001,0,0.012,0.002,10,"758491",false)
		box(0,0.001,i,10,0.002,0.012,"758491",false)
	# One divider with a low opening and a sliding panel.
	for x in [-3.65,0,3.65]:
		box(x,1.6,0,2.7,3.2,0.18,"43515c")
	box(-1.825,2.25,0,0.95,1.9,0.18,"8d452b")
	box(1.825,2.75,0,0.95,0.9,0.18,"43515c")
	door = box(1.825,1.15,0,0.95,2.3,0.12,"994738")
	switch = box(0.9,1.4,0.14,0.22,0.29,0.14,"ffe4b7",true,true)
	for z in [-2.5,2.5]:
		box(0,3.15,z,3,0.04,0.25,"fef6e9",false,true)
		var l = light(0,z,"ffcaa1" if z<0 else "bfe3ff")
		if z<0: room_light = l
	for x in [-1.825,1.825]:
		var marker = mount(self,Label3D.new())
		marker.position = Vector3(x,2.65 if x>0 else 1.74,0.108)
		marker.text = "E" if x>0 else "CTRL"
		marker.font_size = 58
		marker.outline_size = 0
		marker.font = font
		marker.double_sided = false

func _ready():
	Input.use_accumulated_input = false
	font.base_font = default_font
	font.variation_opentype = { 0x77676874: 580 }
	title_font.base_font = preload("res://Oswald.ttf")
	title_font.variation_opentype = { 0x77676874: 610 }
	mount(self,mic)
	mount(self,tone)
	var stream = AudioStreamWAV.new()
	stream.mix_rate = 22050
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	var bytes = PackedByteArray()
	bytes.resize(22050)
	for i in 11025:
		var t = i/22050.0
		bytes.encode_s16(i*2,int(5200*sin(420*t+sin(t*80))*exp(-10*t)))
	stream.data = bytes
	tone.stream = stream
	school()
	mount(self,player)
	mount(player,hitbox)
	shape.radius = 0.34
	shape.height = 1.8
	hitbox.shape = shape
	hitbox.position.y = 0.9
	mount(player,camera)
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.near = 0.04
	mount(camera,torch)
	torch.visible = false
	torch.spot_range = 12
	torch.spot_angle = 28
	torch.light_energy = 5
	mount(camera,ray)
	ray.add_exception(player)
	ray.target_position = Vector3(0,0,-2.4)
	var cfg = ConfigFile.new()
	if cfg.load("user://input02.cfg")==OK:
		for i in opts.size():
			opts[i] = clampi(int(cfg.get_value("options",str(i),opts[i])),MINIMUM[i],MAXIMUM[i])
	build_ui()
	apply()
	show_page("title")

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		mic.enable(false)
		if page=="play": show_page("pause")

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			if phone.visible: set_phone(false)
			elif page=="play": show_page("pause")
			elif page=="pause": show_page("play")
			elif page=="options": show_page(previous)
			elif page=="level": show_page("title")
			get_viewport().set_input_as_handled()
			return
		if page!="play": return
		match e.physical_keycode:
			KEY_TAB:
				set_phone(not phone.visible)
				get_viewport().set_input_as_handled()
			KEY_F: flashlight()
			KEY_E:
				if not phone.visible: interact()
			KEY_CTRL:
				if opts[9]: toggle_crouch = not toggle_crouch
			KEY_M: show_page("options",2)
	if page=="play" and not phone.visible and e is InputEventMouseMotion:
		var delta = e.screen_relative * deg_to_rad(opts[1]*0.001)
		player.rotate_y(-delta.x)
		camera.rotation.x = clampf(camera.rotation.x-delta.y*(opts[7]*0.01)*(-1 if opts[8] else 1),-1.54,1.54)

func flashlight():
	if phone.visible and phone_view=="home" and is_instance_valid(status): status.text = "Фонарь выключен" if torch.visible else "Фонарь включён"
	if charge>0: torch.visible = not torch.visible

func interact():
	ray.force_raycast_update()
	var obj = ray.get_collider()
	if obj == switch: room_light.visible = not room_light.visible
	if obj == door:
		if opened and abs(player.position.x-1.825)<0.85 and abs(player.position.z)<0.45: return
		opened = not opened
		door.position.x = 0.84 if opened else 1.825

func key(code):
	return float(Input.is_physical_key_pressed(code))

func crouch(want):
	if want == low: return
	if not want and player.test_move(player.global_transform,Vector3.UP*0.68): return
	low = want
	shape.height = 1.12 if low else 1.8
	hitbox.position.y = shape.height/2

func _physics_process(dt):
	if page != "play": return
	crouch(toggle_crouch if opts[9] else Input.is_key_pressed(KEY_CTRL))
	var dir = Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)).normalized()
	if phone.visible: dir = Vector3.ZERO
	var speed = 1.6 if low else (5.7 if Input.is_key_pressed(KEY_SHIFT) else 3.55)
	var target = player.basis * dir * speed
	var accel = 35 if opts[13] else (105 if dir!=Vector3.ZERO else 170)
	var v = Vector3(player.velocity.x,0,player.velocity.z).move_toward(target,accel*dt)
	player.velocity = Vector3(v.x,player.velocity.y-18*dt,v.z)
	player.move_and_slide()
	var pace = player.get_real_velocity().length()
	phase += pace*dt*3.6
	eye = lerpf(eye,1.01 if low else 1.64,1-exp(-24*dt))
	camera.position.y = minf(eye,shape.height-0.07)+sin(phase)*0.0018*pace*opts[2]
	elapsed += dt
	charge = maxf(0,charge-dt*drain*(0.06*float(phone.visible)+0.14*float(torch.visible)))
	if charge<=0:
		if phone.visible: set_phone(false)
		torch.hide()
	var obj = ray.get_collider()
	prompt.text = "" if phone.visible else ("E    Дверь" if obj==door else ("E    Свет" if obj==switch else ""))
	signal_cooldown = maxf(0,signal_cooldown-dt)
	if mic.enabled and mic.hold>0 and signal_cooldown<=0 and not mic.playback.playing and not mic.recording:
		signal_cooldown = 2.5
		tone.play()

func _process(dt):
	if page=="play":
		mic_dot.text = "●   СЛИШНО" if mic.hold>0 else ("●   Микрофон" if mic.enabled else "M    Микрофон выкл.")
		mic_dot.modulate = RED if mic.hold>0 else ICE
		guide.visible = bool(opts[12]) and not phone.visible
		tick -= dt
		if tick<=0:
			tick = 0.2
			fps.text = "%d FPS" % Engine.get_frames_per_second()
			var minutes = 1310+floori(elapsed/60)
			clock.text = "%02d:%02d" % [floori(minutes/60.0)%24,minutes%60]
			battery.text = "%d %%" % ceili(charge)
	if is_instance_valid(meter) and meter.is_inside_tree():
		meter.value = clampf(mic.peak+80,0,80)
		readout.text = "Выключен" if not mic.enabled else ("Нет сигнала" if mic.peak < -79 else ("Слышно   " if mic.hold>0 else "Тихо   ") + str(roundi(mic.peak))+" дБ")
		mic_btn.text = "Отключить микрофон" if mic.enabled else "Включить микрофон"
		if is_instance_valid(record_btn) and record_btn.is_inside_tree():
			record_btn.disabled = not mic.enabled
			record_btn.text = ("Стоп     %02d / 30 с" % int(mic.duration)) if mic.recording else "Записать до 30 с"
			play_btn.disabled = not mic.clip or mic.recording
			play_btn.text = "Остановить" if mic.playback.playing else "Прослушать"

func label(parent,text,x,y,size,color=Color.WHITE):
	var l = mount(parent,Label.new())
	l.position = Vector2(x,y)
	l.text = text
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	return l

func rect(parent,x,y,w,h,color):
	var r = mount(parent,ColorRect.new())
	r.position = Vector2(x,y)
	r.size = Vector2(w,h)
	r.color = color
	return r

func skin(color,r=0):
	var st = StyleBoxFlat.new()
	st.bg_color = color
	st.set_corner_radius_all(r)
	return st

func btn(parent,title,x,y,w,h,fn,mode=0):
	var b = mount(parent,Button.new())
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.text = title
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if mode==0 else HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",23 if mode==0 else 16)
	b.add_theme_color_override("font_color",ICE)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_focus_color",Color.WHITE)
	for state in ["normal","hover","focus","pressed","disabled"]:
		var c = [Color.TRANSPARENT,Color("23252c"),Color("b93531"),Color("ffffff1c")][mode]
		if state=="disabled": c = Color("181923")
		elif state=="pressed": c = Color("922c26")
		elif state=="hover": c = Color("ffffff10") if mode==0 else Color("98423f")
		elif state=="focus": c = Color.TRANSPARENT
		var st = skin(c,0 if not mode else 9)
		if not mode:
			st.content_margin_left = 22
			st.border_width_left = 3
			st.border_color = RED if state in ["focus","hover"] else Color.TRANSPARENT
		elif state=="focus":
			st.set_border_width_all(1)
			st.border_color = Color("ffafa280")
		b.add_theme_stylebox_override(state,st)
	b.mouse_entered.connect(b.grab_focus)
	if fn.is_valid(): b.pressed.connect(fn)
	return b

func clear(node):
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func build_ui():
	mount(self,ui)
	mount(ui,hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center = mount(hud,Control.new())
	center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rect(center,-2,-2,4,4,ICE)
	prompt = label(center,"",-44,28,17)
	var bottom = mount(hud,Control.new())
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	label(bottom,"100  HP",38,-75,15)
	rect(bottom,38,-44,132,3,ICE)
	guide = label(bottom,"TAB   Телефон      /      F   Фонарь      /      ESC   Настройки",210,-63,16,ICE)
	fps = label(hud,"",0,0,15,ICE)
	fps.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fps.position = Vector2(hud.size.x-114,26)
	mic_dot = label(hud,"",38,26,15,ICE)
	mount(hud,phone)
	phone.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	phone.size = Vector2(296,576)
	phone.position = Vector2(hud.size.x-354,hud.size.y/2-288)
	var style = skin(Color("101522"),36)
	style.set_border_width_all(6)
	style.border_color = Color("06070c")
	style.shadow_color = Color("00000080")
	style.shadow_size = 19
	phone.add_theme_stylebox_override("panel",style)
	var wallpaper = GradientTexture2D.new()
	wallpaper.gradient = Gradient.new()
	wallpaper.gradient.colors = PackedColorArray([Color("27264c"),Color("4b4794"),Color("d06d68"),Color("332841"),Color("151624")])
	wallpaper.gradient.offsets = PackedFloat32Array([0,0.4,0.57,0.75,1])
	wallpaper.fill_from = Vector2(0.28,0.0)
	wallpaper.fill_to = Vector2(0.72,1.0)
	var bg = mount(phone,Panel.new())
	bg.position = Vector2(7,7)
	bg.size = Vector2(282,562)
	bg.add_theme_stylebox_override("panel",skin(Color("101522"),29))
	bg.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	var wall = mount(bg,TextureRect.new())
	wall.texture = wallpaper
	wall.size = bg.size
	label(phone,"Сеть  •  —",26,19,12)
	battery = label(phone,"100 %",217,19,12)
	rect(phone,130,19,36,6,Color("0b0b14"))
	clock = label(phone,"21:50",0,55,58)
	clock.size.x = 296
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mount(phone,phone_area)
	btn(phone,"Свернуть     Tab",60,508,176,39,set_phone.bind(false),3)
	rect(phone,113,555,70,3,ICE)
	phone.hide()
	mount(ui,night)
	night.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night.material = ShaderMaterial.new()
	night.material.shader = preload("res://sky.gdshader")
	var baked = mount(self,SubViewport.new())
	baked.size = Vector2i(1280,720)
	baked.transparent_bg = true
	baked.disable_3d = true
	baked.render_target_update_mode = SubViewport.UPDATE_ONCE
	mount(baked,preload("res://skyline.gd").new())
	var forest = mount(night,TextureRect.new())
	forest.texture = baked.get_texture()
	forest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	forest.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	forest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fade = mount(night,TextureRect.new())
	var fade_texture = GradientTexture2D.new()
	fade_texture.gradient = Gradient.new()
	fade_texture.gradient.colors = PackedColorArray([Color("07080c"),Color("07080c"),Color("07080c00")])
	fade_texture.gradient.offsets = PackedFloat32Array([0,0.305,0.54])
	fade.texture = fade_texture
	fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mount(ui,menu)
	menu.set_anchors_preset(Control.PRESET_CENTER)
	menu.size = Vector2(1280,720)
	menu.position = (get_viewport().get_visible_rect().size-menu.size)/2

func set_phone(on):
	if on and charge<=0: return
	phone.visible = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		phone_screen("home")
		phone.pivot_offset = Vector2(148,560)
		phone.scale = Vector2(0.9,0.9)
		create_tween().tween_property(phone,"scale",Vector2.ONE,.15).set_trans(Tween.TRANS_QUAD)
	else:
		mic.stop_record()
		mic.playback.stop()
		clear(phone_area)

func phone_screen(screen):
	mic.stop_record()
	mic.playback.stop()
	clear(phone_area)
	phone_view = screen
	var p = phone_area
	if screen=="home":
		label(p,"Пятница, 22 декабря",65,131,15)
		btn(p,"Сообщения     •     Папа",22,192,252,54,phone_screen.bind("sms"),1)
		btn(p,"Диктофон",22,277,120,61,phone_screen.bind("mic"),2)
		btn(p,"Заметки",154,277,120,61,phone_screen.bind("notes"),1)
		btn(p,"Фонарик",22,350,120,61,flashlight,1)
		btn(p,"Настройки",154,350,120,61,show_page.bind("options",2),1)
		status = label(p,"",25,437,14)
		status.text = "Фонарь включён" if torch.visible else "Фонарь выключен"
	else:
		var card = mount(p,Panel.new())
		card.position = Vector2(17,147)
		card.size = Vector2(262,302)
		card.add_theme_stylebox_override("panel",skin(Color("111421f7"),18))
		if screen=="mic":
			label(p,"Диктофон",36,158,20)
			mic_controls(p,34,200,228,true)
		else:
			label(p,"Папа" if screen=="sms" else "Заметки",36,168,22)
			var body = "Я в магазине. Скоро буду.\n\nЕсли услышишь звонок,\nне открывай дверь.\n\n21:48" if screen=="sms" else "Проверить шум\n\nВключи микрофон\nв диктофоне. Если\nслишком громко,\nуслышишь отклик."
			label(p,body,36,221,16)
		btn(p,"На главный экран",32,456,232,40,phone_screen.bind("home"),1)

func mic_controls(parent,x,y,w,small):
	mic_btn = btn(parent,"Включить микрофон",x,y,w,38,func(): mic.enable(not mic.enabled),2)
	readout = label(parent,"Выключен",x,y+43,15)
	meter = mount(parent,ProgressBar.new())
	meter.position = Vector2(x,y+71)
	meter.size = Vector2(w,8)
	meter.max_value = 80
	meter.add_theme_font_size_override("font_size",1)
	meter.show_percentage = false
	meter.add_theme_stylebox_override("background",skin(Color("3a3940"),4))
	meter.add_theme_stylebox_override("fill",skin(RED,4))
	if small:
		record_btn = btn(parent,"Запись",x,y+95,w,38,mic.record,1)
		play_btn = btn(parent,"Прослушать",x,y+140,w,38,func():
			if mic.playback.playing: mic.playback.stop()
			elif mic.clip: mic.playback.play()
		,1)
		label(parent,"В памяти до выхода из игры",x,y+193,13,SOFT)

func apply():
	camera.fov = opts[0]
	get_viewport().scaling_3d_scale = opts[3]/100.0
	Engine.max_fps = caps[opts[4]]
	fps.visible = bool(opts[5])
	mic.threshold = -opts[10]
	tone.volume_db = linear_to_db(opts[11]/100.0)
	mic.playback.volume_db = tone.volume_db
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if opts[6] else DisplayServer.VSYNC_DISABLED)
	var fullscreen = DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	if fullscreen != bool(opts[14]):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if opts[14] else DisplayServer.WINDOW_MODE_WINDOWED)

func save_opts():
	var cfg = ConfigFile.new()
	for i in opts.size(): cfg.set_value("options",str(i),opts[i])
	cfg.save("user://input02.cfg")

func option_text(i):
	var v = opts[i]
	match i:
		0: return str(v)+"°"
		1: return "%.3f°" % (v*.001)
		3,7,11: return str(v)+" %"
		4: return str(caps[v]) if v else "Без лимита"
		9: return "Переключать" if v else "Удерживать"
		10: return "−%d дБ" % v
		13: return "Плавный" if v else "Быстрый"
		_: return "Вкл" if v else "Выкл"

func row(i,name_text,y):
	label(menu,name_text,416,y+5,18)
	if MAXIMUM[i]==1:
		var b = btn(menu,option_text(i),960,y,188,37,Callable(),1)
		b.pressed.connect(func():
			opts[i] = 1-opts[i]
			b.text = option_text(i)
			apply()
			save_opts()
		)
	else:
		var val = label(menu,option_text(i),1012,y+5,17,ICE)
		var slider = mount(menu,HSlider.new())
		slider.position = Vector2(665,y+4)
		slider.size = Vector2(317,30)
		slider.min_value = MINIMUM[i]
		slider.max_value = MAXIMUM[i]
		slider.value = opts[i]
		slider.add_theme_stylebox_override("grabber_area",skin(RED,3))
		slider.add_theme_stylebox_override("grabber_area_highlight",skin(RED,3))
		slider.value_changed.connect(func(v):
			opts[i] = roundi(v)
			val.text = option_text(i)
			apply()
			save_opts()
		)

func options(which):
	tab = which
	clear(menu)
	rect(menu,0,0,1280,720,Color("0c0c10f8"))
	label(menu,"НАСТРОЙКИ",84,51,47).add_theme_font_override("font",title_font)
	rect(menu,86,143,1070,1,Color("454145"))
	var names = ["Управление","Изображение","Микрофон и звук"]
	for i in names.size():
		btn(menu,names[i],85,186+i*62,265,50,options.bind(i),2 if tab==i else 1)
	btn(menu,"Назад     Esc",85,592,265,48,show_page.bind(previous),1)
	if tab==0:
		row(1,"Чувствительность",183)
		row(7,"Вертикальная ось",242)
		row(8,"Инверсия Y",301)
		row(0,"Горизонтальный FOV",360)
		row(13,"Разгон и торможение",419)
		row(9,"Приседание",478)
		row(2,"Покачивание камеры",537)
		label(menu,"Чувствительность указана в градусах на единицу смещения мыши.",416,616,15,SOFT)
	elif tab==1:
		row(14,"Полный экран",183)
		row(3,"Масштаб рендера",247)
		row(4,"Лимит FPS",311)
		row(6,"VSync",375)
		row(5,"Показать FPS",439)
		row(12,"Подсказки",503)
		label(menu,"Для меньшей задержки оставь VSync выключенным.",416,610,16,SOFT)
	else:
		var device = mount(menu,OptionButton.new())
		device.position = Vector2(416,184)
		device.size = Vector2(732,42)
		device.add_theme_font_override("font",font)
		for d in AudioServer.get_input_device_list():
			device.add_item("Системный микрофон" if d=="Default" else d)
			if d==AudioServer.input_device: device.select(device.item_count-1)
		device.item_selected.connect(func(index):
			var was = mic.enabled
			mic.enable(false)
			AudioServer.input_device = AudioServer.get_input_device_list()[index]
			if was: mic.enable(true)
		)
		mic_controls(menu,416,251,732,false)
		row(10,"Порог шума",363)
		row(11,"Громкость",426)
		label(menu,"При превышении порога игра подаст сигнал. Для записи открой\nтелефон по Tab и выбери «Диктофон». Звук остаётся на устройстве.\n\nМикрофон выключается при потере фокуса и выходе в главное меню.",416,512,16,SOFT)

func start(rate):
	drain = rate
	camera.rotation = Vector3.ZERO
	show_page("play")

func show_page(next,which=0):
	if phone.visible: set_phone(false)
	if next=="options": previous = "pause" if page=="play" else page
	page = next
	hud.visible = page=="play"
	menu.visible = not hud.visible
	night.visible = menu.visible
	camera.current = hud.visible
	get_viewport().disable_3d = not hud.visible
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if hud.visible else Input.MOUSE_MODE_VISIBLE
	clear(menu)
	if hud.visible: return
	if page=="options":
		options(which)
		return
	if page=="title":
		mic.enable(false)
		player.position = Vector3(0,0.01,3.65)
		player.rotation = Vector3.ZERO
		player.velocity = Vector3.ZERO
		camera.rotation = Vector3.ZERO
		camera.position.y = 1.64
		eye = 1.64
		toggle_crouch = false
		crouch(false)
		elapsed = 0
		charge = 100
		torch.hide()
		room_light.show()
		opened = false
		door.position.x = 1.825
	label(menu,"V I T H E L     /     0 2",96,64,14,SOFT)
	rect(menu,96,104,38,2,RED)
	var heading = "22:22" if page=="title" else ("ПАУЗА" if page=="pause" else "СЛОЖНОСТЬ")
	var title = label(menu,heading,86,97,145 if page=="title" else 76,ICE)
	title.add_theme_font_override("font",title_font)
	if page=="level":
		btn(menu,"Лёгкая",86,295,300,51,start.bind(0.7)).grab_focus()
		btn(menu,"Обычная",86,350,300,51,start.bind(1.0))
		btn(menu,"Сложная",86,405,300,51,start.bind(1.3))
		label(menu,"Кошмар   /   закрыто",108,473,17,SOFT)
		btn(menu,"Назад",86,535,300,51,show_page.bind("title"))
	else:
		var paused = page=="pause"
		btn(menu,"Продолжить" if paused else "Играть",86,334,300,51,show_page.bind("play" if paused else "level")).grab_focus()
		btn(menu,"Настройки",86,392,300,51,show_page.bind("options"))
		btn(menu,"Микрофон",86,450,300,51,show_page.bind("options",2))
		btn(menu,"Главное меню" if paused else "Выход",86,508,300,51,show_page.bind("title") if paused else get_tree().quit)
	label(menu,"TAB     Телефон         /         M     Микрофон",96,644,15,SOFT)
	label(menu,"0.2    /    ТЕСТ",1086,645,14,SOFT)
