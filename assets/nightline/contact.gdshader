shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	vec2 d = (UV-.5)*2.;
	float alpha = clamp(1.-dot(d,d),0.,1.);
	ALBEDO = vec3(.001,.002,.006);
	ALPHA = alpha * alpha * .84;
}
