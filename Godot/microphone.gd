extends Node
var live := AudioStreamPlayer.new()
var playback := AudioStreamPlayer.new()
var capture := AudioEffectRecord.new()
var bus := -1
var enabled := false
var peak := -100.0
var duration := 0.0
var hold := 0.0
var threshold := -34.0
var recording := false
var clip: AudioStreamWAV

func _ready():
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count-1,"Silence")
	AudioServer.set_bus_mute(AudioServer.bus_count-1,true)
	AudioServer.add_bus()
	bus = AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"LocalMic")
	AudioServer.set_bus_send(bus,"Silence")
	AudioServer.add_bus_effect(bus,capture)
	add_child(live)
	add_child(playback)
	live.bus = "LocalMic"
	live.stream = AudioStreamMicrophone.new()

func enable(on):
	stop_record()
	playback.stop()
	enabled = on
	quiet_time = 0
	found_signal = false
	if on:
		live.play()
	else:
		live.stop()
		peak = -100
		hold = 0

func record():
	if not enabled: return
	if recording:
		stop_record()
	else:
		playback.stop()
		duration = 0
		capture.set_recording_active(true)
		recording = true

func stop_record():
	if recording:
		capture.set_recording_active(false)
		clip = capture.get_recording()
		playback.stream = clip
		recording = false

func _process(dt):
	if not enabled: return
	var db = maxf(AudioServer.get_bus_peak_volume_left_db(bus,0),AudioServer.get_bus_peak_volume_right_db(bus,0))
	peak = maxf(-100,maxf(db,peak-dt*55))
	quiet_time += dt
	if db > -79:
		found_signal = true
		quiet_time = 0
	hold = 0.65 if peak>=threshold else maxf(0,hold-dt)
	if recording:
		duration += dt
		if duration>=30: stop_record()

func _exit_tree():
	enable(false)
	if bus>=1:
		AudioServer.remove_bus(bus)
		AudioServer.remove_bus(bus-1)

var inputs := PackedStringArray()
var chosen := "Default"
var quiet_time := 0.0
var found_signal := false
var missing := false

func scan():
	var was = enabled
	enable(false)
	inputs = AudioServer.get_input_device_list()
	if not inputs.has("Default"): inputs.insert(0,"Default")
	if not inputs.has(chosen):
		chosen = "Default"
		missing = true
	else: missing = false
	AudioServer.input_device = chosen
	if was and not missing: enable(true)

func select_input(index):
	if index<0 or index>=inputs.size(): return
	var was = enabled
	enable(false)
	chosen = inputs[index]
	AudioServer.input_device = chosen
	missing = false
	if was: enable(true)

func report():
	if not enabled:
		if missing: return "Устройство отключено"
		return "Выключен"
	if peak>=-79:
		return ("Слышно   " if hold>0 else "Тихо   ") + str(roundi(peak))+" дБ"
	if quiet_time<2.0: return "Скажи пару слов…"
	return "Нет сигнала  •  проверь ввод"

func diagnostic():
	if missing: return "Выбранный вход пропал. Подключи микрофон и нажми «Обновить»."
	if enabled and found_signal and quiet_time<3: return "Звук получен. Для записи открой телефон и выбери «Диктофон»."
	if inputs.size()<=1: return "Windows не передала список микрофонов. Проверь раздел «Ввод»."
	if enabled and quiet_time>2: return "Нет сигнала. Проверь отключение звука на гарнитуре и доступ к микрофону."
	return "Включи микрофон и произнеси пару слов. Запись запускается отдельно."
