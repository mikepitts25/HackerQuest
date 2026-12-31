// One offset impact per paving cell. The ring and its echo are world-locked
// so camera travel never drags the pattern. Zero intensity is fully static.
uniform float rainfall : hint_range(0.,1.) = 0.;

float impact(vec2 point) {
	if (rainfall<=0.) return 0.;
	vec2 tile = point*1.14;
	vec3 k = fract(vec3(floor(tile).xyx)*vec3(.1031,.103,.0973));
	k += dot(k,k.yzx+33.33);
	vec3 seed = fract((k.xxy+k.yzz)*k.zyx);
	float clock = TIME*(.705+.56*seed.z)+seed.x;
	float t = fract(clock);
	vec2 local = fract(tile)-.5-(seed.yz-.5)*.484;
	float d = length(local);
	float strength = step(fract(seed.z+floor(clock)*.61803),rainfall*.79);
	float ring = 1.-smoothstep(.004,.023,abs(d-t*.295));
	float echo = 1.-smoothstep(.003,.016,abs(d+.086-t*.295));
	float centre = (1.-smoothstep(.009,.058,d))*(1.-smoothstep(0.,.157,t));
	return (ring+.39*echo+centre)*smoothstep(.012,.083,t)*(1.-smoothstep(.19,.88,t))*strength;
}
