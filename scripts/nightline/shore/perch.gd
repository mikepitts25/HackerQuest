extends Node3D
## A found bell used to leave an empty patch of pavement. A posted reply
## turns the same spot into a wind-up theatre. No new collision or save flag.
const PS := preload("res://scripts/nightline/shore/postscript.gd")
const Automaton := preload("res://scripts/nightline/shore/automaton.gd")
const West := preload("res://scripts/nightline/shore/marionettes.gd")
const East := preload("res://scripts/nightline/shore/clockwork.gd")
const Show := preload("res://scripts/nightline/shore/music_box.gd")
var toy: Automaton
var port: Area3D
var _city: Node3D
var _now := .0
var _near := true


func install(district: Node3D, here: String) -> void:
	name = "PaperStage"
	_city = district.main
	district.add_child(self)
	rotation.y = PI*.25
	var core := here=="corp_datacenter"
	if core:
		port = district.get_node("LendingLibrary").port
		position = port.global_position+Vector3.UP*3.939
	else:
		var spot: Vector2 = _city.trail.SPOTS[PS.Book.STOPS.find(here)].p
		position = Vector3(spot.x,0,spot.y)
		set_meta("waypoint","postscript")
		port = district._interact(self,"Watch "+str(PS.TITLES[here]),Vector3(1.126,1.572,1.053),perform)
		port.set_meta("approach",global_basis*Vector3(.34,0,.975))
		port.tap_surfaces(self,[AABB(Vector3(-.669,0,-.624),Vector3(1.338,1.932,1.248))])
		var k := Automaton.Kit.new(self)
		Automaton.Kit.contact(self,1.91,1.372)
		k.box(Vector3(0,.353,0),Vector3(.949,.667,.681),"982930")
		k.box(Vector3(0,.476,.353),Vector3(.674,.108,.043),Automaton.INK)
		k.box(Vector3(0,.674,0),Vector3(1.147,.136,.864),"db5531")
		k.box(Vector3(0,.751,0),Vector3(1.088,.041,.812),Automaton.GOLD,Vector3.ZERO,true)
		k.box(Vector3(0,.243,.344),Vector3(.407,.157,.034),Automaton.BRASS)
		k.box(Vector3(0,.244,.367),Vector3(.282,.031,.023),Automaton.MILK,Vector3.ZERO,true)
		k.finish()
	var podium := Automaton.joint(self,"MusicBox")
	podium.position.y = .247 if core else .931
	podium.scale = Vector3.ONE*(.64 if core else .415)
	toy = West.new() if here in ["plaza","market","underpass"] else East.new()
	toy.zone = here
	toy.mount(podium,PS.Mail.ending(GameState.shore,here))
	refresh()


func refresh() -> void:
	if not toy.focused: toy.play(2.31 if GameState.reduced_motion else Audio.record_beat())
	set_process(not GameState.reduced_motion)


func _process(delta: float) -> void:
	if toy.focused or (GameState.is_ui_locked() and get_viewport().disable_3d): return
	_now -= delta
	if _now<0.:
		_now = .183
		_near = _city.player.global_position.distance_squared_to(global_position)<210.
	if _near: toy.update(delta)


func perform() -> void:
	if GameState.is_ui_locked() or _city.player.crossing or not _city.player.in_reach(port): return
	if not PS.ready(GameState,toy.zone) or not PS.Mail.local(GameState,toy.zone,_city.current_district_id): return
	if GameState.trace_active:
		GameState.notify("Lose the patrol first.",GameState.COL_WARN)
		return
	var scene := Show.new()
	_city.get_node("UILayer").add_child(scene)
	scene.open(_city,toy)
