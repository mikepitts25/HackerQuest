extends Node3D
## End of the submerged line. Each socket is fed by one specific station.
## Late deliveries and old saves can change the sockets without a district reload.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Bell := preload("res://scripts/nightline/bell.gd")
const M := preload("res://scripts/nightline/models.gd")
const Line := preload("res://scripts/nightline/line.gd")
const DARK := "112437"
const IRON := "365567"
const RED := "fe5a44"
const AMBER := "ffb748"
const CYAN := "3feccd"

var _signal := Node3D.new()
var _sockets: Array[MeshInstance3D] = []
var _label: Label3D
var _live := false
var _history := ""


func install(parent: Node3D, at: Vector3) -> void:
	name = "TheTrunk"
	position = at
	parent.add_child(self)
	set_meta("waypoint","trunk")
	_hub()
	add_child(_signal)
	_live = not GameState.game_beaten
	if _live:
		_heart()
	GameState.stats_changed.connect(refresh)
	refresh()


func _hub() -> void:
	var k := Kit.new(self)
	for n in 24:
		var theta := TAU*n/24
		var d := Vector3(sin(theta),0,cos(theta))
		var v := Vector3(0,theta,0)
		k.box(d*1.35+Vector3.UP*.068,Vector3(.34,.056,.091),IRON,v)
		k.box(d*1.51+Vector3.UP*.063,Vector3(.21,.06,.034),AMBER if n%4==0 else IRON,v,n%4==0)
		k.box(d*.612+Vector3.UP*.643,Vector3(.176,1.19,.201),DARK,v)
		k.box(d*.746+Vector3.UP*1.12,Vector3(.192,.111,.145),IRON,v)
		k.box(d*.723+Vector3.UP*.166,Vector3(.197,.19,.3),IRON,v)
	# Six copper feeders and six color-coded lens assemblies. No new collision
	# around the lens rail, so the player can still approach from any side.
	for i in 6:
		var a := i*TAU/6 + PI/12
		var d := Vector3(sin(a),0,cos(a))
		var v := Vector3(0,a,0)
		k.box(d*.765 + Vector3.UP*.707,Vector3(.205,1.14,.16),"a86646",v)
		k.box(d*.8+Vector3.UP*1.365,Vector3(.476,.427,.474),DARK,v)
		k.box(d*.836+Vector3.UP*1.461,Vector3(.39,.164,.515),IRON,v)
		var crystal := M.block(self,d*.825+Vector3.UP*1.63,Vector3(.351,.301,.402),IRON,.071)
		crystal.rotation.y = a
		_sockets.append(crystal)
		for j in 3:
			k.box(d*.857+Vector3.UP*(.401+j*.185),Vector3(.23,.059,.127),IRON,v)
	_cylinder(Vector3(0,.29,0), .824,.592,DARK)
	_cylinder(Vector3(0,.767,0), .689,.618,IRON)
	_cylinder(Vector3(0,1.225,0), .717,.39,DARK)
	_cylinder(Vector3(0,1.452,0), .65,.109,"976341")
	_label = k.banner("",Vector3(0,1.044,0),.237,"ffe2a1",PI/4)
	_label.translate_object_local(Vector3(0,-.224,1.104))
	k.box(_label.position - Vector3(.052,0,.052), Vector3(1.751,.414,.105),DARK,Vector3(0,PI/4,0))
	k.finish()


func _cylinder(p: Vector3, r: float, h: float, color: String) -> void:
	var body := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = r
	shape.bottom_radius = r
	shape.radial_segments = 24
	shape.height = h
	shape.material = M.finish(color)
	body.mesh = shape
	body.position = p
	add_child(body)


func _heart() -> void:
	var jelly := Bell.new()
	jelly.install(_signal,Vector3(0,3.54,0),2.19,true)
	var k := Kit.new(_signal)
	k.lamp(Vector3(0,2.4,0),RED,6.6,2.02)
	k.lamp(Vector3(0,3.9,0),CYAN,9.3,1.88)
	# Braided fiber tethers run to the canopy, leaving room for its long free arms.
	for i in 6:
		var a := i*TAU/6 + PI/12
		var last := Vector3(sin(a),0,cos(a))*.825+Vector3.UP*1.715
		for j in range(1,17):
			var t := j/16.0
			var r := .825+.61*t+.494*sin(t*PI)
			var theta := a+.54*t
			var p := Vector3(r*sin(theta),1.715+1.728*t,r*cos(theta))
			k.line(last,p,.041,IRON if j%3 else RED,j%3==0)
			last = p
	for i in 36:
		var a := TAU * i/36
		k.box(Vector3(sin(a),0,cos(a))*.56+Vector3.UP*1.56,Vector3(.08,.091,.057),RED,Vector3(0,a,0),true)
	k.finish()


func refresh() -> void:
	var signature := ("off" if GameState.game_beaten else "on") + str(GameState.line_history)
	if _history == signature:
		return
	_history = signature
	for i in 6:
		var s: String = GameState.line_history.get(Line.ORDER[i],"")
		var tone := CYAN if s=="V" else (AMBER if s=="$" else IRON)
		_sockets[i].material_override = M.finish(tone, .21 if s.is_empty() or GameState.game_beaten else 2.2)
	_label.text = "END OF LINE" if GameState.game_beaten else "THE TRUNK"
	if GameState.game_beaten and _live:
		_live = false
		if GameState.reduced_motion:
			_signal.hide()
		else:
			var dying := _signal.create_tween()
			dying.tween_property(_signal, "scale", Vector3.ONE*.05, .72).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
			dying.tween_callback(_signal.hide)
