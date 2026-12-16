extends Node
const NAMES = ["Виталик","Ильмир","Рамиль"]
const COLORS = ["4961d9","108776","b9574c"]
var chats = []
var selected := -1
var online := true
var h
var g
var p
var sent = [0,0,0]
var replies = []
var unread = [0,0,0]
var evidence := false
var proof := false
var comfort := 0.0
var ping := AudioStreamPlayer.new()
var toast
var toast_time := 0.0

func setup(game):
	g = game
	h = g.handset
	p = g.phone_area
	add_child(ping)
	ping.stream = preload("res://audio/bell_03.ogg")
	toast = g.label(g.hud,"",38,93,15,Color("c5dfff"))
	toast.add_theme_color_override("font_outline_color",Color.BLACK)
	toast.add_theme_constant_override("outline_size",4)
	reset()

func reset():
	chats = [[[false,"геометрию сделал?"],[true,"ещё в школе сижу"],[false,"опять смена?"]],[[false,"завтра физра первая?"],[true,"да вроде"],[false,"форму не забудь"]],[[true,"скинешь дз?"],[false,"в дневнике смотри"]]]
	selected = -1
	replies = [null,null,null]
	sent = [0,0,0]
	unread = [0,0,0]
	evidence = false
	proof = false
	comfort = 0
	toast_time = 0
	toast.text = ""
	online = true

func open(index):
	selected = index
	if index>=0: unread[index] = 0
	g.phone_screen("max")

func options():
	var texts = ["я один в школе","ты не спишь?","как завтра учимся?"]
	if g.chapter.stage>=2: texts = ["тут свет вырубило","кто мог звонить в школе?","мне тут не по себе"]
	if g.cctv.seen: texts[0]="на камере кто-то есть"
	if g.chapter.stage>=5: texts[1]="на доске мой почерк"
	if g.sound.tension>.5: texts[2]="у меня сердце колотится"
	if selected>=0:
		var last=chats[selected].back()[1]
		if last is String:
			if "делаешь" in last or "зачем" in last or "отец скоро" in last:
				texts=["папа на смене, я с ним","жду отца, он в магазине","остался, тут звонок был"]
			elif "магазин" in last or "вернётся" in last:
				texts=["уже минут двадцать жду","телефон у него молчит","попросил запереть дверь"]
			elif "звуки" in last or "звонок" in last:
				texts=["будто мяч в зале стучит","школьный звонок в десять","три стука в дверь"]
			elif "точно один" in last or "кто тебя" in last or "чёрный" in last:
				texts=["он только на фото","я один, клянусь","позвони моему папе"]
			elif "подвал" in last:
				texts=["ищу модуль в инвентарной","уже включил резерв" if g.campus.powered else "боюсь идти туда","где спуск?"]
			elif "сфоткай" in last or "сними" in last:
				texts=["сек, открою камеру","он исчез","мне страшно"]
			elif "смене" in last and sent[selected]>0:
				texts=["папа ушёл в магазин","слышу шаги наверху","я теперь один"]
	if not h.photos.is_empty(): texts[2]="Отправить фото из галереи"
	return texts

func send(i):
	var j = selected
	if j<0 or replies[j]!=null: return
	var photo = i==2 and not h.photos.is_empty()
	var line = options()[i]
	var content = h.photos[h.photo_index] if photo else line
	chats[j].append([true,content])
	replies[j] = [1.5+j*.5+(2.5 if photo else 0.0),i,photo,line,photo and content in h.strange]
	sent[j]+=1
	g.phone_screen("max")

func cancel():
	chats[selected].pop_back()
	replies[selected] = null
	sent[selected] -= 1
	g.phone_screen("max")

func answer(j,request):
	var line = request[3]
	if request[2]:
		evidence = true
		if request[4]:
			proof = true
			return ["тим, а кто тебя снял?","ты ж сказал один в школе","че за чёрный у доски"][j]
		return ["увидел. сохранил себе","ты че там делаешь один","это у нас в школе??"][j]
	var replies_by_line={
		"папа на смене, я с ним":"он же на смене завтра вроде",
		"жду отца, он в магазине":"он когда вернётся?",
		"остался, тут звонок был":"че за звонок?",
		"уже минут двадцать жду":"набери его ещё раз",
		"телефон у него молчит":"ща сам ему наберу",
		"попросил запереть дверь":"тогда никому не открывай",
		"будто мяч в зале стучит":"у нас зал с шести закрыт",
		"школьный звонок в десять":"его ж на ночь вырубают",
		"три стука в дверь":"не открывай пока",
		"он только на фото":"скинь ещё одну",
		"я один, клянусь":"верю. я тут, пиши",
		"позвони моему папе":"гудки идут",
		"где спуск?":"по коридору справа второй проход",
		"ищу модуль в инвентарной":"глянь на парте",
		"боюсь идти туда":"я на связи. включи фонарик",
		"уже включил резерв":"проверь первую камеру",
		"сек, открою камеру":"жду",
		"он исчез":"проверь фото",
		"мне страшно":"я с тобой",
		"папа ушёл в магазин":"он когда вернётся?",
		"слышу шаги наверху":"ты точно один?",
		"я теперь один":"иди поближе к свету"
	}
	if line in replies_by_line: return replies_by_line[line]
	if sent[j]>5: return "погоди, я занят"
	if sent[j]>1 and chats[j].size()>=3 and chats[j][-3][1]==line:
		return ["ты это уже писал","сообщения дублируются?","вижу я"][j]
	if "камере" in line: return ["уходи с поста. я позвоню твоему","ты точно один?","сними, я не верю"][j]
	if "почерк" in line: return ["ты ж днём всё стёр","сфоткай","кто ещё ключи брал?"][j]
	if "сердце" in line or "не по себе" in line: return ["сядь у света. я тут","давай я побуду на связи","не ходи один"][j]
	if g.chapter.stage>=2: return [["а резерв в подвале?","у нас звонок до шести только"],["че за звуки","там же никого"],["а мне откуда знать","проверь камеры"]][j][request[1]%2]
	return [["я помню. отец скоро?","не, че там","как всегда, к восьми"],["ты че там делаешь","теперь нет","физра первая"],["в школе? зачем","че хотел","глянь расписание"]][j][request[1]]

func _process(dt):
	if g.page!="play": return
	comfort = maxf(0,comfort-dt)
	toast_time -= dt
	if toast_time<=0: toast.text = ""
	var was = online
	online = g.chapter.stage<3 or g.campus.powered or fmod(g.elapsed,16.0)>6.0
	var viewing = g.phone_open and g.phone_view=="max" and not h.locked
	if viewing and was!=online: g.phone_screen("max")
	for j in 3:
		var req = replies[j]
		if req==null or not online: continue
		req[0]-=dt
		if req[0]>0: continue
		var response = answer(j,req)
		chats[j].append([false,response])
		replies[j] = null
		comfort = 15.0
		if not viewing or selected!=j:
			unread[j]+=1
			toast.text = "MAX   /   "+NAMES[j]+"    "+response
			toast_time = 4.0
			ping.volume_db = linear_to_db(g.opts[11]*.004)
			ping.play()
		if viewing: g.phone_screen("max")

func display():
	h.panel(p,13,45,270,476,"101b32",23)
	h.panel(p,13,45,270,74,"20375b",20)
	g.label(p,"MAX" if selected<0 else NAMES[selected],34,58,21)
	g.label(p,"В сети" if online else "Ожидание сети",34,86,13,Color("8cccff"))
	if selected<0:
		for i in 3:
			var y=135+i*79
			h.panel(p,26,y+10,43,43,COLORS[i],22)
			h.text(p,NAMES[i][0],26,y+19,43,19)
			g.label(p,NAMES[i],80,y+7,16)
			var last = chats[i].back()[1]
			var msg = last if last is String else "Фотография"
			g.label(p,msg.left(22),80,y+33,13,Color("b7c5de"))
			if unread[i]: h.text(p,str(unread[i]),237,y+9,25,13,Color("84eaff"))
			h.panel(p,79,y+66,181,1,"30415e",0)
			h.hit(p,20,y,250,68,open.bind(i))
		h.text(p,"Фото доставлено" if evidence else "Личные сообщения",22,448,252,14,Color("9daec6"))
		return
	g.btn(p,"Чаты",195,62,72,38,open.bind(-1),1)
	var sc = g.mount(p,ScrollContainer.new())
	sc.position = Vector2(22,126)
	sc.size = Vector2(254,223)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rows = g.mount(sc,VBoxContainer.new())
	rows.custom_minimum_size.x = 237
	for entry in chats[selected]:
		var item = g.mount(rows,Control.new())
		var photo = not (entry[1] is String)
		var w = 200
		var x = 35 if entry[0] else 0
		var l = h.panel(item,x,0,w,42,"3b5ed0" if entry[0] else "283b59",13)
		if photo:
			var pic = g.mount(l,TextureRect.new())
			pic.position = Vector2(5,5)
			pic.size = Vector2(190,107)
			pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pic.texture = entry[1]
			l.size.y = 117
		else:
			var msg = g.label(l,entry[1],11,8,14)
			msg.size.x = w-21
			msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size.y = maxf(37,msg.get_minimum_size().y+17)
		item.custom_minimum_size.y = l.size.y+3
	if replies[selected]!=null:
		h.text(p,"Печатает…" if online else "В очереди без сети",23,383,247,15)
		g.btn(p,"Отменить",43,433,210,44,cancel,1)
	else:
		for i in 3:
			var button = g.btn(p,options()[i],24,358+i*50,248,44,send.bind(i),1)
			button.add_theme_font_size_override("font_size",14)
	await get_tree().process_frame
	if is_instance_valid(sc): sc.scroll_vertical = 100000
