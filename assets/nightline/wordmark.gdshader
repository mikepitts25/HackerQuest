shader_type canvas_item;
render_mode unshaded;

// Register the original vector inks in two offset color passes. A single
// traveling reflection on entry is driven by the title, never by a clock.
uniform float glint = -1.;
void fragment() {
	vec4 front = texture(TEXTURE, UV);
	float left = texture(TEXTURE, UV + vec2(.006, -.012)).a;
	float right = texture(TEXTURE, UV + vec2(-.006, -.011)).a;
	vec3 ink = mix(vec3(1.,.98,1.),vec3(.75,.85,1.),smoothstep(.20,.44,UV.y));
	if (front.g > front.r) {
		ink = mix(vec3(.29,1.,1.), vec3(.024,.77,1.), smoothstep(.5,.91,UV.y));
	} else if (front.b < .55) {
		ink = vec3(1.,.21,.61);
	}
	float streak = 1. - smoothstep(.0,.13,abs(UV.x + .21 * UV.y - glint));
	ink += vec3(.50,.28,.22) * streak;
	vec3 rim = mix(vec3(.14,.55,.95),vec3(1.,.10,.54),right);
	COLOR = vec4(mix(rim,ink,front.a),max(max(left,right), front.a));
}
