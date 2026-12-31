shader_type spatial;
render_mode unshaded, cull_back;
uniform int edition = -1;
uniform float phase;
uniform float accent;

void fragment() {
	vec2 p = (UV-.5)*vec2(1.46,1.);
	float t = phase*.392699;
	float d = length(p);
	float a = atan(p.y,p.x+.0001);
	float shaft = pow(.5+.5*sin(p.x*21.+p.y*5.+sin(t)),4.);
	float gauge = 1.-smoothstep(.0,.053,abs(fract(d*6.)-.3));
	float sonar = exp(-8.*fract(d*2.-phase*.125));
	float sweep = pow(.5+.5*cos(a-t),18.);
	float dot1 = 1.-smoothstep(.016,.054,length(p+vec2(.296,.156)));
	float dot2 = 1.-smoothstep(.016,.054,length(p-vec2(.274,.189)));
	vec3 deep = vec3(.009,.015,.087);
	vec3 mist = vec3(.002,.338,.514);
	vec3 tone = edition==1 ? vec3(1.,.51,.072) : vec3(.091,.973,.983);
	vec3 water = mix(deep,mist,(.61+.19*shaft)*(1.-UV.y));
	water += tone*(.173*gauge+.219*sonar+.188*sweep+.097*shaft);
	water += (dot1+dot2)*tone;
	float trace = p.y+.113*sin(47.*p.x-t*4.)*exp(-47.*p.x*p.x)+.026*sin(31.*p.x+t);
	water += tone*(1.-smoothstep(.003,.017,abs(trace)))*(.69+accent*.31);
	ALBEDO = water*(1.-smoothstep(.355,.697,d));
}
