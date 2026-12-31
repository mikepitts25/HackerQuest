shader_type canvas_item;
render_mode unshaded;

// All four vertices retain their drop's home position in a 720 x 1280
// reference frame. UV stores its depth and opacity. Motion wraps off screen.
uniform vec2 area = vec2(720.0, 1280.0);
uniform float strength : hint_range(0, 1) = 1.0;
uniform bool morning = false;
varying vec2 shape;

void vertex() {
	int corner = VERTEX_ID % 4;
	float id = float(VERTEX_ID / 4);
	shape = vec2(corner == 1 || corner == 2 ? 1.0 : -1.0, corner > 1 ? 1.0 : -1.0);
	vec2 start = VERTEX / vec2(720.0, 1280.0) * area;
	float z = UV.x;
	if (morning) {
		float x = mod(start.x + TIME * (10.0 + z * 22.0), area.x);
		float y = mod(start.y - TIME * 18.0 * z + 11.0 * sin(TIME + id), area.y);
		float a = max(0.0, sin(TIME * z + id * 13.0) * 0.42) * (1.0 - y / area.y);
		VERTEX = vec2(x,y) + shape * (2.3 * z + 0.6);
		COLOR *= vec4(1.0, 0.85, 0.56, id < 45.0 ? a : 0.0);
	} else {
		float y = mod(start.y + TIME * (335.0 + 642.0 * z), area.y + 48.0);
		float gust = .25*sin(TIME*.34)+.74*sin(TIME*.894);
		float slope = .141+.116*strength+.082*gust;
		float x = mod(start.x-y*slope+gust*(y-area.y*.45)*.059,area.x+32.)-16.;
		vec2 trail = vec2(slope, -1.0) * (22.+strength*11.) * z;
		VERTEX = vec2(x,y) + trail * (shape.y * 0.5 + 0.5);
		VERTEX += vec2(1.0,slope)*shape.x*(.81*z+.524);
		COLOR *= vec4(0.69,0.95,1.0,UV.y*(.34+strength)*1.138);
	}
}

void fragment() {
	float edge = morning ? length(shape) : max(abs(shape.x), pow(abs(shape.y), 7.0));
	COLOR.a *= 1.0 - smoothstep(morning ? 0.45 : 0.0, 1.0, edge);
}
