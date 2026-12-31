extends "res://scripts/nightline/shore/automaton.gd"
## Four eastern stages. The crane and the cat are the very same models
## found on Vera's press and on the six platforms.
const Flock := preload("res://scripts/nightline/shore/paper_flock.gd")
const Null := preload("res://scripts/nightline/null_cat.gd")
var _wing: Array[Node3D] = []


func assemble(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	match zone:
		"corp_row": _typewriter(k,a,b,c)
		"darknet": _cinema(k,a,b,c)
		"drowned_quarter": _light(k,a,b,c)
		"corp_datacenter": _library(k,a,b,c)


func perform(t: float, wave: float, bob: float, turn: float) -> void:
	match zone:
		"corp_row":
			primary.position += Vector3(.199*wave,0,0)
			secondary.position = primary.position+Vector3(.0,.181+.457*turn,0)
			secondary.scale.y = .353+.651*turn
			detail.position += Vector3(.736*turn+.106*wave,.711*turn+.129*sin(t),0)
			detail.rotation.y = -.336+.067*wave
			for i in 2:
				_wing[i].rotation.x = (1. if i==0 else -1.)*(.372+.911*sin(4*t))
		"darknet":
			primary.position += Vector3(-.44*turn,.202*bob*turn,.321*turn)
			primary.rotation.y = -.533+.722*turn+.109*wave
			secondary.rotation.z = .119+(.71-.361*turn)*bob
			detail.position += Vector3(.093*wave,.738*turn+.128*sin(t),0)
			detail.rotation.z = -.197+.188*wave
		"drowned_quarter":
			primary.rotation.y = 2*t+turn*PI
			secondary.position += Vector3(.746*turn+.141*wave,.041*wave,.109*sin(t))
			secondary.rotation.z = .117*sin(t*2.+1.343)
			detail.position += Vector3(-.886*turn,.624*turn+.061*bob,0)
		"corp_datacenter":
			primary.rotation.z = .135+2.855*turn
			secondary.position += Vector3(.457*turn,.419*turn+.061*wave,0)
			secondary.rotation.z = -.231+.272*turn+.077*wave
			detail.position += Vector3(-.973*turn+.11*sin(t),.586*turn+.15*wave,0)
			for i in 2: _wing[i].rotation.y = (-1. if i==0 else 1.)*(.531+.511*cos(8*t))


func _typewriter(k: Kit, a: Kit, b: Kit, _c: Kit) -> void:
	Model.block(stage,Vector3(0,.271,.016),Vector3(1.954,.455,1.391),OCEAN,.13)
	Model.block(stage,Vector3(0,.49,-.272),Vector3(1.894,.397,.939),NAVY,.115)
	for j in 3:
		for i in 8:
			var p := Vector3(-.704+i*.191+.055*(j%2),.544+j*.052,.638-.165*j)
			k.pod(p,Vector3(.142,.088,.157),PEARL if i!=0 else VERMILION)
			k.pod(p+Vector3.UP*.047,Vector3(.043,.024,.094),INK)
	k.box(Vector3(.0,.348,.751),Vector3(.97,.148,.176),GOLD)
	for i in 9:
		var angle := (i-4.)*.317
		k.line(Vector3(0,.596,.0),Vector3(sin(angle)*.411,.531+.391*cos(angle),-.08),.049,BRASS)
	primary.position = Vector3(0,.84,-.169)
	a.pod(Vector3.ZERO,Vector3(2.181,.277,.317),STEEL)
	for s in [-1,1]:
		a.box(Vector3(1.017*s,0,0),Vector3(.138,.241,.285),VERMILION)
		bead(a,Vector3(1.111*s,.009,.0),.108,INK)
	a.line(Vector3(-.793,.017,0),Vector3(-1.04,.38,.0),.066,BRASS)
	b.box(Vector3.ZERO,Vector3(1.385,1.247,.044),PEARL)
	for i in 6:
		b.box(Vector3(-.171*(i%2),.382-i*.131,.029),Vector3(1.072-.342*(i%2),.034,.017),NAVY)
	b.box(Vector3(.516,.414,.047),Vector3(.219,.238,.032),PINK)
	detail.position = Vector3(-.483,1.266,.327)
	detail.scale = Vector3.ONE*.728
	var bird := Flock.new()
	bird.side = side
	bird.fold(detail,ink)
	for part in detail.get_children():
		if part is Node3D and not part is MeshInstance3D: _wing.append(part)


func _cinema(k: Kit, _a: Kit, b: Kit, c: Kit) -> void:
	# A working slate hinge above a miniature velvet seat.
	var at := Vector3(-.529,.581,-.195)
	Model.block(stage,at,Vector3(1.469,.966,.261),NAVY,.057)
	k.box(at+Vector3.BACK*.144,Vector3(1.347,.814,.039),PEARL)
	k.box(at+Vector3.BACK*.17,Vector3(1.26,.732,.035),INK)
	secondary.position = at+Vector3(-.657,.482,.08)
	b.box(Vector3(.656,0,.0),Vector3(1.418,.192,.192),INK)
	for i in 5:
		b.box(Vector3(.124+i*.253,0,.101),Vector3(.113,.191,.021),ink,Vector3(.0,.0,-.441),true)
		k.box(at+Vector3(-.517+i*.253,.331,.197),Vector3(.113,.141,.029),PEARL,Vector3(.0,.0,.441),true)
	for i in 3:
		k.box(at+Vector3(-.133*(i%2),.099-.13*i,.201),Vector3(1.043-.271*(i%2),.033,.017),STEEL)
	bead(b,Vector3(-.012,0,.092),.073,BRASS)
	primary.position = Vector3(.696,.093,.423)
	primary.scale = Vector3.ONE*1.221
	var cat := Null.new()
	cat.build(primary,true)
	# The music box drives its own cam even when the real cat is following.
	cat.set_process(false)
	detail.position = Vector3(.344,.893,-.31)
	c.pod(Vector3.ZERO,Vector3(.819,.713,.561),PERIWINKLE)
	for s in [-1,1]:
		for i in 3:
			var tip := Vector3(.639*s,.319-.288*i,.092)
			c.line(Vector3(.239*s,.149-i*.143,0),tip,.091,PINK)
			c.line(tip,tip+Vector3(.127*s,.229,.04),.064,PINK)
			bead(c,tip+Vector3(.127*s,.229,.04),.079,ink,true)
	Paper.eyes(c,Vector3(0,.101,.238),.127,.14)
	c.pod(Vector3(.026,-.117,.277),Vector3(.341,.106,.064),INK)
	for j in 3: c.box(Vector3(-.06+.082*j,-.092,.303),Vector3(.056,.067,.039),PEARL)
	var tub := Vector3(-.369,.36,.689)
	for i in 12:
		var angle := i*TAU/12.
		k.box(tub+Vector3(cos(angle),0,sin(angle))*.268,Vector3(.163,.508,.097),PEARL if i%2 else VERMILION,Vector3(0,-angle+PI*.5,0))
		bead(k,tub+Vector3(.201*cos(angle),.268+.026*(i%3),.196*sin(angle)),.097,LEMON)
	bead(k,tub+Vector3.UP*.308,.161,PEARL)


func _light(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	var p := Vector3(-.571,0,-.153)
	for j in 6:
		var r := .739-j*.051
		var r2 := r-.051
		for i in 12:
			var u := Vector3(cos(i*TAU/12.),0,sin(i*TAU/12.))
			var v := u.rotated(Vector3.UP,-TAU/12.)
			var shift := p+Vector3.UP*(.023+j*.229)
			var color := Color(PEARL if j%2 else VERMILION).darkened(.35*absf(u.x))
			panel(shift+u*r*.5,shift+u*r2*.5+Vector3.UP*.233,shift+v*r2*.5+Vector3.UP*.233,shift+v*r*.5,color.to_html(false))
	finish(stage)
	for y in [.611,1.043]:
		k.box(p+Vector3(0,y,.156),Vector3(.155,.191,.32),NAVY)
		k.box(p+Vector3(0,y,.321),Vector3(.093,.131,.035),LEMON,Vector3.ZERO,true)
	k.pod(p+Vector3.UP*1.382,Vector3(.893,.149,.853),INK)
	for i in 8:
		var d := Vector3(cos(i*.785),0,sin(i*.785))*.319
		k.box(p+Vector3.UP*1.61+d,Vector3(.037,.439,.037),BRASS)
	primary.position = p+Vector3.UP*1.61
	bead(a,Vector3.ZERO,.21,LEMON,true)
	k.pod(p+Vector3.UP*1.839,Vector3(.838,.284,.836),VERMILION)
	bead(k,p+Vector3.UP*2.013,.071,GOLD,true)
	# Semi-transparent two-sided light fan. Its edge turns with the lens.
	triangle(Vector3(.181,-.056,0),Vector3(1.184,-.271,0),Vector3(1.183,.214,0),LEMON)
	var fan := finish(primary)
	var glass := StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.render_priority = 16
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(1.,.819,.263,.412)
	fan.material_override = glass
	secondary.position = Vector3(-.421,.289,.593)
	b.pod(Vector3(0,.01,0),Vector3(1.233,.386,.524),OCEAN)
	b.box(Vector3(.019,.079,0),Vector3(1.168,.097,.457),VERMILION)
	b.box(Vector3(.011,.013,.222),Vector3(.923,.046,.069),PEARL)
	mast(b,Vector3(.0,.548,0),.48,ink)
	triangle(Vector3(-.061,.193,0),Vector3(-.524,.182,0),Vector3(-.061,.923,0),MILK)
	triangle(Vector3(.043,.19,0),Vector3(.463,.19,0),Vector3(.044,.751,0),LEMON)
	finish(secondary)
	for j in 4:
		k.pod(Vector3(-.814+j*.591,.104,.561+.374*(j%2)),Vector3(.51,.167,.228),ICE,Vector3.ZERO,true)
	detail.position = Vector3(.923,.965,-.314)
	plate(c,Vector3.ZERO,.368,ink)
	for i in 12:
		var at := i*TAU/12.
		c.box(Vector3(.497*cos(at),.497*sin(at),0),Vector3(.144,.039,.037),LEMON,Vector3(0,0,at),true)


func _library(k: Kit, a: Kit, b: Kit, c: Kit) -> void:
	for s in [-1,1]:
		var rot := Vector3(0,0,.139*s)
		for j in 5:
			k.box(Vector3(.546*s,.164+.042*j,.095),Vector3(1.132,.074,1.206),BROWN if j==0 else PEARL,rot)
		for j in 5:
			k.box(Vector3(.583*s,.455,.493-j*.183),Vector3(.759-.182*(j%3),.015,.043),BRASS,rot)
		k.line(Vector3(s*.485,.24,-.323),Vector3(s*.654,1.241,-.321),.079,BRASS)
	primary.position = Vector3(0,.346,.083)
	a.box(Vector3(.556,0,0),Vector3(1.111,.036,1.115),PEARL)
	for j in 5:
		a.box(Vector3(.524,.022,.423-j*.193),Vector3(.779-.182*(j%3),.014,.036),OCEAN)
	secondary.position = Vector3(-.288,.846,.284)
	for s in [-1,1]:
		var p := Vector3(.422*s,0,0)
		b.line(Vector3(s*.832,.018,-.015),Vector3(s*.741,.027,-.785),.069,BRASS)
		rim(b,p,.372,.077,ink,true)
		rim(b,p+Vector3.BACK*.041,.32,.034,BRASS)
		b.line(p+Vector3(-.227,.034,.026),p+Vector3(-.06,.201,.026),.043,PEARL,true)
		b.line(p+Vector3(-.136,-.019,.026),p+Vector3(.051,.168,.026),.029,PEARL,true)
		bead(b,Vector3(.833*s,.028,0),.068,GOLD)
	rim(b,Vector3(.0,-.036,0),.128,.074,GOLD,false,12,0.,PI)
	detail.position = Vector3(.739,1.371,.387)
	var left := joint(detail,"WingL")
	var right := joint(detail,"WingR")
	_wing = [left,right]
	var l := Kit.new(left)
	var r := Kit.new(right)
	Paper.wings(l,r,.39,ink,VERMILION)
	l.finish()
	r.finish()
	c.pod(Vector3.ZERO,Vector3(.112,.293,.156),BROWN)
	bead(c,Vector3(0,.167,.02),.074,LEMON,true)
	for s in [-1,1]:
		c.line(Vector3(0,.14,0),Vector3(.097*s,.294,.033),.022,GOLD)
