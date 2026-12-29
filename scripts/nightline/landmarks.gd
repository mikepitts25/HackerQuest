extends RefCounted
## Each neighborhood commissioned a different monument after the flood.
## All five use the old plinth footprint so the memorial bells stay accessible.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const INK := "111e2a"
const PEARL := "fff0ca"
const GOLD := "ffb742"
const STEEL := "586f87"
const TEAL := "2b8a8e"
const RUST := "b6572f"
const RED := "ee493f"
const SKY := "7ce6ff"


static func build(district: Node3D, at: Vector2, plaque: String, accent: Color) -> void:
	var holder := Node3D.new()
	holder.name = "Monument"
	holder.position = Vector3(at.x,0,at.y)
	holder.rotation.y = PI*.25
	district.add_child(holder)
	Kit.contact(holder,2.24,2.24)
	var k := Kit.new(holder,443)
	var tone := accent.to_html(false)
	k.box(Vector3.UP*.096,Vector3(1.53,.192,1.53),STEEL,Vector3(0,PI*.25,0))
	k.box(Vector3.UP*.189,Vector3(1.217,.111,1.217),INK)
	k.box(Vector3.UP*.367,Vector3(1.146,.344,1.146),"27445a")
	k.box(Vector3.UP*.548,Vector3(1.294,.047,1.294),tone,Vector3.ZERO,true)
	k.box(Vector3.UP*.622,Vector3(1.381,.106,1.381),STEEL)
	k.box(Vector3(0,.369,.588),Vector3(1.014,.29,.05),GOLD)
	k.box(Vector3(0,.369,.618),Vector3(.96,.248,.021),INK)
	for side in [-1,1]:
		k.box(Vector3(side*.421,.372,.64),Vector3(.037,.037,.021),tone,Vector3(0,0,.785),true)
	for i in 4:
		k.box(Vector3(0,.281+i*.059,.637),Vector3(.647 if i<3 else .367,.014,.017),GOLD)
	match district.main.get("current_district_id"):
		"market": _cat(k)
		"underpass": _lantern(k)
		"corp_row": _prism(k)
		"darknet": _heart(k)
		_: _grid(k)
	k.lamp(Vector3(0,1.161,1.47),tone,4.52,1.78)
	k.finish()
	district._collider(at,Vector3(1.6,2.4,1.6))
	var sign: Label3D = district._sign(plaque,at,3.225,28)
	sign.reparent(holder)
	Sightlines.mark_box(holder,Vector3(1.61,2.94,1.61))


static func _ring(k: Kit, center: Vector3, radius: Vector2, roll: Vector3, w: float, color: String, lit: bool) -> void:
	var axis := Basis.from_euler(roll)
	var a := center+axis*Vector3.RIGHT*radius.x
	for i in 20:
		var angle := (i+1)*TAU/20.
		var b := center+axis*Vector3(radius.x*cos(angle),radius.y*sin(angle),0)
		k.line(a,b,w,color,lit)
		a = b


# A small model of the city grid with two luminous orbits and an amber relay.
static func _grid(k: Kit) -> void:
	var c := Vector3.UP*1.774
	k.pod(Vector3.UP*.727,Vector3(1.27,.23,1.27),RUST)
	k.box(Vector3.UP*.992,Vector3(.23,.44,.23),TEAL)
	k.pod(c,Vector3(1.11,1.11,1.11),"105063")
	_ring(k,c,Vector2(.618,.618),Vector3(.27,.29,0),.052,GOLD,false)
	_ring(k,c,Vector2(.588,.581),Vector3(0,1.27,.581),.044,SKY,true)
	_ring(k,c,Vector2(.632,.63),Vector3(1.571,0,0),.037,"60ffd6",true)
	_ring(k,c,Vector2(.99,.88),Vector3(.97,0,.72),.05,SKY,true)
	_ring(k,c,Vector2(.917,.808),Vector3(-1.07,0,-.87),.049,GOLD,true)
	for at in [Vector3(.74,.656,.03),Vector3(-.589,.709,0),Vector3(-.741,-.651,-.06)]:
		k.pod(c+at,Vector3.ONE*.224,GOLD)
		k.pod(c+at+Vector3.BACK*.041,Vector3.ONE*.155,PEARL,Vector3.ZERO,true)


# The traders left their giant lucky cat and a few small offerings.
static func _cat(k: Kit) -> void:
	k.pod(Vector3.UP*.738,Vector3(1.46,.241,1.29),RED)
	k.pod(Vector3.UP*1.207,Vector3(1.10,1.25,1.05),PEARL)
	k.pod(Vector3.UP*1.625,Vector3(1.185,.222,1.02),RED)
	k.pod(Vector3(0,1.532,.523),Vector3(.243,.25,.19),GOLD,Vector3.ZERO,true)
	k.pod(Vector3.UP*2.08,Vector3(1.42,1.14,1.12),PEARL)
	for side in [-1,1]:
		var x: float = side
		k.pod(Vector3(x*.329,.888,.426),Vector3(.429,.308,.461),PEARL)
		k.box(Vector3(x*.468,2.479,.025),Vector3(.412,.532,.39),RUST if side==1 else INK,Vector3(0,0,-x*.31))
		k.box(Vector3(x*.461,2.539,.227),Vector3(.234,.281,.047),RED,Vector3(0,0,-x*.31))
		k.pod(Vector3(x*.243,2.149,.509),Vector3(.107,.163,.068),INK)
		k.pod(Vector3(x*.246,2.188,.542),Vector3.ONE*.034,SKY,Vector3.ZERO,true)
		for j in 3:
			k.line(Vector3(x*.358,1.952+j*.064,.469),Vector3(x*.667,1.879+j*.109,.33),.023,RUST)
		k.line(Vector3(0,1.957,.556),Vector3(x*.117,1.873,.527),.037,INK)
	k.pod(Vector3(.34,2.319,.369),Vector3(.591,.518,.319),RUST)
	k.pod(Vector3(0,1.986,.553),Vector3(.139,.086,.062),RED)
	k.pod(Vector3(-.604,1.447,.263),Vector3(.367,.829,.365),PEARL,Vector3(0,0,-.58))
	k.pod(Vector3(-.799,1.879,.24),Vector3(.406,.477,.432),PEARL)
	k.pod(Vector3(-.81,1.85,.45),Vector3(.174,.132,.065),RED)
	for i in 3:
		k.pod(Vector3(-.915+.105*i,1.987,.429),Vector3(.059,.086,.055),RED)
	k.pod(Vector3(.477,1.334,.373),Vector3(.316,.579,.396),PEARL,Vector3(0,0,-.6))
	k.pod(Vector3(.096,1.149,.58),Vector3(.602,.678,.169),GOLD)
	k.box(Vector3(.096,1.149,.676),Vector3(.117,.128,.021),RUST)
	for i in 4:
		k.pod(Vector3(.564,.701+i*.039,.566),Vector3(.176,.046,.144),GOLD)


# A signal lamp surrounded by the ticket stubs of the last passengers.
static func _lantern(k: Kit) -> void:
	_ring(k,Vector3.UP*2.469,Vector2(.434,.448),Vector3.ZERO,.071,RUST,false)
	k.pod(Vector3.UP*.826,Vector3(1.133,.351,1.133),RUST)
	k.pod(Vector3.UP*1.517,Vector3(.951,1.272,.951),"ff7737",Vector3.ZERO,true)
	k.pod(Vector3(0,1.437,.263),Vector3(.499,.942,.516),PEARL,Vector3.ZERO,true)
	for i in 6:
		var angle := TAU*(i+.5)/6.
		k.box(Vector3(.507*sin(angle),1.542,.507*cos(angle)),Vector3(.079,1.219,.079),INK)
	for y in [1.035,2.031,2.121]:
		_ring(k,Vector3.UP*y,Vector2.ONE*.53,Vector3(1.57,0,0),.068,GOLD,false)
	k.pod(Vector3.UP*2.219,Vector3(1.326,.372,1.326),TEAL)
	k.pod(Vector3.UP*2.384,Vector3(.533,.25,.533),INK)
	for i in 9:
		var p := Vector3(-.596+i*.148,.699,.567+.05*cos(i))
		if i%2:
			k.box(p,Vector3(.176,.025,.113),PEARL,Vector3(0,i*.7,0))
		else:
			k.box(p+Vector3.UP*.079,Vector3(.067,.162,.067),RED)
			k.pod(p+Vector3.UP*.213,Vector3(.067,.111,.063),PEARL,Vector3.ZERO,true)


static func _prism(k: Kit) -> void:
	for side in [-1,1]:
		var foot := Vector3(side*.619,.756,0)
		var peak := Vector3(0,2.759,0)
		k.line(foot,peak,.251,STEEL)
		k.line(foot+Vector3.BACK*.132,peak+Vector3.BACK*.132,.099,SKY,true)
		k.line(foot,Vector3(side*.149,1.441,0),.116,"3484a4")
		k.box(foot,Vector3(.34,.208,.405),INK)
	k.box(Vector3(0,1.623,.265),Vector3.ONE*.412,"2fb0df",Vector3(.68,.21,.79))
	_ring(k,Vector3(0,1.653,.28),Vector2(.401,.388),Vector3(-.182,.23,.785),.028,PEARL,true)
	k.line(Vector3(0,.776,.344),Vector3(0,1.174,.344),.046,SKY,true)
	k.pod(Vector3(0,.781,.344),Vector3(.482,.172,.51),TEAL)


# The first exploit was a heart a student drew across the stock ticker.
static func _heart(k: Kit) -> void:
	var pixels := ["0110110","1111111","1111111","0111110","0011100","0001000"]
	k.box(Vector3.UP*1.171,Vector3(.171,.951,.268),TEAL)
	k.box(Vector3.UP*.79,Vector3(.79,.217,.664),INK)
	for j in pixels.size():
		for i in pixels[j].length():
			if pixels[j][i]=="0": continue
			var p := Vector3((i-3)*.199,2.317-j*.199,0)
			k.box(p,Vector3(.206,.206,.41),"652958")
			k.box(p+Vector3.BACK*.227,Vector3(.18,.18,.061),
					PEARL if j==1 and i in [1,2] else ("ff3e7e" if j<3 else "cd3261"),Vector3.ZERO,true)
	for side in [-1,1]:
		for i in 3:
			var a := Vector3(side*(.416+i*.061),1.663+i*.128,-.081)
			k.line(a,a+Vector3(side*.324,.244,0),.116,"6affd8",true)
	_ring(k,Vector3.UP*2.691,Vector2(.432,.369),Vector3(1.431,0,-.142),.033,GOLD,true)
