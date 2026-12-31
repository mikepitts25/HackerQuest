extends "res://scripts/nightline/shore/show.gd"
## Two articulated paper animals and a tin on rods. The silhouettes
## come from the puppets, with the sun and clouds on a lit scrim behind.
const LACQUER := "ae1f33"
const PLUM := "361128"
const VERMILION := "ff4926"
var _hare: Node3D
var _cat: Node3D
var _bowl: Node3D
var _ear: Node3D
var _lanterns: Array[Node3D] = []


func build(k: Kit) -> void:
	Kit.contact(stage,5.84,2.243)
	k.box(Vector3(0,1.861,-.276),Vector3(4.774,3.292,.609),PLUM)
	k.box(Vector3(0,.71,0),Vector3(4.882,1.387,1.502),LACQUER)
	for y in [.16,1.146,1.473]:
		k.box(Vector3(0,y,.024),Vector3(5.071,.127,1.601),PLUM)
		k.box(Vector3(0,y+.021,.835),Vector3(4.885,.027,.077),GOLD,Vector3.ZERO,true)
	for i in 22:
		var x := -.5*4.34+i*.206
		k.box(Vector3(x,.692,.756),Vector3(.087,.802,.107),BRASS)
		k.box(Vector3(x,.773,.826),Vector3(.029,.428,.035),VERMILION,Vector3.ZERO,true)
	var height := 1.606 if side==0 else 2.163
	var top := 1.429+height
	screen(Vector3(0,1.44+height*.5,.087),Vector2(4.19,height),preload("res://assets/nightline/shore/rice_paper.gdshader"))
	for s in [-1,1]:
		var x: float = 2.175*s
		k.box(Vector3(x,top*.5,0),Vector3(.273,top,.841),LACQUER)
		for j in 4:
			var u: float = (2.12-.137*j)*s
			var h := height*(.948-.194*j)
			k.pod(Vector3(u,top+.092-.425*h,.314),Vector3(.349,h*.854,.396),[LACQUER,PLUM,LACQUER,RED][j])
			k.pod(Vector3(u,top+.09-h*.849,.371),Vector3(.093,.116,.097),GOLD,Vector3.ZERO,true)
		var prev := Vector3(0,top+.377,0)
		for n in 14:
			var a := (n+1.)/14.
			var p := Vector3(2.986*s*a,top+.227+.19*cos(a*3.4)+.566*a*a*a*a*a*a,0.)
			k.box(p,Vector3(.229,.137,1.684),PLUM)
			k.line(prev+Vector3.BACK*.867,p+Vector3.BACK*.867,.128,LACQUER)
			k.line(prev+Vector3.BACK*.953,p+Vector3.BACK*.953,.042,GOLD,true)
			prev = p
		k.box(Vector3(s*1.289,top+.054,.293),Vector3(2.753,.217,.536),PLUM)
		k.line(Vector3(s*1.889,top-.014,.537),Vector3(0,top-.014,.537),.046,GOLD,true)
		_lantern(Vector3(s*2.589,top+.081,.219),1.)
		_lantern(Vector3(s*2.427,top-.758,-.392),.75)
	k.box(Vector3(0,top+.188,.64),Vector3(2.673,.517,.299),LACQUER)
	k.banner(["LATE  SUPPER","SUNRISE","SUN  THEATRE"][side],Vector3(0,top+.18,.804),.32,MILK)
	_hare = joint(stage,"Hare")
	var hare := Kit.new(_hare)
	hare.line(Vector3.DOWN*.854,Vector3.ZERO,.044,INK)
	hare.pod(Vector3.ZERO,Vector3(.53,.632,.149),INK,Vector3(0,0,-.309))
	hare.pod(Vector3(-.278,-.092,0),Vector3.ONE*.173,INK)
	hare.pod(Vector3(.182,.3,0),Vector3(.506,.453,.135),INK)
	hare.pod(Vector3(.282,.331,.074),Vector3.ONE*.057,MILK,Vector3.ZERO,true)
	hare.pod(Vector3(.275,.657,0),Vector3(.128,.555,.108),INK,Vector3(0,0,-.31))
	hare.pod(Vector3(.123,-.217,.035),Vector3(.559,.186,.155),INK)
	hare.pod(Vector3(.284,.049,.043),Vector3(.379,.129,.143),INK,Vector3(0,0,.267))
	hare.finish()
	_ear = joint(_hare,"Ear",Vector3(.091,.437,0))
	var ear := Kit.new(_ear)
	ear.pod(Vector3(0,.231,0),Vector3(.153,.579,.117),INK)
	ear.finish()
	_cat = joint(stage,"Cat")
	var cat := Kit.new(_cat)
	cat.line(Vector3.DOWN*.632,Vector3.ZERO,.043,INK)
	cat.pod(Vector3.ZERO,Vector3(.519,.537,.131),INK)
	cat.pod(Vector3(-.043,.324,0),Vector3(.61,.449,.126),INK)
	for s in [-1,1]:
		cat.box(Vector3(s*.183-.043,.485,0),Vector3(.21,.21,.076),INK,Vector3(0,0,.76))
		cat.pod(Vector3(s*.098-.043,.32,.073),Vector3(.075,.06,.02),GOLD,Vector3.ZERO,true)
		for j in 2: cat.line(Vector3(s*.112,.224+j*.053,0),Vector3(s*.379,.176+j*.115,0),.018,INK)
	rim(cat,Vector3(.358,-.006,0),.236,.079,INK,false,13,-2.16,4.14)
	cat.finish()
	_bowl = joint(stage,"HotTin")
	var tin := Kit.new(_bowl)
	tin.pod(Vector3.ZERO,Vector3(.611,.422,.153),INK)
	tin.box(Vector3(0,.117,0),Vector3(.712,.149,.158),INK)
	tin.box(Vector3(.0,.032,.091),Vector3(.543,.046,.017),RED,Vector3.ZERO,true)
	tin.line(Vector3(0,.026,0),Vector3(0,-.82,0),.031,INK)
	tin.finish()
	lit(Vector3(0,2.234,1.358),VERMILION,4.16,1.896)


func _lantern(p: Vector3, factor: float) -> void:
	var lantern := joint(stage,"Lamp",p)
	lantern.scale = Vector3.ONE*factor
	var k := Kit.new(lantern)
	k.line(Vector3.ZERO,Vector3.DOWN*1.224,.035,PLUM)
	k.pod(Vector3(0,-.659,0),Vector3(.513,.722,.526),VERMILION,Vector3.ZERO,true)
	for i in 7:
		var span := .519-.022*pow(i-3.,2)
		k.pod(Vector3(0,-.417-.08*i,0),Vector3(span,.024,span),LACQUER)
	for y in [-.335,-.983,-1.23]: k.pod(Vector3(0,y,0),Vector3(.226,.082,.226),GOLD)
	k.box(Vector3(0,-1.319,0),Vector3(.094,.253,.088),RED,Vector3.ZERO,true)
	k.finish()
	_lanterns.append(lantern)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	var hop := maxf(0.,sin(a*2.))
	_hare.position = Vector3(-.691+.511*sin(a*.5),1.846+hop*(.213 if side==0 else .543)+_flare*.167,.335)
	_hare.rotation.z = -.13*cos(a*2.)
	_ear.rotation.z = .496+.359*sin(a*2.)
	_cat.position = Vector3(.953+.186*cos(a),1.729+.218*maxf(0.,cos(a)),.313)
	_cat.rotation.z = .157*maxf(0.,sin(a))
	_bowl.position = Vector3(.226,1.678+maxf(.0,-cos(a))*.432,.491)
	for i in _lanterns.size(): _lanterns[i].rotation.z = .102*sin(a*.5+i)
