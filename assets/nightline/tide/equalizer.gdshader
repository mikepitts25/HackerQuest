shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float beat;
uniform vec3 ink_a : source_color = vec3(1.,.04,.42);
uniform vec3 ink_b : source_color = vec3(.07,.88,1.);

void fragment(){
	vec2 led = vec2(UV.x,1.-UV.y)*vec2(40.,8.);
	vec2 index = floor(led);
	float phase = index.x*.618 + beat*1.5707963;
	float a = .5+.5*sin(phase);
	float b = .5+.5*cos(phase*2.-index.x*.21);
	float h = 1.+floor((a*.53 + b*.31 + .15*cos(beat*6.2831853)+.15)*6.89);
	float light = step(index.y,h);
	vec2 gap = abs(fract(led)-.5);
	float dot_mask = (1.-smoothstep(.31,.43,max(gap.x,gap.y)));
	vec3 hue = mix(ink_b,ink_a,smoothstep(.03,.78,index.y/8.));
	ALBEDO = vec3(.01,.008,.036) + hue*dot_mask*(.06+light*.92);
}
