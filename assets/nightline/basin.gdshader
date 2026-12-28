shader_type spatial;
render_mode unshaded;
uniform bool daybreak = false;
uniform bool still = false;
uniform vec2 span;
uniform sampler2D flood : source_color, repeat_disable, filter_linear;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

void fragment() {
	vec2 p = vec2(world.x-world.y, world.x+world.y)*.7071;
	float t = still ? 0. : TIME*.53;
	float drift = sin(1.71*p.x+2.65*p.y+t*.81);
	float roll = sin(-.537*p.x+9.74*p.y-t*1.52+drift);
	float ripple = sin(2.16*p.x+31.0*p.y+drift*2.+roll*3.+t);
	vec2 edge = min(UV,vec2(1.)-UV)*span;
	float gap = min(edge.x,edge.y);
	float foam = 1.-smoothstep(.035,.249,gap + .055*drift+.04*ripple);
	vec3 water = vec3(.002,.021,.043)+vec3(.001,.026,.037)*(.47+.25*drift+.18*roll+.09*ripple);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	vec2 uv = fract(p*.073 + vec2(.021*roll + .032*ripple,.051*drift+.01*ripple));
	vec3 wreck = texture(flood,(vec2(1.,2.)+.03+.94*uv)/vec2(2.,3.)).rgb;
	water += vec3(.13,.25,.32)*wreck*(.64+.29*roll+.07*ripple);
#endif
	float glint = smoothstep(1.44,2.0,roll+.65*ripple+.35*drift);
	water += vec3(.046,.39,.42)*(glint + .74*foam);
	if (daybreak) {
		float path = 1.-smoothstep(.0,3.8,abs(mod(p.x+.34*p.y+.41*drift+.28*ripple,9.)-4.5));
		float gold = path*(.66+.23*roll+.13*ripple);
		vec3 sky = mix(vec3(.028,.233,.31),vec3(.817,.466,.26),gold);
		water = sky+water*.46+(.35+.82*path)*glint*vec3(1.,.786,.36)+vec3(.51,.68,.67)*foam;
	}
	ALBEDO = water;
}
