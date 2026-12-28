shader_type spatial;

// Paint the actual beveled face. Local coordinates stay attached to the
// head through every pose, including when the operator turns in profile.
uniform vec4 complexion : source_color;
uniform vec4 shadow_tint : source_color;
uniform vec4 cheek_tint : source_color;
uniform vec4 lip_tint : source_color;
uniform vec4 freckle_tint : source_color;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

float oval(vec2 p, vec2 radius, float softness) {
	vec2 d = p / radius;
	return 1.0 - smoothstep(1.0 - softness, 1.0, dot(d, d));
}

void fragment() {
	vec3 paint = complexion.rgb;
	if (local.z > 0.165) {
		vec2 p = vec2(abs(local.x), local.y);
		if (shadow_tint.a > 0.0) {
			vec2 lid = p - vec2(0.13, 0.010);
			lid.y -= lid.x * 0.18;
			paint = mix(paint, shadow_tint.rgb, oval(lid, vec2(0.067, 0.032), 0.66) * 0.97);
		}
		if (cheek_tint.a > 0.0) {
			vec2 cheek = p - vec2(0.14, -0.097);
			cheek.y -= cheek.x * 0.13;
			paint = mix(paint, cheek_tint.rgb, oval(cheek, vec2(0.073, 0.034), 1.0) * 0.72);
		}
		if (freckle_tint.a > 0.0) {
			vec2 q = p + vec2(0.0, sign(local.x) * 0.003);
			float dots = oval(q - vec2(0.086, -0.089), vec2(0.0048), 0.68)
				+ oval(q - vec2(0.107, -0.103), vec2(0.0058), 0.68)
				+ oval(q - vec2(0.132, -0.09), vec2(0.005), 0.68)
				+ oval(q - vec2(0.159, -0.099), vec2(0.006), 0.68)
				+ oval(q - vec2(0.173, -0.079), vec2(0.004), 0.68);
			paint = mix(paint, freckle_tint.rgb, dots * 0.82);
		}
		if (lip_tint.a > 0.0) {
			vec2 mouth = p - vec2(0.0, -0.118);
			mouth.y -= 4.0 * mouth.x * mouth.x;
			float top = oval(mouth - vec2(0.016, 0.004), vec2(0.031, 0.01), 0.33);
			float bottom = oval(mouth + vec2(0.0, 0.004), vec2(0.04, 0.014), 0.33);
			float crease = oval(mouth, vec2(0.047, 0.0045), 0.40);
			vec3 tint = lip_tint.rgb * (1.0 - 0.5 * crease);
			tint += vec3(0.22, 0.12, 0.12) * oval(mouth + vec2(0.0, 0.01), vec2(0.017, 0.0035), 0.65);
			paint = mix(paint, tint, max(max(top, bottom), crease));
		}
	}
	ALBEDO = paint;
	ROUGHNESS = 0.68;
}
