shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, fog_disabled;

uniform float drift;
uniform vec3 ink : source_color = vec3(.96,.85,.66);

void fragment(){
	float y = 1.-UV.y;
	float phase = y*6.-drift;
	float x = (UV.x-.5)*2.1-.29*y*y-.33*sin(phase)*y;
	float a = x+.15*y*cos(y*10.+phase*.63);
	float b = x-.24*y*sin(y*13.-drift*1.35);
	float trail = exp(-a*a/(.012+.036*y))*(.46+.33*sin(phase*2.6));
	trail += exp(-b*b/(.004+.028*y))*(.46+.28*cos(phase*3.1));
	trail += exp(-x*x/(.025+.32*y*y))*.21;
	float envelope = (1.-smoothstep(.15,.98,y))*smoothstep(.0,.13,y);
	ALBEDO = ink;
	ALPHA = trail*envelope*.63;
}
