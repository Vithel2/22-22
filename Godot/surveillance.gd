extends Node
const NAMES = ["Коридор 1","Коридор 2","Лестница","Спортзал","Столовая","Подвал"]
const POS = [Vector3(5.4,2.95,3.7),Vector3(28.6,6.3,3.5),Vector3(15,6.35,6),Vector3(28.4,3,-.6),Vector3(11.5,3,-.7),Vector3(15,-.53,4.6)]
const AIM = [Vector3(17,1,2.2),Vector3(17,4,2),Vector3(9,1,6),Vector3(22,1,-6),Vector3(15,1,-6),Vector3(7,-2,-2)]
var g
var feed = SubViewport.new()
var lens = Camera3D.new()
var active = [true,false,false,false,false,false]
var current := 0
var battery := 100.0
var wait := 0.0
var clock := 0.0
var info
var display
var status
var shadow
var seen := false
var in_frame := false

func setup(game):
	g = game
	feed.size = Vector2i(720,405)
	feed.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(feed)
	feed.world_3d = g.get_world_3d()
	feed.add_child(lens)
	lens.current = true
	lens.fov = 73
	for pt in POS:
		g.box(pt.x,pt.y+.08,pt.z,.27,.17,.25,"1a1e22",false)
	shadow = g.mount(g,Node3D.new())
	for i in 4:
		var piece = g.mount(shadow,MeshInstance3D.new())
		piece.mesh = CapsuleMesh.new()
		piece.mesh.radius = [.13,.23,.078,.078][i]
		piece.mesh.height = [.32,.79,.81,.81][i]
		piece.position = Vector3([0,0,-.12,.12][i],[1.66,1.14,.4,.4][i],0)
		piece.material_override = StandardMaterial3D.new()
		piece.material_override.albedo_color = Color("030408")
		piece.layers = 2
	g.camera.set_cull_mask_value(2,false)
	reset()

func reset():
	active = [true,false,false,false,false,false]
	battery = 100
	current = 0
	clock = 0
	seen = false
	in_frame = false
	shadow.hide()
	g.campus.powered = false
	g.campus.led.get_child(0).material_override.albedo_color = Color("f6953e")

func use(obj):
	if obj==g.campus.backup:
		g.campus.powered = true
		battery = 100
		g.campus.led.get_child(0).material_override.albedo_color = Color("63edaa")
		g.click.play()
		return true
	if obj==g.campus.laptop:
		g.show_page("cctv")
		return true
	return false

func select(i):
	current = i
	active[i] = true
	wait = 0
	screen()

func toggle(i):
	active[i] = not active[i]
	screen()

func screen():
	var m = g.menu
	g.clear(m)
	g.rect(m,0,0,1280,720,Color("081115"))
	var teal = Color("8fdfc5")
	g.label(m,"ПОСТ 02    /    ВИДЕОНАБЛЮДЕНИЕ",60,41,23,teal)
	info = g.label(m,"",837,48,16,teal)
	g.rect(m,60,103,820,462,Color.BLACK)
	display = g.mount(m,TextureRect.new())
	display.texture = feed.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.position = Vector2(60,103)
	display.size = Vector2(820,462)
	display.modulate = Color("a7e4cf")
	for i in range(0,462,5):
		g.rect(m,60,103+i,820,1,Color("00000033"))
	g.label(m,"CAM 0%d   /   "%(current+1)+NAMES[current],80,120,17,teal)
	status = g.label(m,"",103,324,20,teal)
	for i in 6:
		g.btn(m,"0%d    "%(i+1)+NAMES[i],912,104+i*76,219,58,select.bind(i),2 if i==current else 1)
		g.btn(m,"Вкл" if active[i] else "Выкл",1139,104+i*76,77,58,toggle.bind(i),1)
	g.label(m,"ВЫБОР КАНАЛА     /     ПИТАНИЕ СПРАВА",60,604,15,g.SOFT)
	g.btn(m,"Закрыть    Esc",965,594,250,52,g.show_page.bind("play"),1)
	wait = 0
	refresh()

func refresh():
	var on = g.campus.powered and battery>0
	display.visible = on and active[current]
	info.text = "РЕЗЕРВ   %d %%      /      АКТИВНО   %d из 6" % [ceili(battery) if g.campus.powered else 0,active.count(true)]
	status.text = "" if display.visible else ("Канал отключён" if on else "Нет питания. Включи резерв в подвале.")
	if not display.visible: return
	lens.keep_aspect = Camera3D.KEEP_HEIGHT
	lens.fov = 73
	lens.near = .05
	lens.position = POS[current]
	lens.look_at(AIM[current])
	shadow.position = Vector3(10,0,2.35)
	shadow.visible = current==0 and fmod(clock,12)<4.5
	if shadow.visible: seen = true
	feed.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(dt):
	if g.page!="cctv" and g.page!="play": return
	if g.campus.powered:
		battery = maxf(0,battery-dt*(.035+.051*active.count(true)))
	if g.page!="cctv": return
	clock += dt
	wait -= dt
	if wait<=0:
		wait = .36 if fmod(clock,9)>.0 and fmod(clock,9)<.45 else .1
		refresh()

func preview(dt):
	wait -= dt
	if wait>0: return
	wait=.125
	shadow.position = Vector3(23.5,3.4,-6.37)
	var pos = g.player.global_position
	var offset = shadow.position + Vector3.UP - g.camera.global_position
	var aim = -g.camera.global_basis.z
	in_frame = seen and pos.y>3 and pos.z<0 and pos.x>18 and aim.dot(offset.normalized())>.91 and offset.length()>1.25
	shadow.visible = in_frame
	lens.keep_aspect = Camera3D.KEEP_WIDTH
	lens.fov = g.camera.fov
	lens.global_transform = g.camera.global_transform
	lens.near = g.camera.near
	feed.render_target_update_mode = SubViewport.UPDATE_ONCE
