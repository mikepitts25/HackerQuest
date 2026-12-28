extends RefCounted
## Compact street props use the existing origins, trigger volumes and approach
## points. Each prop's metalwork, bulbs and lettering are drawn as a small batch.
const Kit := preload("res://scripts/nightline/scenery.gd")
const INK := "112533"
const FRAME := "264357"
const BRASS := "c76a3d"
const WOOD := "824136"
const LIGHT := "ffe6a3"
const GOLD := "ffb531"
const MINT := "60edd7"
const RED := "ef5240"
const NAMES := {
	"plaza_board":"DISPATCH","plaza_repair":"PATCH","plaza_coffee":"WIRED",
	"market_salvage":"SPARKS","market_pawn":"SERVICE","market_vex":"VEX",
	"underpass_ozark":"OZARK","underpass_courier":"COURIER","underpass_utility":"UTILITY",
	"corp_board":"AXIOM","corp_contact":"ATRIUM","corp_service":"SERVICE",
	"contracts":"ORACLE","darknet_counter":"CAFÉ","darknet_rig":"RIG HALL","darknet_broker":"BROKER",
	"drowned_fathom":"FATHOM","drowned_drop":"SALVAGE","drowned_relay":"SPINE"
}
const PALETTE := [GOLD,"ff7750","b799fa","7bdfff","ff7abd",MINT]

static func _stand(parent: Node3D, at: Vector2, yaw := 45.0) -> Node3D:
	var stand := Node3D.new()
	parent.add_child(stand)
	stand.position = Vector3(at.x,0,at.y)
	stand.rotation.y = deg_to_rad(yaw)
	return stand


static func _nameplate(k: Kit, text: String, p: Vector3, w: float, tone: String) -> void:
	k.box(p,Vector3(w+.054,.417,.114),tone)
	k.box(p+Vector3(0,0,.033),Vector3(w,.362,.109),INK)
	k.banner(text,p+Vector3(0,.01,.095),minf(.324,w*1.98/maxi(text.length(),1)),tone)


static func kiosk(parent: Node3D, pos: Vector2, key: String, tier: int) -> Node3D:
	var stand := _stand(parent,pos,0)
	var unit := _stand(stand,Vector2(-.155,-.155))
	Kit.contact(unit,2.969,1.875)
	var k := Kit.new(unit,key.hash())
	var color: String = PALETTE[tier]
	var special := key == "plaza_repair"
	k.box(Vector3(0,.088,0),Vector3(1.47,.139,.95),INK)
	k.box(Vector3(0,.177,0),Vector3(1.38,.043,.825),color,Vector3.ZERO,true)
	k.box(Vector3(0,.88,0),Vector3(1.31,1.42,.73),FRAME)
	k.box(Vector3(0,.48,.33),Vector3(1.19,.67,.108),INK)
	# Receipt slot, side vents and four physical keys.
	k.box(Vector3(-.175,.644,.409),Vector3(.66,.071,.036),BRASS)
	k.box(Vector3(-.175,.64,.438),Vector3(.52,.04,.055),LIGHT,Vector3.ZERO,true)
	k.box(Vector3(-.161,.57,.453),Vector3(.254,.14,.012),LIGHT,Vector3(-.23,0,0))
	for i in 4:
		k.box(Vector3(.325,.333+i*.066,.395),Vector3(.291,.025,.02),FRAME)
		k.box(Vector3(.06+i*.116,.866,.515),Vector3(.076,.056,.091),color if i == 3 else "d3e2d4")
	for side in [-1,1]:
		k.box(Vector3(side*.617,1.178,.137),Vector3(.095,.654,.554),color)
		k.box(Vector3(side*.646,1.157,.421),Vector3(.04,.373,.02),LIGHT,Vector3.ZERO,true)
	k.box(Vector3(0,.81,.439),Vector3(1.397,.084,.368),"41556c")
	k.box(Vector3(0,1.175,.361),Vector3(1.131,.592,.19),INK)
	k.box(Vector3(0,1.175,.463),Vector3(1.037,.503,.023),"124b57")
	# The Patch counter displays the signal puzzle. Other kiosks carry
	# district-colored job slips.
	if special or key.ends_with("relay") or key.ends_with("utility") or key.ends_with("rig"):
		for i in 16:
			var height := .051 + .317 * absf(sin(i*.65)) * k.rng.randf_range(.37,1.0)
			k.box(Vector3(-.447+i*.0596,1.18,.481),Vector3(.028,height,.012),MINT if i<9 else GOLD,Vector3.ZERO,true)
	else:
		for i in 3:
			var p := Vector3((i-1)*.321,1.206 if i != 1 else 1.152,.49)
			k.box(p,Vector3(.257,.316,.021),[LIGHT,color,MINT][i],Vector3(0,0,(i-1)*.093),true)
			for j in 3: k.box(p+Vector3(0,-.077+j*.057,.019),Vector3(.187,.018,.009),INK)
	k.box(Vector3(0,1.544,.042),Vector3(1.53,.129,1.085),INK)
	k.box(Vector3(0,1.59,.097),Vector3(1.566,.035,1.055),color,Vector3.ZERO,true)
	_nameplate(k,NAMES[key],Vector3(0,1.834,.184),1.481,color)
	k.line(Vector3(-.611,1.611,-.285),Vector3(-.732,2.287,-.285),.038,INK)
	k.pod(Vector3(-.732,2.299,-.285),Vector3.ONE*.138,RED,Vector3.ZERO,true)
	if special:
		# A side workbench with an open laptop, drivers and parts boxes.
		k.box(Vector3(-1.102,.421,.023),Vector3(.767,.74,.582),WOOD)
		k.box(Vector3(-1.1,.838,.05),Vector3(.827,.09,.766),BRASS)
		k.box(Vector3(-1.1,.922,.093),Vector3(.59,.045,.321),INK)
		k.box(Vector3(-1.1,1.087,-.038),Vector3(.598,.374,.043),INK,Vector3(-.15,0,0))
		k.box(Vector3(-1.1,1.087,-.013),Vector3(.512,.284,.03),MINT,Vector3(-.15,0,0),true)
		k.plant(Vector3(.924,.047,-.111),.87)
		k.lamp(Vector3(-.06,1.23,.768),GOLD,3.8,.85)
	k.finish()
	return stand


static func shop(parent: Node3D, pos: Vector2, label: String, accent: String, pet := false) -> Node3D:
	var stand := _stand(parent,pos,0)
	var unit := _stand(stand,Vector2(-.26,-.26))
	Kit.contact(unit,4.53,2.44)
	var k := Kit.new(unit,label.hash())
	# Rolled canvas, corrugated roof, copper trim, grate and shelves.
	k.box(Vector3(0,.539,-.137),Vector3(2.45,.969,1.05),WOOD)
	k.box(Vector3(0,.182,.414),Vector3(2.5,.073,.06),INK)
	k.box(Vector3(0,1.03,-.044),Vector3(2.672,.131,1.262),BRASS)
	k.box(Vector3(0,1.472,-.476),Vector3(2.266,.86,.116),INK)
	k.box(Vector3(0,1.605,-.405),Vector3(2.048,.362,.056),"ffab48",Vector3.ZERO,true)
	for j in 13:
		k.box(Vector3(j*.165-.985,1.581,-.347),Vector3(.037,.524,.043),WOOD)
	for signum in [-1,1]:
		k.box(Vector3(1.157*signum,1.019,-.183),Vector3(.1,2.004,.092),BRASS)
		k.box(Vector3(1.257*signum,.537,.366),Vector3(.065,.781,.069),INK)
		k.box(Vector3(1.25*signum,1.643,.399),Vector3(.031,.476,.031),INK)
		k.pod(Vector3(1.25*signum,1.403,.399),Vector3(.285,.478,.281),accent,Vector3.ZERO,true)
		k.box(Vector3(1.25*signum,1.179,.399),Vector3(.175,.07,.159),INK)
	for j in 5:
		k.box(Vector3(j*.471-.941,.557,.401),Vector3(.407,.56,.035),INK)
		for slat in 4:
			k.box(Vector3(j*.471-.941,.368+slat*.115,.424),Vector3(.361,.045,.041),"b86644")
	k.box(Vector3(0,2.027,-.03),Vector3(2.99,.16,1.8),INK,Vector3(-.083,0.,0.))
	for i in 13:
		var x := -.5*2.781+i*.232
		k.box(Vector3(x,2.124,-.031),Vector3(.211,.045,1.78),FRAME,Vector3(-.083,0,0))
		k.box(Vector3(x,1.871,.81),Vector3(.221,.252,.071),accent if i % 2 == 0 else LIGHT)
	k.box(Vector3(0,1.983,.875),Vector3(3.045,.037,.055),LIGHT,Vector3.ZERO,true)
	_nameplate(k,label.to_upper(),Vector3(0,2.35,.403),2.29,accent)
	if pet:
		cat(k,Vector3(-.118,1.089,.271),.73)
		k.box(Vector3(.554,1.171,.218),Vector3(.315,.136,.284),MINT)
		for i in 3:
			k.pod(Vector3(.475+i*.066,1.251,.232),Vector3.ONE*.09,"a86635")
	else:
		for j in 5:
			var x := -.725+j*.361
			if label == "Pawn shop":
				k.box(Vector3(x,1.138,.19),Vector3(.283,.093,.23),INK)
				k.box(Vector3(x,1.214,.062),Vector3(.283,.236,.043),FRAME,Vector3(-.155,0,0))
				k.box(Vector3(x,1.214,.091),Vector3(.236,.187,.044),[MINT,RED,LIGHT][j%3],Vector3(-.155,0,0),true)
			else:
				k.pod(Vector3(x,1.161,.224),Vector3(.237,.154,.229),"faf5d8")
				k.pod(Vector3(x,1.216,.224),Vector3(.195,.064,.186),"ba5b2b")
				k.line(Vector3(x+.059,1.213,.201),Vector3(x+.109,1.404,.034),.015,GOLD)
	k.plant(Vector3(-1.594,.05,-.164),.86)
	k.lamp(Vector3(0,1.495,.753),LIGHT,3.65,1.04)
	k.finish()
	return stand


static func cat(k: Kit, at: Vector3, size: float) -> void:
	k.pod(at+Vector3(0,.267,0)*size,Vector3(.436,.57,.417)*size,INK)
	k.pod(at+Vector3(0,.549,.065)*size,Vector3(.537,.432,.472)*size,"1c2738")
	for side in [-1,1]:
		k.box(at+Vector3(side*.153,.71,.051)*size,Vector3(.155,.178,.095)*size,INK,Vector3(0,0,side*.4))
		k.box(at+Vector3(side*.113,.557,.284)*size,Vector3(.076,.06,.021)*size,GOLD,Vector3.ZERO,true)
		k.pod(at+Vector3(side*.121,.064,.099)*size,Vector3(.132,.12,.19)*size,"293347")
	k.pod(at+Vector3(0,.357,.223)*size,Vector3.ONE*.12,GOLD,Vector3.ZERO,true)
	k.line(at+Vector3(.113,.087,0)*size,at+Vector3(.438,.21,.062)*size,.074*size,INK)
	k.line(at+Vector3(.438,.21,.062)*size,at+Vector3(.5,.426,.05)*size,.074*size,INK)


static func garden(parent: Node3D,pos: Vector2) -> void:
	var k := Kit.new(_stand(parent,pos,0),hash(pos))
	Kit.contact(k.host,1.78,1.82)
	k.box(Vector3(0,.224,0),Vector3(.842,.379,.84),INK)
	k.box(Vector3(0,.32,0),Vector3(.884,.05,.88),BRASS)
	k.box(Vector3(0,.429,0),Vector3(.914,.095,.913),"485a62")
	k.box(Vector3(0,.468,0),Vector3(.799,.071,.805),INK)
	for n in 4:
		var x := -.21 if n%2==0 else .19
		var z := -.168 if n<2 else .174
		k.plant(Vector3(x,.41,z),k.rng.randf_range(.465,.837),n==1)
	k.finish()


static func park_bench(parent: Node3D,pos: Vector2,yaw: float) -> void:
	var k := Kit.new(_stand(parent,pos,yaw))
	Kit.contact(k.host,2.91,1.19)
	for side in [-1,1]:
		var x: float = .553*side
		k.box(Vector3(x,.249,.009),Vector3(.069,.43,.383),INK)
		k.box(Vector3(x,.585,-.212),Vector3(.059,.643,.063),FRAME,Vector3(-.25,0,0))
		k.box(Vector3(x,.617,.032),Vector3(.089,.037,.532),BRASS)
		k.box(Vector3(x,.512,.21),Vector3(.061,.227,.072),FRAME)
		k.box(Vector3(x,.089,0),Vector3(.126,.071,.541),FRAME)
	for n in 3:
		var wood: String = ["813f31","bd6342","934735"][n]
		k.box(Vector3(0,.443,-.137+n*.146),Vector3(1.452,.066,.132),wood)
		k.box(Vector3(0,.589+n*.145,-.191-n*.039),Vector3(1.45,.116,.061),wood,Vector3(-.25,0,0))
	k.box(Vector3(.143,.861,-.236),Vector3(.215,.054,.041),LIGHT)
	k.finish()


static func lamp(parent: Node3D,pos: Vector2,color: Color) -> void:
	var k := Kit.new(_stand(parent,pos))
	var hue := color.to_html(false)
	k.box(Vector3(0,.213,0),Vector3(.36,.34,.36),INK)
	k.box(Vector3(0,.379,0),Vector3(.274,.093,.262),BRASS)
	k.box(Vector3(0,1.581,0),Vector3(.128,2.52,.128),FRAME)
	k.box(Vector3(.038,2.964,0),Vector3(.128,.399,.128),FRAME,Vector3(0,0,-.24))
	k.box(Vector3(.324,3.126,0),Vector3(.661,.097,.131),BRASS)
	k.line(Vector3(.545,3.123,0),Vector3(.545,2.84,0),.051,INK)
	k.pod(Vector3(.545,2.637,0),Vector3(.443,.526,.457),hue,Vector3.ZERO,true)
	for j in [-1,1]:
		k.box(Vector3(.545,2.631+j*.246,0),Vector3(.294,.08,.28),INK)
	k.box(Vector3(0,1.545,0),Vector3(.137,.069,.139),hue,Vector3.ZERO,true)
	k.lamp(Vector3(.57,2.55,0),hue,5.0,.96)
	k.finish()


static func route_marker(holder: Node3D, label: String, tint: Color, still: bool) -> void:
	var ink := tint.lerp(Color(GOLD),.62).to_html(false)
	var ring := Kit.new(holder)
	for j in 18:
		if j%6==0: continue
		var angle := TAU*j/18.0
		var x := Vector3(sin(angle)*.86,.076,cos(angle)*.86)
		ring.box(x,Vector3(.283,.022,.069),ink,Vector3(0,angle,0),true)
	ring.finish()
	var icon := _stand(holder,Vector2.ZERO)
	var k := Kit.new(icon)
	# A folded dispatch envelope at the same height as the operator's eyes.
	k.box(Vector3(0,1.074,0),Vector3(.895,.581,.113),GOLD,Vector3.ZERO,true)
	k.box(Vector3(0,1.074,.039),Vector3(.784,.473,.071),INK)
	for j in [-1,1]:
		k.line(Vector3(.395*j,1.303,.092),Vector3(0,1.013,.09),.056,GOLD,true)
		k.line(Vector3(.39*j,.841,.092),Vector3(.141*j,1.094,.088),.037,"ea753b")
	k.box(Vector3(0,.51,0),Vector3(.128,.128,.065),GOLD,Vector3(0,0,.785),true)
	var nameplate := k.banner(label,Vector3(0,1.811,0),.231,LIGHT)
	nameplate.outline_size = 12
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	k.finish()
	if still:return
	var motion := icon.create_tween().set_loops()
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	motion.tween_property(icon,"position:y",.137,1.15)
	motion.tween_property(icon,"position:y",0.0,1.15)


static func portal(parent: Node3D, dest: String, is_open: bool) -> Node3D:
	var base := _stand(parent,Vector2.ZERO,0)
	var unit := _stand(base,Vector2.ZERO)
	var k := Kit.new(unit)
	var tone := MINT if is_open else "ff9477"
	k.box(Vector3(0,.061,0),Vector3(1.923,.066,1.211),INK)
	for signum in [-1,1]:
		var x: float = signum*.796
		k.box(Vector3(x,1.017,0),Vector3(.192,1.968,.16),FRAME)
		k.box(Vector3(x,.186,0),Vector3(.349,.321,.421),INK)
		k.box(Vector3(x,.977,.099),Vector3(.049,1.132,.033),tone,Vector3.ZERO,true)
		k.box(Vector3(x,.668,.164),Vector3(.257,.473,.306),INK)
		k.box(Vector3(x,.752,.333),Vector3(.174,.169,.034),tone,Vector3.ZERO,true)
	k.box(Vector3(0,1.953,.0),Vector3(2.066,.143,.428),FRAME)
	k.box(Vector3(0,1.871,.032),Vector3(1.658,.05,.288),tone,Vector3.ZERO,true)
	_nameplate(k,dest.to_upper() if is_open else "×  " + dest.to_upper(),Vector3(0,2.185,.146),2.011,tone)
	if is_open:
		for n in 3:
			for dir in [-1,1]:
				k.line(Vector3(.325*dir,.114,.473-n*.351),Vector3(0,.114,.304-n*.351),.054,tone,true)
	else:
		k.box(Vector3(0,.692,0),Vector3(1.526,.06,.076),tone,Vector3.ZERO,true)
	k.finish()
	return base


# Stalls for the three smaller side activities, plus the collectible clues.
static func cache_or_stall(parent: Node3D, pos: Vector2, text: String, tint: Color) -> Node3D:
	var stand := _stand(parent,pos,0)
	var unit := _stand(stand,Vector2.ZERO)
	var k := Kit.new(unit,hash(pos))
	var color := tint.to_html(false)
	Kit.contact(unit,2.44,1.81)
	match text:
		"FAVORS":
			for s in [-1,1]:
				k.box(Vector3(s*.6,.887,0),Vector3(.095,1.76,.112),WOOD)
				k.box(Vector3(s*.6,.203,0),Vector3(.191,.341,.324),FRAME)
			k.box(Vector3(0,1.214,0),Vector3(1.395,1.091,.139),BRASS)
			k.box(Vector3(0,1.214,.062),Vector3(1.257,.933,.073),"59383c")
			for i in 6:
				var p := Vector3((i%3-1)*.371+(i%2)*.034,1.436-floorf(i/3.)*.417,.123)
				k.box(p,Vector3(.266,.335,.021),LIGHT if i<4 else "9ae0da",Vector3(0,0,k.rng.randf_range(-.21,.21)))
				k.box(p+Vector3(0,.098,.025),Vector3(.053,.043,.039),RED)
				for j in 3:
					k.box(p+Vector3(0,.016-j*.047,.019),Vector3(.153-j*.024,.017,.007),INK)
			k.box(Vector3(0,1.795,.037),Vector3(1.68,.112,.654),color)
			k.box(Vector3(0,1.736,.29),Vector3(1.452,.041,.046),LIGHT,Vector3.ZERO,true)
			_nameplate(k,text,Vector3(0,2.018,.032),1.308,MINT)
		"CIPHER":
			# A little open suitcase with a folded message and a numbered key.
			k.box(Vector3(0,.163,0),Vector3(.881,.256,.671),INK)
			k.box(Vector3(0,.314,0),Vector3(.919,.086,.71),color)
			k.box(Vector3(0,.542,-.361),Vector3(.862,.57,.093),FRAME,Vector3(-.25,0,0))
			k.box(Vector3(0,.349,.379),Vector3(.13,.162,.055),GOLD)
			k.box(Vector3(0,.382,.018),Vector3(.452,.045,.389),LIGHT,Vector3(0,.16,0))
			for j in 4:
				k.box(Vector3(.026,.412,-.095+j*.064),Vector3(.243,.019,.018),INK)
			_nameplate(k,text,Vector3(0,.632,-.249),1.154,MINT)
			k.pod(Vector3(0,.999,-.192),Vector3(.18,.18,.18),GOLD,Vector3.ZERO,true)
		_:
			k.box(Vector3(0,.377,0),Vector3(1.072,.624,.762),color)
			for j in 4:
				k.box(Vector3(0,.18+j*.146,.383),Vector3(1.103,.104,.052),WOOD)
			for s in [-1,1]:
				k.box(Vector3(s*.474,.398,.013),Vector3(.078,.697,.866),BRASS)
			k.box(Vector3(0,.722,0),Vector3(1.171,.105,.884),INK)
			if text=="GOODS":
				for i in 3:
					k.box(Vector3((i-1)*.341,.896,.019),Vector3(.289,.271,.638),["ce6848",GOLD,MINT][i])
					k.box(Vector3((i-1)*.341,.957,.347),Vector3(.141,.063,.045),LIGHT)
				_nameplate(k,text,Vector3(0,1.322,-.291),1.234,GOLD)
			else:
				k.box(Vector3(0,.581,.467),Vector3(.269,.286,.099),INK)
				k.box(Vector3(0,.581,.521),Vector3(.07,.111,.022),RED,Vector3.ZERO,true)
				k.banner("?",Vector3(0,.953,.108),.381,GOLD)
	k.finish()
	return stand
