shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://assets/nightline/tide/drizzle.gdshaderinc"
uniform float wind;
uniform bool morning;
varying vec2 world;

float random(vec2 p) {
	vec3 b = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	b += dot(b,b.yzx+33.33);
	return fract((b.x+b.y)*b.z);
}

void vertex(){
	world = VERTEX.xz;
}

void fragment() {
	vec2 deck = vec2(world.x-world.y,world.x+world.y)*.707107;
	vec2 panel = vec2(deck.x*.56,deck.y*3.1);
	panel.x += mod(floor(panel.y),3.)*.358;
	float grain = random(floor(deck*vec2(4.,190.)));
	float board = random(floor(panel));
	vec2 cut = min(fract(panel),1.-fract(panel));
	float rim = smoothstep(.006,.021,min(cut.x*3.,cut.y));
	float wet = smoothstep(-.83,1.1,sin(2.64*deck.x+grain*.36)+cos(3.21*deck.y)+board*.36);
	vec3 wood = mix(vec3(.032,.039,.061),vec3(.123,.067,.039),board);
	ALBEDO = wood*(.78+grain*.41)*(.36+.64*rim);
	ROUGHNESS = morning?.63:mix(.57,.231,wet);
	vec2 tide = deck+vec2(.107*(grain-.5),0.);
	vec3 spill = vec3(.064,.63,.88)*.179/(1.+.416*abs(tide.y+5.73));
	spill += vec3(.916,.368,.096)*(.072+.122*grain)/(1.+2.34*pow(abs(tide.x-.38),2.)+.125*abs(tide.y));
	spill += vec3(.063,.48,.77)*.115*pow(max(0.,cos(tide.x*3.281+sin(wind)*.1)),4.);
	EMISSION = spill*(morning?.156:.793)*(.41+.58*wet)*rim;
	EMISSION += vec3(.132,.319,.41)*impact(world)*(.25+.75*wet);
}
