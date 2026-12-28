extends Node3D
## Null wears the collar from the harbor illustration. The carrier, head,
## four paws and curled tail move independently. No animation clock governs
## follow speed. The companion controller owns movement through the street.
const Kit := preload("res://scripts/nightline/scenery.gd")
const M := preload("res://scripts/nightline/models.gd")
const INK := "111828"
const FUR := "232840"
const GOLD := "ffbf47"
var _head := Node3D.new()
var _tail := Node3D.new()
var _feet: Array[Node3D] = []
var running := false
var _time := 0.0
var _step := 0.0
var _sitting := false


func build(parent: Node3D, perched := false) -> void:
	parent.add_child(self)
	_sitting = perched
	var kit := Kit.new(self)
	kit.pod(Vector3(0,.29,-.017),Vector3(.307,.357,.53),INK)
	if perched:
		kit.pod(Vector3(0,.211,-.119),Vector3(.401,.307,.412),FUR)
		kit.pod(Vector3(0,.394,.104),Vector3(.327,.409,.281),INK)
	for i in 4:
		var s := -1. if i%2 else 1.
		var z := .156 if i<2 else (-.039 if perched else -.172)
		var leg := Node3D.new()
		leg.position = Vector3(s*.091,.235,z)
		add_child(leg)
		M.block(leg,Vector3(0,-.078,0),Vector3(.094,.207,.109),INK,.023)
		M.block(leg,Vector3(0,-.18,.022),Vector3(.112,.092,.154),FUR,.036)
		_feet.append(leg)
	kit.finish()
	_head.position = Vector3(0,.582 if perched else .456,.17 if perched else .237)
	add_child(_head)
	var face := Kit.new(_head)
	face.pod(Vector3.ZERO,Vector3(.445,.401,.358),FUR)
	face.pod(Vector3(0,-.027,.073),Vector3(.411,.327,.302),INK)
	face.box(Vector3(0,-.152,-.024),Vector3(.306,.076,.304),"d94c27")
	face.pod(Vector3(0,-.194,.153),Vector3(.09,.109,.094),GOLD,Vector3.ZERO,true)
	for j in [-1,1]:
		var s: float = j
		face.box(Vector3(s*.131,.148,-.018),Vector3(.134,.157,.129),INK,Vector3(0,0,-s*.328))
		face.box(Vector3(s*.145,.204,-.018),Vector3(.061,.144,.089),INK,Vector3(0,0,-s*.346))
		face.box(Vector3(s*.132,.176,.048),Vector3(.069,.096,.018),"a95b54",Vector3(0,0,-s*.31))
		face.pod(Vector3(s*.088,.014,.21),Vector3(.073,.086,.029),GOLD,Vector3.ZERO,true)
		face.pod(Vector3(s*.091,.019,.225),Vector3(.021,.065,.016),INK)
		for n in 2:
			face.line(Vector3(s*.091,-.058,.214),Vector3(s*.249,-.029-n*.059,.217),.008,"a0a6b0")
	face.box(Vector3(0,-.037,.234),Vector3(.029,.03,.021),"e97b5b",Vector3(0,0,.785))
	face.finish()
	add_child(_tail)
	_tail.position = Vector3(0,.24,-.219)
	var curl := Kit.new(_tail)
	var last := Vector3.ZERO
	for p: Vector3 in [Vector3(-.059,.02,-.16),Vector3(-.105,.158,-.235),Vector3(-.107,.351,-.216),Vector3(-.05,.425,-.151),Vector3(.026,.404,-.127)]:
		curl.line(last,p,.078,INK)
		curl.pod(p,Vector3.ONE*.092,FUR)
		last = p
	curl.finish()


func _process(delta: float) -> void:
	if GameState.reduced_motion:
		_head.rotation = Vector3.ZERO
		_tail.rotation = Vector3.ZERO
		for leg in _feet: leg.rotation.x = 0.
		set_process(false)
		GameState.stats_changed.connect(_resume,CONNECT_ONE_SHOT)
		return
	_time += delta
	if running: _step += delta*18.
	for i in _feet.size():
		var target := sin(_step+PI*(1. if i==1 or i==2 else 0.))*.66 if running else 0.
		_feet[i].rotation.x = lerpf(_feet[i].rotation.x,target,minf(1.,delta*28.))
	_head.rotation.y = .32*sin(_time*1.28) if not running else 0.
	_head.rotation.z = .14*cos(_time*1.17) if _sitting else 0.
	_tail.rotation.y = .74*sin(_time*2.15)
	_tail.rotation.z = .29*cos(_time*1.91)


func _resume() -> void:
	set_process(true)
