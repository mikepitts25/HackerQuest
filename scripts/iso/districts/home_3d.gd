extends "res://scripts/iso/district_3d.gd"
## Platform 4B. Reopening another bay never moves the bed, stairs or workbench.
## The boundary is invisible on the track side so the cutaway stays playable.
const BAYS := [Vector2(11.8,9.2),Vector2(14.2,9.4),Vector2(17.2,10.4),Vector2(20.8,11.5)]
const BED := Vector2(2.38,2.67)
const DESK := Vector2(7.08,1.96)
const BENCH := Vector2(3.41,7.42)
const LOCKER := Vector2(8.13,6.93)
const STAIRS := Vector2(1.34,5.83)
const DRINKS := Vector2(1.463,7.89)
const Jukebox := preload("res://scripts/nightline/jukebox.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Corners := preload("res://scripts/nightline/street_corners.gd")
var deck: Jukebox
var restored := 0
const FURNITURE_VISUALS := {
	"espresso":Vector2(4.59,1.68), "vpn_rack":Vector2(8.65,1.68),
	"server_closet":Vector2(9.38,1.68), "potted_palm":Vector2(4.947,7.49),
	"band_posters":Vector2(1.05,9.427), "shag_rug":Vector2(5.71,4.42),
	"neon_sign":Vector2(7.13,1.1), "jelly_tank":Vector2(1.45,3.8),
	"arcade_cab":Vector2(10.47,3.07),
}


func _build() -> void:
	ambient_life_enabled = false
	restored = GameState.platform_stage()
	area_size = BAYS[restored]
	var w := area_size.x
	var d := area_size.y
	for x: float in [.87,w+.13]:
		_collider(Vector2(x,d*.5),Vector3(.26,2.0,d+1.))
	for z: float in [.87,d+.13]:
		_collider(Vector2(w*.5,z),Vector3(w+1.,2.,.26))
	var bed := _fixture("bed",BED,"Sleep",Vector3(1.08,.65,2.04),main.do_sleep)
	var desk := _fixture("desk",DESK,"Use desk",Vector3(1.67,1.1,.78),main.use_desk)
	var bench := _fixture("repairs",BENCH,"Restore Platform 4B",Vector3(1.35,1.1,.72),main.open_apartments)
	var locker := _fixture("furnish",LOCKER,"Furnish Platform 4B",Vector3(1.13,1.1,.68),main.open_furnish)
	_drinks_machine()
	var pieces := {}
	if restored==0:
		_collider(Vector2(4.137,2.739),Vector3(.543,.373,.543))
	for key in GameState.owned_furniture:
		if not FURNITURE_VISUALS.has(key): continue
		var point: Vector2 = FURNITURE_VISUALS[key]
		if key == "arcade_cab":
			pieces[key] = _fixture("home_arcade",point,"Play arcade",Vector3(.81,1.62,.83),_play)
		else:
			pieces[key] = _stand(key,point)
			if key not in ["neon_sign","band_posters","shag_rug"]:
				_collider(point,Vector3(.55,1.,.85 if key=="jelly_tank" else .54))
	if restored >= 1:
		_collider(Vector2(12.14,2.38),Vector3(2.44,1.,1.16))
		deck = Jukebox.new()
		deck.build(self,Vector2(11.66,4.78))
	if restored >= 2:
		_collider(Vector2(5.58,1.81),Vector3(.8,2.1,.76))
		_collider(Vector2(15.43,2.24),Vector3(2.44,1.65,1.47))
		_collider(Vector2(13.71,6.96),Vector3(3.21,.89,1.08))
	if restored == 3:
		for z: float in [2.4,6.5]:
			_collider(Vector2(18.86,z),Vector3(2.64,.74,1.46))
	preload("res://scripts/nightline/hideout.gd").new().stage(self,bed,desk,bench,locker,pieces)
	_exit("Plaza",STAIRS,"plaza","from_home",90.)
	_mark("start",Vector2(4.81,4.84))
	_mark("fast_travel",Vector2(4.81,4.84))
	_mark("from_plaza",Vector2(3.34,5.58))


func _drinks_machine() -> void:
	# The machine that picked up the first stop request still stands by
	# the stairs. It only has enough power to run after the second repair.
	var live := restored >= 2
	var frame := _stand("drinks",DRINKS)
	frame.set_meta("waypoint","drinks")
	frame.rotation.y = PI*.5
	var machine := Kit.new(frame)
	Corners.paint_machine(machine,Vector3.ZERO,0,live)
	if live:
		machine.lamp(Vector3(0,1.26,.624),"ff538e",2.32,1.83)
	else:
		machine.box(Vector3(0,1.08,.424),Vector3(1.054,.358,.043),"221d29")
		machine.banner("EMPTY",Vector3(0,1.08,.45),.176,"ff88a4")
	machine.finish()
	_collider(DRINKS,Vector3(.804,2.,1.293))
	var label := "Peach soda · $5  +1 energy" if live else "Check drinks machine"
	var target := _interact(frame,label,Vector3(1.24,1.8,.72),_soda)
	target.set_meta("approach",Vector3(.932,0,.26))
	target.tap_surfaces(frame,[AABB(Vector3(-.64,0,-.41),Vector3(1.28,2.03,.916))])


func _soda() -> void:
	if restored < 2:
		main.hud.show_dialog(["The pink light still comes on for eight seconds. Restore the signal workshop to keep the machine running."])
	else:
		GameState.buy_meal("Peach soda",5,1,"dispense")


func _stand(id: String, point: Vector2) -> Node3D:
	var stand := Node3D.new()
	stand.name = id
	stand.position = Vector3(point.x,0,point.y)
	add_child(stand)
	return stand


func _fixture(id: String, point: Vector2, prompt: String, size: Vector3, callback: Callable) -> Node3D:
	var stand := _stand(id,point)
	stand.set_meta("waypoint",id)
	var area := _interact(stand,prompt,size,callback)
	if id in ["repairs","furnish","desk"]:
		area.set_meta("approach",Vector3(.316,0,1.032))
	_collider(point,size)
	return stand


func _play() -> void:
	if GameState.line_projects.has("darknet"):
		main.open_arcade()
	else:
		main.hud.show_dialog(["The cabinet needs a signal from the Darknet Café. Reopen its arcade to play at home."])
