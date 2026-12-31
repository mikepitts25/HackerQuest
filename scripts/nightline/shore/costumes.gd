extends RefCounted
## Goggle rims, theatre masks and hat brims are legible from the street
## camera. Keep the detail on the animated joints, including on a board.
const Kit := preload("res://scripts/nightline/scenery.gd")
const M := preload("res://scripts/nightline/models.gd")
const DARK := "17152d"
const GOLD := "ffbf42"
const IVORY := "ffedce"
const MINT := "56ffdb"
const LOOK := {
	"bea":["f8a11e","47f4ca","bb421d","914733"],
	"min":["a7293b","ffe3ae","161728","df8f60"],
	"rafi":["e75921","47f8ff","27233a","a05b3a"],
	"vera":["512683","ffd035","f4e3ca","713724"],
	"kiko":["303459","ff438a","be77dd","e58d64"],
	"alma":["176554","ff724d","382049","b35e41"],
	"moss":["b5cad3","72ffe0","70af85","75432e"],
	"gus":["2f335b","ffcb53","efdbbe","864831"],
	"asha":["6753a0","b0fc35","3b1829","c96a3d"],
	"tilda":["f7b719","fff490","15213b","ee9964"],
	"pip":["974424","67ffd2","cd4823","eea975"],
	"leon":["27253a","ff6732","232033","80412b"],
	"nell":["e8a921","f84136","21192d","bf6a43"],
	"noor":["252956","ffd766","e9921e","ab623c"],
	"clove":["ffac18","f559bf","732c83","d77b4c"],
}


static func clothes(d: Kit, who: String, edge: String) -> void:
	match who:
		"bea","asha","min","moss":
			for s in [-1,1]:
				d.line(Vector3(s*.173,.227,-.03),Vector3(s*.105,.062,.197),.048,"873522" if who=="bea" else edge)
				d.pod(Vector3(s*.105,.061,.223),Vector3.ONE*.045,GOLD)
			if who=="asha":
				for i in 12:
					d.pod(Vector3(sin(72.*i)*.177,.098-i*.021,.218),Vector3.ONE*(.026+.017*(i%3)),[edge,"ff573a","60c3f1"][i%3])
		"rafi","tilda":
			if who=="rafi":
				for s in [-1,1]:
					d.pod(Vector3(s*.159,.041,-.279),Vector3(.171,.587,.201),MINT)
					d.box(Vector3(s*.159,.072,-.279),Vector3(.167,.112,.206),DARK)
				d.pod(Vector3(0,.204,.014),Vector3(.698,.182,.596),"ff8030")
			else:
				for s in [-1,1]:
					d.line(Vector3(s*.172,.232,.088),Vector3(s*.114,-.065,.248),.03,DARK)
					d.line(Vector3(s*.114,-.065,.248),Vector3(0,-.176,.252),.025,DARK)
				d.pod(Vector3(0,-.156,.264),Vector3(.103,.103,.043),IVORY)
			d.box(Vector3(0,-.108,-.163),Vector3(.512,.072,.054),edge,Vector3.ZERO,true)
		"vera","leon","gus","pip":
			for s in [-1,1]:
				d.box(Vector3(.134*s,.154,.181),Vector3(.146,.218,.048),edge if who=="leon" else DARK,Vector3(0,0,-.39*s))
				d.pod(Vector3(s*.047,.063 if who=="pip" else -.141,.226),Vector3(.118,.092,.057) if who=="pip" else Vector3.ONE*.037,"f44342" if who=="pip" else GOLD)
			d.box(Vector3(0,.092,.224),Vector3(.052,.227,.03),"e81738" if who=="gus" else IVORY)
		"alma","kiko","nell","noor":
			d.pod(Vector3(0,.186,.018),Vector3(.656,.168,.553),edge)
			d.pod(Vector3(-.2,.15,-.28),Vector3(.138,.448,.062),edge,Vector3(.322,0,.183))
			d.box(Vector3(.162,.143,.278),Vector3(.177,.058,.018),GOLD)
		"clove":
			for i in 16:
				d.pod(Vector3(-.19+(i%4)*.123,.133-(i/4)*.093,.182),Vector3(.056,.067,.039),DARK,Vector3(0,0,sin(i)))


static func _lenses(h: Kit, y: float, rim: String, glass: String) -> void:
	h.box(Vector3(0,y,.263),Vector3(.218,.033,.031),rim)
	for s in [-1,1]:
		var p := Vector3(s*.12,y,.24)
		h.pod(p,Vector3(.233,.195,.112),rim)
		h.pod(p+Vector3(0,0,.056),Vector3(.18,.142,.077),glass)
		h.pod(p+Vector3(-.031,.033,.096),Vector3(.067,.029,.012),IVORY,Vector3(0,0,-.49),true)


static func _curls(h: Kit, who: String, locks: String) -> void:
	var high := who=="bea" or who=="asha"
	var center := Vector3(-.041,.318,-.079) if high else Vector3(0,.041,-.098)
	for i in 16:
		var theta := TAU*i/16.
		var v := Vector3(sin(theta)*(.28 if high else .291),cos(theta)*.14,.135*sin(i*1.271))
		if not high: v.y *= 1.91
		var silver := who=="alma" and i in [0,14,15]
		var shade := "eee2cc" if silver else (Color(locks).lightened(.144).to_html(false) if i%3==0 else locks)
		h.pod(center+v,Vector3(.215,.223,.275),shade)
	if high: h.pod(center+Vector3.UP*.04,Vector3(.53,.44,.391),locks)
	else: h.pod(center,Vector3(.638,.679,.324),locks)


static func _pins(h: Kit, locks: String, who: String) -> void:
	for i in 13:
		var a := i*TAU/13.
		var tilt := sin(a)
		var p := Vector3(sin(a)*.247,.15+.17*cos(a),cos(a)*.193)
		h.pod(p,Vector3(.088,.353,.108) if who=="moss" else Vector3(.146,.348,.175),locks,Vector3(.3*cos(a),0,tilt*.448-.34))
		if who=="moss":
			h.pod(p+Vector3(.044,-.13,.021),Vector3(.089,.12,.1),locks)
			if i in [1,6,9]: h.pod(p,Vector3(.106,.06,.12),GOLD)


static func face(h: Kit, head: MeshInstance3D, hair: MeshInstance3D, who: String, locks: String, edge: String) -> void:
	var coat: String = LOOK[who][0]
	if hair: hair.hide()
	h.pod(Vector3(0,.182,-.02),Vector3(.516,.188,.469),locks)
	h.box(Vector3(0,-.084,.204),Vector3(.092,.018,.02),DARK)
	match who:
		"bea","asha","alma":
			_curls(h,who,locks)
			if who=="bea":
				_lenses(h,.236,GOLD,"114154")
				h.box(Vector3(0,.184,.068),Vector3(.532,.08,.389),DARK)
			if who=="asha": h.pod(Vector3(-.147,-.028,.208),Vector3(.131,.048,.027),"21b7d9",Vector3(0,0,.489))
			for s in [-1,1]:
				h.pod(Vector3(s*.25,-.096,.18),Vector3(.064,.102,.056),edge if who=="asha" else GOLD,Vector3.ZERO,true)
		"min":
			h.pod(Vector3(-.062,.289,-.127),Vector3(.29,.215,.302),locks)
			h.pod(Vector3(-.062,.412,-.127),Vector3(.181,.124,.199),locks)
			h.pod(Vector3(-.062,.318,-.127),Vector3(.316,.055,.311),coat)
			for s in [-1,1]: h.pod(Vector3(.19*s,.083,.101),Vector3(.098,.334,.178),locks,Vector3(.16,0,.237*s))
			var mask := Vector3(.166,.211,.174)
			h.pod(mask,Vector3(.286,.271,.156),IVORY)
			for s in [-1,1]:
				var p := mask+Vector3(s*.067+.07,.175,.006)
				var rot := Vector3(0,0,-.34-s*.19)
				h.pod(p,Vector3(.107,.319,.117),IVORY,rot)
				h.pod(p+Vector3(0,0,.044),Vector3(.052,.237,.066),coat,rot)
				h.box(mask+Vector3(s*.062,-.01,.076),Vector3(.062,.025,.02),coat,Vector3(0,0,.14*s))
		"rafi","leon","gus":
			for s in [-1,1]:
				h.pod(Vector3(.191*s,-.104,.13),Vector3(.198,.264,.216),locks)
				h.pod(Vector3(s*.08,-.077,.229),Vector3(.218,.083,.11),locks,Vector3(0,0,-.274*s))
			if who!="gus":
				for i in 7: h.pod(Vector3(-.167+i*.056,-.18,.181),Vector3(.116,.175+.052*sin(i),.189),("cbcccb" if who=="leon" and i==5 else locks))
			if who=="rafi":
				h.box(Vector3(0,.185,0),Vector3(.552,.095,.412),DARK)
				_lenses(h,.187,DARK,"18aeca")
			elif who=="leon":
				for i in 8: h.box(Vector3(-.2+.056*i,.225,0),Vector3(.064,.135,.43),locks,Vector3(.13,0,-.13))
				h.pod(Vector3(-.244,.031,.047),Vector3(.075,.134,.109),MINT,Vector3.ZERO,true)
			else:
				h.pod(Vector3(0,.278,0),Vector3(.648,.217,.59),coat)
				h.pod(Vector3(0,.177,.165),Vector3(.549,.048,.398),DARK)
				h.box(Vector3(0,.228,.221),Vector3(.392,.072,.058),GOLD)
		"vera","pip":
			for s in [-1,1]:
				h.pod(Vector3(s*.207,.015,-.069),Vector3(.158,.46,.353),locks,Vector3(0,0,s*.164))
				if who=="vera":
					h.pod(Vector3(s*.153,.201,.078),Vector3(.274,.228,.344),locks,Vector3(.117,0,-.389))
					h.pod(Vector3(s*.227,-.174,.133),Vector3(.057,.12,.061),GOLD)
			if who=="pip":
				h.pod(Vector3(-.052,.236,-.018),Vector3(.654,.246,.576),coat,Vector3(0,0,-.22))
				h.pod(Vector3(0,.177,.167),Vector3(.591,.063,.382),"572833")
				_lenses(h,.024,edge,DARK)
			else:
				h.box(Vector3(0,.052,.23),Vector3(.208,.027,.02),GOLD)
				for s in [-1,1]:
					M.block(head,Vector3(.115*s,.034,.232),Vector3(.213,.104,.04),GOLD,.02,.154*s)
					M.block(head,Vector3(.115*s,.034,.251),Vector3(.173,.072,.022),"733923",.014,.154*s)
		"kiko","moss":
			_pins(h,locks,who)
			if who=="moss":
				h.pod(Vector3(-.108,.039,.239),Vector3(.221,.231,.052),GOLD)
				h.pod(Vector3(-.108,.039,.27),Vector3(.182,.192,.032),"20736a")
				h.line(Vector3(-.204,.023,.24),Vector3(-.23,-.216,.173),.018,GOLD)
			else:
				for s in [-1,1]:
					var pin := Vector3(s*.211,.302,.072)
					for side in [-1,1]:
						h.pod(pin+Vector3(side*.072,.044,0),Vector3(.104,.164,.028),edge,Vector3(0,0,-.7*side),true)
						h.pod(pin+Vector3(side*.055,-.023,0),Vector3(.077,.085,.044),coat)
					h.line(pin+Vector3.DOWN*.06,pin+Vector3.UP*.069,.026,DARK)
				h.box(Vector3(0,-.087,.218),Vector3(.114,.038,.023),IVORY)
		"noor","tilda","nell":
			for s in [-1,1]:
				h.pod(Vector3(.198*s,-.056,-.021),Vector3(.174,.452,.343),locks)
				if who=="nell":
					for i in 5: h.pod(Vector3(s*(.226+.027*sin(i*3.)),.08-i*.084,.008-i*.037),Vector3(.143,.148,.176),locks)
				else:
					h.pod(Vector3(.239*s,.048,-.039),Vector3(.153,.544,.466),GOLD,Vector3(0,0,.117*s))
			if who=="nell":
				h.pod(Vector3(0,.22,-.035),Vector3(.566,.374,.529),edge)
				h.pod(Vector3(0,.184,.01),Vector3(.609,.158,.579),IVORY)
				h.pod(Vector3(0,.18,.01),Vector3(.623,.083,.598),edge)
				h.pod(Vector3(.06,.434,-.077),Vector3.ONE*.204,IVORY)
			else:
				h.pod(Vector3(0,.233,-.034),Vector3(.599,.253,.57),GOLD)
				for s in [-1,1]:
					h.pod(Vector3(.124*s,.195,.152),Vector3(.381,.115,.326),IVORY if who=="noor" else GOLD,Vector3(.044,0,-.374*s))
				if who=="noor": _lenses(h,.032,GOLD,"493b59")
		"clove":
			for i in 6:
				h.pod(Vector3(-.19+.078*i,.256+.093*sin(i*.713),.028),Vector3(.17,.254,.461),locks,Vector3(.209,.149,.553))
			for s in [-1,1]:
				h.pod(Vector3(s*.089,-.072,.226),Vector3(.178,.065,.067),locks,Vector3(0,0,-.297*s))
				h.pod(Vector3(s*.179,-.084,.225),Vector3(.045,.084,.059),locks,Vector3(0,0,-.423*s))
				h.pod(Vector3(s*.22,-.077,.151),Vector3(.049,.109,.045),GOLD,Vector3.ZERO,true)
