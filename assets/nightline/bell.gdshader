shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 tint : source_color = vec4(0.1, 0.9, 0.84, 1.0);
uniform float age = 0.0;
uniform bool threads = false;
varying vec3 local;

void vertex() {
	local = VERTEX;
	if (threads) {
		float drop = abs(VERTEX.y);
		float phase = drop * 7.0 + age * 2.3 + COLOR.r * 5.0;
		VERTEX.xz += vec2(sin(phase), cos(phase)) * drop * 0.09;
	} else {
		float wave = sin(atan(VERTEX.x + 0.0001, VERTEX.z) * 12.0 + 1.6 * age);
		VERTEX.y += wave * 0.062 * smoothstep(0.67,1.0,UV.y);
	}
}

void fragment() {
	if (threads) {
		float beam = pow(max(0.0,cos(local.y*11.0+age*2.2)),8.0);
		ALBEDO = tint.rgb * (0.87 + beam) + vec3(beam * .33);
		ALPHA = .85;
	} else {
		float edge = pow(clamp(1.0 - abs(dot(VIEW, NORMAL)),0.0,1.0),2.2);
		float a = atan(local.x+.0001, local.z);
		float rib = pow(max(0.0,0.5 + 0.5 * cos(a*12.0 + local.y * 1.5)),22.0);
		float rim = smoothstep(.925, .988, UV.y);
		float wave = pow(max(0.0,cos(age*2.8+UV.y*12.0+cos(6.0*a)*.28)),9.0);
		float biolum = min(1.0, edge*.84 + rim + rib*.56 + wave*.22);
		ALBEDO = tint.rgb * (.146 + .99*biolum) + vec3(.79,1.,.86) * (rim*.55 + edge*.25);
		ALPHA = .24 + .7*biolum;
	}
}
