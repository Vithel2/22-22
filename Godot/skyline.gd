extends Control
var rng = RandomNumberGenerator.new()
func _draw():
	rng.seed = 2222
	for layer in 3:
		var ink = [Color("360e13"),Color("1c0b10"),Color("08090d")][layer]
		var base = 424+layer*64
		for i in 136:
			var x = 384+i*7
			var h = rng.randf_range(18,82)+abs(x-910)*0.24+layer*6
			var top = base-h+sin(x*.012)*31
			draw_rect(Rect2(x-4,top+0.77*h,9,390),ink)
			var root = Vector2(x,base+65)
			draw_line(root,Vector2(x,top),ink,2)
			for k in 24:
				var r = (k+1)/24.0
				var w = h*r*rng.randf_range(.07,.22)
				var v = Vector2(x,top+r*h*0.84)
				draw_line(v,v+Vector2(w,h*.085),ink,1+r*4)
				draw_line(v,v+Vector2(-w,h*.085),ink,1+r*4)
		draw_rect(Rect2(0,base+29,1383,350),ink)
	var black = Color("07080c")
	for x in [749,1136]:
		var y = 201 if x==749 else 91
		draw_line(Vector2(x,y),Vector2(x-10,590),black,8)
		for j in [0,29]:
			draw_line(Vector2(x-35,y+10+j),Vector2(x+35,y+10+j),black,5)
			for a in [-26,26]: draw_rect(Rect2(x+a,y+2+j,5,9),black)
	for offset in [-26,26]:
		for j in [0,29]:
			for n in range(-50,100):
				var pts = PackedVector2Array()
				for k in [n,n+1]:
					var r=k/80.0
					pts.append(Vector2(749+offset+387*r,204+j-r*110+abs(sin(PI*r))*(50+offset*.47+j*.27)))
				draw_line(pts[0],pts[1],black,1.35,true)
