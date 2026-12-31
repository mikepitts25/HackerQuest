shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 ink : source_color;
uniform float beat;
uniform float lifted;
uniform bool water;
uniform float seed;

float pick(vec2 p) {
	return fract(52.982*fract(dot(p,vec2(.06711,.00584))));
}

void fragment() {
	vec2 p = (UV-.5)*vec2(20.,31.)+vec2(.0,4.26);
	float r = length(p);
	float wave = sin(beat*.788+p.y*54.+sin(p.x*37.+beat*.221)*.97);
	float jitter = pick(floor(p*vec2(12.,73.)));
	float wet = (.025+.046*wave+.062*jitter);
	vec3 surface = vec3(.005,.012,.038);
	float rift = abs(p.x);
	float bloom = exp(-.273*abs(p.y))*exp(-.201*rift);
	float angle = atan(p.y,p.x);
	float c = step(.314,fract(24.*angle/6.2832+beat*.03125));
	float rail = exp(-abs(r-3.71)*22.)*.61+exp(-abs(r-3.55)*45.)*.83*c;
	float slit = .14*step(.96,fract((p.x+.12*wave)*1.54));
	vec3 fleck = mix(ink,vec3(.07,.67,.95),.543+.42*cos(p.x*6.51+seed));
	surface += fleck*(slit+.082+wet)*(.65+.45*bloom);
	if (water) {
		surface += fleck*(max(0.,jitter+wave-1.42)*.77+.041);
		rail *= .13;
	} else {
		vec2 edge = abs(fract(p*1.2)-.5);
		surface *= 1.-.56*step(.493,max(edge.x,edge.y));
	}
	float pulse = lifted*exp(-abs(r-2.918-fract(beat*.25)*2.)*5.)*.46;
	surface += ink*(.093*bloom+rail+pulse);
	ALBEDO = surface;
}
