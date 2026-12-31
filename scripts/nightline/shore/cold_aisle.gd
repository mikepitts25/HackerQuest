extends Node3D
## The mechanical library inside Axiom. One reusable pair of MultiMeshes
## per row. The three delivery cages travel on the original floor rails.
const Show := preload("res://scripts/nightline/shore/show.gd")
const Kit := Show.Kit
const Sight := preload("res://scripts/nightline/sightlines.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const DEEP := "101b31"
const IRON := "2a4157"
const BRASS := "c76a30"
const STEEL := "7392ad"
const PARCHMENT := "ffe0a2"
const CYAN := "62e5ff"
const LIGHTS := ["81fcff","53f3bd","ffae56","a892ff"]
const CORE := Vector3(34,0,5)
var _clock := .0
var _rings: Array[Node3D] = []
var _shuttles: Array[Node3D] = []
var _halo := ShaderMaterial.new()
var _district: Node3D
var _core: Node3D
var port: Area3D


func install(district: Node3D) -> void:
	name = "LendingLibrary"
	district.add_child(self)
	_district = district
	var k := Kit.new(self)
	_halo.shader = preload("res://assets/nightline/shore/read_light.gdshader")
	for lane in 4:
		var template := _stack(lane)
		for col in 7:
			# The core owns the last bay on row A.
			if lane==0 and col==6: continue
			var stack: Node3D = template if col==0 else template.duplicate()
			stack.name = "Cabinet%d%d"%[lane,col]
			add_child(stack)
			stack.position = Vector3(6.+col*4.5,0,5.5+lane*3.8)
			Sight.mark_box(stack,Vector3(.88,2.52,.766))
			var at := Vector2(stack.position.x,stack.position.z)
			district._collider(at,Vector3(.776,1.827,.631))
			var p := stack.position
			k.box(p+Vector3.UP*.096,Vector3(1.283,.142,1.107),DEEP)
			for s in [-1,1]:
				k.box(p+Vector3(s*.503,.192,0),Vector3(.163,.122,1.029),IRON)
				k.box(p+Vector3(s*.503,.261,.354),Vector3(.171,.027,.175),LIGHTS[lane],Vector3.ZERO,true)
		if lane<3: _rail(k,lane)
	_mainframe(k)
	k.finish()
	if is_instance_valid(_district.main.get("player")):
		GameState.stats_changed.connect(_refresh)
	_refresh()


func _stack(lane: int) -> Node3D:
	var host := Node3D.new()
	var k := Kit.new(host)
	var signal_color: String = LIGHTS[lane]
	k.box(Vector3(0,1.221,0),Vector3(.771,2.122,.599),IRON)
	k.box(Vector3(0,1.23,.287),Vector3(.626,1.96,.122),DEEP)
	k.box(Vector3(.381,1.275,0),Vector3(.059,1.93,.529),DEEP)
	for s in [-1,1]:
		k.box(Vector3(s*.36,1.251,.327),Vector3(.081,2.114,.114),STEEL)
		k.box(Vector3(s*.361,1.768,.395),Vector3(.035,.802,.023),signal_color,Vector3.ZERO,true)
		k.box(Vector3(.411,1.183,s*.214),Vector3(.056,1.891,.065),BRASS)
		for j in 3:
			k.box(Vector3(.417,.364+j*.767,s*.214),Vector3(.074,.131,.086),STEEL)
	for j in 8:
		var y := .401+j*.215
		k.box(Vector3(0,y,.352),Vector3(.564,.167,.032),IRON if j%3!=lane%3 else STEEL)
		k.box(Vector3(.027,y,.369),Vector3(.387,.063,.029),DEEP)
		k.box(Vector3(-.211,y,.385),Vector3(.056,.076,.028),PARCHMENT if (j+lane)%3 else signal_color,Vector3.ZERO,true)
		k.box(Vector3(.412,y,0),Vector3(.049,.084,.257),IRON)
		if (lane+j)%3:
			k.box(Vector3(.435,y,.034),Vector3(.012,.036,.16),signal_color,Vector3.ZERO,true)
	k.box(Vector3(0,2.18,.356),Vector3(.556,.052,.043),signal_color,Vector3.ZERO,true)
	k.box(Vector3(0,2.32,0),Vector3(.901,.123,.79),DEEP)
	k.box(Vector3(0,2.386,0),Vector3(.842,.083,.717),STEEL)
	for i in 6:
		k.box(Vector3(.056,2.435,-.232+i*.093),Vector3(.515,.024,.065),DEEP)
	# Count stripes on the lid to identify rows even without colour.
	for j in lane+1:
		k.box(Vector3(-.321,2.435,.247-.136*j),Vector3(.086,.033,.091),signal_color,Vector3.ZERO,true)
	k.finish()
	for node: MultiMeshInstance3D in host.get_children():
		if node.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			node.material_override = _halo
	return host


func _rail(k: Kit, lane: int) -> void:
	var z := 7.4+3.8*lane
	var color: String = LIGHTS[lane]
	for s in [-1,1]:
		k.box(Vector3(21,.082,z+.235*s),Vector3(34.15,.048,.061),STEEL)
		for j in 17:
			k.box(Vector3(4.39+j*2,.087,z+.138*s),Vector3(.322,.029,.054),color,Vector3(0,s*.439,0),true)
	for x in [4.1,37.9]:
		k.box(Vector3(x,.119,z),Vector3(.166,.106,.611),BRASS)
		k.box(Vector3(x,.184,z),Vector3(.111,.029,.391),color,Vector3.ZERO,true)
	var part := Show.joint(self,"Shuttle")
	var cart := Kit.new(part)
	cart.box(Vector3.ZERO,Vector3(1.123,.133,.557),DEEP)
	cart.box(Vector3(0,.162,0),Vector3(.836,.273,.433),IRON)
	for s in [-1,1]:
		cart.box(Vector3(.526*s,.103,0),Vector3(.113,.148,.482),BRASS)
		cart.box(Vector3(.588*s,.116,0),Vector3(.03,.078,.323),PARCHMENT,Vector3.ZERO,true)
		cart.box(Vector3(.0,.069,s*.278),Vector3(.952,.046,.023),color,Vector3.ZERO,true)
	for j in 5:
		cart.box(Vector3(-.32+j*.16,.275,.0),Vector3(.128,.254,.321),BRASS if j%3 else STEEL,Vector3(0,0,.097))
		cart.box(Vector3(-.333+j*.16,.405,.0),Vector3(.124,.041,.203),color,Vector3.ZERO,true)
	cart.finish()
	_shuttles.append(part)


func _mainframe(k: Kit) -> void:
	_core = Show.joint(self,"Index",CORE)
	_core.set_meta("waypoint","postscript")
	var frame := Show.joint(_core,"Iris")
	frame.rotation.y = PI*.25
	Sight.mark_box(frame,Vector3(3.21,4.43,2.213))
	var t := Kit.new(frame)
	t.box(Vector3(0,.314,0),Vector3(2.715,.618,1.824),DEEP)
	t.box(Vector3(0,1.986,-.329),Vector3(2.435,3.319,.958),IRON)
	for s in [-1,1]:
		t.box(Vector3(1.227*s,1.94,.035),Vector3(.247,3.4,1.57),DEEP)
		for i in 12:
			t.box(Vector3(1.249*s,.629+i*.246,.0),Vector3(.352,.117,1.469),STEEL if i%4==0 else IRON)
			t.box(Vector3(1.248*s,.629+i*.246,.752),Vector3(.197,.077,.049),CYAN if i%4 else PARCHMENT,Vector3.ZERO,true)
		for i in 3:
			var start := Vector3(1.286*s,3.135-i*.239,-.591)
			var elbow := Vector3((1.68+.171*i)*s,2.589-i*.226,-.581)
			var tube: String = [BRASS,IRON,CYAN][i]
			t.line(start,elbow,.127,tube)
			t.line(elbow,Vector3(elbow.x,.151,elbow.z),.11,tube)
	t.box(Vector3(0,3.711,0),Vector3(2.961,.179,1.789),DEEP)
	t.box(Vector3(0,3.829,0),Vector3(2.799,.071,1.437),STEEL)
	t.box(Vector3(0,.557,.952),Vector3(2.446,.112,.099),CYAN,Vector3.ZERO,true)
	for i in 14:
		t.box(Vector3(-1.154+i*.178,3.888,0),Vector3(.134,.102,1.214),IRON)
		t.box(Vector3(-1.154+i*.178,3.948,-.387),Vector3(.096,.028,.211),CYAN,Vector3.ZERO,true)
	t.box(Vector3(0,3.394,.667),Vector3(2.122,.454,.352),DEEP)
	t.banner("AXIOM   /   09",Vector3(0,3.398,.862),.249,PARCHMENT)
	var center := Vector3(0,2.017,.621)
	Show.disc(t,center-Vector3.BACK*.25,1.15,DEEP)
	Show.rim(t,center,1.082,.096,BRASS)
	for i in 2:
		var ring := Show.joint(frame,"Rotor",center+Vector3.BACK*i*.095)
		var rotor := Kit.new(ring)
		var r := .947-.224*i
		for j in 4+i:
			var angle := TAU*j/(4.+i)
			Show.rim(rotor,Vector3.ZERO,r,.061,PARCHMENT if i else CYAN,true,11,angle,(TAU-.913)/(4.+i))
			rotor.box(Vector3(r*cos(angle),r*sin(angle),.068),Vector3(.177,.077,.105),STEEL,Vector3(0,0,angle))
		rotor.finish()
		_rings.append(ring)
	var eye := Show.joint(frame,"BorrowedTime",center+Vector3.BACK*.189)
	var iris := Kit.new(eye)
	for i in 5:
		iris.box(Vector3(0,.0,0),Vector3(.529,.529,.081),BRASS if i%2 else CYAN,Vector3(0,i*.627,PI*.25),true)
	iris.finish()
	_rings.append(eye)
	for i in 3:
		t.box(Vector3(-.729+.734*i,.896,.594),Vector3(.644,.307,.442),IRON)
		t.box(Vector3(-.729+.734*i,.918,.827),Vector3(.355,.037,.036),PARCHMENT,Vector3.ZERO,true)
	t.lamp(Vector3(0,2.45,1.688),CYAN,5.72,2.41)
	t.finish()
	for i in 2:
		k.box(CORE+Vector3(0,.081,1.28+i*.238),Vector3(3.977,.053,.147),BRASS if i==0 else IRON)
	_district._collider(Vector2(CORE.x,CORE.z),Vector3(2.66,3.704,2.014))
	port = _district._interact(_core,"Inspect the mainframe",Vector3(2.951,2.801,2.529),_inspect)
	port.set_meta("approach",Vector3(.32,0,1.53))
	port.tap_surfaces(frame,[AABB(Vector3(-1.493,0,-.975),Vector3(2.986,3.919,1.95))])


func _inspect() -> void:
	var life := _district.get_node_or_null("ReturnMail")
	if life and life.perch:
		life.perch.perform()
		return
	if GameState.line_history.has("corp_row"):
		GameState.notify("One book out on loan. Twelve years overdue. Ask Moss in the Memory garden.",GameState.COL_INFO)
	else:
		GameState.notify("The brass plate reads ‘Sol, systems clerk.’ Someone’s taped a library slip over the camera.",GameState.COL_INFO)


func _refresh() -> void:
	var ready := Mail.ending(GameState.shore,"corp_datacenter")>=0
	port.prompt_text = "Read the last page" if ready else "Inspect the mainframe"
	_halo.set_shader_parameter("opened",ready)
	_pose(2.31 if GameState.reduced_motion else _clock)
	set_process(not GameState.reduced_motion)


func _process(delta: float) -> void:
	if GameState.is_ui_locked() and get_viewport().disable_3d: return
	_clock = fmod(_clock+delta,84.)
	_pose(_clock)


func _pose(t: float) -> void:
	_halo.set_shader_parameter("tick",t)
	_rings[0].rotation.z = t*TAU/14.
	_rings[1].rotation.z = -t*TAU/6.
	_rings[2].rotation.y = t*TAU/7.
	var runner: Node3D = _district.main.get("player")
	for i in 3:
		# The cage retracts into the track to let the player cross.
		var at := Vector3(21.+16.1*sin(t*TAU/28.+i*2.091),0,7.4+3.8*i)
		var height := smoothstep(.536,1.581,at.distance_to(runner.global_position)) if runner else 1.
		_shuttles[i].position = at+Vector3.UP*(.674*height-.471)
