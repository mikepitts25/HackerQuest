shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform float wind = 0.;
uniform bool ribbon = false;
uniform vec3 sunlight : source_color = vec3(1.,.79,.139);
varying vec3 paper;

void vertex() {
	paper = VERTEX;
	if (ribbon) {
		float drop = UV.y;
		float wave = drop*12. - wind*2.7 + COLOR.r*4.8;
		VERTEX.z += drop*.47*sin(wave);
		VERTEX.y += drop*(.214*sin(wave+.87) + .29*cos(wind*1.35));
		VERTEX.x += drop*.23*sin(wind*1.22+drop*7.9);
	} else {
		float tip = abs(UV.x*2.0-1.);
		float phase = wind*2.1 - tip*2.3 + UV.y*.61;
		VERTEX.y += tip*tip*.314*sin(phase)+.047*cos(wind*3.+paper.x*3.2)*UV.y;
		VERTEX.z += (.085+.105*tip)*sin(phase)*UV.y;
	}
}

float seam(float x, float width) {
	return 1.-smoothstep(.0,width,abs(x));
}

void fragment() {
	vec3 vermilion = vec3(1.,.114,.012);
	vec3 gold = sunlight*1.53+vec3(.11,.031,.006);
	if (ribbon) {
		float fold = .5+.5*cos(UV.y*20.-wind*2.7+COLOR.r*4.8);
		ALBEDO = mix(vermilion,gold,.08+.47*COLOR.r)*(.45+.71*fold);
	} else {
		float u = abs(UV.x*2.-1.);
		float v = UV.y;
		float foil = sin(paper.x*164.+cos(paper.y*175.))*sin(paper.y*123.);
		float warm = clamp(.97-u*.44-.43*v+.19*cos(u*4.+v*3.+wind*.54)+foil*.066,0.,1.);
		vec3 web = mix(vermilion,gold,warm);
		float edge = max(seam(v,.069),seam(v-1.,.061));
		float rib = max(seam(u,.016),seam(u-.216,.013));
		float panel = seam(fract(u*6.79+.5)-.5,.058);
		float brace = max(seam(v-.266-u*.167,.026),seam(v-.711+u*.247,.022));
		float frame = max(edge,max(rib,brace));
		float fleck = seam(length(vec2(fract(u*8.6)-.5,(v-.577)*3.11)),.167);
		web *= 1.-.49*panel;
		web += gold*(fleck*.65+.192*seam(v-.1,.061));
		web = mix(web,vec3(.511,.063,.012),frame*.91);
		web += vec3(.83,.29,.047)*seam(v-.035,.039);
		ALBEDO = web;
	}
}
