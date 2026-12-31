shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, fog_disabled;
uniform vec3 tint : source_color;
uniform bool floor_pool = false;

void fragment() {
	if (floor_pool) {
		vec2 uv = UV*2.-1.;
		float field = dot(uv,uv);
		float center = max(0.,1.-field);
		float repulse = 1.-smoothstep(.0,.092,abs(field-.34));
		ALBEDO = tint;
		ALPHA = center*center*.42+repulse*.19;
	} else {
		float d = abs(UV.x*2.-1.);
		float streak = 1.-smoothstep(.005,.206,d);
		float haze = 1.-smoothstep(.02,1.,d);
		ALBEDO = tint*(.6+streak*1.36)+vec3(.18,.26,.29)*streak;
		ALPHA = (streak*.67+haze*haze*.49)*UV.y;
	}
}
