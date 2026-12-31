shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 ink : source_color;
uniform float time = 0.0;

float speckle(vec2 p) {
	vec2 cell = floor(p);
	float h = fract(sin(dot(mod(cell,100.0),vec2(23.317,4.114)))*791.33);
	vec2 local = fract(p)-.5 + .32*vec2(cos(8.*h),sin(16.*h));
	float r = .032+.058*h;
	return smoothstep(.47,.99,h) * (1.-smoothstep(.0,r,length(local)));
}

void fragment() {
	vec2 p = (UV-.5)*16.;
	float focus = smoothstep(0.,2.85,length(p*vec2(1.,.876)));
	float dust = speckle(p*3.+vec2(.0,.067*time)) + .61*speckle(p*4.4+vec2(-.024,.103)*time);
	ALBEDO = vec3(.002,.009,.038)+ink*(.098*(1.-focus)+.51*dust);
	ALPHA = .986-.046*focus;
}
