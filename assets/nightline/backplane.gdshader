shader_type canvas_item;
render_mode unshaded;

// Quiet circuit paper. Only the margins carry light so text stays on ink.
// Screen-space derivatives keep the dots clear at fractional phone scales.
void fragment() {
	vec2 step_px = max(fwidth(UV), vec2(.0001));
	vec2 p = (UV - .5) / step_px;
	vec2 film = vec2(fract(p.x / 24.), fract(p.y / 24.)) - .5;
	float dot_mask = 1. - smoothstep(.016, .058, length(film));
	float field = smoothstep(.1, .53, abs(UV.x - .5));
	vec2 a = (UV - vec2(.02, -.08)) * vec2(1.12,2.1);
	vec2 b = (UV - vec2(1.05, .86)) * vec2(1.6,1.9);
	vec3 ambient = vec3(.008,.102,.155) * max(0.,1. - length(a))
		+ vec3(.118,.032,.162) * max(0.,1. - length(b));
	float track = fract((p.x + p.y) / 160.);
	float ink = (1. - smoothstep(.0,.011, track)) * field;
	COLOR.rgb += ambient + vec3(.14,.29,.45) * (dot_mask * (.18 + .52*field) + ink * .12);
}
