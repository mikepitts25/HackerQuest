extends "res://scripts/nightline/shore/show.gd"
## Floating in the western basin behind Alma. A perforated sun catches
## the wind over the lamp fleet. Two hull shapes, both rigged in 3D.
const INLET := "114358"
const TEAK := "9d4828"
const LEMON := "ffdc62"
const SCARLET := "ff4933"
var _sun: Node3D
var _boats: Array[Node3D] = []
var _ripples: MultiMesh


func build(k: Kit) -> void:
	for s in [-1,1]:
		var x: float = s*2.445
		k.box(Vector3(x,1.614,-1.365),Vector3(.128,3.966,.126),TEAK)
		k.pod(Vector3(x,3.662,-1.365),Vector3.ONE*.225,MILK,Vector3.ZERO,true)
		var prev := Vector3(x,3.491,-1.326)
		var mid := Vector3(0,3.968,-1.224)
		k.line(prev,mid,.037,INK)
		k.line(prev+Vector3.DOWN*.351,Vector3(0,2.461,-1.288),.026,INK)
		for j in 6:
			var p := prev.lerp(mid,j/6.)
			triangle(p,p+Vector3(.33*s,.061,.009),p+Vector3(.146*s,-.369,.054),[SCARLET,LEMON,MINT][j%3])
		k.garland(Vector3(x,3.54,-1.111),Vector3(s*3.1,.639,1.137),.367,7,GOLD)
		k.box(Vector3(s*3.1,.215,1.137),Vector3(.12,.997,.12),TEAK)
	finish(stage)
	_sun = joint(stage,"CurtainSun",Vector3(0,2.63,-1.145))
	var frame := Kit.new(_sun)
	disc(frame,Vector3.ZERO,1.081,SCARLET if side!=1 else "ffa439",true)
	rim(frame,Vector3.BACK*.057,1.061,.044,LEMON,true,44)
	for i in 28:
		var theta := TAU*i/28.
		var dir := Vector3(cos(theta),sin(theta),0)
		frame.line(dir*1.169,dir*(1.243 if i%2 else 1.402),.053,LEMON,true)
		frame.pod(dir*.867+Vector3.BACK*.06,Vector3.ONE*.069,MILK,Vector3.ZERO,true)
	for j in 5:
		frame.box(Vector3(0,-.285-j*.161,.066),Vector3(2.158-j*j*.066,.048+.012*j,.037),INLET)
	frame.finish()
	for i in 4: _boat(i)
	var shimmer := joint(stage,"Wake")
	var dots := Kit.new(shimmer)
	for j in 49:
		dots.box(Vector3.ZERO,Vector3(.3,.013,.028),MINT if j%5==0 else [SCARLET,LEMON,"f78330"][j%3],Vector3.ZERO,true)
	dots.finish()
	_ripples = shimmer.get_child(0).multimesh
	_ripples.custom_aabb = AABB(Vector3(-3.23,-.19,-1.517),Vector3(6.46,.75,3.641))
	lit(Vector3(1.493,2.258,1.374),GOLD,5.08,2.04)


func _boat(i: int) -> void:
	var boat := joint(stage,"Launch")
	_boats.append(boat)
	var k := Kit.new(boat)
	var sail := SCARLET if i%2==0 else LEMON
	for s in [-1,1]:
		var tip := Vector3(-1.095,.378,0)
		var stern := Vector3(1.176,.413,0)
		var edge := Vector3(0,.29,s*.346)
		var base := Vector3(0,-.051,s*.205)
		triangle(tip,edge,base,TEAK)
		triangle(base,edge,stern,INK)
		triangle(tip,stern,edge,BRASS)
		k.line(tip,edge,.06,sail,true)
		k.line(edge,stern,.06,sail,true)
		var high := Vector3(-.136,1.886,0)
		k.line(high,stern if s==1 else tip,.023,MILK)
		# Three courses of cloth, each with a little more belly.
		var foot := Vector3(-.131,.516,0)
		var tack := Vector3(-.128+s*(.774 if s==-1 else 1.069),.489,.05)
		var mid := foot.lerp(tack,.55)+Vector3.BACK*.27
		var reef := foot.lerp(high,.51)
		var hem := tack.lerp(high,.51)
		var crease := mid.lerp(high,.51)+Vector3.BACK*.039
		var p := high+Vector3(s*.039,-.1 if s==1 else -.378,0)
		panel(foot,mid,crease,reef,sail)
		panel(mid,tack,hem,crease,LEMON if s==1 else MILK)
		triangle(reef,crease,p,LEMON if s==1 else sail)
		triangle(crease,hem,p,MILK)
		k.line(tack,p,.025,SCARLET,true)
		k.line(reef,crease,.025,RED)
		k.line(crease,hem,.025,RED)
	k.line(Vector3(-.133,.216,0),Vector3(-.133,2.029,0),.054,TEAK)
	k.pod(Vector3(-.133,2.019,0),Vector3.ONE*.102,MILK,Vector3.ZERO,true)
	for j in 5: k.pod(Vector3(-.683+j*.342,.262,.241-.033*absf(j-2)),Vector3.ONE*.072,MILK,Vector3.ZERO,true)
	finish(boat)
	k.finish()


func pose(beat: float) -> void:
	var a := beat*PI/8.
	_sun.position.y = 2.533+.24*sin(a*.25)+_flare*.34
	var radius := 2.151 if side==0 else 1.981
	for i in _boats.size():
		var boat := _boats[i]
		var t := a*(.5 if side==0 else .25)+1.571*i-.115
		if side==1: t = i*1.571+.313+.056*sin(a+i)
		var size: float = [.854,.575,.693,.541][i]
		boat.scale = Vector3.ONE*size
		boat.position = Vector3(radius*sin(t),.037+.069*cos(2.*a+i),.531+1.055*cos(t))
		boat.rotation = Vector3(.052*sin(2.*a+i),.354*sin(t)+.376*sin(2.*t),.075*cos(a*2.+i*.75))
	for j in _ripples.instance_count:
		var p := Vector3(2.927*sin(j*1.82),-.009+.018*sin(a*2.+j),.588+1.549*cos(j*.453))
		var size := Vector3(.23+.204*sin(j*3.7+a*2.),.012,.035)
		_ripples.set_instance_transform(j,Transform3D(Basis.from_scale(size),p))
