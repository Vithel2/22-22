shader_type canvas_item;
render_mode unshaded;
float hash(vec2 p){
 return fract(sin(dot(p,vec2(127.1,311.7)))*43758.545);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float mist(vec2 p){
 return noise(p)*.54+noise(p*2.11)*.27+noise(p*4.17)*.13+noise(p*9.)*.06;
}
void fragment(){
 vec2 p=(UV-vec2(.713,.415))*vec2(1.777,1.);
 float d=length(p);
 float t=TIME*.03;
 float n=mist(p*vec2(3.,12.)+vec2(t,.2));
 float m=mist(p*vec2(6.,21.)-vec2(t*1.6,n));
 float g=hash(floor(FRAGCOORD.xy)+floor(TIME*16.));
 float h=smoothstep(.38,.85,UV.y);
 vec3 col=vec3(.016,.019,.025)+vec3(.49,.061,.041)*exp(-d*2.95)*(.18+n+m);
 col+=vec3(.62,.071,.02)*exp(-abs(d-.205)*12.)*(m*.75+.16);
 col=mix(col,vec3(.96,.27,.175)+.07*n,1.-smoothstep(.202,.206,d));
 col*=.42+smoothstep(.15,.65,n*.7+m*.3)*.64;
 col*=1.-.95*smoothstep(.54,.975,UV.y);
 col*=smoothstep(.06,.52,UV.x);
 col+=(g-.5)*.055;
 COLOR=vec4(col,1.);
}
