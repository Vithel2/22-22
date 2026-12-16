extends Node
var g
var laptop
var backup
var led
var groups = {}
var shadows = []
var labels = []
var wing_lamps = []
var powered = false
var school_balls = []
var fixtures = []
var cabinet
const WALL = "9baba6"
const PAINT = "28595c"
const IRON = "202831"
const WOOD = "ad754a"
const H = 3.4

# Static trim and furniture are batched by material and section.
func block(x,y,z,w,h,d,col,solid=false,lit=false):
	var key = [floori(x/9),floori(y/H),col,lit]
	if not groups.has(key): groups[key]=[]
	groups[key].append(Transform3D(Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z)))
	if solid:
		var c = g.mount(cabinet,CollisionShape3D.new())
		c.position = Vector3(x,y,z)
		c.shape = BoxShape3D.new()
		c.shape.size = Vector3(w,h,d)

func bake():
	for k in groups:
		var node = g.mount(g,MultiMeshInstance3D.new())
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(k[2])
		if not k[3] and k[2] in [WALL,WOOD,PAINT,"576568","71503c","78827f","455052","494f4e","936036","a26739","ac7240","92522f","874629"]:
			var tex = "wood_table_001"
			if k[2] in [WALL,PAINT]: tex="plastered_wall_02"
			elif k[2] in ["576568","78827f","455052","494f4e"]: tex="concrete_floor_02"
			mat.albedo_texture = load("res://surfaces/"+tex+".jpg")
			mat.uv1_triplanar = true
			mat.uv1_world_triplanar = true
			mat.uv1_scale = Vector3.ONE*.45
			mat.albedo_color = mat.albedo_color.lightened(.43)
			if tex=="wood_table_001": mat.albedo_color = Color("e4b98e")
		if k[3]: mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mm.mesh = BoxMesh.new()
		mm.mesh.material = mat
		mm.instance_count = groups[k].size()
		for i in mm.instance_count: mm.set_instance_transform(i,groups[k][i])
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	groups.clear()
	var blur = GradientTexture2D.new()
	blur.fill = GradientTexture2D.FILL_RADIAL
	blur.fill_from = Vector2(.5,.5)
	blur.fill_to = Vector2(1,.5)
	blur.gradient = Gradient.new()
	blur.gradient.colors = PackedColorArray([Color("05060ccf"),Color("03071100")])
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = blur
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var node = g.mount(g,MultiMeshInstance3D.new())
	var mesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = PlaneMesh.new()
	mesh.mesh.size = Vector2.ONE
	mesh.mesh.material = mat
	mesh.instance_count = shadows.size()
	for i in shadows.size(): mesh.set_instance_transform(i,shadows[i])
	node.multimesh = mesh
	shadows.clear()

func sign_at(x,y,z,s,sz=30,angle=0.0):
	var l = g.mount(g,Label3D.new())
	l.position = Vector3(x,y,z)
	l.font = g.font
	l.text = s
	l.font_size = sz
	l.outline_size = 0
	l.rotation.y = angle
	l.modulate = Color("f2e3bd")
	l.double_sided = false
	labels.append(l)
	return l

func fixture(x,y,z,warm=false):
	block(x,y+3.08,z,1.88,.1,.41,IRON)
	fixtures.append(g.box(x,y+3.02,z,1.76,.03,.3,"9aa8a4",false,true))
	var lamp = g.light(x,z,"ffb479" if warm else "91c7ec")
	lamp.position.y += y
	lamp.light_energy = 1.18
	lamp.omni_range = 5.1
	wing_lamps.append(lamp)

func window(x,y,z):
	block(x,y+1.76,z,2.38,1.82,.08,"0e293e",false,true)
	for dx in [-1.22,0,1.22]:
		block(x+dx,y+1.76,z+.06,.085,1.93,.1,"b6c1bf")
	for a in [.82,2.2,2.7]:
		block(x,y+a,z+.06,2.55,.07,.12,"b6c1bf")
	block(x,y+.8,z+.13,2.62,.06,.34,"b8bdaf")
	for i in 13: block(x-.77+i*.13,y+.42,z+.13,.104,.56,.12,"788e89")

func desk(x,y,z,chair=true):
	shadows.append(Transform3D(Basis.from_scale(Vector3(2.46,1,1.94)),Vector3(x,y+.013,z+.16)))
	block(x,y+.76,z,1.52,.08,.74,WOOD,true)
	for a in [-.65,.65]:
		for b in [-.27,.27]: block(x+a,y+.37,z+b,.055,.74,.055,IRON)
	block(x-.35,y+.813,z,.34,.02,.25,"d6cfad")
	block(x-.35,y+.83,z,.018,.01,.25,"76634e")
	if chair:
		block(x,y+.43,z+.54,.46,.07,.45,"92522f")
		block(x,y+.68,z+.74,.46,.5,.06,"874629",true)
		for a in [-.2,.2]:
			for b in [.36,.71]: block(x+a,y+.2,z+b,.04,.43,.04,IRON)

func partition(x0,x1,y,title):
	var mid = (x0+x1)/2.0
	var w = (x1-x0-1.68)*.5
	for side in [-1,1]:
		var x = mid+side*(.84+w*.5)
		block(x,y+1.6,0,w,3.2,.14,WALL,true)
		block(x,y+.63,.08,w,1.26,.05,PAINT)
		block(x,y+.08,.12,w,.16,.04,IRON)
		block(mid+.85*side,y+1.18,0,.09,2.36,.23,"503528")
	block(mid,y+2.78,0,1.68,.84,.14,WALL,true)
	block(mid,y+2.69,.1,2.18,.44,.06,"172e35")
	sign_at(mid,y+2.69,.146,title,30)
	block(x0,y+1.60,-4.5,.14,3.2,9,WALL,true)
	for x in range(x0+2,x1,3): window(x,y,-8.88)
	fixture(mid,y,-3)
	fixture(mid,y,-7,true)

func stairs():
	# A continuous slope under narrow visual nosings keeps head motion smooth.
	for y in [-H,0.0]:
		var slope = g.box(10,y+1.625,6.18,sqrt(6.8*6.8+H*H),.15,2.36,"515f61")
		slope.rotation.z = atan(.5)
		slope.get_child(0).hide()
		for i in 20:
			block(6.77+.34*i,y+.17*i+.024,6.18,.34,.29,2.34,"78827f")
			block(6.63+.34*i,y+.17*i+.174,6.18,.05,.01,2.34,"e2c398")
			if i%2==0: block(6.75+i*.34,y+.5+.17*i,5.09,.05,1,.05,IRON)
		g.box(10,y+2.71,5.09,7.62,.085,.08,WOOD,false).rotation.z = atan(.5)
		block(5.8,y-.10,6.18,1.6,.2,2.4,"52666e",true)
		block(14.7,y+H-.10,6.18,2.6,.2,2.4,"52666e",true)
	block(10.5,1.6,7.42,11,10.2,.16,WALL,true)
	for x in [5,16]: block(x,1.6,6.2,.12,10.2,2.4,PAINT,true)
	block(10,1.6,5,6.8,10.2,.13,PAINT,true)
	block(5.8,5,5,1.6,3.2,.12,WALL,true)
	block(14.7,-1.8,5,2.6,3.2,.12,WALL,true)
	block(10.5,6.7,6.2,11,.2,2.4,WALL,true)
	block(10.5,-3.55,6.2,11,.2,2.4,IRON,true)
	sign_at(8.35,1.72,4.91,"ЭТАЖ 2    →",38,PI)
	sign_at(12.22,1.72,4.91,"←    ПОДВАЛ",36,PI)
	for y in [-.4,3.0,6.35]:
		var lamp = g.light(6.1,6.25,"ffc488")
		lamp.position.y = y
		lamp.omni_range = 4
		block(5.14,y-.3,6.15,.16,.29,.69,"fff2c4",false,true)
	for y in [-2.0,1.4,4.8]:
		block(15.91,y,6.24,.04,1.6,1.4,IRON)
		sign_at(15.87,y,6.24,"2" if y>3 else ("1" if y>0 else "−1"),185,-PI/2)

func setup(game):
	g=game
	cabinet=g.mount(g,StaticBody3D.new())
	# Passage from the original lobby into the east wing.
	block(5,1.6,-2.05,.13,3.2,5.9,WALL,true)
	block(5,1.6,4.35,.13,3.2,1.3,WALL,true)
	block(5,2.98,2.3,.14,.44,2.8,WALL,true)
	for y in [0.0,H]:
		block(17,y-.1,-2,24,.2,14,"576568" if y==0 else "71503c",true)
		block(17,y+1.6,-9.05,24,3.2,.14,WALL,true)
		block(29,y+1.6,-5.7,.16,3.2,6.6,WALL,true)
		block(29,y+1.6,1.05,.16,3.2,3.1,WALL,true)
		block(29,y+2.85,-1.45,.16,.7,1.9,WALL,true)
		if y>0: block(29,y+1.25,-1.45,.16,2.5,1.9,WALL,true)
		block(29,y+1.6,4.7,.16,3.2,.6,WALL,true)
		block(22.5,y+1.6,5,13,3.2,.16,WALL,true)
		block(22.5,y+.6,4.9,13,1.2,.05,PAINT)
		for x in range(6,29):
			block(x,y+.003,2.5,.014,.005,4.9,"9e9b85")
		for z in [0.4,1.4,2.4,3.4,4.4]: block(17,y+.002,z,24,.004,.014,"a1a396")
		for x in [7,12,17,22,27]: fixture(x,y,2.6)
		for x in range(17,29):
			block(x,y+1.04,4.61,.93,2,.53,"375560",true)
			for j in range(4): block(x,y+1.72-.06*j,4.335,.51,.024,.02,IRON)
			block(x+.29,y+1,4.319,.055,.19,.052,"cbb88b")
		block(22.5,y+.009,2.5,12,.01,1.6,"633536")
		for z in [1.76,3.24]: block(22.5,y+.019,z,12,.009,.032,"bda266")
	block(17,6.7,-2,24,.2,14,WALL,true)
	block(5,5,2.5,.15,3.2,5,WALL,true)
	stairs()
	partition(5,11,0,"САНУЗЕЛ")
	partition(11,18,0,"СТОЛОВАЯ")
	partition(18,29,0,"СПОРТЗАЛ")
	partition(5,11,H,"УЧИТЕЛЬСКАЯ")
	partition(11,18,H,"БИБЛИОТЕКА")
	partition(18,29,H,"КАБИНЕТ ЕЛЕНКИ")
	furnish()
	extension()
	bake()

func furnish():
	for x in [-3.55,3.55]:
		for z in [-3.56,-1.53]: desk(x,0,z)
	for x in [-4.28,-2.99,2.99,4.28]:
		block(x,.62,.103,1.28,1.21,.035,PAINT)
		block(x,1.24,.12,1.28,.035,.04,"b3a27c")
		block(x,.08,.12,1.28,.15,.06,IRON)
	for x in [-3.45,3.45]: window(x,0,-4.87)
	for x in [-4.35,-3.52,-.18]:
		block(x,2.12,.125,.76,1.04,.045,"d7c994")
		for i in 6: block(x,2.29-i*.094,.16,.49,.028,.02,"473e34")
		block(x,2.47,.16,.66,.14,.02,"992e25")
		sign_at(x,2.47,.176,"ЗВОНКИ" if x>-.5 else "ОБЪЯВЛЕНИЕ",13)
	for x in [-1.825,1.825]:
		var height = 1.30 if x<0 else 2.30
		for side in [-1,1]:
			block(x+side*.52,height*.5,.115,.09,height,.08,IRON)
		block(x,height+.045,.115,1.13,.09,.08,IRON)
		block(x,2.64 if x>0 else 1.68,.097,1.14,.37,.012,"1d2d37")
	block(.9,1.4,.11,.32,.39,.04,IRON)
	block(.9,1.4,.217,.10,.17,.02,"be8e4d")
	for i in 3:
		var x = 6.2+i*1.8
		block(x,1.08,-5.3,1.73,2.13,.1,"426968",true)
		block(x-.83,1.1,-6.96,.09,2.2,3.2,PAINT,true)
		block(x+.58,1.1,-5.19,.09,.13,.12,"dbc692")
		sign_at(x,1.69,-5.23,["УЧЕНИКИ","УЧИТЕЛЯ","ТЕХПЕРСОНАЛ"][i],22)
	block(5.46,.8,-2.9,.76,.18,3.6,"dadbce",true)
	for z in [-1.9,-3.8]: block(5.11,1.68,z,.06,1.26,1.28,"81979f")
	for x in [12.6,16.35]:
		for z in [-2.2,-4.6,-7.1]:
			desk(x,0,z)
			desk(x,H,z)
	for x in [20,21.76,25.24,27]:
		for z in [-2.7,-4.52,-6.34]: desk(x,H,z)
	block(23.5,H+1.62,-8.65,4.4,1.5,.14,"143535")
	sign_at(23.5,H+1.62,-8.55,"22.12     Контрольная работа",52)
	for x in [6.6,9.42]:
		for z in [-2.6,-5.7]: desk(x,H,z)
	for x in [11.3,17.7]:
		block(x,H+1.2,-4.6,.37,2.4,7,WOOD,true)
		for i in 6: block(x,H+.2+i*.38,-4.6,.42,.07,7.1,IRON)
	for i in 42:
		block(18.22+i*.254,.006,-4.5,.245,.01,8.82,["a26739","936036","ac7240"][i%3])
	for z in [-.4,-4.5,-8.6]:
		block(23.5,.023,z,10.25,.012,.058,"efe4b7")
	for x in [18.4,28.6]: block(x,.023,-4.5,.06,.012,8.2,"efe4b7")
	for z in [-8.67,-.29]:
		var x = 21.1
		block(x,2.5,z,1.64,1,.09,"efe9da")
		var hoop = g.mount(g,MeshInstance3D.new())
		hoop.mesh = TorusMesh.new()
		hoop.mesh.inner_radius = .22
		hoop.mesh.outer_radius = .25
		hoop.position = Vector3(x,2.17,z+.32*sign(-4.5-z))
		hoop.material_override = StandardMaterial3D.new()
		hoop.material_override.albedo_color = Color("e65729")
	for r in [1.02,1.13]:
		var ring = g.mount(g,MeshInstance3D.new())
		ring.mesh = TorusMesh.new()
		ring.mesh.inner_radius = r
		ring.mesh.outer_radius = r+.038
		ring.position = Vector3(23.5,.015,-4.5)
		ring.material_override = StandardMaterial3D.new()
		ring.material_override.albedo_color = Color("fff2be")
	for i in 3:
		var ball = g.mount(g,RigidBody3D.new())
		ball.position = Vector3(24+i,.4,-4.3)
		ball.physics_material_override = PhysicsMaterial.new()
		ball.physics_material_override.bounce = .74
		var mesh = g.mount(ball,MeshInstance3D.new())
		mesh.mesh = SphereMesh.new()
		mesh.mesh.radius = .14
		mesh.mesh.height = .28
		mesh.material_override = StandardMaterial3D.new()
		mesh.material_override.albedo_color = Color("da6927")
		var shape = g.mount(ball,CollisionShape3D.new())
		shape.shape = SphereShape3D.new()
		shape.shape.radius = .14
		school_balls.append(ball)
	# Basement and reserve power.
	block(10.5,-3.5,1,11,.2,8,IRON,true)
	block(5,-1.8,1,.14,3.2,8,"455052",true)
	for z in [-1.5,3.5]: block(16,-1.8,z,.14,3.2,3,"455052",true)
	block(10.5,-1.8,-3,11,3.2,.17,"494f4e",true)
	for z in [-1.4,1.2,3.1]: block(10.5,-.6,z,11,.18,.18,"93533b")
	fixture(8,-H,1,true)
	backup = g.box(7,-2,-2.7,1.3,1.64,.43,"6d6d59")
	led = g.box(7,-1.99,-2.45,.47,.28,.05,"f6953e",false,true)
	sign_at(7,-1.53,-2.46,"РЕЗЕРВ   /   E",27)
	block(10,-2.63,-2.45,2.7,1.5,.92,"784f35",true)
	# Computer faces the aisle in the eastern classroom.
	desk(23.5,H,-7.14,false)
	laptop = g.box(23.5,H+1.09,-7.38,.95,.58,.085,IRON)
	block(23.5,H+.83,-7.08,.96,.05,.6,IRON)
	block(23.5,H+1.1,-7.328,.88,.5,.02,"173849",false,true)
	sign_at(23.5,H+1.1,-7.302,"●  МОНИТОР   /   E",17)
	for i in 4: block(23.5,H+.86,-7.25+i*.08,.74,.01,.05,"56616a")
	block(4.91,2.967,2.3,.056,.335,2.25,IRON)
	sign_at(4.87,2.967,2.3,"КОРИДОР   →",31,-PI/2)
	sign_at(3.61,2.3,.14,"КАМЕРЫ    →\nЭТАЖ  2",39)
	sign_at(3.61,1.75,.14,"РЕЗЕРВ  •  ПОДВАЛ",22)

var outage = -1
func lighting(level):
	if level==outage: return
	outage = level
	for i in wing_lamps.size():
		var live = level==0 or (level==1 and i%3==0)
		wing_lamps[i].visible = live
		fixtures[i].visible = live

var relays=[]
var fuse
var keycard
func extension():
	# Side wing, accessed through the gym and from the two corridors.
	for y in [0.0,H]:
		block(35,y-.1,-2,12,.2,14,"576568",true)
		block(35,y+1.6,-9,.14*86,3.2,.15,WALL,true)
		block(35,y+1.6,5,12,3.2,.15,WALL,true)
		block(41,y+1.6,-2,.15,3.2,14,WALL,true)
		partition(35,41,y,"ИНВЕНТАРЬ" if y==0 else "АРХИВ")
		block(35,y+1.6,-1.45,.32,3.2,1.82,WALL,true)
		for a in [30.1,33.9]: block(a,y+1.6,0,2.2,3.2,.14,WALL,true)
		block(32,y+2.82,0,1.6,.76,.14,WALL,true)
		block(32,y+2.8,.1,2.22,.39,.06,IRON)
		sign_at(32,y+2.8,.15,"РАЗДЕВАЛКА" if y==0 else "МУЗЫКА",29)
		for x in [30.8,33.6]: window(x,y,-8.88)
		for z in [-4,3]: fixture(32,y,z,true)
		fixture(38,y,3)
		for x in [30,33,36,39]:
			block(x,y+1.3,4.85,2.3,1.5,.09,PAINT)
			for i in 4: block(x-.81+i*.54,y+1.3,4.78,.44,.68,.03,"bdba94")
	# Banks of lockers with louvres and brass handles.
	for i in 9:
		var z = -3.1-i*.61
		block(29.48,1,z,.7,2,.59,"365662",true)
		for j in 4: block(29.84,1.76-j*.065,z,.03,.025,.36,IRON)
		block(29.88,1.12,z+.19,.08,.17,.04,"eab664")
	for x in [31.25,33.4]:
		block(x,.45,-5,.55,.09,4,WOOD,true)
		for z in [-3.35,-6.65]: block(x,.2,z,.36,.4,.1,IRON)
	desk(39.8,0,-2.3,false)
	block(38,1,-7.95,2,2,1.1,WOOD,true)
	for x in [37.88,38.12]: block(x,1,-7.35,.055,.25,.1,IRON)
	for i in 4:
		var hoop = g.mount(g,MeshInstance3D.new())
		hoop.mesh = TorusMesh.new()
		hoop.mesh.inner_radius=.49
		hoop.mesh.outer_radius=.52
		hoop.position=Vector3(35.32+i*.08,.52,-5.5)
		hoop.rotation.z=PI/2
		hoop.material_override=StandardMaterial3D.new()
		hoop.material_override.albedo_color=Color(["ed7055","ebbc37","3179a6","df5441"][i])
	block(39.8,1,-5.3,.57,.45,1.26,"ad633a",true)
	for x in [39.57,40.03]:
		for z in [-5.7,-4.9]: block(x,.42,z,.094,.84,.094,IRON)
	var green = school_balls[0].duplicate()
	g.add_child(green)
	green.position=Vector3(38,2.19,-7.84)
	green.get_child(0).material_override=StandardMaterial3D.new()
	green.get_child(0).material_override.albedo_color=Color("69d947")
	school_balls.append(green)
	fuse = g.box(39.8,.91,-2.1,.35,.21,.23,"ffb43f",true,true)
	block(39.8,1.37,-2.56,1.42,.51,.04,IRON)
	sign_at(39.8,1.37,-2.526,"РЕЗЕРВ\nII   •   I   •   III",24)
	block(39.8,1.07,-2.56,.04,.55,.04,IRON)
	# Piano and archive
	block(32,H+.66,-7.55,3,1.32,.56,IRON,true)
	for i in 34:
		block(30.68+i*.08,H+.81,-7.1,.074,.05,.42,"efdfcf")
		if i%7 not in [2,6]: block(30.72+i*.08,H+.86,-7.17,.041,.07,.25,IRON)
	for x in [36,40]:
		block(x,H+1,-5,1,2,6,WOOD,true)
		for i in 17:
			for j in 3: block(x+sign(38-x)*.53,H+.42+.61*j,-7.8+i*.35,.14,.53,.31,["4d6053","763e31","cebe9b"][(i+j)%3])
	desk(38,H,-6,false)
	keycard=g.box(38,H+.85,-5.9,.45,.05,.34,"f8de93",true,true)
	# Basement machine hall
	block(22,-3.5,1,12,.2,8,"455052",true)
	for z in [-3,5]: block(22,-1.8,z,12,3.2,.16,"494f4e",true)
	block(28,-1.8,1,.18,3.2,8,"455052",true)
	for x in [10,14,18,22,26]:
		block(x,-1.8,-2.85,.35,3.2,.32,IRON,true)
		block(x,-1.8,4.82,.35,3.2,.32,IRON,true)
		if x>16:
			fixture(x,-H,1,true)
			block(x,-2.42,-1.67,2.4,1.96,1.16,PAINT,true)
			for j in 8: block(x,-1.94-.09*j,-1.07,1.71,.04,.06,IRON)
			relays.append(g.box(x,-1.89,-.97,.56,.45,.16,"d5572d",true,true))
			sign_at(x,-1.89,-.875,str(relays.size()),44)
	for j in 5: block(17,-.55,2+j*.45,21,.18,.19,"995c3e")
	for x in [18.12,28.88]:
		block(x,H+.63,-4.5,.04,1.26,8.94,PAINT)
		block(x,H+1.28,-4.5,.06,.044,8.94,WOOD)
		for z in [-2,-4,-6]:
			block(x,H+2,-0.2+z,.09,1.19,.94,WOOD)
			block(x,H+2,-0.2+z,.105,1.1,.85,"e3cf9d")
			for i in 6: block(x,H+2.35-.13*i,z-.2,.114,.036,.52,PAINT)
	for x in [19.9,27.1]:
		block(x,H+1.12,-8.44,1.55,2.24,.56,WOOD,true)
		for j in 4:
			block(x,H+.38+j*.48,-8.1,1.53,.06,.24,IRON)
			for i in 9: block(x-.57+i*.14,H+.59+j*.48,-8.12,.12,.34,.16,["883737","394f59","d5b683"][(i+j)%3])
	for x in [20,21.76,25.24,27]:
		for z in [-2.7,-4.52,-6.34]:
			block(x+.27,H+.83,z,.39,.05,.25,"3c6262")
			block(x+.27,H+.86,z,.16,.012,.08,"ede3ce")
	for x in [18.22,28.78]:
		for z0 in [-6,-4,-2]:
			for d in [-.48,.48]: block(x,1.4,z0+d,.12,2.8,.07,WOOD)
			for i in 11: block(x, .24+i*.22,z0,.078,.05,.97,"cd995a")
	for i in 2:
		var z = [-8.35,-.61][i]
		g.box(21.1,2.5,[-8.67,-.29][i],1.64,1,.08,"efe9da").get_child(0).hide()
		for j in 16:
			var a = TAU*j/16
			var x = 21.1+.267*cos(a)
			var zz = z+.267*sin(a)
			var rim=g.box(x,2.17,zz,.029,.03,.029,"cd4924")
			rim.get_child(0).hide()
			block(x,2,zz,.012,.32,.012,"faf2de")
