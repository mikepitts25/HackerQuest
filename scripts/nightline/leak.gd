extends Node3D
## A broken drain over the ticket hall. The bucket remains until the station
## is sealed. Keep this on an independent clock so it never rolls gameplay RNG.
const Kit := preload("res://scripts/nightline/scenery.gd")
var _drop := Node3D.new()
var _ripple := Node3D.new()
var _time := .38


func build(parent: Node3D, at: Vector3) -> void:
	parent.add_child(self)
	name = "Leak"
	position = at
	var pipe := Kit.new(self)
	pipe.line(Vector3(0,3.98,-1.391),Vector3(0,3.98,0),.143,"ac5639")
	pipe.line(Vector3(0,3.98,.02),Vector3(0,3.56,.02),.137,"894735")
	pipe.box(Vector3(0,3.611,0),Vector3(.191,.096,.194),"293c42")
	for i in 12:
		var a := TAU*i/12.
		pipe.box(Vector3(sin(a)*.268,.181,cos(a)*.268),Vector3(.152,.364,.035),"a04a2d",Vector3(.066,a,0))
		pipe.box(Vector3(sin(a)*.282,.35,cos(a)*.282),Vector3(.157,.044,.043),"e6aa53",Vector3(0,a,0))
	pipe.pod(Vector3(0,.29,0),Vector3(.552,.055,.552),"1a5b74")
	pipe.pod(Vector3(.083,.022,.121),Vector3(1.38,.028,.811),"124058")
	pipe.pod(Vector3(-.233,.023,.278),Vector3(1.21,.026,.635),"124058")
	pipe.finish()
	add_child(_drop)
	var water := Kit.new(_drop)
	water.pod(Vector3.ZERO,Vector3(.061,.155,.061),"60d0ed",Vector3.ZERO,true)
	water.pod(Vector3.UP*.204,Vector3(.038,.081,.038),"78b9d1",Vector3.ZERO,true)
	water.finish()
	add_child(_ripple)
	_ripple.position.y = .325
	var ring := Kit.new(_ripple)
	for i in 12:
		var a := TAU*i/12.
		var b := TAU*(i+1)/12.
		ring.line(Vector3(sin(a),0,cos(a))*.246,Vector3(sin(b),0,cos(b))*.246,.023,"7bc7d7",true)
	ring.finish()
	_drop.position.y = 3.5
	_ripple.hide()


func _process(delta: float) -> void:
	if GameState.reduced_motion:
		_drop.position.y = 3.425
		_ripple.hide()
		return
	_time = fmod(_time+delta,1.77)
	_drop.visible = _time<.812
	_drop.position.y = 3.487-4.77*_time*_time
	_ripple.visible = _time>=.812 and _time<1.339
	_ripple.scale = Vector3.ONE*clampf((_time-.806)*1.885,.08,1.)
