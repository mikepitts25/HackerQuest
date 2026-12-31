extends "res://scripts/nightline/shore/show.gd"
## A different little street act at the other end of every address.
## The glowing envelope seals once tonight's encounter has been answered.
var _who := ""
var _moving: Node3D
var _extra: Node3D
var _badge: Node3D
var _rest := Vector3.ZERO


func set_up(parent: Node3D, who: String) -> void:
	_who = who
	mount(parent,-1)


func build(k: Kit) -> void:
	_moving = joint(stage,"Act")
	_extra = joint(_moving,"Accent")
	var item := Kit.new(_moving)
	var part := Kit.new(_extra)
	match _who:
		"gus":
			_luggage(k,item,part)
		"asha":
			_window(k,item,part)
		"tilda":
			_dog(k,item,part)
		"pip":
			_papers(k,item,part)
		"leon":
			_movies(k,item,part)
		"nell":
			_buoy(k,item,part)
		"hex":
			_archive(k,item,part)
		"noor":
			_telescope(k,item,part)
		"clove":
			_microphone(k,item,part)
	_rest = _moving.position
	item.finish()
	part.finish()
	_badge = joint(stage,"MailLight",Vector3(.774,1.805,0) if _who!="hex" else Vector3(.654,1.496,.104))
	var signal_lamp := Kit.new(_badge)
	signal_lamp.box(Vector3.ZERO,Vector3(.35,.219,.044),GOLD,Vector3.ZERO,true)
	for s in [-1,1]:
		signal_lamp.line(Vector3(s*.163,.09,.023),Vector3(0,-.021,.023),.027,INK)
	signal_lamp.finish()


func answered(done: bool) -> void:
	_badge.visible = not done


func _luggage(k: Kit, item: Kit, part: Kit) -> void:
	for s in [-1,1]:
		var x: float = .703+s*.439
		k.pod(Vector3(x,.174,0),Vector3(.306,.342,.193),INK)
		k.pod(Vector3(x,.172,.082),Vector3(.169,.173,.086),GOLD)
		k.line(Vector3(x,.223,-.142),Vector3(x,1.159,-.142),.058,BRASS)
	k.box(Vector3(.703,.311,0),Vector3(1.158,.098,.634),BRASS)
	for i in 2:
		var y := .55+.318*i
		k.box(Vector3(.682,y,0),Vector3(.876,.278,.466),STEEL if i else "96473b",Vector3(0,.15*i,0))
		for s in [-1,1]: k.box(Vector3(.682+s*.24,y,0),Vector3(.076,.29,.512),GOLD)
	_moving.position = Vector3(.699,1.193,.029)
	item.box(Vector3.ZERO,Vector3(.621,.316,.39),RED)
	for s in [-1,1]: item.box(Vector3(s*.172,0,0),Vector3(.059,.321,.417),MILK)
	part.box(Vector3(0,.177,0),Vector3(.189,.103,.124),INK)
	part.box(Vector3(.199,-.073,.226),Vector3(.115,.157,.021),GOLD,Vector3(0,0,.4),true)


func _window(k: Kit, item: Kit, part: Kit) -> void:
	for s in [-1,1]:
		k.line(Vector3(.631+s*.374,0,.116),Vector3(.631,1.594,-.099),.059,BRASS)
	k.line(Vector3(.63,0,-.38),Vector3(.63,1.594,-.099),.059,BRASS)
	k.box(Vector3(.631,1.022,-.119),Vector3(.831,.911,.066),"183953")
	_moving.position = Vector3(.631,1.022,-.062)
	disc(item,Vector3.ZERO,.288,"ff6039",true)
	for i in 12:
		var v := Vector3(sin(TAU*i/12.),cos(TAU*i/12.),0)
		item.line(v*.321,v*.381,.034,GOLD,true)
	_extra.position = Vector3(0,0,.041)
	part.pod(Vector3.ZERO,Vector3(.292,.219,.057),MILK)
	part.pod(Vector3(.11,.124,0),Vector3(.154,.159,.059),MILK)
	for s in [-1,1]: part.pod(Vector3(.109+s*.04,.224,0),Vector3(.057,.178,.034),MILK)
	k.box(Vector3(.635,.533,.052),Vector3(.991,.063,.272),BRASS)
	for i in 4: k.pod(Vector3(.388+.162*i,.597,.092),Vector3(.133,.063,.136),[GOLD,MINT,RED,STEEL][i],Vector3.ZERO,true)


func _dog(k: Kit, item: Kit, part: Kit) -> void:
	Kit.contact(stage,1.312,.943,Vector3(.71,0,.06))
	for s in [-1,1]:
		for t in [-1,1]:
			var foot := Vector3(.728+.146*s,.119,t*.212)
			k.pod(foot,Vector3(.146,.276,.138),MILK)
			k.pod(foot+Vector3(0,-.076,.042),Vector3(.146,.082,.177),MILK)
	k.pod(Vector3(.743,.326,.0),Vector3(.483,.388,.728),MILK)
	k.pod(Vector3(.749,.376,-.032),Vector3(.513,.369,.41),RED)
	k.pod(Vector3(.751,.431,-.361),Vector3(.124,.347,.143),MILK,Vector3(-.72,0,0))
	_moving.position = Vector3(.724,.581,.294)
	item.pod(Vector3.ZERO,Vector3(.519,.476,.446),MILK)
	for s in [-1,1]:
		item.pod(Vector3(s*.113,.031,.189),Vector3.ONE*.064,INK)
		item.pod(Vector3(s*.206,.118,.004),Vector3(.149,.278,.203),BRASS,Vector3(.055,.0,-.483*s))
	item.pod(Vector3(0,-.034,.23),Vector3(.272,.174,.198),MILK)
	item.pod(Vector3(0,0,.322),Vector3(.103,.061,.085),INK)
	_extra.position = Vector3(.043,-.114,.254)
	part.pod(Vector3.ZERO,Vector3(.073,.139,.068),"fc777e")
	item.pod(Vector3(0,-.241,.143),Vector3.ONE*.101,GOLD,Vector3.ZERO,true)


func _papers(k: Kit, item: Kit, part: Kit) -> void:
	k.box(Vector3(.688,.46,0),Vector3(.819,.92,.598),RED)
	k.box(Vector3(.688,.476,.305),Vector3(.668,.544,.046),INK)
	k.box(Vector3(.69,.544,.333),Vector3(.528,.365,.035),MILK)
	for i in 3: k.box(Vector3(.689,.601-i*.081,.354),Vector3(.443,.035,.021),STEEL)
	k.banner("EXTRA",Vector3(.694,.863,.322),.168,MILK)
	_moving.position = Vector3(.66,.938,.085)
	item.box(Vector3.ZERO,Vector3(.633,.058,.547),MILK)
	_extra.position = Vector3(.036,.054,.072)
	for i in 4: part.box(Vector3(.0,.0,-.166+.091*i),Vector3(.473,.021,.036),INK)


func _movies(k: Kit, item: Kit, part: Kit) -> void:
	k.box(Vector3(.699,.491,0),Vector3(.713,.982,.574),INK)
	k.box(Vector3(.699,.49,.291),Vector3(.626,.735,.039),STEEL)
	k.banner("ADMIT",Vector3(.704,.596,.329),.167,GOLD)
	k.banner("ONE",Vector3(.704,.336,.329),.189,MILK)
	for j in 5: k.pod(Vector3(.422+.14*j,.899,.292),Vector3.ONE*.068,GOLD,Vector3.ZERO,true)
	_moving.position = Vector3(.706,1.224,0)
	item.box(Vector3.ZERO,Vector3(.427,.448,.427),MILK)
	for i in 3: item.box(Vector3(-.174+.174*i,0,.214),Vector3(.083,.445,.024),RED)
	for i in 19: part.pod(Vector3(.16*sin(2.4*i),.233+sin(i)*.047,.139*cos(i*1.72)),Vector3.ONE*.131,GOLD if i%4==0 else MILK)


func _buoy(k: Kit, item: Kit, part: Kit) -> void:
	k.box(Vector3(.761,.293,0),Vector3(.279,.586,.291),BRASS)
	_moving.position = Vector3(.749,.514,0)
	rim(item,Vector3.ZERO,.419,.148,RED,false,24)
	for i in 4:
		var t := i*PI*.5
		item.box(Vector3(.417*cos(t),.417*sin(t),0),Vector3(.162,.221,.162),MILK,Vector3(0,0,t))
	_extra.position = Vector3(0,.676,0)
	item.line(Vector3.ZERO,Vector3.UP*.648,.061,INK)
	part.pod(Vector3.ZERO,Vector3(.271,.274,.261),GOLD,Vector3.ZERO,true)


func _archive(k: Kit, item: Kit, part: Kit) -> void:
	Kit.contact(stage,1.39,1.026)
	for s in [-1,1]:
		k.pod(Vector3(s*.183,.142,.054),Vector3(.289,.272,.379),INK)
		k.pod(Vector3(s*.184,.148,.168),Vector3(.168,.117,.211),MINT,Vector3.ZERO,true)
	_moving.position.y = .601
	item.pod(Vector3.ZERO,Vector3(.718,.783,.633),"80cbb2")
	item.box(Vector3(0,0,.307),Vector3(.382,.216,.062),INK)
	for j in 3: item.box(Vector3(-.111+.111*j,0,.344),Vector3(.064,.119,.047),[RED,GOLD,MINT][j],Vector3.ZERO,true)
	_extra.position = Vector3(0,.612,.015)
	Model.block(_extra,Vector3.ZERO,Vector3(.917,.706,.574),"a4f5c5",.124)
	Model.block(_extra,Vector3(0,0,.292),Vector3(.796,.571,.116),INK,.136)
	for s in [-1,1]:
		part.pod(Vector3(s*.184,.058,.367),Vector3(.071,.153,.026),GOLD,Vector3.ZERO,true)
		part.line(Vector3(0,-.153,.372),Vector3(.067*s,-.084,.372),.029,GOLD,true)
		part.pod(Vector3(.459*s,.023,0),Vector3(.185,.347,.348),BRASS)
		part.line(Vector3(.224*s,.289,0),Vector3(.326*s,.589,-.119),.046,MILK)
		part.pod(Vector3(.326*s,.589,-.119),Vector3.ONE*.083,RED,Vector3.ZERO,true)
		item.line(Vector3(.271*s,.186,.011),Vector3(.374*s,-.086,.16),.09,INK)
		item.pod(Vector3(.399*s,-.096,.195),Vector3.ONE*.163,MILK)


func _telescope(k: Kit, item: Kit, part: Kit) -> void:
	for j in 3:
		k.line(Vector3(.666+.406*cos(j*TAU/3.),0,.409*sin(j*TAU/3.)),Vector3(.655,.84,0),.06,BRASS)
	_moving.position = Vector3(.661,.919,0)
	for i in 6:
		item.pod(Vector3(-.349+.157*i,0,0),Vector3(.257,.171+.038*i,.171+.038*i),STEEL if i%2 else BRASS)
	_extra.position = Vector3(.507,0,0)
	part.pod(Vector3.ZERO,Vector3(.162,.421,.421),GOLD)
	part.pod(Vector3(.07,0,0),Vector3(.092,.293,.293),MINT,Vector3.ZERO,true)


func _microphone(k: Kit, item: Kit, part: Kit) -> void:
	k.pod(Vector3(.594,.056,0),Vector3(.673,.133,.651),INK)
	k.line(Vector3(.589,.057,0),Vector3(.583,.87,.062),.041,GOLD)
	_moving.position = Vector3(.583,.87,.062)
	item.line(Vector3.ZERO,Vector3(-.294,.343,.193),.039,GOLD)
	item.pod(Vector3(-.298,.393,.193),Vector3(.169,.268,.181),STEEL,Vector3(0,0,.266))
	for j in 3: item.line(Vector3(-.353,.349+j*.042,.272),Vector3(-.221,.349+j*.042,.272),.021,INK)
	_extra.position = Vector3(.239,.204,-.052)
	for j in 3: part.box(Vector3(.092*j,.0,0),Vector3(.049,.139+.152*(j%2),.052),GOLD,Vector3.ZERO,true)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	_badge.position.y = (1.496 if _who=="hex" else 1.751)+.046*sin(a*2.)
	_badge.rotation.y = .289*sin(a)
	match _who:
		"gus":
			_moving.position.y = _rest.y+.132*maxf(0.,sin(a*2.))
			_moving.rotation.z = .086*sin(a*2.)
		"asha":
			_moving.rotation.z = .068*sin(a)
			_extra.position.y = -.091+.116*absf(sin(a))
		"tilda":
			_moving.rotation = Vector3(.126*cos(a),.524*sin(a),.243*sin(a*2.))
			_extra.position.y = -.123+.014*cos(6.*a)
		"pip":
			_moving.position.y = _rest.y+.314*absf(sin(a))
			_moving.rotation.x = .532*cos(a)
		"leon":
			_extra.position.y = .093*maxf(0.,cos(4.*a))
		"nell":
			_moving.rotation.z = .178*cos(a)
		"hex":
			_moving.position.y = _rest.y+.047*sin(a*2.)
			_extra.rotation = Vector3(.144*cos(a),sin(a)*.481,.145*sin(2.*a))
		"noor":
			_moving.rotation = Vector3(0,-.59+.394*sin(a*.25),.448+.314*cos(a*.5))
		"clove":
			_moving.rotation.z = .189*sin(a*2.)
			_extra.scale.y = .94+.497*sin(a*4.)
