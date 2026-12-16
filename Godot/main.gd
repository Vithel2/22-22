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
var panel: VBoxContainer
var opts := [100,10,1,100,0,1,0]
var caps := [0,30,60,90,120,144]
var tick := 0.0
const ICE = Color("a4e0e8")
const SOFT = Color("869ca8")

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
	env.ambient_light_color = Color("607e99")
	env.ambient_light_energy = 0.32
	env.fog_enabled = true
	env.fog_light_color = Color("122535")
	env.fog_density = 0.035
	box(3,-0.1,-12,10,0.2,30,"56636a")
	box(3,3.3,-12,10,0.2,30,"889193")
	for z in [3,-27]:
		box(3,1.6,z,10,3.2,0.16,"57666d")
	for x in [-2,8]:
		box(x,1.6,-12,0.16,3.2,30,"91a4a5")
	for z in [-7,-17]:
		box(5,1.6,z,6,3.2,0.15,"617078")
	for z in [-2,-12,-22]:
		for side in [-1,1]:
			var mid = z+side*2.8
			box(2,1.6,mid,0.16,3.2,4.4,"95a4a2")
			box(1.91,0.57,mid,0.04,1.14,4.4,"285456",false)
			box(1.88,1.15,mid,0.05,0.05,4.4,"ccad78",false)
			box(1.9,1.16,z+side*0.64,0.24,2.32,0.08,"342e2c",false)
		box(2,2.75,z,0.16,0.9,1.2,"768f90")
		var lamp = light(5,z,"ffc28a")
		if z == -2: room_light = lamp
		for k in [-2.5,2.5]:
			box(0,3.15,z+k,0.32,0.05,1.5,"cde9ef",false,true)
			light(0,z+k,"aadcf3")
			box(-1.9,1.85,z+k,0.06,1.85,3.4,"102b43",false,true)
			for j in [-1.7,0,1.7]:
				box(-1.84,1.85,z+k+j,0.06,1.94,0.07,"617584",false)
			box(-1.8,0.91,z+k,0.28,0.08,3.6,"b1baba",false)
	for x in [-1.5,1.5]:
		box(x,0.003,-12,0.045,0.005,29.8,"baab82",false)
	for z in range(-26,3,2):
		box(0,0.002,z,3.8,0.003,0.013,"344048",false)
	door = box(2,1.15,-2,0.11,2.3,1.19,"754734")
	switch = box(1.85,1.34,-3,0.12,0.21,0.14,"ffbe69",true,true)
	box(0,2.25,-18.8,4,1.9,1,"475359")
	for n in range(12):
		box(-1.83+n*0.33,1.36,-18.28,0.16,0.1,0.02,"ffc179",false,true)

func _ready():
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
	if cfg.load("user://options.cfg") == OK:
		for i in opts.size():
			opts[i] = clampi(int(cfg.get_value("controls",str(i),opts[i])),[80,1,0,50,0,0,0][i],[115,30,1,100,5,1,1][i])
	build_ui()
	apply()
	show_page("title")

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			if page == "play": show_page("pause")
			elif page == "pause": show_page("play")
			elif page == "options": show_page(previous)
			elif page == "level": show_page("title")
			return
		if page != "play": return
		match e.physical_keycode:
			KEY_TAB: phone.visible = not phone.visible and charge > 0
			KEY_F: torch.visible = not torch.visible and charge > 0
			KEY_E: interact()
	if page == "play" and e is InputEventMouseMotion:
		player.rotate_y(-e.relative.x*opts[1]*0.00018)
		camera.rotation.x = clampf(camera.rotation.x-e.relative.y*opts[1]*0.00018,-1.48,1.48)

func interact():
	ray.force_raycast_update()
	var obj = ray.get_collider()
	if obj == switch: room_light.visible = not room_light.visible
	if obj == door:
		if opened and abs(player.position.x-2)<0.45 and abs(player.position.z+2)<1: return
		opened = not opened
		door.position.z = -0.76 if opened else -2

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
	crouch(Input.is_key_pressed(KEY_CTRL))
	var dir = Vector3(key(KEY_D)-key(KEY_A),0,key(KEY_S)-key(KEY_W)).normalized()
	var speed = 1.45 if low else (5.45 if Input.is_key_pressed(KEY_SHIFT) else 3.15)
	var target = player.basis * dir * speed
	var v = Vector3(player.velocity.x,0,player.velocity.z).move_toward(target,22*dt)
	player.velocity = Vector3(v.x,player.velocity.y-18*dt,v.z)
	player.move_and_slide()
	var pace = player.get_real_velocity().length()
	phase += pace*dt*3.6
	eye = lerpf(eye,1.01 if low else 1.64,1-exp(-18*dt))
	camera.position.y = minf(eye,shape.height-0.07)+sin(phase)*0.0018*pace*opts[2]
	elapsed += dt
	charge = maxf(0,charge-dt*drain*(0.06*float(phone.visible)+0.14*float(torch.visible)))
	if charge<=0:
		phone.hide()
		torch.hide()
	var obj = ray.get_collider()
	prompt.text = "" if phone.visible else ("E    Дверь" if obj==door else ("E    Свет" if obj==switch else ""))
	tick -= dt
	if tick<=0:
		tick = 0.25
		fps.text = "%d FPS" % Engine.get_frames_per_second()
		var minutes = 1310+floori(elapsed/60)
		clock.text = "%02d:%02d" % [floori(minutes/60.0)%24,minutes%60]
		battery.text = "%d %%" % ceili(charge)

func _process(_dt):
	if page == "title" or page == "level" or (page=="options" and previous=="title"):
		camera.rotation.y = -0.18+0.06*sin(Time.get_ticks_msec()*0.00035)

func label(parent,text,x,y,size,color=Color.WHITE):
	var l = mount(parent,Label.new())
	l.position = Vector2(x,y)
	l.text = text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	return l

func rect(parent,x,y,w,h,color):
	var r = mount(parent,ColorRect.new())
	r.position = Vector2(x,y)
	r.size = Vector2(w,h)
	r.color = color
	return r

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
	label(bottom,"100  HP",42,-82,16)
	rect(bottom,42,-52,150,4,ICE)
	fps = label(hud,"",0,0,16,ICE)
	fps.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fps.position = Vector2(hud.size.x-114,28)
	mount(center,phone)
	phone.position = Vector2(-124,-226)
	phone.size = Vector2(248,452)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("0b1c26")
	style.set_corner_radius_all(29)
	style.set_border_width_all(5)
	style.border_color = Color("070d12")
	phone.add_theme_stylebox_override("panel",style)
	label(phone,"СЕТЬ  /  —",26,31,13,SOFT)
	battery = label(phone,"100 %",166,31,14,ICE)
	clock = label(phone,"21:50",40,112,54)
	label(phone,"F     Фонарик",33,370,18,ICE)
	rect(phone,88,423,72,3,SOFT)
	mount(ui,menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade = rect(menu,0,0,0,0,Color("000d1840"))
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var strip = rect(menu,0,0,506,720,Color("04101be9"))
	strip.anchor_bottom = 1
	strip.offset_bottom = 0
	rect(menu,68,65,36,3,ICE)
	label(menu,"V I T H E L      /      0 1",120,54,15,ICE)
	label(menu,"Ш К О Л А     •     З И М А",68,643,13,SOFT)
	panel = mount(menu,VBoxContainer.new())
	panel.position = Vector2(64,92)
	panel.custom_minimum_size.x = 383
	panel.add_theme_constant_override("separation",7)

func button(text,fn):
	var b = mount(panel,Button.new())
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 46
	b.add_theme_font_size_override("font_size",19)
	b.add_theme_color_override("font_hover_color",ICE)
	for state in ["normal","hover","pressed","focus"]:
		var style = StyleBoxFlat.new()
		style.content_margin_left = 15
		style.bg_color = Color("29465696") if state in ["hover","pressed"] else Color.TRANSPARENT
		if state != "normal":
			style.border_width_left = 3
			style.border_color = ICE
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(fn)
	return b

func apply():
	camera.fov = opts[0]
	get_viewport().scaling_3d_scale = opts[3]/100.0
	Engine.max_fps = caps[opts[4]]
	fps.visible = bool(opts[5])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if opts[6] else DisplayServer.VSYNC_DISABLED)

func option(i):
	var values = [str(opts[0])+"°","%.1f"%(opts[1]*0.1),["Выкл","Вкл"][opts[2]],str(opts[3])+"%",str(caps[opts[4]]) if opts[4] else "Без лимита",["Выкл","Вкл"][opts[5]],["Выкл","Вкл"][opts[6]]]
	return ["Угол обзора","Чувствительность","Покачивание","Рендер","Лимит FPS","Счётчик FPS","VSync"][i]+"      "+values[i]

func change(i):
	opts[i] += [5,1,1,10,1,1,1][i]
	if opts[i]>[115,30,1,100,5,1,1][i]: opts[i] = [80,1,0,50,0,0,0][i]
	panel.get_child(i+1).text = option(i)
	apply()
	var cfg = ConfigFile.new()
	for j in opts.size(): cfg.set_value("controls",str(j),opts[j])
	cfg.save("user://options.cfg")

func start(rate):
	drain = rate
	camera.rotation = Vector3.ZERO
	show_page("play")

func show_page(next):
	if next=="options": previous=page
	page = next
	hud.visible = page=="play"
	menu.visible = not hud.visible
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if hud.visible else Input.MOUSE_MODE_VISIBLE
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
	if hud.visible: return
	if page=="title":
		player.position = Vector3(-0.45,0.01,1.5)
		player.rotation = Vector3.ZERO
		player.velocity = Vector3.ZERO
		camera.rotation = Vector3.ZERO
		camera.position.y = 1.64
		eye = 1.64
		crouch(false)
		elapsed = 0
		charge = 100
		phone.hide()
		torch.hide()
		room_light.show()
		opened = false
		door.position.z = -2
		label(panel,"22:22",0,0,112)
		label(panel,"ПОСЛЕ ЗВОНКА",0,0,16,SOFT).custom_minimum_size.y = 85
		button("Играть",show_page.bind("level"))
		button("Настройки",show_page.bind("options"))
		button("Выход",get_tree().quit)
	elif page=="level":
		label(panel,"Сложность",0,0,48).custom_minimum_size.y=110
		button("Лёгкая",start.bind(0.7))
		button("Обычная",start.bind(1.0))
		button("Сложная",start.bind(1.3))
		label(panel,"   Кошмар     /     закрыто",0,0,18,SOFT)
		button("Назад",show_page.bind("title"))
	elif page=="pause":
		label(panel,"Пауза",0,0,56)
		button("Продолжить",show_page.bind("play"))
		button("Настройки",show_page.bind("options"))
		button("Главное меню",show_page.bind("title"))
	elif page=="options":
		label(panel,"Настройки",0,0,42)
		for i in opts.size(): button(option(i),change.bind(i))
		button("Назад",show_page.bind(previous))
	for child in panel.get_children():
		if child is Button:
			child.grab_focus()
			break
