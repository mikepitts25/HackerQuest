extends "res://scripts/nightline/shore/show.gd"
## An old rolling press. A sheet lifts off its roller into a flock of
## folded appeals. Wing and body mesh are shared between the small birds.
const ROSE := "ff74ae"
const LILAC := "b793ff"
const VELVET := "482361"
const PAPER := "fff3df"
var _wheel: Node3D
var _rollers: Array[Node3D] = []
var _birds: Array[Node3D] = []
var _stacks: Array[Node3D] = []


func build(k: Kit) -> void:
	var color := PAPER if side==1 else (LILAC if side==0 else ROSE)
	Kit.contact(stage,5.69,2.528)
	k.box(Vector3(0,.176,0),Vector3(4.874,.352,1.874),INK)
	k.box(Vector3(0,.853,0),Vector3(4.573,1.198,1.512),VELVET)
	for i in 12:
		var x := -2.043+i*.369
		k.box(Vector3(x,.849,.736),Vector3(.326,.937,.173),BRASS if i%2 else ROSE)
		k.box(Vector3(x,.85,.835),Vector3(.254,.791,.046),INK)
		k.box(Vector3(x,1.128,.872),Vector3(.18,.086,.029),PAPER if i%5 else color,Vector3.ZERO,true)
	for j in 3:
		k.box(Vector3(0,1.317+.12*j,0),Vector3(4.798+.164*j,.12,1.846),[BRASS,INK,BRASS][j])
	k.box(Vector3(0,1.433,.93),Vector3(4.087,.043,.039),color,Vector3.ZERO,true)
	# Wing-shaped pylons echo the folds of the birds.
	for s in [-1,1]:
		var x: float = 1.601*s
		k.box(Vector3(x,2.092,0),Vector3(.282,1.568,1.06),INK)
		for j in 4:
			var start := Vector3(x+s*j*.194,1.568,-.645)
			var stop := start+Vector3(s*.503,2.42-.253*j,0)
			k.line(start,stop,.212,VELVET)
			k.line(start+Vector3.BACK*.121,stop+Vector3.BACK*.121,.043,color,true)
		var stack := joint(stage,"Folio",Vector3(s*2.091,1.645,.163))
		var file := Kit.new(stack)
		for j in 8:
			file.box(Vector3(0,.04*j,0),Vector3(.576,.039,.626),BRASS if j%4==0 else PAPER,Vector3(0,.01*sin(j*11.),0))
		file.finish()
		_stacks.append(stack)
		var roller := joint(stage,"Drum",Vector3(0,2.183+.294*s,.074))
		var drum := Kit.new(roller)
		for n in 14:
			var a := TAU*n/14.
			drum.box(Vector3(0,.258*cos(a),.258*sin(a)),Vector3(3.043,.089,.147),[INK,STEEL,STEEL,GOLD,STEEL,STEEL,STEEL][n%7],Vector3(a,0,0))
		drum.finish()
		_rollers.append(roller)
	k.box(Vector3(0,2.849,.032),Vector3(3.642,.176,1.071),INK)
	k.box(Vector3(0,2.868,.583),Vector3(3.659,.057,.06),GOLD,Vector3.ZERO,true)
	_wheel = joint(stage,"Flywheel",Vector3(-1.557,2.334,.748))
	var fly := Kit.new(_wheel)
	wheels(fly,Vector3.ZERO,.538,BRASS,14)
	rim(fly,Vector3.BACK*.072,.446,.047,ROSE,true)
	fly.finish()
	for i in 3:
		var p := Vector3(-.84+i*.843,2.104,.562)
		k.box(p,Vector3(.777,.051,.591),color)
		k.box(p+Vector3(0,-.241,.515),Vector3(.777,.897,.054),PAPER,Vector3(-.247,0,0))
		for j in 4:
			k.box(p+Vector3(0,-.031-j*.139,.495+j*.035),Vector3(.543-.059*j,.035,.029),VELVET)
	_bird(color)
	for i in range(1,6):
		var smaller := _birds[0].duplicate() as Node3D
		stage.add_child(smaller)
		_birds.append(smaller)
	lit(Vector3(0,2.881,1.474),ROSE if side!=0 else LILAC,4.479,2.081)


func _bird(color: String) -> void:
	var bird := joint(stage,"Crane")
	fold(bird,color)
	_birds.append(bird)


func fold(bird: Node3D, color: String) -> void:
	# Low-poly folded body, tail flap, neck and beak.
	var a := Vector3(-.376,.043,0)
	var b := Vector3(.261,.031,0)
	var top := Vector3(0,.234,0)
	var peak := Vector3(.649,.712,0)
	for s in [-1,1]:
		var hip := Vector3(0,-.218,s*.131)
		triangle(a,Vector3(-1.09,.512,0),hip,color)
		triangle(a,top,hip,"e73c68")
		triangle(b,top,hip,color)
		triangle(hip,peak,b,color)
		triangle(peak,Vector3(.582,.449,.047*s),Vector3(1.,.486,0),GOLD)
	finish(bird)
	for s in [-1,1]:
		var wing := joint(bird,"Fold")
		var tip := Vector3(-.386,.261,1.092*s)
		var fold := Vector3(.021,.071,.633*s)
		triangle(a,tip,fold,"a741a7" if side==0 else "ff93af")
		triangle(fold,tip,b,color)
		triangle(a,fold,b,color)
		finish(wing)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	_wheel.rotation.z = a
	for i in 2:
		_rollers[i].rotation.x = a*2. if i else -a*2.
		_stacks[i].scale.y = .517+.674*absf(sin(a+i*1.57))
	for i in _birds.size():
		var bird := _birds[i]
		var t := a*.5+i*TAU/5.
		if i==0:
			bird.position = Vector3(.114+.135*sin(t),3.941+.187*cos(a)+.21*_flare,.139)
			bird.rotation.y = .34*sin(t)-.36
			bird.scale = Vector3.ONE*1.194
		else:
			bird.position = Vector3(2.418*sin(t),3.892+.583*cos(2*t)+sin(2*t+.294)*.211,.937*cos(t))
			bird.rotation.y = t
			bird.scale = Vector3.ONE*(.36+.044*sin(i*7.))
		for j in 2:
			var fold: Node3D = bird.get_child(1+j)
			fold.rotation.x = (1. if j==0 else -1.)*(.44+.846*sin(a*2.+i*.791))
