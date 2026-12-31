shader_type spatial;
render_mode unshaded, cull_back;
uniform int edition = -1;
uniform float phase;
uniform float accent;

float box(vec2 p, vec2 ext) {
	return 1.-step(.01,max(abs(p.x)-ext.x,abs(p.y)-ext.y));
}

void fragment() {
	vec2 uv = UV-.5;
	float lens = dot(uv,uv);
	uv *= (1.+.21*lens);
	float height = phase*.25;
	float wear = (fract(phase*.0625)>.955 && edition<0) ? .066*sin(floor(uv.y*29.)*11.41) : 0.;
	vec2 p = floor((uv+vec2(wear,.0))*vec2(36.,23.)+.5);
	vec2 q = vec2(abs(p.x),p.y-floor(sin(phase*1.5708)*.71+.5));
	vec3 tube = mix(vec3(.015,.006,.071),vec3(.146,.016,.26),1.-UV.y);
	float line = 1.-step(.5,abs(p.y-9.+floor(1.7*sin(height+p.x*.428))));
	vec3 paint = edition==0 ? vec3(.132,1.,.693) : vec3(1.,.141,.559);
	tube += vec3(.052,.15,.25)*line;
	float face = max(box(q,vec2(9.,3.)),box(q,vec2(7.,4.)));
	face = max(face,box(q-vec2(6.,-5.),vec2(1.,1.)));
	face = max(face,box(q-vec2(7.,-4.),vec2(1.,3.)));
	face = max(face,box(q-vec2(5.,-4.),vec2(1.,1.)));
	face = max(face,box(q-vec2(9.,1.),vec2(3.,.1)));
	face = max(face,box(q-vec2(11.,3.),vec2(1.,.1)));
	vec2 pupil = q-vec2(5.,-1.);
	float eye = box(pupil,vec2(1.,.1));
	if (fract(phase*.125)<.936) {
		eye = max(eye,box(pupil,vec2(.1,1.)));
	}
	float mouth = max(box(q-vec2(0.,1.),vec2(.2,.2)),box(q-vec2(1.,2.),vec2(.4,.1)));
	face *= 1.-max(eye,mouth);
	if (edition==1) {
		face = max(box(p,vec2(7.,8.))-box(p,vec2(5.,7.)),box(vec2(p.x-5.,p.y),vec2(2.,7.)));
		face += box(vec2(p.x,p.y-8.),vec2(13.,.1));
		float x = p.x+5.-floor(2.*cos(phase*.785));
		face = max(face,box(vec2(x,p.y),vec2(7.,.1)));
		face = max(face,box(vec2(x+abs(p.y)-6.,p.y),vec2(1.,4.)));
		paint = vec3(1.,.59,.024);
	}
	tube += (paint+accent*.15)*face;
	float scan = .935+.065*sin(409.*uv.y);
	ALBEDO = tube*scan*(1.-.824*lens);
}
