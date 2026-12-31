shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, fog_disabled;
uniform float beat;
uniform vec3 tint : source_color;
uniform float side;

void vertex() {
	float t = 1.-UV.y;
	float swing = sin(beat*.392699 + side*2.);
	VERTEX.x = side*(t*(5.78+.74*swing)+VERTEX.x*(.069+t*.97));
	VERTEX.y = -t*(2.94+side*VERTEX.x*.186);
	VERTEX.z = t*(8.6+VERTEX.x*.18);
}
void fragment() {
	float t = 1.-UV.y;
	float cut = pow(clamp(1.0-abs(UV.x*2.-1.),0.,1.),.45);
	float rays = .5+.5*cos((UV.x+.051*sin(beat*.785398))*31.4159);
	float wave = pow(rays,15.);
	ALBEDO = tint*(1.12+.86*wave);
	ALPHA = (.096+.62*wave)*pow(1.-t,1.29)*cut;
}
