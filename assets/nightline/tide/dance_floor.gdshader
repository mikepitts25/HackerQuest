shader_type spatial;
render_mode unshaded, cull_back;
uniform float beat;
uniform float solo = 0.;
uniform vec3 ink_a : source_color = vec3(1.,.04,.42);
uniform vec3 ink_b : source_color = vec3(.07,.88,1.);
varying vec2 world;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}

void vertex() {
	world = VERTEX.xz;
}

void fragment() {
	vec2 p = vec2(world.x-world.y,world.x+world.y)*.7071068;
	vec2 d = abs(p-vec2(0.,-.16));
	vec2 tile = (p+vec2(.0,4.0))/.89;
	vec2 lattice = min(fract(tile),1.-fract(tile));
	float seam = min(lattice.x,lattice.y);
	float line = 1.-smoothstep(.007,.028,seam);
	float crack = hash(floor(p*vec2(11.,33.)));
	float speck = hash(floor(p*vec2(29.,92.)));
	float rough = .77+crack*.173+speck*.13;
	float inside = step(max(d.x/4.44,d.y/3.99),1.);
	float dist = length(p*vec2(.79,.52));
	float sweep = .5+.5*cos(dist*2.35-beat*1.570796);
	float square = hash(floor(tile));
	float stripe = .5+.5*cos((floor(tile.x)+.5)*.81+floor(tile.y)*.43+beat*.7854);
	vec3 violet = vec3(.115,.024,.6);
	vec3 color = mix(ink_a,ink_b,stripe);
	vec3 cold = vec3(.009,.007,.033);
	vec3 albedo = cold*(1.+square*.58)+.017*violet;
	albedo += (line*.034+square*.042)*violet;
	vec2 shine = p+vec2(.34*(crack-.5),0.);
	// The rows of the backline and the bell break up in the polished tile.
	float banks = pow(max(0.,cos(shine.x*4.25+.82*crack)),4.);
	float bell = 1./(1.+shine.x*shine.x*1.42+.143*pow(abs(p.y+3.),2.));
	albedo += ink_a*bell*(.291+speck*.18+crack*.16);
	albedo += ink_b*banks*(.102+.05*sweep)/(1.+.33*abs(d.x-3.63)+.136*abs(p.y+4.));
	albedo += color*inside*(.018+square*.031+sweep*.036+.51*line);
	albedo += violet*inside*sweep*.085;
	vec2 edge = abs(d-vec2(4.44,3.99));
	float diag = min(edge.x+step(4.03,d.y),edge.y+step(4.49,d.x));
	albedo += mix(ink_a,ink_b,step(0.,p.x*p.y))*(.91*exp(-diag*36.)+.085*exp(-diag*4.));
	// A circular pool of light follows the soloist's four-beat phrase.
	float ring = length(p);
	float program = sin(ring*16.-beat*3.141593);
	albedo += solo*(color*(.14+.09*program)*(1.-smoothstep(.0,2.4,ring))
		+ink_b*.88*exp(-53.*abs(ring-1.58-.084*cos(beat*3.141593))));
	albedo *= (1.-.24*line)*rough;
	ALBEDO = albedo;
}
