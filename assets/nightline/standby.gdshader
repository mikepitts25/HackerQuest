shader_type canvas_item;
render_mode unshaded;

// The panel looks into the first photograph on the platform sheet.
// Preserve the lamp, desk and mural when the available height changes.
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform float height_ratio = 1.0;
uniform float lamp = 0.;
uniform float radio = 0.;
uniform float vending = 0.;
uniform bool street = false;
uniform float room_top = .09;
uniform bool blackout = false;
uniform bool tripped = false;

float glow(vec2 p, vec2 center, vec2 scale) {
	vec2 d = (p - center) / scale;
	return exp(-dot(d, d));
}

void fragment() {
	float zoom = clamp(height_ratio, 1., 1.56);
	vec2 p = (UV - .5) * vec2(1., height_ratio) / zoom + .5;
	float pink = vending * glow(p, vec2(.02, .78), vec2(.38, .56));
	if (street) {
		// Lightweight veil over the real 3D room during the captured pulse.
		pink = vending * glow(UV, vec2(.02, .38), vec2(.36, .116));
		float shade = .04 + .89 * smoothstep(.45, .64, UV.y) + .94 * (1.-smoothstep(room_top - .04, room_top + .09, UV.y));
		COLOR = vec4(mix(vec3(.027,.043,.11), vec3(.92,.10,.53), pink), min(.98,shade + (blackout ? .52 : 0.)));
	} else {
		float margin = min(p.y, 1. - p.y);
		p.y = clamp(p.y, 0., 1.);
		vec3 photo = texture(sheet, .004 + p * .492).rgb;
		float gray = dot(photo, vec3(.27,.60,.13));
		float desk = glow(p, vec2(.74, .57), vec2(.14,.24));
		vec3 cold = gray * vec3(.23,.48,.74) + vec3(.015,.018,.060);
		vec3 light = mix(cold, photo, lamp * (1. - desk));
		light += lamp * glow(p, vec2(.27,.49), vec2(.15,.22)) * vec3(.18,.05,.0);
		light = mix(light, photo + vec3(.05,.4,.36), desk * radio);
		light += vec3(.67,.14,.37) * pink;
		if (tripped) { light *= .48; }
		float fade = height_ratio > 1.56 ? 1. - smoothstep(0., .052, margin) : 0.;
		COLOR = vec4(mix(light, vec3(.027,.043,.11), fade), 1.);
	}
}
