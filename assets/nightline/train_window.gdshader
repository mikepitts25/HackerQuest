shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float clock = 0.0;
uniform float dawn = 0.0;

float random(vec2 p) {
	return fract(sin(dot(p, vec2(88.12,47.41))) * 1795.19);
}

void fragment() {
	vec2 p = vec2(UV.x,1.0-UV.y);
	float sky = smoothstep(0.0,1.0,p.y);
	vec3 water = mix(vec3(0.001,0.017,0.07),vec3(0.0,0.58,0.63),sky);
	float sun = length((p-vec2(0.5,0.53))*vec2(1.37,1.0));
	vec3 morning = mix(vec3(1.0,0.42,0.19),vec3(0.099,0.32,0.54),smoothstep(.47,1.,sky));
	morning += vec3(1.0,0.72,0.43)*(exp(-6.0*sun)+2.0*(1.0-smoothstep(.094,.098,sun)));
	vec3 col = mix(water,morning,dawn);
	// The towers seen through glass are at three depths under the bay.
	for (int layer=0;layer<3;layer++) {
		float near_plane = float(layer) * 0.5;
		vec2 q = vec2((p.x+clock*.011*(1.+near_plane))*mix(17.0,8.0,near_plane),p.y);
		float key = floor(q.x);
		float high = .13 + .52 * random(vec2(key,near_plane))-.1*near_plane-.18*dawn;
		if (q.y<high && fract(q.x)<.94) {
			vec2 room = vec2(q.x*4., q.y*29.);
			vec3 tint = mix(vec3(.026,.12,.17),vec3(.001,.012,.048),near_plane);
			if (min(fract(room.x),fract(room.y))>.36 && random(floor(room))>.73) {
				tint = mix(vec3(.98,.47,.12),vec3(.22,.96,.93),random(floor(room*1.1)));
			}
			col = mix(col,tint,.64+.36*near_plane);
		}
	}
	float ripples = 0.5+0.5*sin(p.x*45.+sin(p.y*4.+clock*.34)*2.+sin(p.x*27.-clock*.56));
	col += vec3(.015,.22,.21)*pow(ripples,6.)*p.y*(1.-dawn);
	for (int i=0;i<2;++i) {
		vec2 grid = vec2(p.x*14.+clock*.07,p.y*11.-clock*(.3+.23*float(i)));
		vec2 id = floor(grid);
		float sparkle = 1.-smoothstep(.0,.043+.033*float(i),length(fract(grid)-vec2(.5+sin(clock*.9+id.x)*.18,random(id))));
		col += sparkle * vec3(.29,1.,.98) * (1.-dawn);
	}
	ALBEDO = col;
}
