shader_type canvas_item;
render_mode unshaded, blend_add;

// Low amber light above the bay, broken by the slats of the railway bridge.
// Drawn behind the HUD on clear mornings only. A fixed sky in quiet mode.
uniform bool still = false;

void fragment() {
	vec2 p = UV - vec2(1.38,-.16);
	float t = still ? 0. : TIME*.16;
	float a = p.x/(p.y+.067);
	float w = sin(a*15.0+t*.47) + .36*sin(a*63.-t*.32) + .18*sin(a*143.+t*.21);
	float louvre = smoothstep(-.8,1.1,w);
	float sun = clamp(1.0-length(p*vec2(.48,1.03)),0.,1.);
	float rays = (.4+louvre*.67)*sun*sun;
	COLOR = vec4(1.,.674,.32,rays*.336);
}
