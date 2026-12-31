extends RefCounted
## Dress the existing animated skeletons. All additions live on their original
## joint, so walkers, hoverboard riders and the crew keep their animations.
const M := preload("res://scripts/nightline/models.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Styles := preload("res://scripts/nightline/tide/costumes.gd")
const Bus := preload("res://scripts/nightline/bus/tailor.gd")
const Locals := preload("res://scripts/nightline/shore/costumes.gd")
const INK := "17213a"
const GOLD := "ffbd45"
const MINT := "64f8db"
static var _boot: ArrayMesh
# Coat, accent, hair and complexion from the portrait.
const LOOK := {
	"rook":["421a49","ff4287","f1354b","b6624c"],
	"sena":["117787","fabb35","1b1933","ae5f38"],
	"paz":["fb551c","fff3c9","00aea9","bc6b45"],
	"otis":["395c75","ff9e47","e4e6ed","864537"],
	"dove":["356557","f793bd","cc97f4","efaa89"],
	"jin":["f3e5c4","56ced5","242d60","e69a72"],
	"orla":["1f6259","ffd76b","bacbd5","b66e4b"],
	"mako":["acdc42","f7e864","a9441b","df8866"],
	"teo":["05767b","ff4735","074357","bf724d"],
	"aya":["ea6134","ffcb67","ddd6cd","bb7050"],
	"patron":["d44a42","f6ac51","211c41","9f4f3e"],
	"regular":["215b6f","4cdcdc","d48858","ecae83"],
	"rider":["286364","ffb82a","6e2459","cc8155"],
	"player_band":["6e2352","ff5977","db3856","9f5041"],
	"nia":["e25423","fabb23","152649","8d4c35"],
	"bao":["f3e3bc","db342d","252138","c8784e"],
	"bram":["2d4669","ffc650","c6bda8","995536"],
	"fin":["e8ebe1","3be8ea","f6dbc3","f3c7b2"],
	"tempo":["6e248c","ff52bc","532154","804032"],
	"sula":["2b6062","eeaa42","a3a29b","a06039"],
	"pix":["303760","ff9426","864fa9","e9a485"],
	"riot":["191a36","fa476d","ee346d","9c543c"],
	"r10t":["191a36","fa476d","ee346d","9c543c"],
	"byte_bully":["cc362e","ff9e4f","312139","a55334"],
	"packet_jackal":["1a2942","ff981d","1b2944","ad6243"],
	"tunnel_warden":["d98a20","ffd356","c9c4af","ad6349"],
	"ice_barron":["e4e6df","e7ac4e","edfaff","8d503d"],
	"ghost_admin":["452f72","eba2ff","292036","d3a4bd"],
	"deep_marrow":["173847","67ffda","724835","b36e43"],
	"tracker_unit":["1e2947","ff594f","e3d7c5","e1d7c9"],
	"oracle":["4c2568","bb7afd","c4bfd3","ba805d"],
	"glitch":["dd511b","ffac1c","201c2b","9b5531"],
	"marlowe":["192b47","e8af44","d7d0bc","91553b"],
	"vex":["8c1f46","ff5a96","e8d2ca","f1af99"],
	"cipher":["dee1e6","33fff1","ccd8dc","d69470"],
	"sparks":["343647","ff8317","261b27","bb673e"],
	"tess":["057679","ffdd6c","ead9b7","7f412a"],
	"ozark":["9c4221","ff912a","b95222","be7551"],
	"script_kid":["9bc124","ecff61","342929","c58451"],
	"street_hacker":["d84520","91d7de","2d2130","894638"],
	"fathom":["214868","30c4df","162b40","b97153"]
}

static func _tint(piece: MeshInstance3D, fallback: String) -> String:
	if piece and piece.mesh is BoxMesh and piece.mesh.material is StandardMaterial3D:
		return piece.mesh.material.albedo_color.to_html(false)
	return fallback


static func dress(ch: Node3D, who := "") -> void:
	Kit.contact(ch,1.47,1.19)
	var body := ch.get_node_or_null("Body") as MeshInstance3D
	if not body: body = ch.get_node_or_null("Coat") as MeshInstance3D
	if not body: body = ch.get_node_or_null("Cloak") as MeshInstance3D
	if not body: return
	var head := body.get_node_or_null("Head") as MeshInstance3D
	if not body or not head or not body.mesh is BoxMesh or not head.mesh is BoxMesh: return
	if not who.is_empty(): ch.set_meta("portrait",who)
	var head_size: Vector3 = head.mesh.size
	var body_size: Vector3 = body.mesh.size
	var hair := head.get_node_or_null("Hair") as MeshInstance3D
	var tone := _tint(body, "36456a")
	var style := int(absf(ch.position.x*87.0 + ch.position.z*91.0)) % 6
	var colors: Array = LOOK.get(who,[tone,[GOLD,MINT,"d3555d","96cdf1","f59ac5","89b676"][style],_tint(hair,INK),_tint(head,"b76e54")])
	if Styles.CLUB.has(who): colors = Styles.CLUB[who]
	if Locals.LOOK.has(who): colors = Locals.LOOK[who]
	if Bus.LOOK.has(who): colors = Bus.LOOK[who]
	var coat: String = colors[0]
	var edge: String = colors[1]
	var locks: String = colors[2]
	var skin: String = colors[3]
	# Convert the box parts before attaching accessories. Keep the existing
	# animation tracks, proportions and citizen skin / hair choices.
	for piece: MeshInstance3D in ch.find_children("*","MeshInstance3D",true,false):
		if not piece.mesh is BoxMesh: continue
		var size: Vector3 = piece.mesh.size
		var pigment := _tint(piece,INK)
		var bevel := .018
		match str(piece.name):
			"Body","Coat","Cloak":
				pigment = coat
				bevel = .074
			"Head":
				pigment = skin
				bevel = .079
			"ArmL","ArmR","SleeveL","SleeveR":
				pigment = coat
				bevel = .04
			"HandL","HandR": pigment = skin
			"EyeL","EyeR":
				pigment = "151628"
				size.y *= .83
			"LegL","LegR":
				pigment = INK
				bevel = .028
			"Antenna","AntennaTip":
				piece.visible = false
			"Visor":
				pigment = INK
				bevel = .017
			"HatBrim","HatCrown":
				pigment = "233853"
				bevel = .035
			"HoodTop","HoodBack":
				pigment = coat
				bevel = .06
			"ZipStrip","Tie","GlitchPanel","CircuitStrip": pigment = edge
			"LapelL","LapelR","PadL","PadR": pigment = INK
			"Beanie","Hair":
				pigment = INK if who == "pix" else locks
				bevel = .061
			"Mohawk":
				pigment = locks
				bevel = .04
			_: continue
		M.shape(piece,size,pigment,bevel)
	for side in ["L","R"]:
		var leg := ch.get_node_or_null("Leg"+side) as MeshInstance3D
		if leg and not leg.get_node_or_null("Shoe"+side):
			M.block(leg, Vector3(0,.05-leg.position.y,.026), Vector3(.18,.10,.245),"202234",.032)
	var d := Kit.new(body)
	var chest := body_size.z*.5
	var shoulder := body_size.y*.5
	d.box(Vector3(.0,shoulder-.034,.015),Vector3(body_size.x+.03,.09,body_size.z+.035),edge)
	d.box(Vector3(.0,0,chest+.009),Vector3(.024,body_size.y-.05,.022),"233344")
	d.box(Vector3(-.121,.056,chest+.012),Vector3(.087,.043,.018),edge,Vector3.ZERO,true)
	if who != "" or style%2 == 0:
		d.line(Vector3(-.193, shoulder, chest),Vector3(.16,-shoulder+.05,chest),.057,INK)
		d.box(Vector3(.138,-.10,chest+.093),Vector3(.208,.145,.16),Color(coat).darkened(.33).to_html(false))
		d.box(Vector3(.14,-.081,chest+.18),Vector3(.18,.027,.02),edge)
	else:
		d.box(Vector3(0,.04,-chest-.063),Vector3(.35,.34,.19),INK)
		d.box(Vector3(0,.105,-chest-.165),Vector3(.33,.043,.036),edge)
	if who in ["sparks","glitch"]:
		d.box(Vector3(.0,-.045,chest+.091),Vector3(.326,.292,.053),"e1721f")
		for dir in [-1,1]:
			d.line(Vector3(dir*.14,shoulder,.047),Vector3(dir*.097,.073,chest+.132),.061,edge)
			d.pod(Vector3(dir*.097,.062,chest+.13),Vector3.ONE*.045,"ffd392")
		d.box(Vector3(.0,-.078,chest+.121),Vector3(.23,.092,.032),"91431c")
		d.box(Vector3(.058,-.043,chest+.14),Vector3(.024,.121,.026),MINT)
	if who in ["bao","teo"]:
		d.box(Vector3(.0,-.071,chest+.113),Vector3(.357,.434,.071),"eadfc6")
		d.box(Vector3(.0,-.112,chest+.151),Vector3(.326,.063,.029),edge)
		d.pod(Vector3(-.052,.034,chest+.158),Vector3(.075,.075,.026),edge)
	elif who=="aya":
		for side in [-1,1]:
			d.box(Vector3(side*.174,-.016,chest+.05),Vector3(.059,.432,.032),"f6d69d",Vector3.ZERO,true)
		d.box(Vector3(0,-.099,chest+.037),Vector3(.519,.083,.05),"253251")
	elif who=="sula":
		d.pod(Vector3(0,shoulder,.05),Vector3(.71,.182,.608),"bd7842")
		d.pod(Vector3(0,.038,chest+.173),Vector3(.187,.187,.055),"57f886",Vector3.ZERO,true)
	elif who=="bram":
		d.box(Vector3(0,-.012,chest+.12),Vector3(.383,.262,.064),"405785")
		for side in [-1,1]:
			d.box(Vector3(side*.131,.089,chest+.112),Vector3(.071,.274,.061),"705037",Vector3(0,0,.138*side))
			d.pod(Vector3(side*.123,.065,chest+.151),Vector3.ONE*.044,GOLD)
	if who=="tess":
		for side in [-1,1]:
			d.line(Vector3(side*.177,shoulder+.017,-.114),Vector3(side*.187,.061,chest+.066),.025,"d9feee")
	if Locals.LOOK.has(who): Locals.clothes(d,who,edge)
	if Bus.LOOK.has(who): Bus.clothes(d,who,edge)
	d.finish()
	var h := Kit.new(head)
	var z := head_size.z*.5
	var w := head_size.x*.5
	var top := head_size.y*.5
	for signum in [-1,1]:
		var dir: int = signum
		h.box(Vector3(dir*.09,.05,z+.025),Vector3(.023,.026,.008),"e0dcce",Vector3.ZERO,true)
		if who in ["pix","riot","r10t","tunnel_warden","byte_bully","tracker_unit","nia","tempo"] or (who == "" and style in [0,4]):
			h.box(Vector3(dir*(w+.025),0,0),Vector3(.088,.171,.169),INK)
			h.box(Vector3(dir*(w+.074),0,0),Vector3(.03,.113,.11),edge,Vector3.ZERO,true)
		else:
			h.box(Vector3(dir*w,-.02,0),Vector3(.066,.098,.064),skin)
	match who:
		"rook","sena","paz","otis","dove","jin","orla","mako","teo","aya":
			Styles.finish(h,head,hair,who,locks,edge)
		"nia":
			for side in [-1,1]:
				for i in 8:
					var theta := TAU*i/8.
					var p := Vector3(side*.224+sin(theta)*.095,top+.069+cos(theta)*.09,-.074+i*.009)
					h.pod(p,Vector3(.178,.183,.21),locks if i%2 else "293759")
				h.pod(Vector3(side*(w+.083),-.014,0),Vector3(.127,.241,.234),GOLD)
				h.pod(Vector3(side*(w+.148),-.014,0),Vector3(.018,.138,.125),INK)
			h.line(Vector3(.192,.211,z),Vector3(.092,.217,z+.061),.032,edge)
		"bao":
			for i in 7:
				h.pod(Vector3(-.198+.068*i,top+.047+sin(i*1.98)*.045,0),Vector3(.164,.273,.377),locks,Vector3(.29,0,-.613))
			M.block(head,Vector3(0,top-.026,.006),Vector3(.535,.11,.512),edge,.04)
			for i in 2:
				h.pod(Vector3(-.315,.153-.141*i,.042),Vector3(.092,.378,.087),edge,Vector3(0,0,-.76+i*.327))
			h.box(Vector3(0,-.074,z+.035),Vector3(.124,.032,.016),"fff3cf")
		"bram":
			h.pod(Vector3(.0,top+.018,0),Vector3(.647,.416,.558),coat)
			M.block(head,Vector3(.0,top-.025,.041),Vector3(.68,.069,.618),coat,.029)
			h.pod(Vector3(.0,top+.063,.276),Vector3(.17,.17,.117),edge)
			h.pod(Vector3(.0,top+.064,.307),Vector3(.119,.119,.078),"ffdb84",Vector3.ZERO,true)
			for i in 9:
				var x := -.21+.0525*i
				h.pod(Vector3(x,-.173+absf(x)*.25,z-.013),Vector3(.112,.238-absf(x)*.321,.174),locks)
		"fin":
			for side in [-1,1]:
				M.block(head,Vector3(w*side,.0,.003),Vector3(.119,.498,.473),locks,.043)
				h.box(Vector3((w+.063)*side,-.037,.005),Vector3(.027,.385,.034),INK,Vector3(.35,0,0))
				h.box(Vector3(.149*side,-.033,z+.019),Vector3(.094,.014,.017),edge,Vector3(0,0,.53*side),true)
			h.pod(Vector3(-.221,.067,z+.031),Vector3(.164,.074,.042),"f7652d",Vector3(0,0,.48))
			for j in 9:
				h.pod(Vector3(-.21+.052*j,top-.026,z-.014),Vector3(.071,.192,.107),locks)
		"tempo":
			for side in [-1,1]:
				for j in 4:
					for k in 6:
						h.pod(Vector3(side*(.239+.033*j+.014*sin(k)),.211-k*.122,.043-j*.076),
								Vector3(.113,.156,.096),locks if k%3 else "892771")
				h.pod(Vector3(w*side,.098,z),Vector3(.068,.063,.141),edge,Vector3.ZERO,true)
			M.block(head,Vector3(0,.125,z+.052),Vector3(.539,.064,.123),edge,.025,0,1.33)
			h.box(Vector3(.0,.177,z+.13),Vector3(.59,.032,.16),"b21f6b",Vector3(-.129,0,0))
		"sula":
			h.pod(Vector3(.0,.058,-.1),Vector3(.759,.764,.601),"a06128")
			for i in 20:
				var a := i*TAU/20.
				h.pod(Vector3(.351*cos(a),.048+.34*sin(a),.136),Vector3.ONE*.112,edge if i%3 else "c07236")
			for i in 5:
				h.pod(Vector3(-.161+.074*i,.165,z-.014),Vector3(.156,.148,.13),locks,Vector3(.24,0,.396))
			h.pod(Vector3(.002,.378,.042),Vector3(.293,.143,.322),edge)
		"tracker_unit":
			M.block(head,Vector3(0,.044,z+.009),Vector3(.504,.129,.072),INK,.04)
			M.block(head,Vector3(0,.052,z+.052),Vector3(.408,.03,.021),edge,.008,0,1.52)
			for side in [-1,1]:
				h.box(Vector3(side*.177,-.089,z+.032),Vector3(.089,.173,.05),INK,Vector3(0,0,-.04*side))
				h.box(Vector3(side*.173,-.083,z+.061),Vector3(.052,.15,.035),skin)
				h.box(Vector3(side*.122,top+.033,z-.021),Vector3(.018,.168,.115),INK,Vector3(-.172,.22*side,0))
		"glitch","sparks":
			for i in 12:
				var a := i*TAU/12.
				h.pod(Vector3(cos(a)*w,top+sin(i*1.1)*.025,sin(a)*z),Vector3(.145,.195,.162),locks)
			if who == "glitch":
				M.block(head,Vector3(0,.034,z+.04),Vector3(.513,.15,.077),INK,.036)
				M.block(head,Vector3(0,.029,z+.087),Vector3(.424,.098,.035),edge,.026,0,.68)
				h.box(Vector3(.113,.041,z+.109),Vector3(.022,.082,.021),"ffeda8",Vector3(0,0,-.46),true)
			else:
				for s in [-1,1]:
					h.pod(Vector3(s*.088,-.078,z+.021),Vector3(.231,.094,.084),locks,Vector3(0,0,s*.164))
					h.pod(Vector3(s*.111,top+.018,z+.039),Vector3(.221,.196,.134),edge)
					h.pod(Vector3(s*.111,top+.018,z+.091),Vector3(.161,.15,.085),"304559")
					h.pod(Vector3(s*.111,top+.034,z+.136),Vector3(.084,.023,.015),"ffd392")
		"marlowe":
			h.box(Vector3(0,.298,0),Vector3(.424,.053,.382),INK)
			h.box(Vector3(.147,.301,z),Vector3(.059,.053,.021),GOLD)
			M.block(head,Vector3(0,-.155,z*.46),Vector3(.452,.127,.292),locks,.06)
			for s in [-1,1]:
				h.box(Vector3(s*.193,-.061,z-.047),Vector3(.066,.186,.121),locks)
				h.box(Vector3(s*.087,-.081,z+.031),Vector3(.187,.052,.061),locks,Vector3(0,0,-.148*s))
				h.box(Vector3(s*.109,.085,z+.017),Vector3(.126,.022,.035),locks)
		"vex","script_kid":
			var hood := Color(coat).darkened(.18).to_html(false)
			M.block(head,Vector3(0,top+.071,.012),Vector3(.569,.155,.54),hood,.059)
			M.block(head,Vector3(0,top+.01,.251),Vector3(.55,.049,.097),edge,.021)
			for s in [-1,1]:
				h.box(Vector3(s*(w+.043),.02,.067),Vector3(.096,.492,.387),hood,Vector3(0,0,.128*s))
				h.box(Vector3(s*.185,.017,z+.035),Vector3(.054,.387,.089),locks,Vector3(0,0,.073*s))
				h.box(Vector3(s*.148,top-.026,z),Vector3(.21,.105,.14),locks,Vector3(0,0,s*.166))
				h.box(Vector3(s*(w+.056),-.04,z+.024),Vector3(.026,.37,.025),edge,Vector3(0,0,.127*s),true)
				h.pod(Vector3(s*(w+.013),-.097,z+.041),Vector3(.038,.065,.028),GOLD)
			if who=="script_kid": h.box(Vector3(0,.04,z+.06),Vector3(.427,.069,.056),GOLD,Vector3.ZERO,true)
		"cipher":
			M.block(head,Vector3(0,.032,z+.042),Vector3(.516,.161,.078),INK,.042)
			M.block(head,Vector3(0,.022,z+.085),Vector3(.418,.083,.032),edge,.017,0,.7)
			for i in 6:
				h.pod(Vector3(-.202+i*.076,top+.061-.013*absf(2.-i),-.023),Vector3(.15,.202,.518),locks,Vector3(-.32,.51,.23))
		"tess","street_hacker":
			var bright := who=="tess"
			for i in 7:
				var x := -.184+i*.063
				for j in 6:
					h.pod(Vector3(x,top+.025+sin(j*.51)*.066,.182-j*.081),Vector3(.075,.12,.134),locks)
			for s in [-1,1]:
				h.box(Vector3(s*w,-.118,-.018),Vector3(.025,.079,.049),GOLD)
				for j in 8:
					h.pod(Vector3(.087*s+j*.012*s,.345-.078*j,-.267-j*.022),Vector3(.105,.13,.115),locks if j!=4 else (edge if bright else "c64231"))
			h.pod(Vector3(0,.296,-.261),Vector3(.356,.156,.223),locks)
		"oracle","ozark","fathom":
			if who=="oracle":
				head.get_node("HoodTop").hide()
				head.get_node("HoodBack").hide()
				h.pod(Vector3(.0,.225,-.16),Vector3(.642,.317,.447),locks)
				h.pod(Vector3(-.091,.277,-.315),Vector3(.334,.295,.286),locks)
				h.box(Vector3(0,.062,z+.04),Vector3(.412,.082,.041),edge,Vector3.ZERO,true)
			if who=="ozark":
				M.block(head,Vector3(0,-.166,.139),Vector3(.477,.256,.298),locks,.076)
				for i in 4:
					h.pod(Vector3(-.135+i*.09,-.25,.211),Vector3(.146,.196,.187),locks)
			for s in [-1,1]:
				h.pod(Vector3(s*w,.068,-.041),Vector3(.132,.319,.261),locks)
				h.box(Vector3(s*w,-.098,.097),Vector3(.039,.157,.046),GOLD)
				if who!="oracle":
					h.pod(Vector3(s*.117,top+.022,z+.016),Vector3(.234,.226,.167),INK)
					h.pod(Vector3(s*.117,top+.022,z+.076),Vector3(.153,.172,.094),edge,Vector3.ZERO,true)
		"packet_jackal":
			# The street mask echoes the pointed silhouette in his printed card.
			M.block(head,Vector3(0,.063,z),Vector3(.48,.145,.15),INK,.05)
			h.box(Vector3(0,-.045,z+.095),Vector3(.247,.157,.296),edge,Vector3(.18,0,0))
			h.box(Vector3(0,-.08,z+.238),Vector3(.127,.094,.069),INK)
			for side in [-1,1]:
				h.box(Vector3(.155*side,top+.128,-.02),Vector3(.118,.26,.136),edge,Vector3(0,0,-.29*side))
				h.box(Vector3(.11*side,.066,z+.081),Vector3(.129,.038,.023),GOLD,Vector3(0,0,.24*side),true)
		"deep_marrow":
			h.pod(Vector3(0,.023,0),Vector3(.69,.7,.69),"795137")
			for side in [-1,1]:
				h.pod(Vector3(.151*side,.035,z+.088),Vector3(.254,.257,.142),INK)
				h.pod(Vector3(.151*side,.035,z+.147),Vector3(.17,.17,.073),MINT,Vector3.ZERO,true)
				h.line(Vector3(side*.288,.003,0),Vector3(side*.32,-.33,.16),.07,"c68940")
		"ghost_admin":
			h.box(Vector3(0,.045,z+.027),Vector3(.45,.115,.051),"3a255f")
			for side in [-1,1]:
				h.box(Vector3(side*.115,.043,z+.055),Vector3(.144,.022,.02),edge,Vector3.ZERO,true)
				h.box(Vector3(side*w,.013,0),Vector3(.102,.56,.45),locks,Vector3(0,0,.145*side))
				h.box(Vector3(side*(w+.043),.025,.06),Vector3(.022,.52,.034),edge,Vector3(0,0,.145*side),true)
			h.box(Vector3(0,0,-z),Vector3(.48,.55,.18),locks)
			for j in 9:
				var x := -.26+j*.065
				h.line(Vector3(x*.79,.213,z+.067),Vector3(x,-.25,z+.088),.009,"a464cb",true)
		"ice_barron":
			h.box(Vector3(0,.065,z+.042),Vector3(.45,.024,.044),GOLD, Vector3.ZERO,true)
			for i in 4:
				h.pod(Vector3(-.141+i*.092,top+.07-.014*absf(2.-i),-.035),Vector3(.19,.178,.536),locks,Vector3(.21,-.37,-.23))
			h.pod(Vector3(.004,-.114,z+.026),Vector3(.073,.112,.021),"d8eeff")
			h.box(Vector3(.126,.04,z+.038),Vector3(.132,.082,.029),"8d8956")
			h.box(Vector3(.126,.049,z+.055),Vector3(.091,.018,.02),GOLD,Vector3.ZERO,true)
		"byte_bully":
			M.block(head,Vector3(0,-.094,z),Vector3(.482,.143,.11),coat,.029)
			for i in 5: h.box(Vector3(-.14+i*.07,-.09,z+.062),Vector3(.028,.063,.017),INK)
			if hair: hair.scale.x = .33
		"tunnel_warden":
			for i in 6:
				h.box(Vector3(-.168+i*.063,top+.066,.067),Vector3(.102,.14,.395),locks,Vector3(-.25,.25,.58))
			h.box(Vector3(-.136,.056,z+.037),Vector3(.172,.168,.038),"273044")
			h.box(Vector3(-.136,.056,z+.067),Vector3(.115,.108,.04),"f5ae32",Vector3.ZERO,true)
		"riot","r10t","player_band":
			for i in 5:
				h.box(Vector3(-.134+.056*i,top+.066,.043),Vector3(.078,.158,.36),locks,Vector3(-.41,.63,.40))
			h.box(Vector3(-.095,.043,z+.051),Vector3(.157,.03,.021),MINT,Vector3.ZERO,true)
		"pix":
			M.block(head,Vector3(0,.206,-.043),Vector3(.485,.174,.448),INK,.067)
			h.box(Vector3(.133,.178,z+.022),Vector3(.124,.075,.035),edge,Vector3(0,0,-.28))
			for side in [-1,1]:
				h.box(Vector3(side*w,-.011,.111),Vector3(.07,.38,.136),locks,Vector3(.32,0,-.13*side))
				h.line(Vector3(side*.087,.225,.01),Vector3(.186*side,.415,-.036),.019,INK)
				h.pod(Vector3(.186*side,.415,-.036),Vector3.ONE*.061,GOLD,Vector3.ZERO,true)
				h.pod(Vector3(side*.201,-.017,-.079),Vector3(.128,.45,.207),locks)
				h.pod(Vector3(side*.25,-.197,-.143),Vector3(.195,.155,.191),locks)
				h.pod(Vector3(side*.247,-.223,.118),Vector3(.129,.146,.11),edge)
			h.pod(Vector3(-.084,.119,.182),Vector3(.213,.116,.112),locks,Vector3(0,0,.39))
		_:
			if Locals.LOOK.has(who):
				Locals.face(h,head,hair,who,locks,edge)
			elif Bus.LOOK.has(who):
				Bus.face(h,hair,who,locks,edge)
			elif Styles.CLUB.has(who):
				Styles.club_style(h,hair,who,locks,edge)
			elif hair:
				h.box(Vector3(-.10,.163,z-.029),Vector3(.194,.11,.122),locks,Vector3(.21,0,.21))
				if style in [2,3]:
					h.box(Vector3(0,top+.089,0),Vector3(.49,.117,.46),coat)
					h.box(Vector3(0,top+.051,z),Vector3(.52,.037,.27),edge)
				if hair.scale.y > 1.5:
					h.box(Vector3(0,-.01,-z),Vector3(.50,.5,.136),locks)
	h.finish(Styles.CLUB.has(who))
	# Only this rig has identical left and right limbs with rigid hands.
	# Coat, skin and hair vary from person to person. The boots are common.
	if ch.scene_file_path=="res://assets/iso/characters/char_citizen.tscn":
		_boot = M.join_trim(ch.get_node("LegL"),_boot)
		M.join_trim(ch.get_node("LegR"),_boot)
		var sleeve := M.join_trim(body.get_node("ArmL"))
		M.join_trim(body.get_node("ArmR"),sleeve)
		M.join_trim(head)
