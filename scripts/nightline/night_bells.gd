extends Control
## Optional exploration. The cat's trace reveals a bearing, never a path
## across walls. Listening is free and does not advance the story or the day.
const Line := preload("res://scripts/nightline/line.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Cat := preload("res://scripts/nightline/null_cat.gd")
const Book := preload("res://scripts/nightline/bell_book.gd")
const SPOTS := [
	{"p":Vector2(37.4,24.3),"hint":"Beside the founders’ statue","name":"Third step",
	"kept":"Mara’s bell has a dent in it. The lost property clerk knows why. She used it to break the glass so the cat could get out.",
	"sold":"There’s a dent in Mara’s bell and a tuft of black fur in its handle. Nobody at the counter remembers who got out first."},
	{"p":Vector2(36.8,9.1),"hint":"Where Kage serves ramen","name":"A little sun",
	"kept":"Jun’s boy puts a bowl of broth outside every night. This time he draws a sun in the steam. Null rubs her cheek against his hand.",
	"sold":"Somebody leaves a bowl of broth outside Kage every night. There’s a little circle in the grease, just wide enough for a paw."},
	{"p":Vector2(29.6,28.3),"hint":"At the memorial for the lost","name":"Other side",
	"kept":"Inez left a ticket under the bell. The same seat, carriage and minute as yours. On the back she wrote, “Only one of us has to make it.”",
	"sold":"They’ve engraved the cat’s name by mistake. Null sits on the stone and washes herself. On the far side of the glass, a second cat does the same."},
	{"p":Vector2(46.1,17.4),"hint":"At the Axiom entrance","name":"A case for Sol",
	"kept":"Someone’s left a wire frame and two very thick lenses. You set the glasses on the ledge. A man in the reflection starts reading again.",
	"sold":"A pair of glasses sits beneath an office clock. A sticky note asks whoever picks them up to give them to Dad. It’s unsigned."},
	{"p":Vector2(45.1,31.0),"hint":"Near the operator’s desk","name":"Off duty",
	"kept":"Ren’s night log ends at 02:13. Every entry after that is a tiny ink paw. Null has been covering his shift for twelve years.",
	"sold":"The time clock punches a card on its own. Twelve years of perfect attendance, signed with a tiny ink paw."},
	{"p":Vector2(20.3,25.9),"hint":"On the south bridge","name":"Window seat",
	"kept":"Lio’s initials are scratched inside the brass. When Pix holds it to her ear, she grins. “She taught that cat to ring for breakfast.”",
	"sold":"You find Lio’s initials under the brass. Pix turns it over in her hand for a long time. “I wish I remembered what she sounded like.”"},
]
const BEARINGS := ["Right","Down right","Down","Down left","Left","Up left","Up","Up right"]
var _main: Node
var _block: Node3D
var _zone := ""
var _stand: Node3D
var _area: Area3D
var _cat: Node3D
var _tone := 0.0
var _rest := 0.0
var _tracking := false
var _position := Vector2.ZERO


func install(main: Node) -> void:
	_main = main
	name = "BellTrail"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main.get_node("UILayer").add_child(self)
	_main.get_node("UILayer").move_child(self,1)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GameState.stats_changed.connect(refresh)
	set_process(false)


func enter(block: Node3D, zone: String) -> void:
	cancel()
	_block = block
	_zone = zone
	_stand = null
	_cat = null
	_area = null
	refresh()


func refresh() -> void:
	if not is_instance_valid(_block):
		return
	var i := Line.ORDER.find(_zone)
	if i < 0 or not GameState.line_history.has(_zone) or GameState.night_bells.has(_zone):
		if is_instance_valid(_stand):
			_stand.hide()
			_stand.queue_free()
			_stand = null
			_area = null
			_cat = null
		return
	if not is_instance_valid(_stand):
		_position = SPOTS[i].p
		_stand = Node3D.new()
		_stand.name = "BellPerch"
		_stand.position = Vector3(_position.x,0,_position.y)
		_stand.rotation.y = PI/4
		_stand.set_meta("waypoint","bell")
		_block.add_child(_stand)
		_stand.add_to_group("bell_perch")
		Kit.contact(_stand,1.9,1.38)
		var k := Kit.new(_stand)
		# A red station mailbox. Six individual brass bells have been tied to them.
		k.box(Vector3(0,.296,0),Vector3(.899,.502,.551),"933928")
		k.box(Vector3(0,.448,.285),Vector3(.581,.095,.043),"11212e")
		k.box(Vector3(0,.593,0),Vector3(1,.129,.71),"d15b39")
		k.box(Vector3(0,.666,0),Vector3(.886,.034,.607),"ffbc58")
		k.line(Vector3(.406,.624,-.22),Vector3(.406,1.254,-.22),.042,"68423a")
		k.line(Vector3(.406,1.228,-.22),Vector3(.406,1.228,.197),.045,"e2a958")
		k.line(Vector3(.406,1.227,.137),Vector3(.406,.981,.137),.024,"ffc055")
		k.pod(Vector3(.406,.951,.137),Vector3(.214,.245,.21),"ffb22b",Vector3.ZERO,true)
		k.pod(Vector3(.406,.858,.137),Vector3(.296,.07,.29),"ffe17b",Vector3.ZERO,true)
		k.pod(Vector3(.406,.792,.137),Vector3(.068,.086,.073),"fda947",Vector3.ZERO,true)
		k.banner("0%d    /    MAIL" % [i+1],Vector3(0,.255,.294),.165,"ffe4aa")
		k.finish()
		_cat = Cat.new()
		_cat.build(_stand,true)
		_cat.position = Vector3(-.122,.67,.015)
		_cat.scale = Vector3.ONE*1.22
		_area = _block._interact(_stand,"Pick up bell",Vector3(1.02,1.32,.94),_take.bind(_zone))
	_cat.visible = GameState.active_pet != "cat"


func _take(zone: String) -> void:
	if GameState.is_ui_locked() or zone != _zone:
		return
	if GameState.trace_active:
		GameState.notify("Clear the trace first.",GameState.COL_WARN)
		return
	if not GameState.recover_bell(zone):
		return
	cancel()
	Audio.sfx("collar",0.)
	book(zone,true)


func book(zone := "", fresh := false) -> void:
	if GameState.is_ui_locked() or GameState.trace_active or GameState.line_history.is_empty():
		return
	_main.player.route.stop()
	var page := Book.new()
	_main.get_node("UILayer").add_child(page)
	page.selected.connect(_track)
	page.open(SPOTS,_zone,zone,fresh,_tracking)


func _track(zone: String) -> void:
	cancel()
	if zone == "" or not GameState.line_history.has(zone) or GameState.night_bells.has(zone):
		return
	if zone != _zone:
		_main.go_to(zone,"fast_travel")
	if _zone == zone and is_instance_valid(_area):
		_tracking = true
		GameState.quest_changed.emit()
		listen()


func cancel() -> void:
	var changed := _tracking
	_tracking = false
	_tone = 0.
	_rest = 0.
	set_process(false)
	queue_redraw()
	if changed:
		GameState.quest_changed.emit()


func tracking() -> bool:
	return _tracking and is_instance_valid(_area) and not GameState.trace_active


func reached() -> bool:
	return tracking() and _main.player._current == _area


func clue() -> String:
	return SPOTS[Line.ORDER.find(_zone)].hint if _zone in Line.ORDER else ""


func listen() -> void:
	if not tracking() or GameState.is_ui_locked():
		return
	if reached():
		_area.interact()
		return
	if _rest > 0.:
		return
	_rest = .72
	_tone = 7.
	Audio.sfx("collar",0.)
	set_process(true)
	queue_redraw()


func _process(dt: float) -> void:
	_rest = maxf(0.,_rest-dt)
	if not tracking() or GameState.is_ui_locked():
		queue_redraw()
		return
	_tone = maxf(0.,_tone-dt)
	queue_redraw()
	if _tone <= 0.:
		set_process(false)


func _draw() -> void:
	if _tone <= 0. or not tracking() or GameState.is_ui_locked() or reached():
		return
	var camera: Camera3D = _main.player.get_node("Camera3D")
	var runner: Vector3 = _main.player.global_position
	var center := camera.unproject_position(runner+Vector3.UP*.66)
	var v := camera.unproject_position(_stand.global_position+Vector3.UP*.66)-center
	var d := v.normalized()
	if d.is_zero_approx(): d = Vector2.UP
	var cross := d.orthogonal()
	var phase := .5 if GameState.reduced_motion else fmod(7.-_tone,1.58)/1.58
	var goal := center+d*minf(141.+phase*21.,maxf(83.,v.length()*.69))
	var fade := Color(UITheme.GOLD,minf(_tone*2.,1.))
	if not GameState.reduced_motion:
		draw_arc(center,62.+167.*phase,0,TAU,64,Color(fade,.41*(1.-phase)),3.,true)
	draw_circle(goal,34.,UITheme.INK,true,-1.,true)
	draw_arc(goal,32.,0,TAU,48,fade,3.,true)
	draw_colored_polygon(PackedVector2Array([goal+20.*d,goal-13.*d+15.*cross,goal-d*6.,goal-13.*d-15.*cross]),fade)
	var metres := ceili(runner.distance_to(_stand.global_position))
	var label := "%s   /   %d m" % [BEARINGS[posmod(roundi(v.angle()*4./PI),8)],metres]
	var anchor := center+Vector2(0,218)
	draw_rect(Rect2(anchor-Vector2(118,26),Vector2(236,52)),UITheme.INK)
	draw_string(UITheme.STRONG,anchor+Vector2(-118,8),label,HORIZONTAL_ALIGNMENT_CENTER,236,25,fade)
