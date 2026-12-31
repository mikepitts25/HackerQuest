extends "res://scripts/nightline/shore/show.gd"
## An old bound ledger is the soil of the archive. Five mechanical
## reading lamps open like water lilies above retracting catalogue drawers.
const GLASS := "80ffd6"
const JADE := "16725f"
const SAGE := "49bca9"
var _petals := MultiMesh.new()
var _lamps: Array[Node3D] = []
var _drawers: Array[Node3D] = []
var _rings: Array[Node3D] = []


func build(k: Kit) -> void:
	Kit.contact(stage,5.623,2.117)
	k.box(Vector3(0,.676,0),Vector3(5.117,1.276,1.548),INK)
	for i in 9:
		var x := -.56*4+i*.56
		var rack := joint(stage,"Catalogue",Vector3(x,.692,.113))
		_drawers.append(rack)
		var d := Kit.new(rack)
		for j in 3:
			var p := Vector3(0,-.381+j*.383,.638)
			d.box(p,Vector3(.504,.343,.337),JADE if (i+j)%3 else STEEL)
			d.box(p+Vector3.BACK*.185,Vector3(.297,.154,.038),GOLD)
			d.box(p+Vector3.BACK*.211,Vector3(.232,.105,.032),MILK)
			d.box(p+Vector3(0,-.091,.235),Vector3(.201,.049,.107),INK)
		d.finish()
	for i in 4:
		k.box(Vector3(0,1.342+.077*i,0),Vector3(5.345,.077,1.641),[BRASS,INK,GLASS,"10435a"][i],Vector3.ZERO,i==2)
	for j in 35:
		var p := Vector3(2.493*sin(j*1.91),1.622,.708*cos(j*2.381))
		k.pod(p,Vector3(.192,.024,.094),SAGE if j%4 else GOLD,Vector3.ZERO,true)
	for s in [-1,1]:
		var x: float = 2.371*s
		k.box(Vector3(x,2.534,-.623),Vector3(.096,2.243,.108),BRASS)
		k.pod(Vector3(x,3.682,-.622),Vector3.ONE*.224,GOLD,Vector3.ZERO,true)
		var p := Vector3(x,3.342,-.623)
		k.garland(p,Vector3(0,4.432,-.842),.46,6,GLASS)
		for j in 6:
			var next := Vector3(s*(2.191-.39*j),1.818,-.4)
			k.line(p,next,.026,SAGE)
			k.pod(p,Vector3(.065,.136,.065),GLASS,Vector3.ZERO,true)
			p = p.lerp(Vector3(0,4.654,-.84),.21)
	for i in 5:
		var distance := absf(i-2.)
		var p := Vector3((i-2)*1.055,3.311-.511*distance,-.335+.367*distance)
		k.line(Vector3(p.x,1.637,0),p,.097,BRASS)
		k.line(Vector3(p.x+.049,1.637,0),p+Vector3.RIGHT*.049,.039,MINT,true)
		var bud := joint(stage,"ReadingLamp",p)
		bud.scale = Vector3.ONE*(1.294 if i==2 else .653)
		_lamps.append(bud)
		var head := Kit.new(bud)
		head.pod(Vector3.ZERO,Vector3(.639,.243,.687),INK)
		head.pod(Vector3.UP*.245,Vector3(.426,.622,.428),GOLD if side!=0 else GLASS,Vector3.ZERO,true)
		for j in 9:
			var a := j*TAU/9.
			var stem := Vector3(.173*cos(a),0,.173*sin(a))
			head.line(stem,stem+Vector3.UP*.379,.023,BRASS)
		head.finish()
		var halo := joint(bud,"Index",Vector3.UP*.368)
		_rings.append(halo)
		var rim_kit := Kit.new(halo)
		rim(rim_kit,Vector3(0,0,-.212),.677,.029,MINT,true,30)
		for n in 7:
			var a := n*TAU/7.
			rim_kit.pod(Vector3(.678*cos(a),.678*sin(a),-.212),Vector3.ONE*.078,MILK,Vector3.ZERO,true)
		rim_kit.finish()
	# All forty petals use one material and one draw, including in the street.
	_petals.transform_format = MultiMesh.TRANSFORM_3D
	_petals.mesh = _blade()
	_petals.instance_count = 40
	_petals.custom_aabb = AABB(Vector3(-3.56,1.,-2.),Vector3(7.12,4.2,4.))
	var blooms := MultiMeshInstance3D.new()
	blooms.multimesh = _petals
	blooms.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(blooms)
	if side==1:
		for s in [-1,1]:
			rim(k,Vector3(s*.414,1.742,.934),.358,.047,GOLD,true,21)
		k.box(Vector3(0,1.885,.934),Vector3(.251,.038,.057),MILK,Vector3.ZERO,true)
	lit(Vector3(0,2.383,1.732),GLASS if side!=1 else GOLD,4.578,2.22)


func _blade() -> ArrayMesh:
	var a := Vector3(0,0,.091)
	var b := Vector3(0,.438,.433)
	var c := Vector3(0,1.026,.501)
	for s in [-1,1]:
		var mid := Vector3(s*.244,.446,.317)
		var seam := mid.lerp(b,.136)
		triangle(a,b,seam,JADE if side!=1 else BRASS)
		triangle(b,seam,c,SAGE if side!=1 else "e6642f")
		triangle(a,seam,mid,GOLD if side==1 else GLASS)
		triangle(seam,c,mid,MILK)
	return surface()


func pose(beat: float) -> void:
	for i in 5:
		var a := beat*PI/8.+i*.892
		_rings[i].rotation.z = a*.48
		var crown := _lamps[i].transform
		var sway := .217*sin(a)
		for j in 8:
			var open := .33+sin(a+.191*j)*.331+(.253 if side==0 else .0)+_flare*.243
			var blade := Basis.from_euler(Vector3(open,sway+j*TAU/8.,0.))
			_petals.set_instance_transform(i*8+j,crown*Transform3D(blade,Vector3.ZERO))
	for j in _drawers.size():
		var reach := maxf(.0,cos(beat*PI*.25-j*.71))
		_drawers[j].position.z = .048+.347*pow(reach,5.)
