shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;
uniform float run_time = 0.0;
uniform vec3 ink : source_color = vec3(.2,.8,.82);
uniform float rain = 1.0;
varying vec3 local_point;

void vertex() {
	local_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = UV;
	float x = local_point.x-local_point.z;
	float t = run_time;
	float glow = max(0.0,1.0-uv.y);
	vec3 sky = mix(vec3(.015,.021,.085),ink*.62,pow(glow,2.0));
	float sweep = fract(x*.16+.3*uv.y-t*.093);
	sky += vec3(.27,.29,.26)*smoothstep(.59,.62,sweep)*(1.0-smoothstep(.71,.74,sweep));
	sky += vec3(.18,.22,.28)*(1.0-smoothstep(.0,.017,abs(.812-sweep)));
	// A strip of buildings moves with the glass. The lights are staggered
	// at the two ends of the car so adjacent panes don't mirror each other.
	float u = (x*.57+t*.17)*5.0;
	float slit = .68+.196*sin(floor(u)*31.65);
	float skyline = smoothstep(slit-.02,slit,uv.y);
	sky *= 1.0-.71*skyline;
	vec2 cell = fract(vec2(u,uv.y*8.0));
	float pane = (1.0-smoothstep(.22,.31,abs(cell.x-.5)))*(1.0-smoothstep(.13,.25,abs(cell.y-.5)));
	sky += vec3(.88,.301,.073)*skyline*pane*step(.0,sin(floor(u)*13.07+floor(uv.y*8.0)*37.41));
	// Short beads of water. Freeze at a single time for reduced motion.
	float lane = x*12.0+uv.y*.78;
	float noise = sin(floor(lane)*34.31);
	vec2 drop = vec2(fract(lane)-.5,fract(uv.y*.92-t*(.25+.14*noise)+noise*71.)-.5);
	float streak = 1.0-smoothstep(.008,.07,abs(drop.x));
	sky += rain*streak*smoothstep(-.17,.003,drop.y)*(1.0-smoothstep(.002,.021,drop.y))*.41;
	ALBEDO = sky;
}
