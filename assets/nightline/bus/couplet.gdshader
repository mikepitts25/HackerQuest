shader_type canvas_item;
render_mode unshaded;
uniform sampler2D face_a : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D face_b : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 crop_a;
uniform vec4 crop_b;
uniform float ratio = 2.26;
uniform vec3 accent : source_color = vec3(.96,.54,.11);

void fragment(){
	float side = UV.x-.5+.132*(UV.y-.5);
	vec2 uv = vec2(UV.x*1.72+(side<0.?.071:-.791),.48+(UV.y-.5)*(1.72/ratio));
	uv = clamp(uv,vec2(.01),vec2(.99));
	vec4 a = texture(face_a,crop_a.xy+uv*crop_a.zw);
	vec4 b = texture(face_b,crop_b.xy+uv*crop_b.zw);
	vec3 paper = mix(a.rgb,b.rgb,step(.0,side));
	paper = mix(paper,vec3(.029,.031,.067),.72*smoothstep(.71,1.,UV.y));
	float seam = 1.-smoothstep(.006,.009,abs(side));
	paper = mix(paper,accent,seam);
	vec2 p = abs(UV-.5);
	float outside = smoothstep(.474,.478,p.x+(p.y-.50)/ratio);
	COLOR = vec4(paper,1.-outside);
}
