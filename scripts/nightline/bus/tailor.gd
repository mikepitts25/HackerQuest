extends RefCounted
## Sixteen commuters at street scale. Carry the portrait's biggest shapes
## and colours through to the animated rig, including a tool on one hand.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Ink := preload("res://scripts/nightline/shore/costumes.gd")
const NIGHT := "161831"
const RED := "ed402e"
const GOLD := "ffb82b"
const ICE := "70ffea"
const PAPER := "fff2ce"
const LOOK := {
	"oona":["109891","ffe9bd","eee6dc","80422f"],
	"kit":["d13b39","ffc034","c45525","f09e6d"],
	"basil":["f9d7a3","e45939","1f1a2e","ac5b35"],
	"del":["ffb018","344eea","122dab","813e28"],
	"yuzu":["547d40","ffcf52","1d2032","e5915f"],
	"nils":["7f3789","fb67a3","fff0d6","de8659"],
	"saff":["ff631e","40e8cb","4e2630","a85838"],
	"remy":["293a73","ff3a27","19182d","d1774d"],
	"luz":["fff5d5","55c7e9","612b1d","c97140"],
	"han":["1f3361","ffc62a","ebdfd4","d48657"],
	"zia":["f32680","fff1c9","ec2980","773b2e"],
	"walt":["e05023","57e7cc","2e1f28","ad5638"],
	"fern":["9bd23d","ffe594","154335","cd724a"],
	"dot":["f5ab23","964387","f5e6ca","ea9563"],
	"dex":["1d1d2b","fb3d17","ff3b18","c76f44"],
	"punch":["198da0","ffb72b","ffb924","ffb52e"],
}


static func clothes(d: Kit, who: String, edge: String) -> void:
	match who:
		"oona","fern","basil","walt","yuzu":
			for s in [-1,1]:
				d.line(Vector3(s*.183,.26,0),Vector3(s*.117,-.002,.214),.051,edge)
				d.pod(Vector3(s*.117,0,.24),Vector3.ONE*.045,GOLD)
			if who=="oona":
				for i in 12:
					d.pod(Vector3(.173*cos(i*7.),.133-i*.025,.231),Vector3(.032,.024+.034*(i%3),.019),[RED,GOLD,ICE][i%3])
		"kit","remy","dot","luz","saff":
			d.pod(Vector3(0,.226,.007),Vector3(.665,.138,.482),edge)
			d.pod(Vector3(-.163,.095,.193),Vector3(.106,.412,.092),edge,Vector3(-.36,0,-.416))
			if who=="luz":
				for s in [-1,1]:
					d.line(Vector3(s*.179,.23,.134),Vector3(s*.071,-.056,.291),.027,NIGHT)
				d.pod(Vector3(0,-.104,.286),Vector3(.133,.125,.061),"60889f")
		"han","punch","dex":
			for s in [-1,1]:
				d.box(Vector3(s*.147,.115,.203),Vector3(.115,.244,.042),NIGHT,Vector3(0.,0.,-.45*s))
				for i in 3: d.pod(Vector3(s*(.087+i*.057),.053+i*.062,.232),Vector3.ONE*.042,PAPER)
				if who=="punch": d.pod(Vector3(s*.075,.116,.273),Vector3(.18,.161,.131),RED)
			if who=="han": d.box(Vector3(0,.006,.246),Vector3(.086,.346,.043),GOLD)
		"del","nils","zia":
			for s in [-1,1]:
				d.box(Vector3(s*.153,.029,.185),Vector3(.024,.457,.036),edge,Vector3(.258,0,-.097*s))
				d.box(Vector3(s*.102,.032,-.179),Vector3(.087,.376,.036),PAPER)


static func face(h: Kit, hair: MeshInstance3D, who: String, locks: String, edge: String) -> void:
	if hair: hair.hide()
	if who not in ["punch","basil","nils","walt"]:
		h.box(Vector3(.0,-.076,.206),Vector3(.092,.018,.018),NIGHT)
		for s in [-1,1]: h.box(Vector3(.051*s,-.067,.206),Vector3(.031,.018,.017),NIGHT,Vector3(0,0,.54*s))
	if who!="nils": h.pod(Vector3(.0,.173,-.031),Vector3(.538,.209,.509),locks)
	match who:
		"oona","kit","dot","fern":
			for j in 17:
				var a := TAU*j/17.
				var p := Vector3(.273*sin(a),.177+.087*cos(3*a),.201*cos(a)-.039)
				var tint := Color(locks).darkened(.1*(j%3)).to_html(false)
				h.pod(p,Vector3(.194,.244,.194) if who!="oona" else Vector3(.249,.284,.243),tint)
				if who=="fern" and j%5==1: _flower(h,p+Vector3.UP*.135)
			h.pod(Vector3(.0,.296,-.059),Vector3(.593,.297,.568),locks)
			if who in ["kit","dot"]:
				h.pod(Vector3(.011,.331,-.057),Vector3(.683,.319,.593),edge)
				h.pod(Vector3(.0,.266,.013),Vector3(.711,.108,.657),edge)
				if who=="dot": h.pod(Vector3(.0,.511,-.03),Vector3.ONE*.21,"e377be")
			elif who=="oona":
				h.pod(Vector3(0,.271,-.108),Vector3(.704,.528,.634),locks)
				h.line(Vector3(-.302,-.044,.242),Vector3(-.264,.43,.237),.049,RED)
				for s in [-1,1]:
					h.pod(Vector3(s*.255,-.117,.1),Vector3(.078,.132,.071),GOLD)
					h.box(Vector3(s*.154,-.032,.22),Vector3(.117,.052,.025),RED if s<0 else ICE,Vector3(0,0,-.26))
		"basil","nils","walt":
			for s in [-1,1]:
				h.pod(Vector3(s*.09,-.07,.228),Vector3(.222,.1,.085),locks,Vector3(0,0,.246*s))
				h.pod(Vector3(s*.193,-.061,.218),Vector3(.121,.073,.064),locks,Vector3(0,0,.954*s))
			if who=="basil":
				h.pod(Vector3(.0,.222,.0),Vector3(.609,.302,.551),RED)
				for j in range(-2,3):
					h.box(Vector3(j*.095,.207,.268),Vector3(.031,.188,.024),PAPER)
				for j in 2: h.box(Vector3(0,.144+.1*j,.266),Vector3(.49,.026,.031),PAPER)
				h.pod(Vector3(.309,.206,-.138),Vector3.ONE*.173,RED)
			elif who=="nils":
				Ink._lenses(h,.024,GOLD,edge)
				for s in [-1,1]: h.pod(Vector3(s*.217,.105,-.051),Vector3(.093,.155,.352),locks)
			else:
				h.pod(Vector3(0,-.159,.115),Vector3(.502,.254,.312),locks)
				h.box(Vector3(0,.262,.064),Vector3(.58,.308,.392),"24524b",Vector3(.398,0,0))
				h.box(Vector3(0,.209,.269),Vector3(.467,.176,.039),NIGHT,Vector3(.398,0,0))
				h.box(Vector3(0,.201,.292),Vector3(.361,.112,.033),ICE,Vector3(.398,0,0),true)
		"yuzu","luz","zia","han":
			for s in [-1,1]:
				h.pod(Vector3(s*.23,.013,-.089),Vector3(.126,.418,.319),locks)
				h.pod(Vector3(s*.261,-.094,.12),Vector3(.062,.092,.055),edge,Vector3.ZERO,true)
				h.pod(Vector3(s*.09,.207,.04),Vector3(.292,.219,.463),locks,Vector3(.24,0,.445*s))
			if who=="yuzu":
				h.pod(Vector3(-.129,.32,.026),Vector3(.378,.167,.335),"679443")
				for j in 4:
					var v := Vector3(-.129,.32,.026)
					var tip := v+Vector3((j-2)*.116,.198+.07*sin(j),.073)
					h.line(v,tip,.017,PAPER)
					h.pod(tip,Vector3.ONE*.065,GOLD if j%2 else RED)
			elif who=="luz":
				for s in [-1,1]: h.pod(Vector3(s*.221,.313,-.114),Vector3.ONE*.236,locks)
			elif who=="zia":
				h.pod(Vector3(.0,.37,-.141),Vector3(.311,.291,.32),edge)
				for i in 6:
					h.pod(Vector3(.095*sin(i),.25,-.314-i*.041),Vector3(.086,.637,.115),locks,Vector3(-.62,0,sin(i)*.348))
			else: Ink._lenses(h,.024,GOLD,"1f3a90")
		"saff":
			h.pod(Vector3(0,.132,-.13),Vector3(.765,.724,.678),"ff6022")
			h.pod(Vector3(0,.264,.14),Vector3(.689,.202,.361),"ff8328",Vector3(.281,0,0))
			for s in [-1,1]:
				h.pod(Vector3(s*.267,.045,.147),Vector3(.121,.341,.109),"ff8328")
				h.line(Vector3(s*.238,-.074,.159),Vector3(s*.112,-.207,.229),.041,"ffbd5b")
		"dex","del":
			for j in 8:
				var p := Vector3(.052*sin(4.*j),.252,-.208+.059*j)
				if who=="del": p.x = -.168+j*.054
				h.pod(p,Vector3(.111,.277,.261) if who=="del" else Vector3(.114,.547,.158),locks,Vector3(.42,.123,-.257))
			for s in [-1,1]:
				if who=="del":
					h.pod(Vector3(s*.265,.018,0),Vector3(.211,.31,.288),NIGHT)
					h.pod(Vector3(s*.315,.018,0),Vector3(.123,.281,.242),GOLD)
				else: h.pod(Vector3(s*.239,-.093,.079),Vector3.ONE*.091,PAPER)
		"remy","punch":
			var shade := GOLD if who=="punch" else "283b6e"
			h.pod(Vector3(.0,.236,-.014),Vector3(.671,.235,.63),shade)
			h.pod(Vector3(0,.153,.226),Vector3(.591,.067,.302),NIGHT)
			if who=="punch":
				h.box(Vector3(0,0,.222),Vector3(.511,.344,.105),NIGHT)
				h.pod(Vector3(0,.246,.296),Vector3(.111,.115,.065),PAPER)
				for s in [-1,1]:
					h.pod(Vector3(s*.09,.0,.277),Vector3(.091,.165,.053),ICE,Vector3.ZERO,true)
					h.pod(Vector3(s*.255,0,0),Vector3(.182,.286,.274),"2296ab")
					h.pod(Vector3(s*.326,0,0),Vector3(.069,.202,.196),GOLD)
			else:
				for s in [-1,1]: h.pod(Vector3(s*.212,.042,.087),Vector3(.091,.233,.21),locks)


static func _flower(k: Kit, p: Vector3) -> void:
	for i in 5:
		var a := TAU*i/5.
		k.pod(p+Vector3(cos(a),sin(a),0)*.069,Vector3(.117,.063,.071),PAPER,Vector3(0,0,a))
	k.pod(p+Vector3.BACK*.023,Vector3.ONE*.082,GOLD)


# Tool origin is the grip. During a shift the wrist and tool rotate
# independently, while on the walk they sit on the back of the coat.
static func tool(grip: Node3D, who: String) -> void:
	var k := Kit.new(grip)
	var copper := "bd7239"
	match who:
		"oona":
			k.line(Vector3(0,-.14,0),Vector3(0,.27,0),.044,copper)
			k.box(Vector3(0,.217,0),Vector3(.191,.116,.064),PAPER)
			for i in 7:
				k.box(Vector3(-.081+i*.027,.309+.011*sin(4*i),0),Vector3(.027,.109,.055),[ICE,ICE,GOLD][i%3],Vector3.ZERO,true)
		"kit":
			k.line(Vector3(0,0,-.13),Vector3(0,0,.346),.066,GOLD)
			k.line(Vector3(0,-.107,-.08),Vector3(0,-.107,.249),.037,copper)
			for i in 4:
				k.box(Vector3(0,-.012,-.063+i*.079),Vector3(.035,.221,.045),GOLD)
				k.pod(Vector3(0,.104,-.063+i*.079),Vector3(.071,.032,.066),PAPER)
				k.pod(Vector3(0,0,.269+.036*i),Vector3(.141+.051*i,.141+.051*i,.08),GOLD)
			k.pod(Vector3(0,0,.412),Vector3(.202,.202,.042),"713c20")
		"basil":
			k.box(Vector3(0,.06,0),Vector3(.473,.039,.334),NIGHT)
			k.pod(Vector3(0,.116,0),Vector3(.417,.173,.317),copper)
			k.pod(Vector3(0,.166,0),Vector3(.381,.115,.293),"ffac4b")
			for i in 3: k.box(Vector3(i*.07-.07,.219,0),Vector3(.027,.021,.131),copper,Vector3(0,.46,0))
		"del","saff","punch":
			k.box(Vector3(0,.093,0),Vector3(.236,.326,.124),NIGHT)
			k.box(Vector3(0,.12,.064),Vector3(.196,.14,.026),ICE,Vector3.ZERO,true)
			for i in 3: k.box(Vector3(.059*i-.059,0,.064),Vector3(.037,.042,.022),RED if i else GOLD)
			if who=="saff":
				k.box(Vector3(0,.336,0),Vector3(.024,.218,.024),PAPER)
				for i in 3:
					var v := Vector3(sin(i*TAU/3.),0,cos(i*TAU/3.))
					k.line(Vector3.UP*.43,Vector3.UP*.43+v*.176,.021,PAPER)
					k.pod(Vector3.UP*.43+v*.188,Vector3(.114,.096,.088),RED)
			elif who=="punch":
				k.box(Vector3(0,.349,0),Vector3(.164,.201,.026),PAPER)
				k.pod(Vector3(0,.373,.027),Vector3.ONE*.064,RED)
			else:
				k.line(Vector3(.065,.19,0),Vector3(.085,.403,0),.024,GOLD)
		"yuzu","dex":
			k.box(Vector3(0,.087,0),Vector3(.069,.396,.059),"95a6b0")
			for s in [-1,1]:
				if who=="yuzu":
					k.pod(Vector3(.074*s,-.052,0),Vector3(.144,.169,.04),RED)
					k.line(Vector3(-.042*s,-.05,0),Vector3(.104*s,.34,0),.04,PAPER)
				else: k.box(Vector3(.074*s,.28,0),Vector3(.078,.149,.061),PAPER,Vector3(0,0,-.315*s))
		"nils","remy","luz":
			var pile := who=="nils"
			var tint := "67adcc" if who=="luz" else PAPER
			for i in (4 if pile else 1):
				k.box(Vector3(0,.078+i*.058,0),Vector3(.391,.054,.262),tint if i%2==0 else "ea86a0")
			if not pile:
				for i in 4: k.box(Vector3(0,.113,.052-.047*i),Vector3(.161+.051*(i%3),.015,.021),NIGHT)
				k.box(Vector3(0,.115,.1),Vector3(.322,.015,.037),RED if who=="remy" else PAPER)
		"han":
			k.box(Vector3(0,.052,0),Vector3(.391,.056,.406),copper)
			for i in 16:
				k.box(Vector3((i%4-1.5)*.09,.092,(i/4-1.5)*.09),Vector3(.09,.021,.09),PAPER if (i+i/4)%2 else NIGHT)
			k.pod(Vector3(.044,.144,.044),Vector3(.067,.126,.069),GOLD)
		"zia":
			k.box(Vector3(0,.112,0),Vector3(.167,.178,.349),"ff3981")
			k.box(Vector3(0,.227,-.086),Vector3(.169,.171,.172),PAPER)
			for i in 3: k.pod(Vector3(0,.0,.118-i*.118),Vector3(.077,.097,.097),ICE,Vector3.ZERO,true)
		"walt":
			k.line(Vector3(0,-.1,-.031),Vector3(0,.18,.054),.085,NIGHT)
			k.line(Vector3(0,.18,.054),Vector3(0,.16,.277),.048,GOLD)
			k.pod(Vector3(0,.16,.296),Vector3(.067,.07,.131),ICE,Vector3.ZERO,true)
		"fern":
			for i in 3:
				var p := Vector3((i-1)*.172,.233+.17*(i%2),0)
				k.line(Vector3(0,-.123,0),p,.028,"64b959")
				_flower(k,p)
		"dot":
			k.pod(Vector3(0,.067,0),Vector3.ONE*.242,"d6578c")
			for s in [-1,1]:
				k.line(Vector3(0,.024,0),Vector3(s*.14,.332,0),.027,GOLD)
	k.finish(true)
