shader_type canvas_item;
render_mode unshaded;
uniform sampler2D plate : source_color,filter_linear;
uniform vec2 drift;
void fragment(){
	vec2 uv=(UV-.5)*.964+.5+drift;
	vec3 c=texture(plate,uv).rgb;
	float lamp=1.-smoothstep(.015,.115,length((uv-vec2(.799,.427))*vec2(1.6,1.)));
	float pulse=sin(TIME*1.27)*.11+sin(TIME*3.2)*.044;
	float dip=smoothstep(.969,1.,sin(TIME*.61))*smoothstep(.12,.66,sin(TIME*9.3));
	c.r+=lamp*(.088+pulse*.36);
	c.r*=1.-lamp*dip*.83;
	float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))+floor(TIME*16.)*.011));
	c*=.96-.58*smoothstep(.32,.76,length(UV-.5));
	c+=(grain-.5)*.033;
	COLOR=vec4(c,1.);
}
