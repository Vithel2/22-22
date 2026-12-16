shader_type canvas_item;
render_mode unshaded;
uniform float amount;
uniform float panic;
uniform float blink;
void fragment(){
	float edge=smoothstep(.14,.7,length(UV-.5));
	float curve=pow(2.*UV.x-1.,2.)*.14;
	float top=mix(-.23,.59,blink)+curve*(1.-blink);
	float bottom=mix(1.23,.49,blink)-curve*(1.-blink);
	float lids=max(1.-smoothstep(top-.045,top+.045,UV.y),smoothstep(bottom-.045,bottom+.045,UV.y));
	COLOR=vec4(mix(vec3(.005,.009,.013),vec3(.39,.004,.012),panic*(1.-lids)),max(lids,edge*(amount*.54+panic*.72)));
}
