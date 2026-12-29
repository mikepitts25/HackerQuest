extends Node3D
## Neon cabs follow the ring road. Play a close pass once per approach,
## with a second mixer cooldown across all cars, so a convoy stays quiet.
const Kit := preload("res://scripts/nightline/scenery.gd")
const GLASS := "142c45"
const TRIM := "243040"
var _player: Node3D
var _close := false
var path: PackedVector2Array
var speed := 3.0

var _seg := 1   # index of the waypoint we're driving toward
var _len := 0
var _taxi := false


# Lay out the car and drop it onto the first waypoint, heading to the second.
func setup(p_path: PackedVector2Array, p_speed: float, color: Color, taxi := false) -> void:
	_player = get_tree().get_first_node_in_group("player")
	_taxi = taxi
	path = p_path
	speed = p_speed
	_len = path.size()
	_build_body(color)
	if _len > 0:
		position = Vector3(path[0].x, 0, path[0].y)
	_seg = 1 % maxi(_len, 1)


# Pre-drive the car `dist` meters along the loop so a lane's cars start spread
# out instead of stacked on the first waypoint.
func skip_ahead(dist: float) -> void:
	var remaining := dist
	var guard := 0
	while remaining > 0.0 and _len >= 2 and guard < _len * 4:
		guard += 1
		var target := Vector3(path[_seg].x, position.y, path[_seg].y)
		var to := target - position
		to.y = 0.0
		var d := to.length()
		if d <= remaining:
			position = target
			remaining -= d
			_seg = (_seg + 1) % _len
		else:
			position += to.normalized() * remaining
			rotation.y = atan2(to.x, to.z)
			remaining = 0.0


func _process(delta: float) -> void:
	if _len < 2 or GameState.reduced_motion: return
	if is_instance_valid(_player):
		var distance := global_position.distance_squared_to(_player.global_position)
		if not _close and distance < 41.:
			_close = true
			Audio.passing_vehicle()
		elif distance > 90.:
			_close = false
	var target := Vector3(path[_seg].x, position.y, path[_seg].y)
	var to := target - position
	to.y = 0.0
	var step := speed * delta
	if to.length() <= step:
		position = target
		_seg = (_seg + 1) % _len
	else:
		position += to.normalized() * step
		rotation.y = atan2(to.x, to.z)


func _build_body(color: Color) -> void:
	var k := Kit.new(self)
	var metal := "ea7c22" if _taxi else color.to_html(false)
	k.box(Vector3(0,.35,0),Vector3(1.032,.267,2.184),TRIM)
	k.box(Vector3(0,.536,0),Vector3(1.107,.197,2.126),metal)
	k.box(Vector3(0,.607,.799),Vector3(1.061,.144,.579),metal,Vector3(.158,0,0))
	k.box(Vector3(0,.676,-.127),Vector3(.934,.438,1.293),GLASS)
	k.box(Vector3(0,.777,.507),Vector3(.934,.409,.293),GLASS,Vector3(-.643,0,0))
	k.box(Vector3(0,.911,-.152),Vector3(.98,.073,1.034),metal)
	k.box(Vector3(0,.635,-.941),Vector3(1.099,.054,.233),TRIM)
	if _taxi:
		k.box(Vector3(0,1.026,-.074),Vector3(.418,.171,.189),"ffdf82",Vector3.ZERO,true)
	for side in [-1,1]:
		var x: float = .532*side
		for z in [-.697,.677]:
			var p := Vector3(x,.253,z)
			k.pod(p,Vector3(.224,.493,.493),"111a29")
			k.pod(p+Vector3(.094*side,0,0),Vector3(.067,.321,.321),TRIM)
			k.pod(p+Vector3(.126*side,0,0),Vector3(.034,.151,.151),"6ddcff",Vector3.ZERO,true)
		k.box(Vector3(x,.42,0),Vector3(.053,.039,.778),"69e6ef",Vector3.ZERO,true)
		k.box(Vector3(x*.894,.747,.052),Vector3(.044,.336,.063),metal)
		k.box(Vector3(x*.652,.526,1.078),Vector3(.327,.077,.054),"ffecb8",Vector3.ZERO,true)
		k.box(Vector3(x*.652,.511,-1.082),Vector3(.32,.083,.05),"ff413b",Vector3.ZERO,true)
		k.box(Vector3(x*.56,.819,.507),Vector3(.093,.046,.362),"4677a4",Vector3(.777,0,0))
	k.finish()
	Kit.contact(self,1.816,2.947)
