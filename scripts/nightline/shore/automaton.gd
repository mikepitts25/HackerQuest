extends "res://scripts/nightline/shore/show.gd"
## Seven wind-up stories. The model on the street and the one in the
## close-up are the same object. Three pauses let a reader set the pace.
const Paper := preload("res://scripts/nightline/shore/miniature.gd")
const VERMILION := "ef4b27"
const BROWN := "87392c"
const OCEAN := "105565"
const PEARL := "fff0cf"
const NAVY := "142042"
const PINK := "ff6999"
const LEMON := "ffda70"
const ICE := "6be9ff"
const PERIWINKLE := "9993f7"
const ACTS := {
	"plaza":["ffca43","56c0ff"], "market":["ffbc45","ff6158"], "underpass":["ff4839","ffbb34"],
	"corp_row":["c98bff","fff2db"], "darknet":["45ffbf","ffbe44"],
	"drowned_quarter":["ffc24e","ff9b53"], "corp_datacenter":["78ffb8","f89050"],
}
var zone: String
var primary: Node3D
var secondary: Node3D
var detail: Node3D
var spindle: Node3D
var chorus: Node3D
var ink: String
var cue := 0
var focused := false
var _step := .0
var _saved := Transform3D.IDENTITY
var _positions: Array[Vector3] = []


func build(k: Kit) -> void:
	ink = ACTS[zone][side]
	_base(k)
	primary = joint(stage,"Lead")
	secondary = joint(stage,"Partner")
	detail = joint(stage,"Finial")
	var a := Kit.new(primary)
	var b := Kit.new(secondary)
	var c := Kit.new(detail)
	assemble(k,a,b,c)
	for part: Kit in [a,b,c]:
		part.finish()
		Model.combine(part.host)
		_positions.append(part.host.position)
	Model.combine(stage)
	_saved = stage.transform


func assemble(_k: Kit, _a: Kit, _b: Kit, _c: Kit) -> void:
	pass


func perform(_angle: float, _wave: float, _bob: float, _turn: float) -> void:
	pass


func close_up(on: bool) -> void:
	focused = on
	cue = 0
	_step = .0
	if focused:
		# Keep a clear line of sight above the player, kiosks and bystanders.
		stage.transform = Transform3D(Basis.IDENTITY,Vector3(0,6.314,0))
	else:
		stage.transform = _saved
	play(2.31 if GameState.reduced_motion else Audio.record_beat())


func advance() -> void:
	cue = (cue+1)%3
	if GameState.reduced_motion: play(2.31)


func update(delta: float) -> void:
	_step = move_toward(_step,float(cue),delta*2.7)
	play(Audio.record_beat())


func pose(beat: float) -> void:
	if GameState.reduced_motion: _step = float(cue)
	var dial := smoothstep(.0,1.8,_step) if focused else .572
	# Theatre tracks all have an integral number of eight-beat measures.
	var theta := beat*TAU/8.
	primary.position = _positions[0]
	secondary.position = _positions[1]
	detail.position = _positions[2]
	var swing := sin(theta*2.)
	var bob := .5-.5*cos(theta*4.)
	spindle.rotation.y = -theta+_step*.654
	chorus.rotation.z = .063*sin(theta)+.317*dial
	perform(theta,swing,bob,dial)


func _base(k: Kit) -> void:
	# Baked face colours on the turned mahogany base, with gold pinstripes
	# and an inlaid star. All six lathe courses share one surface.
	var ribs := [Vector2(1.379,-.381),Vector2(1.465,-.314),Vector2(1.467,-.251),Vector2(1.411,-.219),
			Vector2(1.411,-.093),Vector2(1.517,-.043),Vector2(1.504,.011)]
	var bands := ["723533",BRASS,LEMON,BROWN,BRASS,ink]
	for i in 48:
		var a := TAU*i/48.
		var b := TAU*(i+1)/48.
		var u := Vector3(cos(a),0,sin(a))
		var v := Vector3(cos(b),0,sin(b))
		for j in 6:
			var p: Vector2 = ribs[j]
			var q: Vector2 = ribs[j+1]
			var color := Color(bands[j]).darkened(.39*(.5+.5*sin(a*3.+.16)))
			panel(u*p.x+Vector3.UP*p.y,u*q.x+Vector3.UP*q.y,v*q.x+Vector3.UP*q.y,v*p.x+Vector3.UP*p.y,color.to_html(false))
		triangle(Vector3.UP*.011,u*1.504+Vector3.UP*.011,v*1.504+Vector3.UP*.011,OCEAN if i%2 else "174358")
		if i%6==0:
			triangle(u*.85+Vector3.UP*.022,(u+v)*.681+Vector3.UP*.022,v*.85+Vector3.UP*.022,BRASS)
	finish(stage)
	spindle = joint(stage,"Mainspring")
	var crown := Kit.new(spindle)
	for i in 32:
		var angle := TAU*i/32.
		var p := Vector3(sin(angle)*1.431,-.157,cos(angle)*1.431)
		crown.box(p,Vector3(.108,.081,.039),ink if i%4==0 else GOLD,Vector3(0,angle,0),true)
	crown.finish()
	for s in [-1,1]:
		k.box(Vector3(s*1.174,.143,-.521),Vector3(.248,.282,.244),BRASS)
		k.pod(Vector3(s*1.174,.319,-.521),Vector3.ONE*.216,ink,Vector3.ZERO,true)
	rim(k,Vector3(0,.27,-.521),1.186,.042,BRASS,false,36,0.,PI)
	rim(k,Vector3(0,.27,-.561),1.258,.033,ink,true,36,0.,PI)
	chorus = joint(stage,"Constellation",Vector3(0,.329,-.568))
	var stars := Kit.new(chorus)
	for i in 17:
		var t := PI*i/16.
		var at := Vector3(cos(t),sin(t),0)*1.362
		stars.box(at,Vector3(.077,.077,.068),LEMON,Vector3(0,0,.785),true)
		if i%4==2:
			stars.box(at,Vector3(.043,.257,.038),ink,Vector3.ZERO,true)
			stars.box(at,Vector3(.163,.035,.038),ink,Vector3.ZERO,true)
	stars.finish()


static func bead(k: Kit, p: Vector3, r: float, color: String, on := false) -> void:
	k.pod(p,Vector3.ONE*r*2.,color,Vector3.ZERO,on)


static func plate(k: Kit, p: Vector3, r: float, color: String) -> void:
	k.pod(p,Vector3(2*r,2*r,.084),color,Vector3.ZERO,true)
	rim(k,p,r,.186*r,color,true,20)


static func mast(k: Kit, p: Vector3, r: float, color: String) -> void:
	k.box(p,Vector3(.044,2*r,.044),BRASS)
	k.box(p+Vector3(r*.314,r*.742,.012),Vector3(.615,.411,.059)*r,color,Vector3(0,0,-.077),true)
	bead(k,p+Vector3.UP*r,.054,GOLD,true)
