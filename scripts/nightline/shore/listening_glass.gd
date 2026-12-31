extends "res://scripts/nightline/shore/show.gd"
## A deep-sea helmet turned inside out. The glass is a live hydrophone.
## The carriage rides ABOVE the tank. The big bell stays below the gantry.
const COPPER := "b65b28"
const AZURE := "54eeff"
const IRON := "174160"
var _cart: Node3D
var _needle: Node3D
var _bubbles: MultiMesh
var _fan: Node3D


func build(k: Kit) -> void:
	Kit.contact(stage,5.63,2.411)
	k.box(Vector3(0,.202,0),Vector3(5.136,.378,1.833),IRON)
	k.box(Vector3(0,.144,.92),Vector3(4.635,.049,.036),AZURE,Vector3.ZERO,true)
	var c := Vector3(0,1.946,0)
	k.pod(c,Vector3(3.564,3.368,1.498),COPPER)
	for s in [-1,1]:
		var x: float = s*1.751
		k.pod(Vector3(x,1.925,.02),Vector3(.746,1.184,1.457),GOLD)
		k.pod(Vector3(x*1.056,1.925,.354),Vector3(.748,.964,.932),IRON)
		k.box(Vector3(x,1.92,.779),Vector3(.212,.668,.136),AZURE,Vector3.ZERO,true)
		var prev := Vector3(x,1.896,.04)
		for j in 17:
			var a := PI*.891*j/16.
			var to := Vector3(x+s*(.318+.559*sin(a)),1.315+.641*cos(a),.281*sin(a))
			k.line(prev,to,.29,INK)
			k.pod(to,Vector3.ONE*.351,STEEL if j%3 else COPPER)
			prev = to
		k.box(Vector3(x*1.283,2.203,-.494),Vector3(.171,3.974,.229),IRON)
		k.box(Vector3(x*1.283,3.143,-.361),Vector3(.063,1.453,.047),AZURE,Vector3.ZERO,true)
		k.line(Vector3(x*.731,3.167,.0),Vector3(x*1.437,3.814,.0),.113,COPPER)
	k.box(Vector3(0,.541,.134),Vector3(4.23,.338,1.546),INK)
	for i in 12:
		var x := -1.623+i*.296
		k.box(Vector3(x,.534,.917),Vector3(.121,.211,.062),GOLD if i%2 else RED,Vector3(0,0,-.541),true)
	for i in 2:
		var p := c+Vector3.BACK*(.41+i*.173)
		rim(k,p,1.488-.122*i,.203,[INK,GOLD][i],false,44)
	for i in 18:
		var a := TAU*i/18.
		k.pod(c+Vector3(1.364*cos(a),1.364*sin(a),.708),Vector3.ONE*.117,INK)
	var face := c+Vector3.BACK*.74
	screen(face,Vector2(2.569,2.269),preload("res://assets/nightline/shore/listening_glass.gdshader"))
	rim(k,face,1.222,.137,IRON,false,44)
	rim(k,face+Vector3.BACK*.075,1.14,.043,AZURE,true,44)
	for i in 11:
		var a := .415+.23*i
		k.line(face+Vector3(cos(a),sin(a),.049),face+Vector3(1.095*cos(a),1.095*sin(a),.049),.057,MILK,true)
	_needle = joint(stage,"Hydrophone",face+Vector3.BACK*.087)
	var dial := Kit.new(_needle)
	dial.line(Vector3.ZERO,Vector3.UP*.95,.031,RED,true)
	dial.pod(Vector3.ZERO,Vector3.ONE*.142,GOLD)
	dial.finish()
	_fan = joint(stage,"Screw",Vector3(-1.804,1.946,.892))
	var wheel := Kit.new(_fan)
	wheel.pod(Vector3.ZERO,Vector3.ONE*.124,MILK)
	for j in 4:
		var a := j*PI/2.
		wheel.pod(Vector3(.173*cos(a),.173*sin(a),0),Vector3(.291,.102,.049),GOLD,Vector3(0,0,a+.43))
	wheel.finish()
	var mist := joint(stage,"Air",Vector3(0,.37,0))
	var dots := Kit.new(mist)
	for i in 22: dots.pod(Vector3.ZERO,Vector3.ONE*.05,AZURE if i%3 else MILK,Vector3.ZERO,true)
	dots.finish()
	_bubbles = mist.get_child(0).multimesh
	_bubbles.custom_aabb = AABB(Vector3(-3.1,-.1,-.5),Vector3(6.2,4.41,1.61))
	var color := GOLD if side==1 else (RED if side==0 else MINT)
	for i in 2:
		k.box(Vector3(0,3.697,.546*i-.421),Vector3(5.916,.103,.119),STEEL)
		k.box(Vector3(0,3.659,.549*i-.353),Vector3(5.881,.033,.036),color,Vector3.ZERO,true)
	for j in 21:
		k.box(Vector3(-2.817+j*.281,3.614,-.146),Vector3(.079,.071,.862),IRON)
	_cart = joint(stage,"SecondTrain",Vector3.ZERO)
	var car := Kit.new(_cart)
	car.box(Vector3.ZERO,Vector3(1.583,.534,.714),color)
	car.box(Vector3(0,.312,0),Vector3(1.507,.099,.723),color,Vector3.ZERO,true)
	for i in 4: car.box(Vector3(-.564+.375*i,.081,.363),Vector3(.296,.239,.046),INK)
	for s in [-1,1]:
		car.pod(Vector3(s*.53,-.239,.228),Vector3(.293,.293,.165),INK)
		car.pod(Vector3(s*.53,-.239,.294),Vector3(.184,.184,.076),color,Vector3.ZERO,true)
		car.pod(Vector3(s*.776,-.041,.239),Vector3.ONE*.118,MILK,Vector3.ZERO,true)
	if side==0:
		for i in 2: car.box(Vector3(0,.08,.398),Vector3(.083,.32,.033),MILK,Vector3(0,0,i*PI*.5),true)
	if side==1:
		car.pod(Vector3(.263,.126,.397),Vector3(.226,.193,.094),MILK)
		for i in [-1,1]: car.pod(Vector3(.263+i*.101,.202,.392),Vector3(.09,.192,.086),INK)
	car.finish()
	lit(Vector3(0,2.46,1.586),AZURE,4.393,2.058)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	_needle.rotation.z = .821*sin(a)+.11*sin(4.*a)+_flare*.271
	_cart.position = Vector3(sin(beat*PI/12.-1.16)*2.321,4.122+.036*cos(a),-.143)
	_fan.rotation.z = a*2.
	for i in _bubbles.instance_count:
		var lift := fposmod(.054*beat+i*.397,1.)
		var p := Vector3((-1. if i%2 else 1.)*(2.125+.38*sin(i*1.85+lift*6.)),3.66*lift,.774+.202*cos(i))
		var r := .019+.078*sin(lift*PI)
		_bubbles.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*r),p))
