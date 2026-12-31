extends RefCounted
## Compact silhouettes cut for the same articulated street rig.
const Kit := preload("res://scripts/nightline/scenery.gd")
const M := preload("res://scripts/nightline/models.gd")
const INK := "171635"
const TEAL := "39ffec"
const CLUB := {
	"club_rays":["752b76","ff508e","ec2f5c","713e38"],
	"club_wave":["185774","58e4f6","fa8556","e89668"],
	"club_fins":["16705b","ffcb56","f59ccc","93473e"],
	"club_silver":["d0e3e3","79dbff","bfbdea","8f5142"],
	"club_coil":["b93a57","ffac45","312241","9e5642"],
	"club_pearl":["33548d","e1f7ff","ecb57f","cf794b"],
	"club_stereo":["d34c20","fed43f","006f87","905347"],
	"club_crown":["138697","cdfe62","39215a","cc8155"],
	"club_jet":["832553","f0873e","251835","e7a66f"],
	"club_disco":["6947a5","6bf5e8","d8cdff","733831"],
	"club_comet":["58217d","ef61ee","fc4673","9e5943"],
	"club_mist":["72bfcd","ffeeb6","253051","ba694d"],
}


# The overhead view sees the backs of these heads. Give each a silhouette,
# with the lit details wrapping around the sides.
static func club_style(h: Kit, hair: MeshInstance3D, who: String, locks: String, edge: String) -> void:
	match who:
		"club_rays":
			hair.scale.x = .55
			for j in 6:
				h.box(Vector3(.0,.316,.192-.081*j),Vector3(.126,.296,.107),edge if j==4 else locks,Vector3(-.669,0,0))
		"club_wave":
			for j in 5:
				h.pod(Vector3(-.162+.093*j,.224,.03),Vector3(.175,.216,.447),locks,Vector3(-.22,.19,-.71))
			h.box(Vector3(0,.146,.0),Vector3(.506,.041,.448),edge,Vector3.ZERO,true)
		"club_fins":
			for s in [-1,1]:
				h.pod(Vector3(.211*s,.267,-.013),Vector3(.161,.325,.207),locks,Vector3(.214,0,-.413*s))
				h.box(Vector3(.23*s,.27,-.11),Vector3(.03,.171,.046),edge,Vector3(0,0,-.413*s),true)
		"club_silver":
			for s in [-1,1]:
				h.pod(Vector3(.221*s,.073,.018),Vector3(.132,.532,.384),locks)
			h.box(Vector3(0,.036,.0),Vector3(.543,.119,.496),INK)
			h.box(Vector3(0,.042,.0),Vector3(.551,.035,.507),edge,Vector3.ZERO,true)
		"club_coil":
			for i in 12:
				var a := i*TAU/12.
				h.pod(Vector3(.223*cos(a),.189,.216*sin(a)),Vector3(.189,.229,.191),locks)
			h.pod(Vector3(.0,.299,.0),Vector3(.536,.218,.534),locks)
			h.pod(Vector3(.084,.41,-.059),Vector3(.099,.099,.099),edge,Vector3.ZERO,true)
		"club_pearl":
			h.pod(Vector3(0,.217,0),Vector3(.562,.344,.521),INK)
			h.box(Vector3(0,.184,-.117),Vector3(.466,.052,.579),edge,Vector3(.07,0,0))
			h.box(Vector3(0,.246,-.233),Vector3(.197,.047,.048),edge,Vector3.ZERO,true)
		"club_stereo":
			for s in [-1,1]:
				h.pod(Vector3(s*.183,.312,-.078),Vector3(.297,.311,.288),locks)
				h.pod(Vector3(s*.274,.018,0),Vector3(.124,.261,.232),edge)
				h.pod(Vector3(s*.333,.018,0),Vector3(.048,.15,.141),TEAL,Vector3.ZERO,true)
		"club_crown":
			h.pod(Vector3(.0,.276,0),Vector3(.561,.295,.496),locks)
			for j in 9:
				var a := j*TAU/9.
				h.pod(Vector3(.21*cos(a),.312,.21*sin(a)),Vector3(.083,.097,.083),edge,Vector3.ZERO,true)
		"club_jet":
			for j in 5:
				h.pod(Vector3(.182,.24-.071*j,-.226-.049*j),Vector3(.129,.177,.146),edge if j==1 else locks)
			h.box(Vector3(0,.016,.218),Vector3(.497,.076,.044),edge,Vector3.ZERO,true)
		"club_disco":
			hair.hide()
			h.pod(Vector3(0,.061,0),Vector3(.697,.676,.636),locks)
			h.box(Vector3(.0,.06,.0),Vector3(.577,.146,.537),INK)
			h.box(Vector3(.0,.04,.0),Vector3(.581,.037,.547),edge,Vector3.ZERO,true)
		"club_comet":
			for j in 4:
				h.pod(Vector3(.173-.114*j,.27,-.044),Vector3(.177,.19,.542),locks,Vector3(.218,-.32,0))
			h.pod(Vector3(.0,.293,-.276),Vector3(.241,.165,.173),edge,Vector3.ZERO,true)
			h.pod(Vector3(.0,.402,-.401),Vector3(.219,.265,.314),locks,Vector3(-.52,0,0))
		"club_mist":
			for j in 9:
				var a := .64+float(j)*.622
				h.pod(Vector3(.229*sin(a),.061,.239*cos(a)),Vector3(.123,.435,.123),locks)
				if j%2==1: h.pod(Vector3(.229*sin(a),-.09,.239*cos(a)),Vector3.ONE*.121,edge)


static func finish(h: Kit, head: MeshInstance3D, hair: MeshInstance3D, who: String, locks: String, edge: String) -> void:
	match who:
		"teo":
			for j in 9:
				h.pod(Vector3(-.25+j*.062,.213+sin(j*3.49)*.038,.064),Vector3(.153,.166,.428),locks,Vector3(.145,.29,.12))
			for s in [-1,1]:
				h.pod(Vector3(s*.078,-.084,.224),Vector3(.173,.046,.054),INK,Vector3(0,0,-.27*s))
				h.box(Vector3(s*.161,.37,0),Vector3(.389,.166,.395),"fff0db",Vector3(0,0,.343*s))
			h.box(Vector3(0,.309,.134),Vector3(.584,.079,.173),"ffdfa8")
			h.box(Vector3(0.,-.231,.058),Vector3(.52,.087,.443),edge)
			h.box(Vector3(-.095,-.296,.261),Vector3(.109,.192,.061),edge,Vector3(.21,0,-.384))
		"aya":
			for i in 9:
				h.box(Vector3(-.223+.055*i,.188,.19),Vector3(.065,.19,.066),locks)
			for s in [-1,1]:
				h.pod(Vector3(s*.254,.069,-.073),Vector3(.141,.527,.511),locks)
				var lens := Vector3(s*.112,.026,.228)
				for a in [-1,1]:
					h.box(lens+Vector3(0,.053*a,0),Vector3(.211,.025,.022),"a22b42",Vector3(0,0,.203*s))
					h.box(lens+Vector3(.086*a,.018*s*a,0),Vector3(.027,.109,.024),"bd1733",Vector3(0,0,-.151*s))
				h.box(lens+Vector3(.04,.023,.014),Vector3(.045,.018,.009),"fff9cd",Vector3(0,0,.58),true)
			h.box(Vector3(0,.013,.235),Vector3(.086,.021,.022),"bd1733")
			h.pod(Vector3(.271,-.156,.116),Vector3(.079,.107,.041),edge,Vector3.ZERO,true)
		"rook":
			# Asymmetric sweep, with a turquoise monitor on either ear.
			for i in 8:
				var p := Vector3(-.25+i*.06,.308+.072*cos(.55*i),.069)
				h.pod(p,Vector3(.171,.313,.473),locks if i%2 else "ff593e",Vector3(.18,-.21,-.773))
			for side in [-1,1]:
				h.pod(Vector3(side*.265,-.005,0),Vector3(.16,.315,.273),INK)
				h.pod(Vector3(side*.335,-.005,0),Vector3(.04,.211,.2),TEAL,Vector3.ZERO,true)
				h.pod(Vector3(side*.35,-.005,0),Vector3(.031,.158,.15),INK)
				h.line(Vector3(side*.262,.027,-.06),Vector3(side*.186,.358,-.137),.063,INK)
			h.pod(Vector3(-.169,.126,.189),Vector3(.128,.253,.13),locks,Vector3(-.39,0,-.55))
		"sena":
			h.pod(Vector3(0,.27,-.036),Vector3(.591,.41,.562),edge)
			M.block(head,Vector3(0,.222,.012),Vector3(.59,.121,.552),edge,.058)
			for i in 9:
				h.box(Vector3(-.22+.055*i,.215,.289),Vector3(.017,.095,.009),"d48b28")
			for s in [-1,1]:
				h.pod(Vector3(s*.078,-.084,.222),Vector3(.183,.066,.059),INK,Vector3(0,0,-.31*s))
				var c := Vector3(s*.111,.026,.235)
				for i in 10:
					var a := TAU*i/10.
					h.line(c+Vector3(cos(a),sin(a),0)*.087,c+Vector3(cos(a+.628),sin(a+.628),0)*.087,.015,INK)
				h.box(c+Vector3(.043,.047,.015),Vector3(.034,.009,.014),"fff0a7",Vector3(0,0,-.64),true)
			h.box(Vector3(0,.036,.235),Vector3(.051,.021,.022),INK)
		"paz":
			for i in 9:
				h.pod(Vector3(-.25+.031*sin(3.*i),.198-i*.082,-.042+.043*i),Vector3(.151,.169,.189),locks if i%2 else "137b87")
			h.pod(Vector3(-.246,-.45,.296),Vector3(.133,.068,.134),"ff7329")
			M.block(head,Vector3(0,.19,.021),Vector3(.536,.126,.484),"d76114",.04)
			for side in [-1,1]:
				h.pod(Vector3(side*.114,.2,.24),Vector3(.247,.197,.104),INK)
				h.pod(Vector3(side*.114,.2,.281),Vector3(.213,.161,.064),"ff7b12",Vector3.ZERO,true)
				h.box(Vector3(side*.107,.208,.316),Vector3(.025,.107,.008),"ffdf7b",Vector3(0,0,-.513),true)
				h.pod(Vector3(side*.139,.295,-.014),Vector3(.307,.224,.375),locks,Vector3(.27,0,.183))
		"otis":
			h.pod(Vector3(0,.266,0),Vector3(.596,.315,.512),"ca3430")
			M.block(head,Vector3(0,.187,.134),Vector3(.58,.051,.451),"b5292a",.024)
			for i in 8:
				var x := -.202+i*.058
				h.pod(Vector3(x,-.202+absf(x)*.37,.158),Vector3(.128,.265-absf(x)*.33,.16),locks)
		"dove":
			hair.scale.y = .65
			for i in 9:
				h.pod(Vector3(-.229+i*.057,.21+.014*sin(i),.047),Vector3(.085,.18,.38),locks)
			h.pod(Vector3(.03,-.08,.22),Vector3(.039,.039,.037),"ffe383",Vector3.ZERO,true)
			for j in 3: h.box(Vector3(-.231,.04-.043*j,0),Vector3(.041,.025,.113),edge)
		"jin":
			for i in 6:
				h.pod(Vector3(-.202+i*.081,.224,.097),Vector3(.142,.201+.068*cos(i),.337),locks,Vector3(.24,.43,.27))
			h.pod(Vector3(.245,-.065,.077),Vector3.ONE*.065,"ffeac9",Vector3.ZERO,true)
		"orla":
			h.pod(Vector3(0,.176,-.157),Vector3(.62,.694,.432),"164440")
			h.pod(Vector3(0,.38,-.048),Vector3(.309,.27,.273),locks)
			for s in [-1,1]:
				h.pod(Vector3(s*.233,.069,-.041),Vector3(.149,.461,.421),locks)
				h.pod(Vector3(s*.271,-.054,-.032),Vector3(.146,.501,.573),"1a5e54",Vector3(.114,0,.19*s))
				h.pod(Vector3(s*.116,.196,.185),Vector3(.272,.139,.176),locks,Vector3(.17,0,-.37*s))
		"mako":
			hair.hide()
			h.pod(Vector3(-.246,0,0),Vector3(.103,.222,.19),"8291a3")
			h.box(Vector3(-.291,.021,.015),Vector3(.022,.096,.049),TEAL,Vector3.ZERO,true)
			for i in 8:
				var x := -.195+i*.055
				h.pod(Vector3(x,-.184+absf(x)*.22,.177),Vector3(.097,.109,.081),locks)
