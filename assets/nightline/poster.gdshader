shader_type canvas_item;
render_mode unshaded;

// Keep the art in proportion. On tall phones keep the train in frame,
// on tablets let the sides dissolve into ink.
uniform float width_ratio = 1.;
void fragment() {
	float fit = clamp(.89 / max(width_ratio, .001), 1., 1.24);
	vec2 p = (UV - .5) * vec2(width_ratio, 1.) * fit;
	vec3 art = texture(TEXTURE,clamp(p + .5, vec2(.001), vec2(.999))).rgb;
	float wide = smoothstep(1., 1.2, width_ratio);
	float wings = smoothstep(mix(.43,.36,wide), mix(.56,.50,wide), abs(p.x));
	float ends = smoothstep(.458, .50, abs(p.y));
	float bottom = smoothstep(.7, .965, UV.y);
	float sky = 1. - smoothstep(.04, .29, UV.y);
	vec3 night = vec3(.023,.026,.092);
	art = mix(art, night, max(wings, ends));
	art = mix(art, night, .92 * bottom + .22 * sky);
	COLOR = vec4(art,1.);
}
