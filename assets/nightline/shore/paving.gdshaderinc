// The six railway stops use their seat index. The seventh finish belongs
// to the archive, which has no direct ticket. All slab cuts use world space.
uniform int district = -1;
uniform bool still = false;

vec2 flagstone(vec2 xz) {
	vec2 p = xz*vec2(1.26,1.98);
	if (district==1) {
		// Pairs of narrow clinker bricks, laid basketweave.
		vec2 block = xz*1.35;
		vec2 q = mod(floor(block),2.);
		bool across = q.x==q.y;
		return floor(block)*2.+fract(block)*(across ? vec2(1.,2.) : vec2(2.,1.));
	}
	if (district==2) return xz*vec2(.4,.72);
	if (district==3) return vec2(xz.x+xz.y,xz.x-xz.y)*.496;
	if (district==4) return xz*.928;
	if (district==5) {
		p = xz*vec2(.354,2.52);
		p.x += mod(floor(p.y),4.)*.296;
		return p;
	}
	if (district==6) return xz*.792;
	p.x += mod(floor(p.y), 2.0) * 0.5;
	return p;
}

float reed(float distance_to, float radius) {
	return 1.-smoothstep(.0,radius,abs(distance_to));
}

// Secondary colours are deliberately quieter than the player's navigation
// line. Luminance stays constant when the player turns off animation.
void inlay(vec2 xz, vec2 f, float wear, float chips, float joint,
		float reflectivity, inout vec3 paving, inout vec3 sheen) {
	vec2 d = abs(f-.5);
	float shine = .35+.65*reflectivity;
	float t = still ? 2.26 : TIME;
	if (district==0) {
		// Paired brass studs at the joints of the station's granite.
		float stud = reed(length(d-vec2(.423,.37)),.069);
		float bar = reed(abs(xz.y-38.16)-.128,.045);
		paving += vec3(.32,.147,.031)*(stud*.365+bar)*(.64+.36*chips);
		sheen += vec3(.41,.165,.029)*(bar*.68+stud*.19);
	} else if (district==1) {
		// Kiln marks, red lacquer, broken pools of warm lantern light.
		float fired = .54+wear*.56;
		paving = mix(paving,vec3(.113,.035,.038)*fired,.42+.29*wear);
		float pane = abs(fract((xz.x+.53*xz.y)*.115)-.5);
		float lamp = reed(pane,.336)*shine;
		sheen = sheen*vec3(1.,.633,.84)+vec3(.22,.038,.011)*lamp;
	} else if (district==2) {
		// Expansion joints and the yellow paint along the flood channel.
		float gully = abs(abs(xz.y-17.)-2.67);
		float stripe = reed(gully-.36,.09)*smoothstep(.09,.26,chips);
		float drain = step(.36,fract(xz.x*3.13))*reed(gully,.169);
		paving *= vec3(.97,.91,1.14)*(.86+.26*chips)*(1.-drain);
		paving += stripe*vec3(.452,.197,.021);
		float blue = .5+.5*cos(xz.x*.493+wear*.152);
		sheen = sheen*vec3(.451,.594,1.29)+vec3(.055,.016,.104)*blue*shine;
	} else if (district==3) {
		// Pearl slabs set on the diagonal, with fine seams of bright nickel.
		float nickel = reed(max(d.x,d.y)-.449,.015);
		float stone = .84+wear*.26;
		paving = paving*vec3(1.21,1.14,1.39)+stone*vec3(.024,.029,.071);
		paving += vec3(.291,.361,.438)*nickel*.26;
		sheen += (vec3(.079,.042,.148)*shine*wear+nickel*vec3(.035,.05,.083));
	} else if (district==4) {
		// Theatre linoleum. Two phosphor rails glow where the cable turns.
		float rail = min(abs(abs(xz.x-21.)-15.29),abs(abs(xz.y-19.)-14.11));
		float strip = reed(rail,.075);
		float corner = reed(d.x+d.y-.799,.032);
		float pearl = step(.816,d.x+d.y)*step(.71,wear);
		float bias = .5+.5*cos(xz.x*.313+xz.y*.21+t*.417);
		vec3 hue = mix(vec3(.056,.123,.48),vec3(.513,.027,.275),bias);
		paving = paving*vec3(1.16,.65,1.22)+hue*(.023+.041*wear+corner*.26);
		sheen = sheen*vec3(1.,.5,1.22)+hue*(.043+.132*wear+strip*.803+pearl*.23);
	} else if (district==5) {
		// Sealed planks, iron spikes and wet fibres along the grain.
		float fibre = hash(vec2(floor(xz.x*.64),floor(xz.y*71.)));
		float nail = reed(length((d-vec2(.456,.3))*vec2(6.7,1.)),.086);
		paving = mix(paving,vec3(.162,.069,.032)*(.69+wear*.53),.416);
		paving *= .79+.33*fibre;
		paving += vec3(.296,.259,.162)*nail;
		sheen = sheen*vec3(.91,.97,.923)+vec3(.159,.06,.008)*wear*shine;
	} else if (district==6) {
		// Removable steel plates, recessed bolts, vents, and fibre runs.
		float bolt = reed(length(d-vec2(.391)),.046);
		float vent = step(.68,wear)*step(d.x,.265)*step(d.y,.174)*step(.51,fract(f.y*13.));
		float path = min(abs(xz.y-19.85),abs(xz.y-27.805));
		float lane = min(abs(f.x-.5),abs(f.y-.5));
		float link = reed(path-.218,.053)*smoothstep(.037,.129,lane);
		float pulse = .29+.71*reed(fract(.094*xz.x-.158*t)-.5,.326);
		paving = mix(paving,vec3(.008,.039,.091),.32+.51*wear)*(.99-.75*vent);
		paving += vec3(.108,.214,.312)*bolt;
		sheen = sheen*.23+vec3(.023,.103,.155)*wear*.57;
		sheen += vec3(.011,.424,.956)*(.15*reed(path,.644)+link*pulse);
	}
	paving *= .6+.4*joint;
	sheen *= .84+.16*joint;
}
