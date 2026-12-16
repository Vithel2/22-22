extends Node

var g
var p
var background
var brightness := 100
var shade
var locked := false
var cell
var status_time
var torch_icon
var clock_reading
var counter
var expression := "0"
var stored := 0.0
var op := ""
var fresh := true
var stopwatch := 0.0
var counting := false
var photos := []
var strange := []
var photo_index := 0
var taking := false
var notepad := ""
var deck := 1
var root_page := "home"

const APPS = {
	"max":["MAX","message-circle","505cff"],
	"sms":["Сообщения","message-circle","1394f3"],
	"mic":["Диктофон","mic","ec4750"],
	"notes":["Заметки","notebook-pen","f29c21"],
	"timer":["Часы","clock","39537c"],
	"calc":["Калькулятор","calculator","515867"],
	"tasks":["Дневник","list-checks","12867c"],
	"map":["Карта","map","3385bc"],
	"calendar":["Календарь","calendar-days","dd4154"],
	"light":["Фонарик","flashlight","536bbb"],
	"camera":["Камера","camera","353949"],
	"gallery":["Галерея","images","a851e3"],
	"settings":["Настройки","settings","6d7b97"],
}
const FOLDERS = {
	"tools":["Утилиты",["timer","calc","mic","light"]],
	"school":["Школа",["tasks","calendar","map","notes"]]
}

func panel(parent,x,y,w,h,color,radius):
	var node = g.mount(parent,Panel.new())
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel",g.skin(Color(color),radius))
	return node

func text(parent,caption,x,y,w,size,color=Color.WHITE):
	var l = g.label(parent,caption,x,y,size,color)
	l.size.x = w
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func icon(parent,id,x,y,side):
	var image = g.mount(parent,TextureRect.new())
	image.texture = load("res://glyphs/"+id+".svg")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.position = Vector2(x,y)
	image.size = Vector2(side,side)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image

func hit(parent,x,y,w,h,action):
	var b = g.mount(parent,Button.new())
	b.position = Vector2(x,y)
	b.size = Vector2(w,h)
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,g.skin(Color("ffffff23") if state=="hover" else (Color("00000040") if state=="pressed" else Color.TRANSPARENT),13))
	b.pressed.connect(action)
	return b

func setup(game):
	g = game
	p = g.phone_area
	var shell = g.phone
	var frame = g.skin(Color("08080a"),37)
	frame.set_border_width_all(2)
	frame.border_color = Color("676d78")
	frame.shadow_color = Color("000000a0")
	frame.shadow_size = 22
	shell.add_theme_stylebox_override("panel",frame)
	panel(shell,295,106,3,76,"434653",2)
	panel(shell,295,204,3,36,"737784",2)
	var clip = panel(shell,6,6,284,564,"000000",31)
	clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	background = g.mount(clip,TextureRect.new())
	background.texture = preload("res://spike.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.size = clip.size
	var tint = g.mount(clip,TextureRect.new())
	var gradient = GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("00010bdd"),Color("01020a82"),Color("02050c00"),Color("03040a0a"),Color("030413ad"),Color("000000d9")])
	gradient.gradient.offsets = PackedFloat32Array([0,.18,.37,.56,.74,1])
	gradient.fill_to = Vector2(0,1)
	tint.texture = gradient
	tint.size = clip.size
	panel(shell,141,13,14,14,"020306",7)
	panel(shell,146,17,5,5,"1a2232",3)
	status_time = text(shell,"22:00",22,14,43,12)
	icon(shell,"signal",194,16,13)
	panel(shell,248,18,20,11,"ffffff",3)
	panel(shell,268,21,2,5,"ffffff",1)
	panel(shell,249,19,18,9,"15191d",2)
	cell = panel(shell,250,20,16,7,"ffffff",1)
	g.battery = text(shell,"100%",210,15,38,11)
	g.clock = text(shell,"22:00",19,48,258,51)
	g.clock.add_theme_constant_override("shadow_offset_y",2)
	g.clock.add_theme_color_override("font_shadow_color",Color("000000c0"))
	g.mount(shell,p)
	icon(shell,"chevron-left",40,534,19)
	panel(shell,108,547,80,4,"ffffff",2)
	hit(shell,25,523,55,42,back)
	hit(shell,84,526,126,39,g.phone_screen.bind("home"))
	icon(shell,"x",236,535,17)
	hit(shell,217,523,52,42,g.set_phone.bind(false))
	shade = panel(shell,6,6,284,564,"000000",30)
	shade.modulate.a = 0
	hit(shell,290,196,15,49,toggle_lock)

func toggle_lock():
	locked = not locked
	g.phone_screen("home")

func back():
	if locked:
		g.set_phone(false)
		return
	if g.phone_view=="max" and g.messenger.selected>=0: g.messenger.open(-1)
	elif g.phone_view=="home": g.set_phone(false)
	elif g.phone_view in FOLDERS: g.phone_screen("home")
	else: g.phone_screen(root_page)

func tile(id,x,y,captions=true):
	var folder = id in FOLDERS
	var meta = FOLDERS[id] if folder else APPS[id]
	var plate = panel(p,x,y,46,46,"e7ecffa8" if folder else meta[2],13)
	var style = plate.get_theme_stylebox("panel")
	style.shadow_size = 4
	style.shadow_offset = Vector2(0,2)
	style.shadow_color = Color("00000062")
	style.set_border_width_all(1)
	style.border_color = Color("ffffff55")
	if folder:
		for i in 4:
			var item = APPS[meta[1][i]]
			var mini = panel(plate,5+(i%2)*19,5+int(i/2)*19,17,17,item[2],5)
			icon(mini,item[1],2,2,13)
	else:
		panel(plate,3,2,40,19,"ffffff19",10)
		if id=="max":
			panel(plate,7,7,32,32,"ffffff",16)
			panel(plate,8,26,9,12,"ffffff",3)
			panel(plate,14,14,18,18,"4763ed",9)
			if g.messenger.unread.max()>0: panel(plate,35,-3,13,13,"fa3b4b",7)
		elif id=="timer":
			panel(plate,6,6,34,34,"f5f5fa",17)
			icon(plate,"clock",5,5,36).modulate = Color("222431")
		elif id=="calendar":
			panel(plate,4,12,38,30,"ffffff",7)
			text(plate,"22",4,13,38,21,Color("21212b"))
		elif id=="camera":
			panel(plate,5,5,36,36,"15161e",18)
			panel(plate,9,9,28,28,"384368",14)
			panel(plate,12,12,22,22,"0b1021",11)
			panel(plate,16,15,7,7,"819edf",4)
			panel(plate,35,5,6,6,"ffeaad",3)
		elif id=="gallery":
			for i in 8:
				var a = TAU*i/8
				var petal = panel(plate,18+sin(a)*10,13-cos(a)*10,10,20,Color.from_hsv(i/8.0,.72,1,.94),5)
				petal.pivot_offset = Vector2(5,10)
				petal.rotation = a
			panel(plate,18,18,10,10,"ffffff",5)
		else: icon(plate,meta[1],10,10,26)
		if id=="light": torch_icon = plate
		if id=="sms" and g.story_mode and g.chapter.stage in [1,5,7]:
			var count = panel(plate,33,-4,17,17,"f3354b",9)
			text(count,"1",0,1,17,11)
	if captions:
		var cap = text(p,meta[0],x-13,y+48,72,11)
		cap.add_theme_constant_override("outline_size",3)
		cap.add_theme_color_override("font_outline_color",Color("05060b9a"))
	hit(p,x-4,y-2,54,65 if captions else 50,launch.bind(id))

func launch(id):
	g.click.play()
	match id:
		"max": g.messenger.open(-1)
		"map":
			deck = current_floor()
			g.phone_screen("map")
		"light": g.flashlight()
		_: g.phone_screen(id)

func present(screen):
	g.clock.visible = screen=="home" or locked
	if locked:
		background.modulate = Color("8b8b98")
		text(p,"Пятница, 22 декабря",28,118,240,15)
		g.btn(p,"Разблокировать",45,443,206,44,toggle_lock,1)
		return
	background.modulate = Color.WHITE if screen=="home" else Color("555565")
	if screen=="home":
		root_page = "home"
		text(p,"Пятница, 22 декабря",28,110,240,14)
		text(p,"−18°   ·   Снег",28,131,240,13)
		tile("school",24,357)
		tile("tools",91,357)
		tile("max",158,357)
		tile("gallery",225,357)
		panel(p,136,434,24,3,"ffffffa8",2)
		panel(p,15,453,266,66,"b4bfd53a",24)
		for i in 4: tile(["sms","camera","light","settings"][i],28+i*65,463,false)
		return
	if screen in FOLDERS:
		root_page = screen
		panel(p,20,139,256,282,"151927e8",28)
		text(p,FOLDERS[screen][0],20,155,256,22)
		for i in 4: tile(FOLDERS[screen][1][i],71+int(i%2)*108,212+int(i/2)*95)
		return
	if screen=="max":
		g.messenger.display()
		return
	panel(p,13,46,270,473,"101422fa",24)
	var meta = APPS[screen]
	var stamp = panel(p,31,65,33,33,meta[2],10)
	icon(stamp,meta[1],7,7,19)
	g.label(p,meta[0],75,69,19)
	g.rect(p,31,117,232,1,Color("363948"))
	match screen:
		"sms":
			if g.story_mode: g.chapter.sms(p)
			else:
				g.label(p,"Папа",33,152,22)
				g.label(p,"Я в магазине. Скоро буду.\n\nЕсли услышишь звонок,\nне открывай дверь.\n\n21:48",33,213,16)
		"mic": g.mic_controls(p,34,161,228,true)
		"settings":
			text(p,"HONOR 60",14,146,267,23)
			text(p,"Телефон Тимофея   /   Android",14,188,267,14,g.SOFT)
			g.label(p,"Яркость экрана",34,246,16)
			var slider = g.mount(p,HSlider.new())
			slider.position = Vector2(33,280)
			slider.size = Vector2(230,29)
			slider.min_value = 30
			slider.max_value = 100
			slider.value = brightness
			slider.value_changed.connect(func(v):
				brightness = int(v)
				shade.modulate.a = 1.0-v*.01
			)
			g.btn(p,"Звук и микрофон",32,340,232,45,g.show_page.bind("options",2),1)
			g.btn(p,"Заблокировать",32,404,232,45,toggle_lock,1)
		"camera":
			var preview = g.mount(p,TextureRect.new())
			preview.position = Vector2(20,156)
			preview.size = Vector2(256,144)
			preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			preview.texture = g.cctv.feed.get_texture()
			for i in [1,2]:
				panel(p,20+i*85,156,1,144,"ffffff43",0)
				panel(p,20,156+i*48,256,1,"ffffff43",0)
			text(p,"ФОТО     •     1×",20,316,256,14,Color("ffde88"))
			panel(p,113,362,70,70,"ffffff",35)
			panel(p,116,365,64,64,"121622",32)
			panel(p,120,369,56,56,"ffffff",28)
			hit(p,110,358,76,79,take_photo)
			g.btn(p,"Галерея    %d / 8"%photos.size(),50,450,196,42,g.phone_screen.bind("gallery"),1)
		"gallery": gallery()
		"calc": calculator()
		"timer":
			clock_reading = text(p,"00:00",18,162,260,39)
			counter = text(p,"",18,251,260,24,g.SOFT)
			g.btn(p,"Пауза" if counting else "Старт",32,329,232,46,func():
				counting = not counting
				g.phone_screen("timer")
			,2)
			g.btn(p,"Сбросить",32,393,232,43,func():
				stopwatch = 0
				counting = false
				g.phone_screen("timer")
			,1)
		"map": draw_map()
		"tasks":
			wrap_text(g.chapter.goal.text if g.story_mode and g.chapter.goal.text else "Ночная смена")
			var done = [g.campus.powered,g.cctv.seen,g.messenger.evidence]
			for i in 3:
				var y = 236+i*60
				panel(p,30,y,236,50,"173a36" if done[i] else "202737",12)
				panel(p,43,y+19,12,12,"79edc3" if done[i] else "85899e",6)
				g.label(p,["Питание в подвале","Силуэт на камере 1","Фото другу в MAX"][i],67,y+14,15)
			g.btn(p,"План школы",32,437,232,47,launch.bind("map"),1)
		"calendar":
			panel(p,30,140,65,72,"ea5359",16)
			text(p,"22",30,151,65,31)
			g.label(p,"Декабрь",110,150,19)
			g.label(p,"Пятница",110,179,15,g.SOFT)
			for i in 4:
				var y = 242+58*i
				g.label(p,["08:30","14:10","18:00","22:00"][i],30,y,14,g.SOFT)
				panel(p,84,y,3,34,"ff8b81" if i==3 else "4285cc",1)
				g.label(p,["Первый урок","Конец занятий","Папина смена","Ждать у входа"][i],100,y,15)
		"notes":
			var edit = g.mount(p,TextEdit.new())
			edit.position = Vector2(29,144)
			edit.size = Vector2(238,294)
			edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
			edit.add_theme_font_override("font",g.font)
			edit.text = notepad
			edit.placeholder_text = "Запиши, что заметил…"
			edit.text_changed.connect(func(): notepad = edit.text)
			text(p,"До выхода из игры",18,463,260,13,g.SOFT)

func current_floor():
	return clampi(1+roundi(g.player.position.y/3.4),0,2)

func draw_map():
	for i in 3:
		var b = g.btn(p,["Подвал","1 этаж","2 этаж"][i],24+i*84,134,78,37,func():
			deck=i
			g.phone_screen("map")
		,2 if deck==i else 1)
		b.add_theme_font_size_override("font_size",13)
	panel(p,24,193,248,163,"192333",12)
	var pos = g.player.position
	if deck>0:
		panel(p,80,272,182,42,"33465f",2)
		if deck==1: panel(p,30,231,50,83,"475f77",3)
		for i in 5:
			var x = [81,111,146,201,231][i]
			var w = [28,33,53,28,28][i]
			panel(p,x,199,w,70,"346a73",4)
			panel(p,x+w/2-4,266,9,7,"33465f",0)
			text(p,str(i+1),x,223,w,16)
		text(p,"Коридор",143,283,105,12)
	else:
		panel(p,80,248,115,66,"33465f",3)
		panel(p,86,252,11,10,"ffa760",2)
		for i in 3: panel(p,141+i*20,253,12,10,"558995",2)
	panel(p,80,316,55,19,"684d44",2)
	text(p,"Лестница",80,317,55,10)
	if current_floor()==deck:
		panel(p,50+pos.x*5,268+pos.z*8.3,10,10,"ff793c",5)
	var key = ["Резерв у стены подвала\nТри реле в машинном зале","1   Санузел      2   Столовая\n3   Спортзал\n4   Раздевалка\n5   Инвентарная","1   Учительская\n2   Библиотека\n3   Кабинет Еленки\n4   Музыка       5   Архив"]
	g.label(p,key[deck],35,366,14)
	text(p,"Оранжевая точка — ты" if current_floor()==deck else "Ты на другом этаже",16,475,264,14,Color("ffac7e"))

func wrap_text(s):
	var l = g.label(p,s,34,156,16)
	l.size.x = 228
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func tick(dt):
	if counting: stopwatch += dt
	if not g.phone_open: return
	status_time.text = g.clock.text
	cell.size.x = 16*clampf(g.charge/100,0,1)
	cell.modulate = Color("ff554e") if g.charge<=15 else Color.WHITE
	if locked: return
	if g.phone_view=="home": g.clock.visible = true
	if g.phone_view=="camera" and not g.handset.taking:
		g.cctv.preview(dt)
	if g.phone_view=="timer":
		clock_reading.text = g.clock.text
		counter.text = "%02d:%02d.%d" % [int(stopwatch/60),int(stopwatch)%60,int(stopwatch*10)%10]
	if is_instance_valid(torch_icon):
		torch_icon.modulate = Color(1.8,1.65,.72) if g.torch.visible else Color.WHITE

func take_photo():
	if taking: return
	taking = true
	g.cctv.wait = 0
	g.cctv.preview(0)
	var special = g.cctv.in_frame
	await RenderingServer.frame_post_draw
	taking = false
	if not g.phone_open or g.page!="play" or g.phone_view!="camera": return
	var shot = g.cctv.feed.get_texture().get_image()
	if not shot: return
	if photos.size()>=8:
		var old = photos.pop_front()
		strange.erase(old)
	photos.append(ImageTexture.create_from_image(shot))
	if special: strange.append(photos.back())
	photo_index = photos.size()-1
	g.phone_screen("gallery")

func gallery():
	if photos.is_empty():
		text(p,"Снимков пока нет",18,217,260,17)
		g.btn(p,"Камера",38,315,220,48,g.phone_screen.bind("camera"),1)
		return
	var v = g.mount(p,TextureRect.new())
	v.texture = photos[photo_index]
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.position = Vector2(20,142)
	v.size = Vector2(256,192)
	text(p,"%d / %d" % [photo_index+1,photos.size()],18,337,260,15)
	for i in 2:
		g.btn(p,["Назад","Дальше"][i],30+i*121,379,114,43,func():
			photo_index = posmod(photo_index+2*i-1,photos.size())
			g.phone_screen("gallery")
		,1)
	g.btn(p,"В MAX",30,441,114,40,g.messenger.open.bind(-1),1)
	g.btn(p,"Удалить",151,441,114,40,func():
		strange.erase(photos[photo_index])
		photos.remove_at(photo_index)
		photo_index = maxi(0,photo_index-1)
		g.phone_screen("gallery")
	,1)

func calculator():
	counter = text(p,expression,30,139,236,24)
	for i in 16:
		var key = "789÷456×123−C0=+"[i]
		g.btn(p,key,34+58*(i%4),204+68*int(i/4),52,57,calculate.bind(key),2 if i%4==3 else 1)

func calculate(key):
	if key=="C":
		op = ""
		expression = "0"
		fresh = true
	elif key.is_valid_int():
		if fresh or expression=="0": expression = ""
		if expression.length()<10: expression += key
		fresh = false
	elif expression!="Ошибка":
		var v = float(expression)
		if not fresh and op!="":
			match op:
				"+": v = stored+v
				"−": v = stored-v
				"×": v = stored*v
				"÷": v = stored/v if v!=0 else INF
		stored = v
		expression = String.num(v,4).trim_suffix(".0") if is_finite(v) and abs(v)<1e10 else "Ошибка"
		op = "" if key=="=" or expression=="Ошибка" else key
		fresh = true
	counter.text = expression
