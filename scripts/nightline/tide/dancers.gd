extends RefCounted
## A short phrase on the same downbeat as the turntable. The legs step
## alternately. Each arm rotates around its shoulder, never its midpoint.
const Street := preload("res://scripts/nightline/tide/street.gd")
# The first pair turn to face the camera with the player. Keep them at the
# front of each batch so the close-up can skip all the out-of-shot pieces.
const BACKING := 2
const MOVES := [
	[2.26,-1.83,.56,"stereo"], [-2.36,-1.69,-.21,"wave"],
	[-3.33,-2.14,.31,"rays"], [-3.83,-.37,.16,"fins"],
	[-2.25,.04,-.73,"silver"], [-3.17,1.63,.69,"coil"], [-2.03,2.52,-.17,"pearl"],
	[3.7,-1.21,-.19,"crown"], [2.27,-.17,.54,"jet"],
	[3.78,.57,-.09,"disco"], [2.77,1.46,-.12,"comet"], [3.61,2.37,.11,"mist"],
]
var _rigs: Array[Dictionary] = []
var _frames: Array[Transform3D] = []
var _pieces: Array[Details] = []
var _count := MOVES.size()


# The street rig dresses a character in small batches on each joint.
# On the floor the same boxes, lights and boots move in sync. Collect
# them once per shape, then change only their transforms on the beat.
class Details:
	var batch := MultiMesh.new()
	var joints := PackedInt32Array()
	var offsets: Array[Transform3D] = []
	var colors := PackedColorArray()
	var shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var count: int

	func mount(parent: Node3D, mesh: Mesh) -> void:
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = not colors.is_empty()
		batch.mesh = mesh
		batch.instance_count = joints.size()
		count = joints.size()
		for i in colors.size(): batch.set_instance_color(i,colors[i])
		var group := MultiMeshInstance3D.new()
		group.multimesh = batch
		group.cast_shadow = shadow
		parent.add_child(group)

	func pose(frames: Array[Transform3D]) -> void:
		for i in count:
			batch.set_instance_transform(i,frames[joints[i]]*offsets[i])


func fill(parent: Node3D) -> void:
	var groups := {}
	_frames.resize(4*MOVES.size())
	for i in MOVES.size():
		var entry: Array = MOVES[i]
		var dancer := Street.resident(parent,"club_"+entry[3],Vector3(entry[0],0,entry[1]),PI+entry[2],false)
		dancer.scale = Vector3.ONE*(1.021+cos(i*8.21)*.088)
		dancer.name = "Dancer_%02d" % (i+1)
		var person := rig(dancer,i)
		_rigs.append(person)
		_collect(groups,person.body,4*i)
		_collect(groups,person.head,4*i+1)
		for j in 2:
			var boot: MeshInstance3D = person.feet[j]
			if not groups.has(boot.mesh): groups[boot.mesh] = Details.new()
			var pair: Details = groups[boot.mesh]
			pair.joints.append(4*i+2+j)
			pair.offsets.append(Transform3D.IDENTITY)
			boot.hide()
	for mesh: Mesh in groups:
		var parts: Details = groups[mesh]
		parts.mount(parent,mesh)
		_pieces.append(parts)
	pose(.163)


func _collect(groups: Dictionary, joint: Node3D, frame: int) -> void:
	for node in joint.get_children():
		if not node is MultiMeshInstance3D: continue
		var from: MultiMesh = node.multimesh
		if not groups.has(from.mesh): groups[from.mesh] = Details.new()
		var parts: Details = groups[from.mesh]
		parts.shadow = node.cast_shadow
		for i in from.instance_count:
			parts.joints.append(frame)
			parts.offsets.append(node.transform*from.get_instance_transform(i))
			parts.colors.append(from.get_instance_color(i))
		node.hide()
		node.queue_free()


func stage(on: bool, guests := 0) -> void:
	var size := BACKING-guests if on else MOVES.size()
	if _count==size: return
	_count = size
	for i in _rigs.size():
		var dancer: Node3D = _rigs[i].body.get_parent()
		dancer.visible = i<_count
		if i>=BACKING: continue
		var side := 1. if i==0 else -1.
		var home: Array = MOVES[i]
		dancer.position = Vector3(1.77*side,0,-1.98) if on else Vector3(home[0],0,home[1])
		dancer.rotation.y = -.42*side if on else PI+home[2]
	for part in _pieces:
		part.count = part.joints.bsearch(_count*4)
		part.batch.visible_instance_count = part.count


static func rig(person: Node3D, step: int) -> Dictionary:
	return {"body":person.get_node("Body"),"head":person.get_node("Body/Head"),
		"arms":[person.get_node("Body/ArmL"),person.get_node("Body/ArmR")],
		"feet":[person.get_node("LegL"),person.get_node("LegR")],"index":step}


func pose(beat: float) -> void:
	for index in _count:
		var person: Dictionary = _rigs[index]
		groove(person,beat)
		var i: int = 4*person.index
		var actor: Transform3D = person.body.get_parent().transform
		_frames[i] = actor*person.body.transform
		_frames[i+1] = _frames[i]*person.head.transform
		_frames[i+2] = actor*person.feet[0].transform
		_frames[i+3] = actor*person.feet[1].transform
	for parts in _pieces: parts.pose(_frames)


static func groove(person: Dictionary, beat: float) -> void:
	var index: int = person.index
	# Some people move on the backbeat, some take a half-time step. Each
	# pair turns to check in with one another at the end of the phrase.
	var slow := index%3==1
	var phase := beat*PI*(.5 if slow else 1.)+sin(float(index)*9.41)*.389
	var bounce := .5+.5*cos(phase*2.)
	var swing := sin(phase+.13)*(1. if index%2 else -1.)
	var throw := smoothstep(-.36,.63,cos(beat*PI*.25+index*2.7))
	var turn := smoothstep(.36,1.,sin(beat*PI*.125+floorf(index*.5)*2.1))*(-1. if index%2 else 1.)
	var jump := .089*pow(1.-bounce,3.)*throw if index%4==0 else .0
	var body: Node3D = person.body
	var head: Node3D = person.head
	body.position = Vector3(swing*.062,.497-.046*bounce+jump,.016*cos(phase))
	body.rotation = Vector3(.1+.077*bounce,.237*swing+.402*turn,.092*swing)
	head.rotation = Vector3(.12*sin(2.*phase-.31),.167*cos(phase+.22)+.311*turn,-.165*swing)
	for i in 2:
		var s := -1. if i==0 else 1.
		var step := maxf(0.,-s*swing)
		var leg: Node3D = person.feet[i]
		leg.rotation = Vector3(-step*.499,0,-.076*swing)
		leg.position = Vector3(s*(.139+.055*step),.13+.052*step+jump,step*.065)
		var arm: Node3D = person.arms[i]
		var energy := throw if i==index%2 else .497-.43*swing*s
		if index%4==0: energy = throw
		elif slow: energy *= .48
		arm.rotation = Vector3(-.351-2.27*energy-.297*s*swing,.12*s,.378*s+.331*energy*s)
		arm.position = Vector3(.317*s,.171,0)+arm.basis*Vector3(0,-.151,0)


# The player faces the lens. One phrase takes eight beats on both records.
# Footfalls alternate at the bottom of the bounce. The courier mirrors
# the lead and the kite rigger echoes the shoulder roll half a beat later.
static func lead(person: Dictionary, beat: float, move: int) -> void:
	var index: int = person.index
	var cue := beat-(.5 if index==2 else 0.)
	var mirror := -1. if index==1 else 1.
	var t := cue*PI
	var lean := sin(t*.5)*mirror
	var shift := sin(t)*mirror
	var bob := .5-.5*cos(2.*t)
	var body: Node3D = person.body
	var head: Node3D = person.head
	var wide := body.scale.x
	var gliding := move==1
	var overhead := move==2
	var glide := .334 if index==0 else .258
	var travel := lean*(glide if gliding else .116)
	var step := shift*.098 if not gliding else .054*lean
	var lift := .109*pow(bob,2.) if overhead else 0.
	body.position = Vector3(travel+step,.548+lift-(.037 if gliding else .071)*bob,0.)
	body.rotation = Vector3(.109*bob,(-.63 if gliding else .249)*lean,-.16*shift)
	head.rotation = Vector3(-.129+.121*cos(2.*t-.36),.176*sin(t-.45),.072*shift)
	for i in 2:
		var s := -1. if i==0 else 1.
		var foot := maxf(0.,s*shift)
		var leg: Node3D = person.feet[i]
		leg.rotation = Vector3(-foot*(.239 if gliding else .604),s*.153,.116*shift)
		var slide := shift*.126 if gliding else .088*foot*s
		leg.position = Vector3(travel+s*.146*wide+slide,.154+lift+foot*(.024 if gliding else .081),foot*.097)
		var arm: Node3D = person.arms[i]
		var roll := .5+.5*cos(t*.5+s*1.41)
		if gliding:
			arm.rotation = Vector3(-.794+s*.434*lean,.437*s,.751*s+s*roll*.681)
		elif overhead:
			arm.rotation = Vector3(-2.436-.463*bob-.313*roll,.071*s,.455*s-.485*shift)
		else:
			arm.rotation = Vector3(-.831+s*.704*shift,.054*lean,.312*s+s*roll*.424)
		arm.position = Vector3(.316*s,.171,0)+arm.basis*Vector3(0,-.167,0)
