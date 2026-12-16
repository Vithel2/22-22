shader_type canvas_item;
render_mode unshaded;
uniform float amount;
uniform float blink;
void fragment(){
	float edge=smoothstep(.14,.7,length(UV-.5));
	float curve=pow(2.*UV.x-1.,2.)*.14;
	float top=mix(-.23,.59,blink)+curve*(1.-blink);
	float bottom=mix(1.23,.49,blink)-curve*(1.-blink);
	float lids=max(1.-smoothstep(top-.045,top+.045,UV.y),smoothstep(bottom-.045,bottom+.045,UV.y));
	COLOR=vec4(.005,.009,.013,max(lids,edge*amount*.54));
}
