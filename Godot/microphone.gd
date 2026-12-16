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
	hold = 0.65 if peak>=threshold else maxf(0,hold-dt)
	if recording:
		duration += dt
		if duration>=30: stop_record()

func _exit_tree():
	enable(false)
	if bus>=1:
		AudioServer.remove_bus(bus)
		AudioServer.remove_bus(bus-1)
