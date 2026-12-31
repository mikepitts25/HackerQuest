shader_type canvas_item;
render_mode unshaded;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D place : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 crop;
uniform vec4 street;
uniform vec4 accent : source_color;
uniform float ratio = 2.;

void fragment() {
	vec2 p = vec2(UV.x*ratio,UV.y);
	float line = p.x + (UV.y-.5)*.094;
	vec3 person = texture(face,crop.xy+crop.zw*clamp(p,.002,.998)).rgb;
	float width = max(ratio-.902,.01);
	vec2 bg = vec2((p.x-.902)/width,UV.y);
	bg = (bg-.5)*vec2(min(width,1.),min(1./width,1.))+.5;
	vec3 city = texture(place,street.xy+street.zw*clamp(bg,.003,.997)).rgb;
	vec3 night = vec3(.022,.038,.11);
	vec3 sky = mix(city,night,.18+.78*smoothstep(.04,.66,UV.y));
	float stripe = 1.-smoothstep(.006,.009,abs(line-.973));
	vec3 result = mix(person,sky,smoothstep(.969,.975,line));
	result = mix(result,accent.rgb,stripe);
	float punch = length(vec2(line-.973,fract(UV.y*16.)/16.-.03125));
	result = mix(night,result,smoothstep(.011,.015,punch));
	float cut = min(p.x,ratio-p.x)+min(UV.y,1.-UV.y);
	COLOR = vec4(result,smoothstep(.037,.041,cut));
}
