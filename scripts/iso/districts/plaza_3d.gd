extends "res://scripts/iso/district_3d.gd"
## The Plaza in 3D — social hub. Job board, the regulars (Pix, R10T, Glitch,
## Marlowe, Tess), doors home and to the Market/Underpass, and a tower skyline.
## Big City pass: ~10x the old footprint, with billboards, eateries, and the
## regulars spread out (the shadier ones tucked toward the back).


func _build() -> void:
	area_size = Vector2(70, 48)

	# A flight runs west beneath the southern promenade.
	var landing := Vector2(17.39,44.634)
	stair_opening = Rect2(landing-Vector2(3.355,1.176),Vector2(3.355,2.352))
	_ground()
	_patch(Vector2(8, 8), Vector2(54, 32), Color(0.106, 0.122, 0.169))  # central pavers
	_back_street(Vector2(6, 42), Vector2(58, 3.2), false)               # south promenade
	_border()

	_sign("PLAZA", Vector2(8, 4.5), 2.6, 80)
	_sign("CENTRAL", Vector2(34, 4.5), 1.8, 40)

	var board := Frontage.kiosk(self,Vector2(24,12),"plaza_board",0)
	board.add_to_group("work_source")
	board.set_meta("source_id","plaza_board")
	_interact(board, "Check jobs", Vector3(1.5, 1.5, 0.4),
			func() -> void: main.show_jobs())
	_collider(Vector2(24, 12), Vector3(1.5, 1.5, 0.3))

	# Community board — favors for REP, the Plaza's grind identity.
	var favors := _box_interactable("Help out (favors)", Vector2(28, 12), Vector3(0.9, 1.3, 0.25),
			Color(0.227, 0.651, 0.541), "FAVORS",
			func() -> void: main.open_favors())
	favors.get_parent().set_meta("waypoint","favors")
	var pet_stand := Frontage.shop(self,Vector2(39,37),"PET SHOP","5fe0d4",true)
	pet_stand.set_meta("waypoint","pet_shop")
	_interact(pet_stand,"Visit pet shop",Vector3(2.2,1.2,1.2),func() -> void: main.open_pet_shop())

	# Food on the square — a noodle bar and a coffee cart you can actually use.
	_eatery("Synth-Noodle Bar", Vector2(16, 11), 12, 4, Color(1.0, 0.45, 0.7), 90)
	_eatery("Wired Coffee", Vector2(46, 38), 8, 2, Color(0.85, 0.55, 0.35), 180)

	# The regulars, spread across the square. Mentor/trainer up front; the rival
	# broods off to the side; the broker and the fixer keep to the quiet corners.
	_npc_overrides = {
		"pix": Vector2(30, 18),      # mentor, dead center
		"tess": Vector2(54, 20),     # trainer, east side
		"riot": Vector2(12, 32),     # rival, brooding by the west wall
		"glitch": Vector2(62, 41),   # broker — shady, back of the promenade
		"marlowe": Vector2(60, 11),  # heat fixer — shady, quiet NE corner
	}
	_spawn_npcs("plaza")

	# Lit billboards facing into the square ("pictures" you can read across it).
	_billboard(Vector2(20, 5), 0)
	_billboard(Vector2(50, 5), 0)
	_billboard(Vector2(66, 30), 90)
	_billboard(Vector2(34, 41), 180)

	# Quiet dressing to break up the open ground.
	for p in [Vector2(20, 20), Vector2(40, 20), Vector2(31.3, 28.7), Vector2(48, 28),
			Vector2(16, 28), Vector2(52, 14)]:
		_planter(p)
	for p in [Vector2(14, 16), Vector2(56, 34), Vector2(34, 36), Vector2(24, 26)]:
		_streetlamp(p)
	_bench(Vector2(26, 22), 0)
	_bench(Vector2(44, 24), 180)
	_bench(Vector2(38, 16), 90)

	# A civic statue anchors the centre of the square — the plaza's landmark.
	_statue(Vector2(35, 24), "FOUNDERS\nOF THE GRID", Color(0.5, 0.85, 1.0))

	# A little park of trees scattered through the open paving and along the
	# promenade, softening the bare square.
	for p in [Vector2(46, 16), Vector2(52, 32), Vector2(22, 32), Vector2(11, 42),
			Vector2(60, 40), Vector2(40, 34), Vector2(30, 38), Vector2(58, 12)]:
		_tree(p, randf_range(0.9, 1.2))

	# Strays loitering the square — a couple of cats and a hover-drone overhead.
	_stray(Vector2(28, 26), "cat", 6.0)
	_stray(Vector2(42, 20), "cat", 6.0)
	_stray(Vector2(35, 28), "bird", 8.0)

	_exit("Platform 4B", landing, "home", "from_plaza", 90)
	_exit("Market", Vector2(47, 2.19), "market", "from_plaza")
	_exit("Underpass", Vector2(2.19, 24), "underpass", "from_plaza", 90)
	_exit("Low Tide", Vector2(2.19, 36.2), "low_tide", "from_plaza", 90)
	_spawn_wanderers("plaza")

	_mark("from_home", landing+Vector2(2.08,0))
	_mark("from_market", Vector2(47, 4.65))
	_mark("from_underpass", Vector2(4.65, 24))
	_mark("from_low_tide", Vector2(4.65, 36.2))

	# Skyline ringing the plaza — chunk-kit rows set back for the ring road.
	_skyline_row(Vector2(8, -3.5), Vector2(6.0, 0), 10, ["tower", "shop"])         # north
	_skyline_row(Vector2(73.5, 6), Vector2(0, 6.0), 7, ["shop", "tower"], 90)      # east
	_skyline_row(Vector2(-3.5, 6), Vector2(0, 6.0), 7, ["tower", "shop"], -90)     # west
	_skyline_row(Vector2(8, 51.5), Vector2(6.0, 0), 10, ["shop", "tower"], 180)    # south

	# Civic traffic circling the plaza (G7).
	_ring_road(-1.4, 6, 3.4, Color(0.42, 0.48, 0.6))
