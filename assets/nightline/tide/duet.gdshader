shader_type canvas_item;
render_mode unshaded;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D place : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 crop;
uniform vec4 street;
uniform float ratio = 1.7;

// Two printing plates, cut on the same bias as the action buttons.
// Sample only inside the inset rectangles, even on a very tall phone.
void fragment() {
	vec2 fg = vec2(UV.x*ratio,UV.y);
	float edge = fg.x + .155 * fg.y;
	vec3 ink = texture(face,crop.xy+crop.zw*clamp(fg,.002,.998)).rgb;
	float width = max(ratio-.81,.01);
	vec2 bg = vec2((fg.x-.81)/width,UV.y);
	bg = (bg-.5)*vec2(min(width,1.),min(1./width,1.))+.5;
	vec3 city = texture(place,street.xy+street.zw*clamp(bg,.003,.997)).rgb;
	city = mix(city, vec3(.015,.035,.095), smoothstep(.16,.78,UV.y)*.96);
	vec3 result = mix(ink, city, smoothstep(.989,.994,edge));
	result = mix(result,vec3(1.,.51,.7),1.-smoothstep(.006,.010,abs(edge-.992)));
	result = mix(vec3(.019,.066,.12),result,smoothstep(.001,.004,abs(edge-1.012)));
	COLOR = vec4(result,1.);
}
