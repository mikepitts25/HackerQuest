extends RefCounted
## Style each cut above and below the hat band. Keep the saved cut intact
## when a hat is equipped, including on the shop and prize turntables.
const M := preload("res://scripts/nightline/models.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const BAND := "ffbf49"


static func build(face: Node3D, kit: Kit, cut: String, dye: String, hat: String) -> void:
	if cut == "bald": return
	var covered := hat not in ["", "none"]
	var shine := Color(dye).lightened(.10).to_html(false)
	var dark := Color(dye).darkened(.21).to_html(false)
	if cut == "mohawk":
		_crest(face, dye, shine, covered)
		return

	# The crown has an open center. Closed hats already cover the scalp.
	if not covered and cut in ["curls", "afro"]:
		M.block(face, Vector3(0,.154,-.01), Vector3(.528,.164,.48), dye, .074)
	elif not covered:
		M.block(face, Vector3(0,.163,-.005), Vector3(.557,.217,.535), dye, .083)
	elif hat == "crown":
		M.block(face, Vector3(0,.186,-.005), Vector3(.536,.203,.506), dye, .073)
	M.block(face, Vector3(0,.054,-.12), Vector3(.546,.338,.32), dye, .114)
	for side: float in [-1.,1.]:
		M.block(face, Vector3(side*.218,.048,.092), Vector3(.085,.235,.256), dye, .036)

	match cut:
		"crop":
			M.block(face, Vector3(-.105,.124,.232), Vector3(.24,.097,.097), dye, .044, .36)
			M.block(face, Vector3(.124,.134,.225), Vector3(.205,.114,.112), dye, .044, -.38)
			if not covered:
				M.block(face, Vector3(.037,.255,-.125), Vector3(.28,.225,.25), dye, .105)
				M.block(face, Vector3(-.073,.226,.173), Vector3(.342,.13,.205), "302b43" if dye=="202235" else shine, .056, .15)
		"sweep", "ponytail":
			var height := .147 if covered else .19
			M.block(face, Vector3(-.047,height,.19 if covered else .217), Vector3(.391,.128,.129), dye, .057, .32)
			M.block(face, Vector3(-.128,height-.04,.229 if covered else .254), Vector3(.19,.047,.067), shine, .02, .38)
			M.block(face, Vector3(.177,.133,.188), Vector3(.148,.126,.132), dye, .055, -.6)
			if not covered:
				M.block(face, Vector3(-.069,.252,.07), Vector3(.395,.128,.339), dye, .06, .16)
			if cut == "ponytail":
				_ponytail(face, dye, shine, covered)
		"bob", "waves":
			_bob(face, cut == "waves", dye, shine, dark, covered)
		"curls", "afro":
			_curls(kit, cut == "afro", dye, shine, covered)
		"braids", "locs":
			_plaits(face, kit, cut == "braids", dye, shine, dark, covered)
		"buns":
			for side: float in [-1.,1.]:
				M.block(face, Vector3(side*.124,.154,.19 if covered else .21), Vector3(.26,.133,.127), dye, .056, side*-.32)
				var pivot := Vector3(side*(.33 if covered else .269),.114 if covered else .245,-.135)
				kit.pod(pivot, Vector3(.197,.187,.20), BAND)
				var puff := pivot + Vector3(side*.068,.048,-.033)
				kit.pod(puff, Vector3(.277,.26,.261), dye)
				kit.pod(puff + Vector3(side*.015,.039,.014), Vector3(.28,.155,.261), shine,Vector3(0,0,-side*.37))


static func _ponytail(face: Node3D, dye: String, shine: String, covered: bool) -> void:
	# A lower tie clears the cap and beanie, with the tail still visible
	# in profile and from the rear as the operator walks away.
	var base := Vector3(.074,.079 if covered else .24,-.26)
	M.block(face, base, Vector3(.162,.16,.157), BAND, .061)
	M.block(face, base + Vector3(.05,-.023,-.108), Vector3(.197,.213,.221), dye, .085, .4)
	M.block(face, base + Vector3(.11,-.198,-.185), Vector3(.198,.372,.176), dye, .079, .16).rotate_x(.19)
	M.block(face, base + Vector3(.14,-.38,-.2), Vector3(.153,.192,.153), shine, .068, .33)


static func _bob(face: Node3D, long: bool, dye: String, shine: String, dark: String, covered: bool) -> void:
	M.block(face, Vector3(0,-.045,-.191), Vector3(.564,.37,.229), dye, .084)
	if long:
		for i in 5:
			var x := (i-2)*.108
			M.block(face, Vector3(x,-.21,-.254), Vector3(.16,.42,.165), dark if i%2 else dye, .075, x*-.37).rotate_x(.26)
	else:
		M.block(face, Vector3(.008,.139,.217), Vector3(.431,.107,.115), dye, .042)
		M.block(face, Vector3(-.099,.129,.234), Vector3(.085,.102,.094), shine, .031, -.13)
	for side: float in [-1.,1.]:
		if long:
			M.block(face, Vector3(side*.136,.152,.186 if covered else .216), Vector3(.251,.138,.141), dye, .062, side*-.50)
			M.block(face, Vector3(side*.229,.011,.182), Vector3(.101,.282,.122), shine, .046, side*.12)
			M.block(face, Vector3(side*.254,-.162,.152), Vector3(.129,.257,.153), dye, .06, side*.32)
			M.block(face, Vector3(side*.25,-.318,.211), Vector3(.117,.211,.125), dye, .052, side*-.4).rotate_x(-.43)
		else:
			M.block(face, Vector3(side*.231,-.015,.146), Vector3(.113,.392,.198), dye, .05, side*.09)
			M.block(face, Vector3(side*.229,-.023,.238),Vector3(.029,.244,.025),shine,.012,side*.09)
		M.block(face, Vector3(side*.234,-.057,-.123), Vector3(.123,.335,.268), dye, .055, side*.12)
	if not covered:
		M.block(face,Vector3(0,.211,-.014),Vector3(.53,.174,.47),dye,.079)


static func _curls(kit: Kit, large: bool, dye: String, shine: String, covered: bool) -> void:
	var volume := large and not covered
	if not covered:
		kit.pod(Vector3(0,.219,-.032),Vector3(.694,.404,.67) if large else Vector3(.545,.265,.527),dye)
		for i in 15:
			var a := TAU*i/15.
			var p := Vector3(.257*cos(a),.218 + .024*cos(a*3.),.224*sin(a)-.014)
			var radius := .276 if large else .171
			kit.pod(p,Vector3(radius,radius*1.12,radius),shine if i%4==0 else dye)
		for i in 10:
			var a := TAU*i/10.
			var p := Vector3(.164*cos(a),.315 if large else .258,.144*sin(a)-.014)
			kit.pod(p,Vector3.ONE*(.202 if large else .137),shine if i%4==0 else dye)
	for i in 6:
		var x := -.207+i*.083
		var radius := .10 if covered else (.15 if large else .139)
		kit.pod(Vector3(x,.13+.019*(i%2),.213 if covered else .231),Vector3(radius,radius*.92,radius*.93),dye if i%3 else shine)
	for i in 6:
		var x := -.192+i*.077
		var radius := .185 if volume else .118
		kit.pod(Vector3(x,-.027+.018*(i%2),-.242),Vector3(radius,.25 if large else .149,radius),shine if i%4==0 else dye)
	# Stagger curls around the nape so the back stays textured when
	# walking away from the street camera.
	for i in 5:
		var radius := .187 if volume else .136
		kit.pod(Vector3((i-2)*.092,.075+.02*(i%2),-.259),Vector3.ONE*radius,shine if i%3==0 else dye)
	for side: float in [-1.,1.]:
		for i in 5:
			var radius := .224 if volume else (.152 if large else .119)
			var x := .273 if volume else .225
			kit.pod(Vector3(side*x,.086-i*.019,.144-i*.087),Vector3.ONE*radius,dye if i%2 else shine)
		if large:
			kit.pod(Vector3(side*.185,-.04,-.188),Vector3(.271,.268,.24),dye)


static func _plaits(face: Node3D, kit: Kit, braids: bool, dye: String, shine: String, dark: String, covered: bool) -> void:
	for i in 7:
		var x := (i-3)*.07
		var lock := shine if i%2 else dye
		if not covered:
			kit.pod(Vector3(x,.241,0),Vector3(.095,.157,.548),lock)
		if braids:
			var back := Vector3(x,.018 if covered else .062,-.255+x*x*.61)
			M.block(face,back,Vector3(.087,.205 if covered else .314,.091),lock,.038,x*.38)
	for side: float in [-1.,1.]:
		if braids:
			M.block(face,Vector3(side*.128,.153,.194 if covered else .207),Vector3(.272,.139,.112),dye,.055,side*-.37)
			for i in 8:
				var p := Vector3(side*(.247+.012*(i%2)),.111-i*.062,.174+maxi(0,i-4)*.03)
				kit.pod(p,Vector3(.103,.133,.115),shine if i%2 else dye,Vector3(0,0,(1. if i%2 else -1.)*.44))
				if i == 6:
					M.block(face,p+Vector3(0,-.029,0),Vector3(.098,.036,.116),BAND,.017)
		else:
			for i in 3:
				var p := Vector3(side*(.206+.029*i),-.004-.026*i,.209-i*.054)
				M.block(face,p,Vector3(.069,.344+i*.037,.079),shine if i==1 else dye,.032,side*.105)
				if i == 0:
					M.block(face,p+Vector3(side*.014,-.124,0),Vector3(.074,.037,.083),BAND,.015)
			for i in 4:
				var x := side*(.036+i*.072)
				var length := .47-(i%2)*.065
				M.block(face,Vector3(x,-.094,-.262),Vector3(.088,length,.095),dark if i%2 else dye,.041,x*.23).rotate_x(.235)


static func _crest(face: Node3D, dye: String, shine: String, covered: bool) -> void:
	if not covered:
		for i in 6:
			var height := .189 + sin(float(i)*PI/5.)*.096
			M.block(face,Vector3(0,.257,.189-i*.075),Vector3(.132,height,.119),dye if i%2 else shine,.049).rotate_x(-.32)
	M.block(face,Vector3(0,.162,.202),Vector3(.131,.157,.103),dye,.044)
	M.block(face,Vector3(0,.027,-.214),Vector3(.142,.38,.118),dye,.052)
