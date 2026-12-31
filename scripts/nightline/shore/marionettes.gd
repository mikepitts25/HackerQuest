extends "res://scripts/nightline/shore/automaton.gd"
## West of Axiom. Linkages move on a common cam, so passengers, ears,
## cable and car all stay together when the music pauses or loops.

func assemble(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	match zone:
		"plaza": _tram(k,a,b,c)
		"market": _tureen(k,a,b,c)
		"underpass": _gondola(k,a,b,c)


func perform(t: float, wave: float, bob: float, turn: float) -> void:
	match zone:
		"plaza":
			var x := -.384+.868*turn+.152*sin(t)
			primary.position += Vector3(x,x*.282,0)
			primary.rotation.z = .275
			secondary.position = primary.position+primary.basis*Vector3(.289+turn*.304,.024,.386)
			secondary.rotation.z = .275
			detail.rotation.z = .171*wave*(1.+turn)
		"market":
			primary.position.y += .331*turn+.064*bob
			secondary.position = primary.position+Vector3(.0,.361,.033)
			secondary.rotation.z = .71*(1.-turn)+.062*wave
			secondary.scale.y = .424+turn*.611
			detail.position += Vector3(.305*turn,.333*turn+.09*sin(t),0)
			detail.rotation.z = .24+turn*.616+.048*wave
		"underpass":
			var x := -.474+turn*.988+.103*cos(t)
			primary.position += Vector3(x,x*.267,0)
			primary.rotation.z = .067*wave
			secondary.position = primary.position+primary.basis*Vector3(-.131,.217+.051*bob,.123)
			secondary.rotation.z = -.216+turn*.394+.12*wave
			detail.position = primary.position+primary.basis*Vector3(.437,.184,.198)
			detail.rotation.z = .354*sin(4*t)+turn*.657


func _tram(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	for s in [-1,1]:
		var y: float = .68+.362*s
		k.box(Vector3(s*1.225,y*.5,.144),Vector3(.124,y,.171),BRASS)
		k.box(Vector3(s*1.225,y*.33,.144),Vector3(.231,y*.662,.372),NAVY)
		k.box(Vector3(s*1.225,y-.041,.151),Vector3(.227,.076,.24),GOLD)
	for z in [-.037,.371]:
		k.line(Vector3(-1.322,.325,z),Vector3(1.322,1.068,z),.059,STEEL)
	for j in 17:
		var x := -1.264+.158*j
		k.box(Vector3(x,.692+.281*x,.172),Vector3(.056,.049,.551),BROWN,Vector3(.0,.0,.278))
	for j in 6:
		var x := -.75+.305*j
		k.box(Vector3(x,.132+x*.088,-.138),Vector3(.298,.234+x*.164,.331),OCEAN)
	var top := Vector3(-1.191,1.881,-.288)
	k.line(Vector3(-1.218,.219,-.327),top,.061,BRASS)
	k.line(top,top+Vector3.RIGHT*.51,.056,BRASS)
	detail.position = top+Vector3.RIGHT*.414
	c.pod(Vector3(0,-.183,0),Vector3(.232,.343,.228),GOLD)
	c.pod(Vector3(0,-.259,0),Vector3(.343,.102,.311),LEMON,Vector3.ZERO,true)
	bead(c,Vector3(0,-.337,0),.049,NAVY)
	primary.position = Vector3(0,1.151,.179)
	Model.block(primary,Vector3(0,.01,0),Vector3(1.402,.657,.724),ink,.108)
	Model.block(primary,Vector3(0,.341,0),Vector3(1.543,.116,.786),VERMILION if not side else NAVY,.046)
	for s in [-1,1]:
		a.box(Vector3(.685*s,-.088,0),Vector3(.099,.203,.599),ink)
		a.box(Vector3(.663*s,.193,0),Vector3(.093,.187,.531),NAVY)
		for z in [-.211,.211]:
			bead(a,Vector3(.726*s,-.117,z),.063,MILK,true)
		Paper.wheel(a,Vector3(.469*s,-.325,.246),.129)
		a.box(Vector3(0,-.159,.361*s),Vector3(1.334,.071,.043),PEARL,Vector3.ZERO,true)
	for j in 3:
		var x := -.484+.249*j
		a.box(Vector3(x,.111,.363),Vector3(.21,.261,.029),NAVY)
		bead(a,Vector3(x,.104,.395),.067,[PEARL,PINK,MINT][j],true)
		a.box(Vector3(x,.015,.403),Vector3(.108,.077,.034),[MINT,VERMILION,BRASS][j])
	a.box(Vector3(.296,.023,.373),Vector3(.349,.486,.023),NAVY)
	a.box(Vector3(.283,-.192,.458),Vector3(.275,.049,.164),VERMILION)
	b.box(Vector3(0,0,.033),Vector3(.336,.506,.039),BROWN if side==0 else OCEAN)
	b.box(Vector3(0,.103,.057),Vector3(.244,.209,.029),ICE,Vector3.ZERO,true)
	b.box(Vector3(0,-.066,.087),Vector3(.189,.036,.027),GOLD,Vector3.ZERO,true)


func _tureen(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	# A porcelain bowl built from rings. Curl the lip out over the sides.
	var contour := [Vector2(.522,.045),Vector2(.517,.168),Vector2(.648,.212),
			Vector2(.913,.526),Vector2(.981,.698),Vector2(1.029,.772),Vector2(.937,.81)]
	for i in 36:
		var p := Vector3(cos(i*TAU/36.),0,sin(i*TAU/36.))
		var q := p.rotated(Vector3.UP,-TAU/36.)
		for j in 6:
			var u: Vector2 = contour[j]
			var v: Vector2 = contour[j+1]
			var paint := Color([BROWN,PEARL,VERMILION if i%4==0 else "ffead9",OCEAN,ink,GOLD][j])
			panel(p*u.x+Vector3.UP*u.y,p*v.x+Vector3.UP*v.y,q*v.x+Vector3.UP*v.y,q*u.x+Vector3.UP*u.y,
					paint.darkened(.26*absf(p.x)).to_html(false))
		triangle(Vector3.UP*.803,q*.936+Vector3.UP*.803,p*.936+Vector3.UP*.803,"f59c30")
	finish(stage)
	for i in 10:
		var angle := TAU*i/10.
		k.pod(Vector3(.782*cos(angle),.823,.781*sin(angle)),Vector3(.187,.069,.168),
				MINT if i%3 else LEMON)
	for s in [-1,1]:
		k.line(Vector3(-.612,.512,.127*s),Vector3(-1.152+.103*s,1.743,.091*s),.067,VERMILION)
		bead(k,Vector3(-1.152+.103*s,1.745,.091*s),.041,GOLD)
	primary.position = Vector3(-.029,1.002,.163)
	a.pod(Vector3.ZERO,Vector3(.974,.814,.777),PEARL)
	a.pod(Vector3.ZERO+Vector3.DOWN*.357,Vector3(.711,.761,.663),PEARL)
	Paper.eyes(a,Vector3(0,.068,.343),.109,.168)
	bead(a,Vector3(0,-.041,.392),.047,PINK)
	for s in [-1,1]:
		a.pod(Vector3(.256*s,-.037,.328),Vector3(.156,.092,.057),PINK)
		a.pod(Vector3(.347*s,-.379,.319),Vector3(.217,.284,.182),PEARL,Vector3(0,0,-.38*s))
		b.pod(Vector3(.192*s,.297,-.04),Vector3(.211,.712,.176),PEARL,Vector3(0,0,-s*.219))
		b.pod(Vector3(.192*s,.297,.036),Vector3(.094,.533,.044),PINK,Vector3(0,0,-s*.219))
	Paper.bow(a,Vector3(.146,-.327,.369),VERMILION)
	detail.position = Vector3(.629,1.221,-.22)
	c.pod(Vector3.ZERO,Vector3(1.444,.307,1.434),VERMILION if side else ink)
	c.pod(Vector3(0,.046,0),Vector3(1.296,.246,1.291),PEARL)
	bead(c,Vector3(0,.228,0),.13,GOLD)


func _gondola(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	for s in [-1,1]:
		var p := Vector3(s*1.29,1.995+.344*s,-.209)
		k.line(p,Vector3(s*1.162,.046,-.537),.098,BRASS)
		k.box(p,Vector3(.321,.149,.246),NAVY)
		bead(k,p+Vector3.BACK*.133,.084,ink,true)
	k.line(Vector3(-1.341,1.637,-.093),Vector3(1.341,2.351,-.093),.052,STEEL)
	primary.position = Vector3(0,.874,.133)
	Model.block(primary,Vector3(0,-.161,0),Vector3(1.331,.664,.864),ink,.131)
	Model.block(primary,Vector3(0,.631,.0),Vector3(1.465,.145,.953),NAVY,.069)
	a.box(Vector3(0,-.27,.434),Vector3(1.229,.115,.039),NAVY)
	for s in [-1,1]:
		a.box(Vector3(.597*s,.329,.056),Vector3(.081,.767,.651),ink)
		bead(a,Vector3(.548*s,-.18,.447),.084,PEARL,true)
	a.line(Vector3(0,.669,0),Vector3(0,1.116,-.224),.076,BRASS)
	Paper.wheel(a,Vector3(0,1.095,-.217),.171)
	a.box(Vector3(.011,-.127,.466),Vector3(.376,.342,.067),MILK,Vector3.ZERO,true)
	if side:
		bead(a,Vector3(0,-.176,.513),.075,NAVY)
		for j in 3: bead(a,Vector3(-.082+.08*j,-.076,.513),.033,NAVY)
	else:
		for v in [Vector3(.071,.231,.036),Vector3(.231,.071,.036)]:
			a.box(Vector3(.011,-.127,.503),v,VERMILION)
	b.pod(Vector3.ZERO,Vector3(.627,.549,.518),GOLD)
	for s in [-1,1]:
		b.pod(Vector3(s*.298,.028,.0),Vector3(.179,.419,.233),BROWN,Vector3(0,0,s*.389))
		b.pod(Vector3(s*.191,-.138,.334),Vector3(.141,.127,.097),PEARL)
	Paper.eyes(b,Vector3(0,.057,.225),.088,.111)
	b.pod(Vector3(0,-.073,.228),Vector3(.341,.201,.253),PEARL)
	bead(b,Vector3(0,-.025,.343),.064,NAVY)
	b.pod(Vector3(0,-.159,.331),Vector3(.112,.111,.046),PINK)
	c.box(Vector3(0,.078,0),Vector3(.035,.354,.038),GOLD)
	c.pod(Vector3(0,-.057,0),Vector3(.247,.255,.241),BRASS)
	c.pod(Vector3(0,-.143,0),Vector3(.307,.084,.307),LEMON,Vector3.ZERO,true)
	bead(c,Vector3(0,-.216,0),.047,INK)
