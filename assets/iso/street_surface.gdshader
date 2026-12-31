shader_type spatial;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
render_mode unshaded;
#endif
uniform vec4 base_color : source_color = vec4(0.08, 0.09, 0.12, 1.0);
#include "res://assets/nightline/tide/drizzle.gdshaderinc"
uniform vec2 relay = vec2(-100.0);
uniform vec4 spill : source_color = vec4(1.0,0.42,0.18,1.0);
uniform sampler2D signs : source_color, repeat_disable, filter_linear;
uniform vec2 panel = vec2(0.0);
uniform bool daybreak = false;
uniform bool rainy = true;
// Walkways between the stalls are old freight lanes. Keep the paint in
// world space so the seams between pavement patches never move the markings.
uniform vec4 avenues = vec4(-200.);
uniform vec3 paint : source_color = vec3(.90,.59,.19);
varying vec2 world_xz;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 t=fract(p);
	t=t*t*(3.-2.*t);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),t.x),
		mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.,1.)),t.x),t.y);
}

#include "res://assets/nightline/shore/paving.gdshaderinc"

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 p = flagstone(world_xz);
	vec2 cell = floor(p);
	vec2 f = fract(p);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float grout = smoothstep(0.008, 0.032, edge);
	float wear = hash(cell);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// A single broken reflection on the compatibility renderer. No lighting
	// pass, no specular shadow sampling and no fractal noise per pixel.
	vec2 delta = world_xz-relay;
	vec2 slant = vec2(delta.x-delta.y,delta.x+delta.y)*.707107;
	float distance_fade = 1.-smoothstep(2.0,7.2,length(vec2(slant.x,slant.y+2.9)));
	vec2 uv = vec2(fract(slant.x*.16+wear*.086),clamp((slant.y+3.37)*.145,.025,.97));
	vec3 mural = texture(signs,(panel+.025+.95*uv)/vec2(2.,3.)).rgb;
	vec3 ground = mix(base_color.rgb,vec3(.048,.109,.14),.45)*mix(.4,1.,grout)*(.82+wear*.4);
	vec3 enamel = (mural*.38 + spill.rgb*.094)*distance_fade*(.14+wear*.44)*(rainy?1.0:.32);
	inlay(world_xz,f,wear,wear,grout,.41,ground,enamel);
	ALBEDO = ground + enamel;
#else
	float grain = hash(floor(world_xz*71.));
	vec2 d=world_xz-relay;
	vec2 pos=vec2(d.x-d.y,d.x+d.y)*.707107;
	float fine=noise(pos*vec2(6.7,51.9));
	float streak=noise(pos*vec2(1.1,14.2));
	float water = noise(world_xz*.55)*.6 + noise(world_xz*2.7)*.23 + fine*.09 + streak*.08;
	float wet = smoothstep(.44,.55,water) * (rainy?1.0:.24);
	vec3 paving = mix(base_color.rgb,vec3(.014,.036,.055),.55);
	ALBEDO = paving * mix(.4,1.05,grout) * (.8 + wear*.38 + grain*.14) * (1.-.33*wet);
	ROUGHNESS = mix(.76,.215,wet);
	METALLIC = wet * .22;
	float bands = smoothstep(.49,.65,streak*.54+fine*.29+grain*.17);
	vec2 r = pos+vec2((streak-.5)*.49+(fine-.5)*.37,(grain-.5)*.15);
	// Orthographic light trails under each platform. A broken color sample
	// from its illustration is far cheaper on phones than a second camera.
	float side = 1.-smoothstep(4.0,6.6,abs(r.x-.46));
	float falloff = side*(1.-smoothstep(2.4,8.0,abs(r.y+2.9)));
	vec2 xy = vec2(fract(r.x*.16),clamp((r.y+3.37)*.145,.025,.97));
	vec3 reflected = texture(signs,(panel+.025+.95*xy)/vec2(2.,3.)).rgb;
	float wid = abs(r.x)*1.45;
	float bell = (1.-smoothstep(.2,1.25,wid)) * (1.-smoothstep(.4,3.8,abs(r.y-1.6)));
	vec3 sky = vec3(.034,.12,.17) * noise(pos*vec2(.62,.085));
	vec3 light = sky + falloff*(reflected*.43+spill.rgb*.14) + vec3(.028,.705,.642)*bell;
	EMISSION = light * (.13+wet*.57+bands*.29) * (.35+grout*.65) * (.43+grain*.77);
	EMISSION += light * bands * wet * .52;
	EMISSION += vec3(.128,.247,.347)*impact(world_xz)*(.152+.848*wet)*grout;
	inlay(world_xz,f,wear,grain,grout,wet,ALBEDO,EMISSION);
	SPECULAR = .31;
#endif
	if (daybreak) {
		float a = world_xz.x + world_xz.y * .37;
		float sunny = smoothstep(-.7,.3,sin(.84*a)-.23*sin(4.2*a));
		float flags = mix(.48,.97,grout)*(.69+wear*.51);
		vec3 blush = mix(vec3(.108,.113,.154),vec3(.364,.218,.14),sunny);
		ALBEDO = mix(ALBEDO,blush*flags,.76);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
		EMISSION = EMISSION*.45 + wet*(.15+bands*1.1)*vec3(.45,.227,.122)*sunny;
		ROUGHNESS = mix(.83,.37,wet);
#endif
	}
	vec2 near = min(abs(world_xz-avenues.xy),abs(world_xz-avenues.zw));
	float lane = min(near.x,near.y);
	float across = max(near.x,near.y);
	float along = near.x<near.y ? world_xz.y : world_xz.x;
	float asphalt = 1.-smoothstep(1.71,1.77,lane);
	float dash = (1.-smoothstep(.030,.059,lane)) * step(.37,fract(along*.56));
	float curb = 1.-smoothstep(.026,.06,abs(lane-1.715));
	float rim = 1.-smoothstep(.035,.056,abs(lane-1.88));
	float crossing = (1.-smoothstep(.54,.57,abs(across-2.61))) * step(.48,fract(lane*2.85+.22));
	float white = crossing * (1.-smoothstep(1.29,1.32,lane));
	float amber = max(dash*smoothstep(3.21,3.4,across),curb);
	vec3 road = mix(ALBEDO,ALBEDO*vec3(.41,.44,.53),asphalt);
	float age = .26+.32*wear;
	road = mix(road,paint,(amber+rim*.27)*age);
	ALBEDO = mix(road,vec3(.682,.839,.83), white*age);
}
