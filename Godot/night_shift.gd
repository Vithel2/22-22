extends Node
var g
var full := false
var sequence := 0
var found := false
var diary := false
var held
var points := 0
var scene := -1
var timer := 0.0
var banner
var caption
var overlay
var cue = AudioStreamPlayer.new()
var bounce = AudioStreamPlayer3D.new()
var spawns = []
var previous = {}
var force := 0.0
var charging := false
var delay := 0.0
var toast
var fuse
var keycard
const SHOTS = [
	[Vector3(7,1.58,2.1),Vector3(12,1.45,2.1),Vector3(27,1.7,2.6),"21:57     /     Последний автобус","Папа сказал, что вернётся через десять минут."],
	[Vector3(25,1.42,-2),Vector3(23,1.61,-4),Vector3(21,2.1,-8.5),"22:00     /     Спортзал","А потом в пустом зале кто-то бросил мяч."],
	[Vector3(22,4.7,-2),Vector3(23.4,4.58,-5.7),Vector3(23.5,4.5,-7.3),"22:19     /     Запись с поста","На записи я уже ушёл. Почему же я всё ещё здесь?"],
	[Vector3(38,5.4,-3),Vector3(38,5,-5),Vector3(38,4.2,-6),"22:21     /     Журнал дежурств","Вчерашняя запись моим почерком. «Жди машину. Стук он выучил»."],
	[Vector3(2,1.6,1),Vector3(.1,1.58,3.54),Vector3(0,1.4,4.7),"22:22     /     Третий стук","Замок щёлкнул. За дверью кто-то тихо повторил моё имя."],
	[Vector3(19,5.1,-1),Vector3(21,4.91,-3.3),Vector3(23.5,4.7,-7.4),"22:22     /     Третий стук","Я дождался фар. Из окна второго этажа мне помахали."]
]

func setup(game):
	g=game
	fuse=g.campus.fuse
	keycard=g.campus.keycard
	add_child(cue)
	add_child(bounce)
	bounce.stream=preload("res://audio/hit_01.ogg")
	bounce.max_distance=14
	for ball in g.campus.school_balls:
		spawns.append(ball.position)
		ball.continuous_cd=true
		ball.linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
		ball.linear_damp=0.0
		ball.contact_monitor=true
		ball.max_contacts_reported=4
		ball.body_entered.connect(impact.bind(ball))
		if ball!=g.campus.school_balls.back():
			for a in [Vector3.ZERO,Vector3(PI/2,0,0),Vector3(0,0,PI/2)]:
				var seam=g.mount(ball,MeshInstance3D.new())
				seam.mesh=TorusMesh.new()
				seam.mesh.inner_radius=.137
				seam.mesh.outer_radius=.143
				seam.rotation=a
				seam.material_override=StandardMaterial3D.new()
				seam.material_override.albedo_color=Color("302222")
	toast=g.label(g.hud,"",420,105,19,Color("ffd998"))
	toast.size.x=440
	toast.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_constant_override("outline_size",5)
	toast.add_theme_color_override("font_outline_color",Color.BLACK)
	overlay=g.mount(g.ui,Control.new())
	overlay.set_anchors_preset(Control.PRESET_CENTER)
	overlay.position=g.hud.size*.5-Vector2(640,360)
	g.rect(overlay,-900,-700,3080,786,Color.BLACK)
	g.rect(overlay,-900,616,3080,900,Color.BLACK)
	banner=g.label(overlay,"",66,34,17,Color("eabad0"))
	caption=g.label(overlay,"",30,642,22)
	caption.size.x=1220
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	g.label(overlay,"Пробел   Пропустить",1010,34,15,g.SOFT)
	overlay.hide()

func impact(_body,ball):
	if ball.linear_velocity.length()<1 or ball==held or g.page!="play": return
	bounce.position=ball.position
	bounce.pitch_scale=randf_range(.66,.84)
	bounce.volume_db=linear_to_db(.002*g.opts[11])
	bounce.play()

func reset():
	if held: release_ball(false)
	full=false
	diary=false
	sequence=0
	paint()
	found=false
	scene=-1
	points=0
	delay=0
	previous.clear()
	fuse.show()
	fuse.collision_layer=1
	for i in spawns.size():
		var b=g.campus.school_balls[i]
		b.position=spawns[i]
		b.linear_velocity=Vector3.ZERO
		b.angular_velocity=Vector3.ZERO
		b.sleeping=false
	overlay.hide()
	cue.stop()

func say(line):
	toast.text=line
	delay=4

func cut(i):
	if held: release_ball(false)
	if g.phone_open: g.set_phone(false)
	scene=i
	timer=0
	g.page="film"
	g.hud.hide()
	g.menu.hide()
	g.vignette.hide()
	g.title_cam.current=true
	overlay.show()
	banner.text=SHOTS[i][3]
	caption.text=SHOTS[i][4]
	if i==1:
		var b=g.campus.school_balls[0]
		b.position=Vector3(21.3,2.7,-7)
		b.linear_velocity=Vector3(.3,0,1.5)
	if i>=2:
		cue.stream=preload("res://audio/door_open.ogg")
		cue.volume_db=linear_to_db(g.opts[11]*.002)
		cue.play()
	film(0)

func film(dt):
	timer+=dt
	var shot=SHOTS[scene]
	g.title_cam.position=shot[0].lerp(shot[1],smoothstep(0,4.65,timer))
	g.title_cam.look_at(shot[2])
	overlay.modulate.a=smoothstep(0,.35,timer)*(1-smoothstep(4,4.55,timer))
	g.veil.color.a=1-overlay.modulate.a
	if timer>=4.6:
		if scene==0: cut(1)
		else: skip()

func skip():
	var old=scene
	scene=-1
	overlay.hide()
	g.veil.color.a=1
	g.render_page("ending" if old>=4 else "play")
	g.create_tween().tween_property(g.veil,"color:a",0,.45)

func paint():
	for i in 3:
		var lit = [1,0,2].find(i)<sequence
		g.campus.relays[i].get_child(0).material_override.albedo_color=Color("31b782" if lit else "c3462c")

func use(obj):
	if held:
		release_ball(false)
		return true
	if obj in g.campus.school_balls:
		held=obj
		held.freeze=true
		held.collision_layer=0
		held.collision_mask=0
		charging=false
		force=0
		return true
	if obj==fuse:
		found=true
		fuse.hide()
		fuse.collision_layer=0
		say("Взял модуль резервного питания")
		cue.stream=preload("res://audio/key_open_01.ogg")
		cue.volume_db=linear_to_db(g.opts[11]*.003)
		cue.play()
		if full and g.chapter.stage==6: cut(2)
		return true
	if obj in g.campus.relays:
		if not found:
			say("На табличке в инвентарной был порядок включения")
			return true
		if sequence==3: return true
		var n = g.campus.relays.find(obj)
		sequence=sequence+1 if n==[1,0,2][sequence] else 0
		paint()
		cue.stream=preload("res://audio/switch_01.ogg")
		cue.volume_db=linear_to_db(g.opts[11]*.003)
		cue.play()
		say(["Сброс. На табличке было II, I, III","Щелчок. Ещё два.","Последнее реле.","Резерв готов. Вернись к панели."][sequence])
		return true
	if obj==g.campus.backup and full and found and sequence<3:
		say("Включи три реле в дальнем зале подвала")
		return true
	if obj==g.campus.backup and full and not found:
		say("Нужен модуль из инвентарной за спортзалом")
		return true
	if obj==keycard:
		if full and (not g.cctv.seen or g.chapter.stage!=6):
			say("Сначала выясни, кто попал на запись")
		else:
			diary=true
			cut(3)
		return true
	return false

func release_ball(throw_it):
	var b=held
	if not b: return
	held=null
	var forward=-g.camera.global_basis.z
	b.collision_layer=1
	b.collision_mask=1
	b.freeze=false
	b.sleeping=false
	b.linear_velocity=forward*(4.7+force*5.7)+Vector3.UP*2.7 if throw_it else Vector3.DOWN
	if throw_it:
		for z in [-8.35,-.61]:
			var diff=Vector3(21.1,2.17,z)-b.position
			var horizontal=Vector3(diff.x,0,diff.z)
			if horizontal.length()>1.1 and horizontal.length()<6.7 and forward.dot(diff.normalized())>.958:
				var duration=minf(.94,.69+horizontal.length()*.057)
				b.linear_velocity=(diff+Vector3.UP*4.9*duration*(duration+1.0/120))/duration
				break
	b.angular_velocity=g.camera.global_basis.x*5
	charging=false
	force=0

func update(dt,obj):
	delay-=dt
	toast.visible=delay>0
	if held:
		var eye=g.camera.global_position
		var goal=g.camera.to_global(Vector3(.23,-.22,-.74))
		var query=PhysicsRayQueryParameters3D.create(eye,goal,1,[g.player.get_rid()])
		var hit=g.get_world_3d().direct_space_state.intersect_ray(query)
		if hit: goal=hit.position+(eye-goal).normalized()*.17
		held.global_position=goal
		if charging: force=minf(1,force+dt*1.35)
		g.prompt.text=("Бросок   %d %%"%roundi(force*100)) if charging else "ЛКМ   Бросок     E   Отпустить"
	elif obj in g.campus.school_balls: g.prompt.text="E   Взять мяч"
	elif obj==fuse: g.prompt.text="E   Взять модуль"
	elif obj in g.campus.relays: g.prompt.text="E   Реле %d"%(1+g.campus.relays.find(obj))
	elif obj==keycard: g.prompt.text="E   Читать журнал"
	for b in g.campus.school_balls:
		var p=b.position
		if b!=held and previous.get(b,p).y>2.17 and p.y<=2.17:
			for z in [-8.35,-.61]:
				if Vector2(p.x-21.1,p.z-z).length()<.226:
					points+=1
					say("Попадание!     Счёт  %d"%points)
		previous[b]=p
	if full and g.chapter.stage==6:
		var task="1 этаж   /   Возьми модуль на парте в инвентарной за спортзалом"
		if found: task="Подвал   /   В дальнем зале включи реле 2 → 1 → 3"
		if sequence==3: task="Подвал   /   Включи резерв у оранжевой панели"
		if g.campus.powered: task="2 этаж   /   Открой первую камеру на ноутбуке Еленки"
		if g.cctv.seen: task="2 этаж   /   Найди журнал в архиве за музыкальным классом"
		if diary: task="Вернись на первый этаж к выходу с красной лампой"
		g.chapter.goal.text=task
