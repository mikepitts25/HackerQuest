extends Node3D
## A ticket printer projects a little piece of Train Nine's habitat. The
## transit lamp remembers its cargo even when the district is rebuilt.
const Line := preload("res://scripts/nightline/line.gd")
const M := preload("res://scripts/nightline/models.gd")
const Bell := preload("res://scripts/nightline/bell.gd")

var _station := 0
var _interaction: Area3D
var _signal := Bell.new()
var _ring: MeshInstance3D
var _light := OmniLight3D.new()
var _caption: Label3D
var _last_state := "?"


func install(district: Node3D, index: int) -> void:
	_station = index
	var at: Vector2 = Line.CHAPTERS[index].at
	name = "NightRelay"
	district.add_child(self)
	add_to_group("night_relay")
	position = Vector3(at.x, 0, at.y)
	rotation.y = PI / 4
	preload("res://scripts/nightline/scenery.gd").contact(self,2.71,2.2)
	_machine()
	_signal.install(self, Vector3(0,2.27,0),1.0)
	add_child(_light)
	_light.position.y = 1.74
	_light.light_energy = 2.75
	_light.omni_range = 5.3
	_light.omni_attenuation = 1.65
	_caption = district._sign("", at, 3.27, 47)
	_caption.font = UITheme.HEAD
	_caption.no_depth_test = true
	_caption.outline_size = 12
	_interaction = district._interact(self, "", Vector3(1.44, 1.75, 1.44), district.main.open_relay.bind(index))
	district._collider(at, Vector3(1.05, 1.25, 1.05))
	district._mark("night_line", at + Vector2(1.44, .22))
	district._mark("fast_travel", at + Vector2(1.44, .22))
	GameState.stats_changed.connect(refresh)
	refresh()


func _machine() -> void:
	var ink := "143046"
	M.block(self, Vector3(0,.1,0), Vector3(1.29,.19,1.06), ink, .084)
	M.block(self, Vector3(0,.57,0), Vector3(1.06,.87,.82), "be4f2e", .11)
	M.block(self, Vector3(0,.8,0), Vector3(1.1,.4,.85), "ffab35", .072)
	M.block(self, Vector3(0,1.01,0), Vector3(1.2,.14,.94), ink, .06)
	M.block(self, Vector3(-.175,.794,.424), Vector3(.523,.263,.077), ink, .03)
	M.block(self, Vector3(-.175,.794,.468), Vector3(.433,.192,.019), "84ebd1", .008, 0, .6)
	for i in 3:
		M.block(self, Vector3(.148 + .12*i,.72,.44), Vector3(.074,.069,.061), "fff3d4", .018)
	M.block(self, Vector3(0,.43,.42), Vector3(.69,.17,.13), ink, .03)
	var slip := M.block(self, Vector3(-.072,.35,.517), Vector3(.26,.205,.014), "fff3d4", .003)
	slip.rotation.x = -.35
	for i in 4:
		M.block(self, Vector3(.53,.342+.067*i,0), Vector3(.04,.033,.46), ink, .009)
	M.combine(self,"printer")
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .327
	torus.outer_radius = .39
	torus.rings = 32
	torus.ring_segments = 6
	_ring.mesh = torus
	_ring.position.y = 1.085
	add_child(_ring)


func refresh() -> void:
	var record: String = GameState.line_history.get(Line.ORDER[_station],"")
	if record == _last_state:
		return
	_last_state = record
	var color := "ffb742" if record == "$" else ("74dbff" if record == "V" else "16dabf")
	var channel := "RELAY" if record == "" else ("VOICE" if record == "V" else "FARE")
	_caption.text = "%02d   /   %s" % [_station+1,channel]
	_caption.modulate = Color(color)
	_interaction.prompt_text = "Answer relay" if record == "" else "Station office"
	_light.light_color = Color(color)
	_signal.tint(color)
	_ring.material_override = M.finish(color, 2.2)
