shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float tick = 0.0;
uniform bool opened = false;
varying float lamp;

void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float offset = dot(at,vec3(1.411,4.1,.818));
	lamp = .784+.174*sin(tick*3.14159265+offset);
}

void fragment() {
	vec3 light = COLOR.rgb;
	if (opened) light = mix(light,vec3(1.,.71,.205),.338);
	ALBEDO = light*lamp*1.52;
}
