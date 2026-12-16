extends Node
# The story shares the small movement room. All events use game time, so pause
# freezes both the clock and the time between the bell and the power failure.
enum Part { OFF, INTRO, BELL, DARK, SEARCH, LETTER, RETURN, CHOICE, DONE }
var stage := Part.OFF
var game
var board
var writing
var entrance
var goal
var thought
var voice := AudioStreamPlayer.new()
var look := 0.0
var age := 0.0
var ending := -1
var power = []
var fixtures = []
var normal_markers = []
var env
var objects = []
var details = []
var light
const BELL = preload("res://audio/bell_01.ogg")
const KNOCK = preload("res://audio/wooden_02.ogg")
const MSG = preload("res://audio/bell_03.ogg")
const TIMES = [0,0,3,3,6,10,19,22,22]

func plaque(where,text,size,back=false):
	var sign = Label3D.new()
	game.add_child(sign)
	sign.font = game.font
	sign.text = text
	sign.position = where
	sign.font_size = size
	sign.outline_size = 0
	sign.double_sided = false
	sign.modulate = Color("e6e3ce")
	if back: sign.rotation.y = PI
	objects.append(sign)
	return sign

func setup(owner_game):
	game = owner_game
	add_child(voice)
	goal = game.label(game.hud,"",38,62,17,Color("f6d9b6"))
	thought = game.label(game.hud,"",0,0,23)
	thought.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	thought.position = Vector2(game.hud.size.x*.5-450,game.hud.size.y-165)
	thought.size = Vector2(900,82)
	thought.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for item in [goal,thought]:
		item.add_theme_color_override("font_outline_color",Color("07080aed"))
		item.add_theme_constant_override("outline_size",6)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board = game.box(0,1.66,-4.78,3.7,1.85,.1,"103937")
	entrance = game.box(0,1.25,4.79,1.65,2.5,.14,"482624")
	objects.append_array([board,entrance])
	objects.append(game.box(0,.71,-4.64,3.88,.08,.3,"ae9159",false))
	objects.append(game.box(-.56,1.18,4.66,.26,.06,.11,"c0a576",false))
	objects.append(game.box(0,2.76,4.78,1.03,.33,.12,"12463a",false))
	plaque(Vector3(0,2.76,4.69),"ВЫХОД",44,true)
	plaque(Vector3(0,2.28,-4.7),"22 ДЕКАБРЯ    /    ДЕЖУРСТВО",35)
	writing = plaque(Vector3(0,1.58,-4.68),"",85)
	writing.font = preload("res://Caveat.ttf")
	plaque(Vector3(1.825,2.64,.11),"КЛАСС   2 Б",28)
	plaque(Vector3(-1.825,1.64,.11),"СЛУЖЕБНЫЙ ЛАЗ",23)
	light = game.light(0,4.35,"ff4b31")
	light.omni_range = 3.5
	light.light_energy = .75
	objects.append(light)
	reset(false)

func reset(on):
	voice.stop()
	stage = Part.INTRO if on else Part.OFF
	age = 0
	look = 0
	ending = -1
	for item in objects: item.visible = on
	for obj in [board,entrance]:
		obj.collision_layer = 1 if on else 0
		obj.collision_mask = 1 if on else 0
	for obj in normal_markers: obj.visible = not on
	goal.visible = on
	thought.visible = on
	goal.text = ""
	thought.text = ""
	writing.text = "Дежурный — Тимофей"
	for f in fixtures: f.show()
	for l in power: l.show()
	env.ambient_light_energy = .15 if on else .245
	if on:
		game.torch.light_energy = 2.35
		narrate("Папа уехал в Давлеканово за продуктами.\nЯ обещал дождаться его на посту.")
		goal.text = "Tab    Прочитай сообщение от папы"
	else: game.torch.light_energy = 5.0

func narrate(s):
	thought.text = s
	thought.modulate.a = 0
	thought.create_tween().tween_property(thought,"modulate:a",1.0,.45)

func sound(stream):
	voice.stream = stream
	voice.volume_db = linear_to_db(game.opts[11]*.008)
	voice.play()

func advance(next):
	stage = next
	age = 0
	match stage:
		Part.BELL:
			goal.text = ""
			narrate("Звонок? В десять вечера?")
			sound(BELL)
		Part.DARK:
			for lamp in power: lamp.hide()
			for fixture in fixtures: fixture.hide()
			env.ambient_light_energy = .095
			goal.text = "F    Фонарик     /     E    Проверь жёлтый выключатель"
			narrate("Свет погас. Папа всегда держал здесь фонарик.")
		Part.SEARCH:
			goal.text = "Ctrl    Через низкий лаз слева проберись к доске"
			narrate("За стеной скрипит мел. Но я же запер класс…")
		Part.LETTER:
			writing.text = "Тимофей, не отвечай.\nОн стучит изнутри."
			goal.text = "Tab    Папа снова написал"
			narrate("Это мой почерк.\nЯ стёр эти слова ещё вчера.")
			sound(MSG)
		Part.RETURN:
			goal.text = "Вернись через лаз к двери с надписью «ВЫХОД»"
			narrate("Кто-то повторил папин стук. Надо проверить камеры.\nМодуль от резерва физрук забрал в инвентарную.")
			sound(KNOCK)
		Part.CHOICE:
			goal.text = "E    Открыть дверь     /     Tab    Ответить на сообщение"
			narrate("Из-под двери тянет холодом.\nНа снегу за стеклом нет ни одного следа.")
			sound(MSG)

func tick(dt):
	if stage==Part.OFF or stage==Part.DONE: return
	age += dt
	if age>5.3: thought.modulate.a = maxf(0,thought.modulate.a-dt*2)
	if game.phone_open: return
	match stage:
		Part.INTRO:
			if age>1 and age-dt<=1: sound(MSG)
		Part.BELL:
			if age>=2.2: advance(Part.DARK)
		Part.SEARCH:
			if game.player.position.z<-.45:
				goal.text = "Подойди к доске и удерживай ПКМ на надписи"
			else: goal.text = "Ctrl    Через низкий лаз слева проберись к доске"
			if game.sight.held and game.ray.get_collider()==board:
				look += dt
				if look>=.78: advance(Part.LETTER)
			else: look = 0.0
		Part.RETURN:
			if game.shift.full and not game.shift.diary: return
			if game.player.position.z>2.5 and abs(game.player.position.x)<1.7:
				advance(Part.CHOICE)
			elif game.player.position.z>.2:
				goal.text = "Подойди к двери с красным светом у входа"

func use(obj):
	if stage==Part.OFF: return false
	if obj==game.switch:
		if stage==Part.BELL: return true
		if stage==Part.DARK: advance(Part.SEARCH)
		else:
			age = 0
			narrate("Выключатель не отвечает." if stage>Part.BELL else "Сначала проверю телефон.")
		return true
	if obj==game.door:
		if stage==Part.BELL: return true
		age = 0
		narrate("Заперто. Слева есть лаз.")
		return true
	if obj==entrance:
		if stage==Part.BELL: return true
		if stage==Part.CHOICE: finish(0)
		else:
			age = 0
			narrate("Я обещал папе не открывать.")
		return true
	return false

func sms(parent):
	game.label(parent,"Папа",35,161,21)
	var text = "Я в магазине.\nЗапри дверь. Помнишь\nнаш стук? Два раза,\nпауза и ещё один.\n\n22:00"
	if stage==Part.INTRO:
		game.btn(parent,"Я помню",32,390,232,43,reply.bind(Part.BELL),2)
	elif stage>=Part.LETTER and stage<Part.CHOICE:
		text = "Тим, я у школы.\nОткрой, руки заняты.\n\nОтправлено в 22:19"
		if stage==Part.LETTER:
			game.btn(parent,"Постучи, как обычно",32,390,232,43,reply.bind(Part.RETURN),2)
	elif stage==Part.CHOICE:
		text = "Тим, я ещё в магазине.\nТут кто-то пишет тебе\nс моего номера.\n\nНе открывай.\n22:22"
		game.btn(parent,"Я буду ждать",32,390,232,43,finish.bind(1),2)
	game.label(parent,text,35,205,16)

func reply(next):
	game.set_phone(false)
	advance(next)

func finish(index):
	if stage!=Part.CHOICE: return
	ending = index
	stage = Part.DONE
	voice.stop()
	game.mic.enable(false)
	if game.shift.full: game.shift.cut(4+index)
	else: game.show_page("ending")

func epilogue():
	var m = game.menu
	game.rect(m,0,0,1280,720,Color("03070ad9"))
	game.label(m,"Г Л А В А    I      /      2 2 : 2 2",94,102,16,Color("f09c89"))
	var title = ["На пороге","Третий стук"][ending]
	var body = [
		"Папа вошёл и поставил пакеты у двери.\nНа его ботинках не было снега.\n\nИз одного пакета зазвонил мой телефон.\nТот самый, что я держал в руке.",
		"Я не открыл. Через минуту во двор въехала папина машина.\nМы вышли вместе. На снегу осталось две цепочки следов.\n\nКогда мы проезжали мимо второго этажа, я увидел себя у окна.\nЯ поднял руку и постучал по стеклу. Два раза. Пауза."
	][ending]
	if game.messenger.proof and ending==1 and game.shift.diary:
		title="Две подписи"
		body="Я показал папе снимок из класса. Он сразу узнал мальчика.\n«Это я. Восьмой класс. В тот вечер меня тоже ждали».\n\nМы уехали до третьего стука. В журнале осталось две подписи.\nМоя и папина. Обе за сегодняшнее число."
	game.label(m,title,88,156,61).add_theme_font_override("font",game.title_font)
	game.label(m,body,95,290,23)
	if game.messenger.proof:
		game.label(m,"MAX   /   22:23     На присланном мне снимке у доски теперь стояли двое.",95,488,18,Color("c2d6e7"))
	game.btn(m,"В главное меню",77,550,380,58,game.show_page.bind("title")).grab_focus()
