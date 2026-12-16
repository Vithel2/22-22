extends Control
var phase := 0.0
var bpm := 68.0
var energy := 100.0
var face: Font
var shade := GradientTexture2D.new()
var red := Color("ff545e")
var trace := PackedVector2Array()
var heart := PackedVector2Array()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("05091000"),Color("050910e8"),Color("070910ce"),Color("07091000")])
	shade.gradient.offsets = PackedFloat32Array([0,.14,.76,1])
	shade.fill_to = Vector2(1,0)
	for i in 64:
		var a = i*TAU/64
		heart.append(Vector2(16*pow(sin(a),3),-13*cos(a)+5*cos(2*a)+2*cos(3*a)+cos(4*a)))
	trace.resize(197)

func update(dt,stamina,pace,alarm):
	energy = stamina
	var target = 68+pace*7+(100-energy)*.34+(18 if alarm else 0)
	bpm = lerpf(bpm,target,1-exp(-dt*(1.6 if target>bpm else .53)))
	phase = fposmod(phase+dt*bpm/60.0,1)
	queue_redraw()

func spike(t,w):
	return maxf(0,1-absf(t)/w)

func _draw():
	draw_texture_rect(shade,Rect2(-36,-5,315,95),false)
	var beat = spike(phase-.10,.095)+.48*spike(phase-.30,.09)
	var center = Vector2(19,31)
	draw_circle(center,24+beat*4,Color(1,.06,.11,.055+.065*beat))
	draw_circle(center,18+beat*3,Color(1,.06,.11,.11))
	draw_set_transform(center,0,Vector2.ONE*(.85+.13*beat))
	draw_colored_polygon(heart,red)
	draw_set_transform(Vector2.ZERO)
	draw_string(face,Vector2(51,19),"ЗДОРОВЬЕ   100",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("fff3ed"))
	draw_string(face,Vector2(173,19),"%d уд/мин" % roundi(bpm),HORIZONTAL_ALIGNMENT_RIGHT,73,12,Color("ffa198"))
	for i in trace.size():
		var t = fposmod(phase+(196-i)/119.0,1)
		var y = 3*spike(t-.055,.038)-13*spike(t-.11,.039)+7*spike(t-.16,.032)-4*spike(t-.34,.085)
		trace[i] = Vector2(50+i,36+y)
	draw_polyline(trace,Color(1,.1,.15,.17),5,true)
	draw_polyline(trace,red,1.7,true)
	var ink = Color("ffac60") if energy<27 else Color("e0e6e6")
	draw_string(face,Vector2(4,73),"СИЛЫ",HORIZONTAL_ALIGNMENT_LEFT,-1,12,ink)
	for i in 20:
		var x = 51+i*8.1
		draw_rect(Rect2(x,65,6,7),Color("ffffff30"))
		draw_rect(Rect2(x,65,6*clampf(energy/5-i,0,1),7),ink)
	draw_string(face,Vector2(216,73),str(ceili(energy)),HORIZONTAL_ALIGNMENT_RIGHT,30,13,ink)
