extends Node3D
## Only the public counter is a navigation target. The back of the exhibit
## cuts away for the runner. Its collision and tap area never cover an exit.
const Street := preload("res://scripts/nightline/tide/street.gd")
const Sight := preload("res://scripts/nightline/sightlines.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Rounds := preload("res://scripts/nightline/shore/rounds.gd")
const Book := Mail.Book
const Perch := preload("res://scripts/nightline/shore/perch.gd")
const Show := preload("res://scripts/nightline/shore/show.gd")
const Stall := preload("res://scripts/nightline/shore/stalls.gd")
const Guest := preload("res://scripts/nightline/shore/guest.gd")
const Parcel := preload("res://scripts/nightline/shore/parcel.gd")
const PLACES := {
	"plaza":preload("res://scripts/nightline/shore/clock_loop.gd"),
	"market":preload("res://scripts/nightline/shore/sun_theatre.gd"),
	"underpass":preload("res://scripts/nightline/shore/listening_glass.gd"),
	"corp_row":preload("res://scripts/nightline/shore/paper_flock.gd"),
	"darknet":preload("res://scripts/nightline/shore/night_booth.gd"),
	"drowned_quarter":preload("res://scripts/nightline/shore/regatta.gd"),
	"home":preload("res://scripts/nightline/shore/night_post.gd"),
	"corp_datacenter":preload("res://scripts/nightline/shore/memory_garden.gd"),
}
const STANDS := {
	"plaza":Vector2(28.32,31.76), "market":Vector2(49.03,14.37), "underpass":Vector2(30.42,13.2),
	"corp_row":Vector2(20.37,15.46), "darknet":Vector2(21.948,18.922), "drowned_quarter":Vector2(13.917,24.84),
	"home":Vector2(10.462,7.127), "corp_datacenter":Vector2(23.175,22.406),
}
const CALLS := {
	"plaza":Vector2(8.121,29.957), "market":Vector2(35.247,25.79), "underpass":Vector2(41.47,22.586),
	"corp_row":Vector2(20.547,31.364), "darknet":Vector2(11.781,28.167), "drowned_quarter":Vector2(13.877,18.022),
	"corp_datacenter":Vector2(9.987,25.373), "low_tide":Vector2(14.722,6.293), "kite_pier":Vector2(10.663,10.994),
}
var perch: Perch
var landmark: Show
var visitor: Guest
var display: Parcel.Model
var _card := -1
var _day := -1
var yard: Stall
var frame: Node3D
var counter: Area3D
var tap: Area3D
var _face: Node3D
var _model: Node3D
var _spill: ShaderMaterial
var _zone := ""
var _windows := -1
var _prints := 0
var _still := false
var _operator: Node3D
var _near_landmark := true
var _near_guest := true
var _pause := .0
var _approach := Vector3.ZERO


static func install(district: Node3D, zone: String) -> void:
	if not zone in Book.ZONES: return
	var life := new()
	life.name = "ReturnMail"
	district.add_child(life)
	life._zone = zone
	life._operator = district.main.player
	if STANDS.has(zone): life._shop(district,zone)
	if CALLS.has(zone): life._call(district,zone)
	GameState.stats_changed.connect(life._refresh)
	life._refresh()


func _entry(district: Node3D, stand: Node3D, who: String, title: String, note: String, size: Vector3) -> Area3D:
	var key := "post_"+who
	stand.set_meta("waypoint",key)
	stand.set_meta("mail_entry",{"face":who,"tag":who.capitalize(),"title":title,"note":note})
	var words := "Check night post" if who=="stamp" else "Talk to "+who.capitalize()
	var target: Area3D = district._interact(stand,words,size,district.main.open_mail.bind(key))
	target.set_meta("approach",stand.global_basis*Vector3(.868,0,size.z*.5+.225))
	return target


func _shop(district: Node3D, zone: String) -> void:
	var home := zone=="home"
	var water := zone=="drowned_quarter"
	var who := Book.host(zone)
	frame = Street.anchor(self,"Exhibit",STANDS[zone],PI*.187 if home else PI*.25)
	var people := Street.anchor(self,who,Vector2.ZERO,frame.rotation.y)
	people.position = frame.position+frame.basis*Vector3(0,0,1.514 if not home else .17)
	if water: people.position = Vector3(17.959,0,25.234)
	if not home: Street.resident(people,who,Vector3(-.292,0,0),.284)
	_face = Show.joint(frame,"Cutaway")
	var width := 1.164 if home else 4.93
	var h := 2.67 if home else 4.842
	var bounds := Vector3(width+.452,h,.923 if home else 1.961)
	Sight.mark_box(_face,Vector3(2.789,3.862,1.083) if home else bounds)
	if not water: Street.solid(frame,Vector3(width,1.421,.752 if home else 1.518))
	var size := Vector3(1.098,1.554,1.022)
	counter = _entry(district,people,who,Book.venue(zone),"Return Mail   /   "+Book.title(zone),size)
	if home: counter.set_meta("approach",Vector3(1.03,0,.122))
	var pick := [AABB(Vector3(-bounds.x*.5,0,-bounds.z*.5),bounds)]
	if not home: pick.append(AABB(frame.to_local(people.global_position)-Vector3(.751,0,.395),Vector3(1.221,1.991,.777)))
	counter.tap_surfaces(frame,pick)
	_approach = people.global_position
	if not home:
		var spill := MeshInstance3D.new()
		_spill = ShaderMaterial.new()
		_spill.shader = preload("res://assets/nightline/shore/spill.gdshader")
		_spill.set_shader_parameter("ink",Book.ink(zone))
		var tile := PlaneMesh.new()
		tile.size = Vector2(6.34,4.14)
		tile.material = _spill
		spill.mesh = tile
		spill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		frame.add_child(spill)
		spill.position = Vector3(0,.067,1.484)


func _call(district: Node3D, zone: String) -> void:
	var who := Book.guest(zone)
	var stand := Street.anchor(self,who,CALLS[zone])
	if who!="hex": Street.resident(stand,who,Vector3(-.214,0,.063),.226)
	yard = Stall.new()
	yard.set_up(stand,who)
	visitor = Guest.new()
	visitor.set_up(stand,who)
	tap = _entry(district,stand,who,Book.JOBS[who],"A new encounter every night.",Vector3(1.307,1.511,.953))
	tap.set_meta("approach",stand.global_basis*Vector3(-.86 if who=="clove" else -1.05,0,.79))
	tap.tap_surfaces(stand,[AABB(Vector3(-.683,0,-.441),Vector3(1.943,2.104,1.071)),
		AABB(Vector3(-1.317,0,-1.34),Vector3(3.043,2.785,.716))])


func _refresh() -> void:
	if not is_inside_tree(): return
	if visitor: visitor.answered(Rounds.picked(GameState,_zone)!=-1)
	if frame:
		var ending := Mail.ending(GameState.shore,_zone)
		var total := Mail.posted(GameState.shore) if _zone=="home" else 0
		var photos: int = GameState.shore.get("photos",{}).size() if _zone=="home" else 0
		if landmark==null or landmark.side!=ending or _windows!=total or _prints!=photos:
			if _model:
				_model.hide()
				_model.queue_free()
			_windows = total
			_prints = photos
			_model = Show.joint(_face,"Landmark")
			if _zone in ["corp_datacenter","underpass"]: _model.scale.y = .896
			landmark = PLACES[_zone].new()
			landmark.mount(_model,ending)
			if _prints: preload("res://scripts/nightline/shore/clothesline.gd").hang(_model)
	_window()
	if not perch and Perch.PS.ready(GameState,_zone):
		perch = Perch.new()
		perch.install(get_parent(),_zone)
	elif perch: perch.refresh()
	_still = GameState.reduced_motion
	set_process(not _still)
	_near_landmark = true
	_near_guest = true
	_pose(2.31 if _still else Audio.record_beat())


func _window() -> void:
	# The map never draws a fresh card on its own. Show the prop from the
	# same deck as the encounter, even after an answer or a save reload.
	if _day!=GameState.day:
		_card = Rounds.card(_zone,GameState.day,GameState.street_seed)
		_day = GameState.day
	var reply := Rounds.picked(GameState,_zone)
	if display and display.side==reply and display.stage.get_meta("card")==_card: return
	if display:
		display.stage.hide()
		display.stage.queue_free()
	var home := _zone=="home"
	var stand := Show.joint(_face if home else yard.stage,"Tonight")
	stand.set_meta("card",_card)
	stand.position = Vector3(-.84,1.81,.121) if home else yard.window
	stand.scale = Vector3.ONE*(.431 if home else .598)
	display = Parcel.make(stand,_zone,_card,reply)


func _process(delta: float) -> void:
	if GameState.is_ui_locked() and get_viewport().disable_3d: return
	_pause -= delta
	if _pause<0.:
		_pause = .16
		var p := _operator.global_position
		_near_landmark = counter and p.distance_squared_to(_approach)<219.
		_near_guest = tap and p.distance_squared_to(tap.global_position)<183.
	if _near_landmark or _near_guest: _pose(Audio.record_beat())


func _pose(beat: float) -> void:
	if display and (_near_guest or (_zone=="home" and _near_landmark)):
		display.play(beat)
	if landmark and _near_landmark:
		landmark.play(beat)
		if _spill: _spill.set_shader_parameter("phase",beat)
	if visitor and _near_guest:
		visitor.play(beat)
		yard.pose(beat)
