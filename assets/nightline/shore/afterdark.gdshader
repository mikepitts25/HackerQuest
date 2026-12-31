shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 high : source_color;
uniform vec3 low : source_color;
uniform vec3 ink : source_color;
uniform float beat;
uniform float lifted;
uniform float seed;

float cell(vec2 id) {
	vec3 p = fract(id.xyx * vec3(.1031,.1030,.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

vec3 towers(vec2 p, vec3 tint, float h) {
	float n = cell(vec2(floor(p.x),seed+1.));
	float top = 1.+h*n+n*n*1.04;
	float gap = 1.-step(.026,abs(fract(p.x)-.5));
	vec2 win = vec2(p.x*7.,p.y*6.);
	vec2 uv = abs(fract(win)-.5);
	float lit = (1.-step(.265,uv.x))*(1.-step(.16,uv.y));
	float office = cell(floor(win));
	vec3 light = mix(ink,vec3(.11,.75,.99),step(.51,n));
	float sign = step(.972,fract(p.x))*(1.-step(.045,abs(p.y-top+.751)));
	float roof = (1.-step(.026,abs(top-p.y)))*step(.89,n);
	vec3 block = vec3(.014,.023,.058)+tint*.27+gap*.024;
	block += light*(lit*step(.763,office)*office*.49+sign+roof*.5);
	return mix(tint,block,step(p.y,top));
}

void fragment() {
	vec2 p = vec2(UV.x-.5,1.-UV.y)*vec2(20.,13.);
	float bias = .84+.16*lifted;
	vec3 sky = mix(low,high,smoothstep(.48,6.27,p.y));
	float halo = length(p-vec2(-2.384,4.245));
	sky += ink*(.31*exp(-halo*1.47)+.4*exp(-abs(halo-.823)*23.));
	float disc = 1.-smoothstep(.735,.749,halo);
	float crescent = 1.-smoothstep(.633,.652,length(p-vec2(-2.091,4.379)));
	sky += mix(vec3(1.,.823,.57),ink,.31)*disc*(1.-crescent)*bias;
	vec2 pin = p*vec2(7.,6.);
	float star = cell(floor(pin));
	float sparkle = 1.-smoothstep(.025,.094,length(fract(pin)-.5));
	sky += step(.946,star)*sparkle*max(.01,.65+.34*sin(beat*.852+54.*star));
	float drift = p.x*1.6+p.y*1.9+beat*.083;
	sky += ink*(.03+.032*cos(drift))*exp(-abs(p.y-4.)*2.);
	sky = towers(p*vec2(2.4,1.21)+vec2(24.6,1.52),sky,3.8);
	sky = towers(p*vec2(1.48,1.)+vec2(.18,1.337),sky,1.815);
	ALBEDO = sky;
}
