shader_type spatial;
render_mode unshaded, cull_back;
uniform float wind;
uniform bool morning;
varying vec3 world_p;
varying vec3 face;

float random(vec2 p) {
	vec3 b = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	b += dot(b,b.yzx+33.33);
	return fract((b.x+b.y)*b.z);
}
void vertex() {
	world_p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face = NORMAL;
}

void fragment() {
	vec3 far_color = morning?vec3(.976,.58,.253):vec3(.004,.064,.136);
	float depth = clamp((5.-world_p.x-world_p.z)/49.,0.,1.);
	vec3 bg = mix(vec3(.002,.011,.029),far_color,depth*depth*.93);
	float side = step(.71,abs(face.z));
	vec2 tiles = vec2(mix(world_p.z,world_p.x,side),world_p.y)*vec2(2.07,2.61);
	float lit = random(floor(tiles));
	float section = random(floor(tiles*.161));
	vec2 edge = abs(fract(tiles)-.5);
	float frame = 1.-smoothstep(.286,.44,max(edge.x*.877,edge.y*1.521));
	vec3 hue = mix(vec3(.076,.711,.904),vec3(1.,.452,.151),step(.8,lit));
	if (morning) hue = mix(hue,vec3(.85,.501,.27),.79);
	float amount = step(.767-.17*section,lit)*frame*(1.-abs(face.y));
	float neon = step(.928,section)*smoothstep(.734,.961,fract(tiles.y*.161))*(1.-abs(face.y));
	vec3 glass = bg*(.683+side*.54+section*.235)+vec3(.002,.005,.009);
	glass += (1.-depth*.58)*hue*(amount*lit*lit*.475+neon*.447);
	glass += far_color*(.11+.012*sin(wind));
	ALBEDO = glass;
}
