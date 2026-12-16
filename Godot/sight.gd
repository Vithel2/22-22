extends RefCounted

var held := false
var strength := 0.0
var velocity := 0.0
var time := 0.0
var noise := FastNoiseLite.new()
var motion := 0.0
var ratio := 1.0

func _init():
	noise.seed = 2222
	noise.frequency = 1.0

func reset(camera,base):
	held = false
	strength = 0
	velocity = 0
	ratio = 1
	camera.fov = base
	camera.rotation.y = 0
	camera.rotation.z = 0
	camera.v_offset = 0
	camera.h_offset = 0

func update(camera,dt,base,zoom,sway,speed):
	# Analytical damped response. A small overshoot on entry, critical damping on release.
	time += dt
	var target = 1.0 if held else 0.0
	var a = 10.8 if held else 19.0
	var b = 9.8 if held else 0.0
	var x = strength-target
	var v = velocity+a*x
	var decay = exp(-a*dt)
	var c = cos(b*dt)
	var s = sin(b*dt)/b if held else dt
	strength = target+decay*(x*c+v*s)
	velocity = decay*(velocity*c-(a*velocity+(a*a+b*b)*x)*s)
	if not held and strength<0.0001:
		strength = 0
		velocity = 0
	motion = lerpf(motion,minf(speed/4.0,1.0),1.0-exp(-dt*6.0))
	var weight = strength*sway*(1.55+motion*.72)
	var breath = sin(time*1.64+.33*sin(time*.63))
	var n = noise.get_noise_1d(time*1.47)
	var micro = noise.get_noise_1d(57.0+time*4.7)
	ratio = 1.0/(1.0+strength*(zoom-1.0)+weight*(.005*breath+.002*n))
	camera.fov = rad_to_deg(2.0*atan(tan(deg_to_rad(base)*.5)*ratio))
	# Independent offsets never feed back into the player's yaw or pitch.
	camera.rotation.y = weight*(.00135*sin(time*1.21)+.0013*n+.00035*micro)
	camera.rotation.z = weight*(.0009*breath+.0007*n)
	camera.v_offset = weight*(.0028*breath+.001*n+.00045*micro)
	camera.h_offset = weight*(.0012*n+.00035*micro)
