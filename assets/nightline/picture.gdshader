shader_type canvas_item;
render_mode unshaded;

uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform vec4 tile;
uniform float height_ratio = 1.0;
uniform vec4 edge : source_color;

// Keep the central action in frame. A bounded crop lets very tall displays
// show larger faces without losing either sister at the terminus.
void fragment() {
	float zoom = clamp(1.0+(height_ratio-1.0)*.71,1.,1.32);
	vec2 p = (UV-.5)*vec2(1.,height_ratio)/zoom+.5;
	vec3 rgb;
	if (p.y>=0.0 && p.y<=1.0) {
		rgb = texture(sheet,tile.xy + tile.zw*p).rgb;
	} else {
		float rim = abs(p.y-clamp(p.y,0.,1.));
		vec3 bleed = vec3(0.);
		for (int i=0;i<9;i++){
			float f = float(i);
			vec2 s = vec2(p.x+(f-4.)*(.018+rim*.04),p.y<0.?f*.022:1.-f*.022);
			s = clamp(s,vec2(.01),vec2(.99));
			bleed += textureLod(sheet,tile.xy+tile.zw*s,2.).rgb;
		}
		float fade = smoothstep(0.,max(.001,(height_ratio/zoom-1.)*.5),rim);
		rgb = mix(bleed/27.+edge.rgb*.7,edge.rgb,fade);
	}
	COLOR = vec4(rgb,1.);
}
