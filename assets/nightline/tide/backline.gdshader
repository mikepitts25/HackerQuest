shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float beat;
uniform vec3 ink_a : source_color = vec3(1.,.04,.42);
uniform vec3 ink_b : source_color = vec3(.07,.88,1.);
void fragment() {
	vec2 p = (UV-vec2(.5,.368))*vec2(8.43,6.43);
	float r = length(p);
	// Fit the projection to the masonry arch, whose centre is below
	// the projected bell. The light falls off before the inside rib.
	float vault = length(vec2(p.x,min(p.y-1.934,0.)));
	if (vault>3.97) discard;
	float angle = atan(p.y,p.x+.0001);
	float dust = pow(.5+.5*cos(p.x*19.+12.*sin(p.y*8.6+beat*.3927)),8.);
	vec3 light = mix(ink_a,ink_b,.5+.5*cos(angle*8.+beat*.392699));
	float waves = pow(.5+.5*cos(angle*136.+r*5.+beat*1.570796),6.);
	vec3 fog = (vec3(.155,.006,.492)+ink_a*.16)*exp(-r*.66);
	float halo = exp(-12.*abs(r-2.52))*.23+exp(-13.*abs(r-2.68))*.11;
	float rays = waves*(1.-smoothstep(.0,1.3,abs(r-2.84)))*.32;
	float v = pow(.5+.5*cos(p.x*18.+1.4*cos(beat*.7854)),11.);
	vec3 trail = vec3(.18,.015,.42)*v*smoothstep(1.7,3.8,p.y);
	ALBEDO = vec3(.006,.004,.023)+(fog*(1.+dust*.51)+light*(halo+rays)+trail)*(1.-smoothstep(3.2,3.98,vault));
}
