shader_type spatial;
render_mode unshaded, cull_back;
uniform int edition = -1;
uniform float phase;
uniform float accent;

float ink_cloud(vec2 p) {
	float ring = length(vec2(fract(p.x)-.5,p.y));
	return (1.-smoothstep(.42,.5,ring))*(.84+.16*step(.5,fract(8.*ring)));
}

void fragment() {
	vec2 p = (UV-.5)*vec2(1.86,1.);
	float grain = fract(52.982*fract(dot(floor(UV*vec2(549.,268.)),vec2(.06711,.00584))));
	vec3 paper = mix(vec3(1.,.254,.083),vec3(1.,.87,.42),UV.y);
	float d = length(p+vec2(.08,.069+.036*sin(phase*.3927)));
	vec3 sun = edition==0 ? vec3(1.,.301,.002) : vec3(.91,.017,.041);
	paper = mix(paper,vec3(1.,.781,.343),.24*(.5+.5*cos(184.*d)));
	paper = mix(paper,sun,1.-smoothstep(.336,.341,d));
	paper += accent*.28*vec3(1.,.56,.02)*(1.-smoothstep(.34,.42,d));
	float mist = ink_cloud((p+vec2(phase*.009,0.)-vec2(.28,.195))*vec2(2.4,6.1));
	mist = max(mist,ink_cloud((p+vec2(-phase*.012,0.)-vec2(.178,.29))*vec2(1.76,3.8)));
	paper = mix(paper,vec3(1.,.652,.276),mist);
	float wave = .32+.047*cos(p.x*7.+phase*.19635)+.01*sin(p.x*22.);
	paper = mix(paper,vec3(.23,.022,.035),smoothstep(wave,wave+.006,p.y));
	paper = mix(paper,vec3(.026,.019,.066),smoothstep(.374,.383,p.y+.065*sin(p.x*8.-phase*.39)));
	ALBEDO = paper*(.92+.135*grain)*(1.-.18*dot(p,p));
}
