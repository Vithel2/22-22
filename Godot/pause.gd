extends RefCounted
static func draw(g):
	var m = g.menu
	var h = g.handset
	g.rect(m,-1920,-1080,5120,2880,Color("020810ae"))
	h.panel(m,62,66,429,588,"090f16f5",24)
	g.label(m,"22:22     /     V I T H E L",105,109,14,Color("edac90"))
	g.label(m,"Пауза",101,137,49).add_theme_font_override("font",g.title_font)
	h.panel(m,102,229,340,1,"3e4348",0)
	var actions = [g.show_page.bind("play"),g.resume_phone,g.show_page.bind("options"),g.show_page.bind("options",2),g.show_page.bind("title")]
	for i in 5:
		var b = g.btn(m,["Продолжить","Телефон","Настройки","Микрофон","Главное меню"][i],88,254+i*63,340,52,actions[i])
		b.add_theme_font_size_override("font_size",20)
		if i==0: b.grab_focus()
		if i==1 and g.charge<=0: b.disabled = true
	g.label(m,"Esc    Вернуться в игру",107,593,14,g.SOFT)
	h.panel(m,549,174,645,375,"0a131de8",23)
	g.label(m,"ГЛАВА   I    /    ТРЕТИЙ СТУК" if g.story_mode else "СВОБОДНОЕ ИССЛЕДОВАНИЕ",587,209,15,Color("dfa88e"))
	var task = g.chapter.goal.text if g.story_mode else "Найди ноутбук в кабинете Еленки"
	var objective = g.label(m,task if task else "Прислушайся к звонку",587,251,23)
	objective.size.x = 560
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g.label(m,"План школы   •   Телефон → Школа → Карта" if g.story_mode else ("Этаж 2   •   Кабинет справа" if g.campus.powered else "Резервное питание   •   Спуск в подвал за лестницей"),587,334,16,g.SOFT)
	h.panel(m,589,383,558,1,"394451",0)
	for i in 3:
		var x = 589+190*i
		g.label(m,["Силы","Телефон","Камеры"][i],x,416,15,g.SOFT)
		var v = [g.stride.stamina,g.charge,g.cctv.battery if g.campus.powered else 0][i]
		g.label(m,"%d %%"%ceili(v),x,441,24)
		h.panel(m,x,490,150,5,"3d4850",2)
		h.panel(m,x,490,1.5*v,5,"dda285" if v<23 else "91c7c4",2)
