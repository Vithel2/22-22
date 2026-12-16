shader_type canvas_item;
render_mode unshaded;
uniform float amount;
void fragment(){
	float edge=smoothstep(.14,.7,length(UV-.5));
	COLOR=vec4(.005,.009,.013,edge*amount*.54);
}
