extends Node3D
## A broken reflection, a salt line and the old platform numbers at the water's edge.
const Kit := preload("res://scripts/nightline/scenery.gd")
var paint := ShaderMaterial.new()


func install(parent: Node3D,pos: Vector2,span: Vector2, pier := true) -> void:
	parent.add_child(self)
	position = Vector3(pos.x,0,pos.y)
	var water := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = span
	paint.shader = preload("res://assets/nightline/basin.gdshader")
	paint.set_shader_parameter("span", span)
	paint.set_shader_parameter("flood", preload("res://assets/nightline/stations.png"))
	_apply_motion()
	GameState.stats_changed.connect(_apply_motion)
	surface.material = paint
	water.mesh = surface
	water.position = Vector3(span.x*.5,-.043,span.y*.5)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	if not pier: return
	var k := Kit.new(self,hash(pos))
	# Short copper cleats with the last lamps still in service.
	for i in 4:
		var len_m := span.x if i%2==0 else span.y
		var via := Vector3.RIGHT if i%2==0 else Vector3.BACK
		var a := Vector3(span.x if i==1 else 0.,.015,span.y if i==2 else 0.)
		var b := a+via*len_m
		k.line(a,b,.136,"253d48")
		k.line(a+Vector3.UP*.071,b+Vector3.UP*.071,.031,"bd713e")
		for j in int(len_m/1.76):
			var p := a+via*(.519+j*1.76)
			k.line(p,p+via*.45,.156,"536572")
			k.line(p+Vector3.UP*.09,p+Vector3.UP*.09+via*.23,.049,"62dfd1" if j%4 else "f1973c",true)
	for i in 17:
		var p := Vector3(k.rng.randf_range(.8,span.x-.8),-.029,k.rng.randf_range(.8,span.y-.8))
		for j in k.rng.randi_range(2,7):
			var v := p+Vector3(k.rng.randf()*.46,.0,k.rng.randf()*.43)
			k.pod(v,Vector3(.054,.031,.05),"76e8d2" if j%4 else "7e8eea",Vector3.ZERO,true)
	k.finish()


func _apply_motion() -> void:
	paint.set_shader_parameter("still",GameState.reduced_motion)
	paint.set_shader_parameter("daybreak",GameState.daybreak)
