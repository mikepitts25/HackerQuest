extends "res://scripts/nightline/shore/show.gd"
## Small businesses on the route between the relay and the landmark.
## The whole backdrop and its moving pieces use one sightline cutaway.
const Sight := preload("res://scripts/nightline/sightlines.gd")
const Street := preload("res://scripts/nightline/tide/street.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
var moving: Node3D
var window := Vector3(-1.131,1.763,.722)
var who: String
var _rest := Vector3.ZERO


func set_up(parent: Node3D, guest: String) -> void:
	who = guest
	var back := joint(parent,"Shop",Vector3(.191,0,-.967))
	Sight.mark_box(back,Vector3(3.583,3.126,.942))
	# Keep the rear fixtures off the dance floor and roof and leave the
	# harbour approach walkable in both directions along the narrow quay.
	if guest not in ["noor","clove","nell"]:
		Street.solid(parent,Vector3(2.741,1.52,.434),back.position)
	mount(back,-1)


func build(k: Kit) -> void:
	moving = joint(stage,"Open")
	var rig := Kit.new(moving)
	var role := ""
	match who:
		"gus":
			_baggage(k,rig)
			role = "LEFT  LUGGAGE"
		"asha":
			_sunroom(k,rig)
			role = "GLASS  WORKS"
		"tilda":
			_shelter(k,rig)
			role = "NIGHT  VET"
		"pip":
			_news(k,rig)
			role = "THE  EVENING  WIRE"
		"leon":
			_matinee(k,rig)
			role = "ALL  NIGHT  CINEMA"
		"nell":
			_flags(k,rig)
			role = "PILOT"
		"hex":
			_stacks(k,rig)
			role = "RETURNS"
		"noor":
			_sky(k,rig)
			role = "OBSERVATORY"
		"clove":
			_spot(k,rig)
			role = "ON  AIR"
	_rest = moving.position
	rig.finish()
	_bracket(k)
	if who in ["noor","clove","nell"]: return
	Kit.contact(stage,3.984,1.582)
	var top := 2.543 if who!="hex" else 2.214
	k.box(Vector3(0,top,.158),Vector3(2.887,.472,.282),INK)
	k.box(Vector3(0,top-.226,.197),Vector3(2.92,.048,.314),GOLD,Vector3.ZERO,true)
	k.banner(role,Vector3(0,top,.306),.277,MILK)
	for s in [-1,1]:
		k.box(Vector3(1.364*s,top*.47,0),Vector3(.124,top,.285),BRASS)
		k.box(Vector3(1.364*s,top*.5,.151),Vector3(.037,top*.882,.049),GOLD,Vector3.ZERO,true)


func _bracket(k: Kit) -> void:
	# Keep the nightly object well above the runner and in front of the
	# shop. The projection ring and bracket share the shop's two batches.
	match who:
		"clove": window = Vector3(-.984,2.351,.088)
		"nell": window = Vector3(-1.282,1.457,.473)
		"hex": window = Vector3(-1.238,1.565,.713)
		"noor": window = Vector3(-1.281,1.752,.463)
	var pin := window+Vector3(0,-.422,0)
	k.line(Vector3(pin.x,pin.y-.227,.054),pin,.064,BRASS)
	k.box(pin,Vector3(.918,.077,.378),INK)
	k.line(pin+Vector3(-.418,0,.196),pin+Vector3(.418,0,.196),.037,MINT,true)
	var circle := window+Vector3(0,.026,-.337)
	disc(k,circle,.537,"17304c")
	rim(k,circle+Vector3.BACK*.056,.517,.028,GOLD,true,22)


func _baggage(k: Kit, rig: Kit) -> void:
	k.box(Vector3(0,1.18,0),Vector3(2.696,2.328,.428),INK)
	for i in 4:
		for j in 3:
			var p := Vector3((i-1.5)*.625,.466+.719*j,.231)
			k.box(p,Vector3(.586,.673,.123),STEEL if (i+j)%3 else "1a6b75")
			k.box(p+Vector3(0,.154,.064),Vector3(.318,.119,.027),MILK)
			k.box(p+Vector3(.146,-.113,.081),Vector3(.059,.194,.081),INK)
			k.pod(p+Vector3(.146,-.173,.114),Vector3.ONE*.064,GOLD if j else MINT,Vector3.ZERO,true)
	moving.position = Vector3(0,3.166,.164)
	rig.box(Vector3.ZERO,Vector3(.978,.645,.517),RED)
	rig.box(Vector3(0,.36,0),Vector3(.319,.15,.13),INK)
	for s in [-1,1]: rig.box(Vector3(.278*s,0,0),Vector3(.09,.678,.543),GOLD)


func _sunroom(k: Kit, rig: Kit) -> void:
	for i in 7:
		var x := (i-3)*.361
		for j in 5:
			var p := Vector3(x,.311+.422*j,-.124)
			var color: String = ["354a75","7a4162","19716e","ce4646","e49d42","123d59"][int(absf(i-3)+j)%6]
			k.box(p,Vector3(.334,.382,.104),color)
			if (i+j)%3==1: k.box(p+Vector3.BACK*.075,Vector3(.142,.153,.04),MILK,Vector3(0,0,PI*.25),true)
	for s in [-1,1]:
		var f := Vector3(1.762*s,2.313,.045)
		k.line(Vector3(s*1.41,1.46,0),f,.068,BRASS)
		k.garland(f,Vector3(s*.47,3.163,0),.24,5,GOLD)
		k.plant(Vector3(1.502*s,.044,.113),.741,false)
	moving.position = Vector3(0,3.149,.141)
	disc(rig,Vector3.ZERO,.349,"ff7721",true)
	for j in 12:
		var d := Vector3(cos(j*PI/6.),sin(j*PI/6.),0)
		rig.line(d*.391,d*.501,.059,GOLD,true)


func _shelter(k: Kit, rig: Kit) -> void:
	k.box(Vector3(0,1.095,0),Vector3(2.717,2.182,.291),"155974")
	for s in [-1,1]:
		var p := Vector3(.674*s,.624,.153)
		k.box(p,Vector3(1.23,.993,.323),BRASS)
		k.box(p+Vector3.BACK*.181,Vector3(.91,.859,.088),INK)
		k.pod(p+Vector3(0,-.302,.226),Vector3(.889,.154,.337),RED)
		for j in 4:
			k.box(p+Vector3(-.343+j*.23,0,.248),Vector3(.033,.846,.022),MILK)
		for j in 2:
			var q := Vector3(s*(.868+.222*j),2.137,.217)
			k.box(q,Vector3(.197,.339,.099),MILK)
			k.box(q,Vector3(.182,.116,.122),RED)
			k.box(q+Vector3.UP*.191,Vector3(.109,.041,.086),STEEL)
		k.line(Vector3(0,3.307,0),Vector3(s*1.64,2.768,0),.192,"166070")
	moving.position = Vector3(0,3.1,.294)
	disc(rig,Vector3.ZERO,.462,"306777")
	for j in 2: rig.box(Vector3.BACK*.081,Vector3(.546,.173,.086),MINT,Vector3(0,0,j*PI*.5),true)


func _news(k: Kit, rig: Kit) -> void:
	k.box(Vector3(0,1.177,0),Vector3(2.67,2.259,.493),"7e2739")
	for i in 5:
		for j in 3:
			var p := Vector3((i-2)*.49,.483+j*.69,.279)
			k.box(p,Vector3(.431,.593,.077),MILK)
			k.box(p+Vector3(0,.163,.047),Vector3(.353,.119,.036),RED if (i+j)%4==0 else INK)
			for l in 3: k.box(p+Vector3(0,.006-l*.088,.044),Vector3(.341,.027,.02),STEEL)
	for j in 3: k.box(Vector3(0,.156+j*.699,.331),Vector3(2.537,.084,.144),BRASS)
	moving.position = Vector3(0,2.888,-.009)
	for i in 4:
		var p := Vector3(-.913+i*.601,0,0)
		rig.line(p,p+Vector3.UP*.567,.034,BRASS)
		rig.box(p+Vector3(.199,.395,0),Vector3(.367,.253,.061),RED if i%2 else MILK,Vector3(0,.188,0))


func _matinee(k: Kit, rig: Kit) -> void:
	for s in [-1,1]:
		k.box(Vector3(s*.682,1.14,0),Vector3(1.319,2.2,.116),INK)
		for j in 6:
			var p := Vector3(s*(.087+j*.21),1.2,.161)
			k.pod(p,Vector3(.331,2.374,.283),"991442" if j%2 else "c53853")
		k.box(Vector3(s*1.486,1.282,.143),Vector3(.16,2.592,.264),"79163b")
		for i in 12: k.pod(Vector3(s*1.482,.223+i*.206,.299),Vector3.ONE*.122,GOLD,Vector3.ZERO,true)
	moving.position = Vector3(0,3.152,.061)
	rim(rig,Vector3.ZERO,.436,.116,STEEL)
	disc(rig,Vector3.ZERO,.376,BRASS)
	for j in 6:
		var p := Vector3(.23*cos(j*PI/3.),.23*sin(j*PI/3.),.062)
		rig.pod(p,Vector3(.157,.157,.065),INK)
	rig.pod(Vector3.BACK*.063,Vector3.ONE*.095,GOLD,Vector3.ZERO,true)
	for j in 13: k.pod(Vector3(-1.447+j*.239,2.841,.116),Vector3.ONE*.123,MILK,Vector3.ZERO,true)


func _flags(k: Kit, rig: Kit) -> void:
	for s in [-1,1]:
		var p := Vector3(s*1.262,2.284,0)
		k.line(p,Vector3(p.x,0,0),.097,BRASS)
		k.pod(p,Vector3.ONE*.224,GOLD,Vector3.ZERO,true)
		for j in 4:
			k.box(p-Vector3.UP*(.321+.383*j),Vector3(.128,.187,.128),MILK,Vector3.ZERO,true)
	moving.position = Vector3(0,2.211,0)
	for i in 6:
		var p := Vector3(-1.039+i*.416,-.116*sin(i*PI*.2),0)
		rig.box(p,Vector3(.372,.386,.034),[RED,MILK,STEEL][i%3])
		rig.box(p+Vector3.BACK*.031,Vector3(.232,.194,.019),GOLD if i%2 else INK,Vector3(0,0,.739))
		rig.box(p+Vector3.UP*.197,Vector3(.435,.034,.064),INK)


func _stacks(k: Kit, rig: Kit) -> void:
	for s in [-1,1]:
		var y := 2.384 if s==1 else 2.691
		var rack := Vector3(s*.864,1.087,0)
		k.box(rack,Vector3(.791,2.076,.434),INK)
		for i in 11:
			var p := Vector3(s*.871,.208+.17*i,.247)
			k.box(p,Vector3(.677,.137,.183),STEEL)
			k.box(p+Vector3(-.121,0,.121),Vector3(.337,.086,.051),"143330")
			k.box(p+Vector3(.22,0,.116),Vector3(.113,.074,.038),GOLD if i%3==0 else MINT,Vector3.ZERO,true)
		k.line(rack,Vector3(s*.864,y,0),.064,BRASS)
		k.line(Vector3(s*.864,y,0),Vector3(0,2.733,0),.045,MINT,true)
	moving.position = Vector3(0,2.746,.141)
	for j in 2:
		var a := -.286 if j==0 else .286
		rig.box(Vector3(.233*(j*2-1),0,0),Vector3(.528,.139,.476),MILK,Vector3(0,0,a))
		rig.box(Vector3(.236*(j*2-1),-.104,0),Vector3(.546,.069,.514),RED,Vector3(0,0,a))


func _sky(k: Kit, rig: Kit) -> void:
	var p := Vector3(-.201,.0,0)
	for s in [-1,1]:
		k.line(p+Vector3(s*1.177,0,0),p+Vector3(s*1.177,2.411,0),.047,BRASS)
	rim(k,p+Vector3.UP*2.114,1.178,.039,BRASS,false,26,.0,PI)
	moving.position = p+Vector3.UP*2.739
	var prev := Vector3(-.876,-.437,0)
	for j in 6:
		var at := Vector3(-.643+j*.271,.28*sin(1.7*j),0)
		rig.line(prev,at,.023,MILK)
		rig.pod(at,Vector3.ONE*(.212 if j==4 else .141),GOLD,Vector3.ZERO,true)
		prev = at


func _spot(k: Kit, rig: Kit) -> void:
	for s in [-1,1]:
		var p := Vector3(1.02*s,.603,0)
		k.box(p,Vector3(.421,1.212,.431),INK)
		for i in 3: rim(k,p+Vector3(0,(i-1)*.349,.221),.132,.033,"ee57ed",true,12)
	moving.position = Vector3(-.944,1.383,.115)
	for j in 5: rig.box(Vector3((j-2)*.098,.124,0),Vector3(.064,.217+.146*cos(j*2.7),.051),MINT,Vector3.ZERO,true)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	match who:
		"gus":
			moving.position.y = _rest.y+.082*absf(sin(a))
			moving.rotation.y = .743*sin(a*.5)
		"asha","leon": moving.rotation.z = .556*a
		"tilda": moving.rotation.y = .424*cos(.35*a)
		"pip": moving.rotation.x = .493*cos(a)
		"nell": moving.rotation.x = .589*sin(a*.57)
		"hex":
			moving.rotation.y = .79*cos(a*.42)
			moving.position.y = _rest.y+.13*absf(sin(a))
		"noor":
			moving.rotation.z = .354*sin(a*.23)
			moving.position.y = _rest.y+.065*sin(a)
		"clove": moving.scale.y = .813+.615*absf(sin(2.*a))
