shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform vec3 ink : source_color;
uniform float phase;
uniform float intensity = 1.0;

float grit(vec2 p) {
	return fract(52.982*fract(dot(p,vec2(.06711,.00584))));
}

void fragment() {
	vec2 p = UV-.5;
	float fleck = grit(floor(UV*vec2(54.,149.)));
	float ripple = sin(89.*p.y+sin(p.x*48.)*.5+phase*.785)*.5+.5;
	float r = length(p*vec2(.86,1.08));
	float falloff = 1.-smoothstep(.07,.462,r);
	float streak = .5+.5*cos(p.x*44.+fleck*.98);
	ALBEDO = ink;
	ALPHA = (.11+.20*streak*fleck+.06*ripple)*falloff*intensity;
}
