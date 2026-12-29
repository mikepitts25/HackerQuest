extends Node3D
## A ticket validator converted into a jukebox. The next selection
## is on the action button. The current record stays on the cabinet marquee.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const STEEL := "253443"
const TEAL := "48f4d8"
const PEACH := "ff8065"
const PAPER := "ffda94"
const INK := "11152a"

var _title: Label3D
var _disc: Node3D
var _action: Area3D
var _bars: MultiMesh
var _next := ""


func build(district: Node3D, at: Vector2) -> void:
	name = "Jukebox"
	set_meta("waypoint","jukebox")
	district.add_child(self)
	position = Vector3(at.x,0,at.y)
	var shell := Node3D.new()
	shell.name = "Cabinet"
	add_child(shell)
	var k := Kit.new(shell)
	var size := Vector3(1.38,1.92,.8)
	district._collider(at,size)
	_action = district._interact(self,"Jukebox",size,_play_next)
	_action.set_meta("approach",Vector3(-.407,0,1.074))
	_action.tap_surfaces(shell,[AABB(Vector3(-.694,0,-.52),Vector3(1.388,2.23,1.04))])
	Sightlines.mark_box(shell,Vector3(1.38,2.1,1.04))
	Kit.contact(self,2.1,1.6)
	k.box(Vector3(0,.82,0),Vector3(1.3,1.59,.78),"a13737")
	k.box(Vector3(0,.94,.376),Vector3(1.245,1.392,.117),INK)
	k.box(Vector3(0,.17,.036),Vector3(1.354,.203,.925),STEEL)
	k.box(Vector3(0,1.29,.437),Vector3(1.49,.117,.31),PEACH)
	k.box(Vector3(0,.994,.494),Vector3(1.084,.242,.079),STEEL)
	_title = k.banner("",Vector3(0,.993,.547),.158,PAPER)
	for side in [-1,1]:
		var x: float = side*.629
		k.box(Vector3(x,.942,.424),Vector3(.095,1.465,.076),TEAL,Vector3.ZERO,true)
		k.box(Vector3(x*.74,.539,.45),Vector3(.267,.459,.093),STEEL)
		for y in [.447,.641]:
			for i in 3:
				var radius := .227-.077*i
				k.pod(Vector3(x*.74,y,.502+i*.023),Vector3(radius,radius,.045),
					[PEACH,INK,PAPER][i],Vector3.ZERO,i!=1)
		for i in 8:
			var a := i*PI/16.
			var b := a+PI/16.
			var center := Vector3(0,1.663,.423)
			k.line(center+Vector3(x*cos(a),.499*sin(a),0),center+Vector3(x*cos(b),.499*sin(b),0),.087,TEAL,true)
	k.pod(Vector3(0,1.539,.014),Vector3(1.32,1.21,.765),"ad3039")
	k.pod(Vector3(0,1.624,.361),Vector3(1.18,.935,.081),INK)
	k.line(Vector3(.418,1.378,.568),Vector3(.159,1.553,.576),.037,PAPER)
	k.box(Vector3(.156,1.553,.584),Vector3(.122,.063,.071),PEACH)
	_disc = Node3D.new()
	shell.add_child(_disc)
	_disc.position = Vector3(0,1.67,.462)
	var vinyl := Kit.new(_disc)
	for i in 5:
		var diameter: float = [.776,.722,.602,.563,.309][i]
		vinyl.pod(Vector3(0,0,.011*i),Vector3(diameter,diameter,.026),[PEACH,"262137","424753",INK,PEACH][i])
	vinyl.box(Vector3(.067,.041,.067),Vector3(.128,.033,.019),PAPER,Vector3.ZERO,true)
	vinyl.finish()
	var meter := Node3D.new()
	meter.position = Vector3(-.246,.332,.486)
	shell.add_child(meter)
	var bars := Kit.new(meter)
	for i in 8:
		bars.box(Vector3(.07*i,.172,0),Vector3(.042,.344,.037),TEAL if i<5 else PEACH,Vector3.ZERO,true)
	bars.finish()
	_bars = meter.get_child(0).multimesh
	k.lamp(Vector3(0,1.33,.931),PEACH,2.9,1.82)
	k.finish()


func display(track: String) -> void:
	var records := Audio.SCORES.keys()
	_next = records[(records.find(track)+1)%records.size()]
	_title.text = track.to_upper().replace("_"," ")
	_action.prompt_text = "Play "+_next.capitalize()


func _play_next() -> void:
	Audio.sfx("switch",0.)
	Audio.music(_next,true)
	display(_next)


func _process(delta: float) -> void:
	if GameState.reduced_motion: return
	var beat := Audio.record_beat()
	_disc.rotation.z -= delta*3.49
	for i in _bars.instance_count:
		var wave := sin(beat*PI*(1.+i*.25)+i*.83)
		var h := .122+.268*absf(wave)
		_bars.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(.042,h,.037)),Vector3(.07*i,h*.5,0)))
