extends "res://scripts/iso/district_3d.gd"
## Corp Row in 3D — glass towers and corporate plaza. Unlocks at Black Hat
## status. Cipher works here; doors to the Market and the Darknet Café. The
## servers no longer sprawl across the row: they live behind the doors of the
## AXIOM DATACENTER (corp_datacenter_3d), entered from the plaza. Big City pass:
## ~10x footprint, a wide corporate plaza ringed by skyscrapers, storefronts and
## eateries, and the datacenter block at the back.


func _build() -> void:
	area_size = Vector2(64, 45)

	_ground(Color(0.083, 0.092, 0.11))
	_patch(Vector2(4, 20), Vector2(56, 21), Color(0.1, 0.118, 0.148))     # corporate plaza
	_patch(Vector2(4, 4), Vector2(33, 14), Color(0.092, 0.107, 0.134))    # lobby forecourt
	_back_street(Vector2(4, 41), Vector2(56, 3))                          # service lane
	_border()

	_sign("CORP ROW", Vector2(8, 2.5), 2.6, 72)

	var board := Frontage.kiosk(self,Vector2(12,24),"corp_board",3)
	board.add_to_group("work_source")
	board.set_meta("source_id","corp_board")
	_interact(board, "Corp gigs", Vector3(1.5, 1.5, 0.4),
			func() -> void: main.show_jobs("corp"))
	_collider(Vector2(12, 24), Vector3(1.5, 1.5, 0.3))

	# The AXIOM DATACENTER — the servers moved off the row and behind its doors.
	# A glass-and-steel block at the back; walk to the lit entrance to go inside.
	_datacenter_building(Vector2(40, 4), Vector2(20, 12))
	_exit("Datacenter", Vector2(50, 16.42), "corp_datacenter", "from_corp", 0)
	_mark("from_datacenter", Vector2(50, 19))

	# Corporate towers standing right in the plaza, so you're among skyscrapers
	# (the skyline rows below ring the district from outside the walls).
	_prop(TOWER_SCENE, Vector2(22, 9))
	_prop(TOWER_SCENE, Vector2(31, 10))
	_collider(Vector2(22, 9), Vector3(2.4, 4, 2.4))
	_collider(Vector2(31, 10), Vector3(2.4, 4, 2.4))

	# Cipher (corp intel) keeps a quiet spot off the plaza — discreet, not on the
	# main concourse.
	_npc_overrides = {"cipher": Vector2(10, 32)}
	_spawn_npcs("corp_row")  # Cipher

	# Storefronts and eateries so the row reads like a corporate strip, not an
	# empty courtyard. Overpriced food restores a lot; a chrome boutique for show.
	_eatery("Atrium Cafe", Vector2(22, 24), 16, 5, Color(0.3, 0.8, 1.0), 90)
	_eatery("Skyline Sushi", Vector2(46, 34), 14, 4, Color(0.5, 0.85, 1.0), 180)
	_prop(SHOP_BLDG_SCENE, Vector2(34, 30))
	_collider(Vector2(34, 30), Vector3(2, 1.8, 2))
	_sign("CHROME & CO", Vector2(34, 30), 2.4, 30)

	_billboard(Vector2(16, 18.5), 0, {"slogan": "AXIOM CORP\nwe own tomorrow", "color": Color(0.3, 0.8, 1.0)})
	_billboard(Vector2(58, 30), 90, {"slogan": "RAMWORKS\noverclock your life", "color": Color(0.3, 0.8, 1.0)})
	_billboard(Vector2(12, 39), 180, {"slogan": "GHOST VPN\ndisappear.", "color": Color(0.5, 0.4, 0.95)})

	for p in [Vector2(18, 28), Vector2(30, 36), Vector2(44, 26), Vector2(26, 22), Vector2(52, 38)]:
		_planter(p)
	for p in [Vector2(16, 26), Vector2(28, 34), Vector2(48, 24), Vector2(40, 36)]:
		_streetlamp(p, Color(0.6, 0.9, 1.0))
	_bench(Vector2(24, 30), 0)
	_bench(Vector2(42, 30), 180)

	# A polished corporate monument fronting the lobby — the row's landmark.
	_statue(Vector2(10, 10), "AXIOM\nPLAZA", Color(0.3, 0.8, 1.0))

	# Manicured trees lining the corporate plaza.
	for p in [Vector2(38, 24), Vector2(50, 26), Vector2(20, 38), Vector2(48, 40),
			Vector2(8, 40), Vector2(16, 38)]:
		_tree(p, randf_range(0.95, 1.15))

	# Surveillance drones drifting the row, and a stray cat slumming the back lane.
	_stray(Vector2(28, 26), "bird", 9.0)
	_stray(Vector2(44, 22), "bird", 8.0)
	_stray(Vector2(14, 38), "cat", 6.0)

	_exit("Market", Vector2(2.19, 35.6), "market", "from_corp", 90)
	_exit("Darknet Cafe", Vector2(17.2, .94), "darknet", "from_corp")
	_spawn_wanderers("corp_row")

	_mark("from_market", Vector2(4.61, 35.6))
	_mark("from_darknet", Vector2(17.2, 3.36))

	# Glass-tower skyline ringing the row — chunk-kit rows set back for the road.
	_skyline_row(Vector2(8, -3.5), Vector2(6.0, 0), 9, ["tower"])             # north
	_skyline_row(Vector2(-3.5, 8), Vector2(0, 6.0), 6, ["tower"], -90)       # west
	_skyline_row(Vector2(67.5, 8), Vector2(0, 6.0), 6, ["tower"], 90)        # east
	_skyline_row(Vector2(8, 48.5), Vector2(6.0, 0), 9, ["tower", "shop"], 180) # south

	# Sleek corporate sedans gliding the row (G7) — dark, cyan-lit, quick.
	_ring_road(-1.4, 5, 3.8, Color(0.16, 0.2, 0.26))


# South entrance faces the corporate concourse.
func _datacenter_building(pos: Vector2, size: Vector2) -> void:
	var h := 7.0
	var cx := pos.x + size.x / 2.0
	var cz := pos.y + size.y / 2.0

	# The tower cuts away as a single unit from the service lane to the
	# north and west. The footprint remains solid underneath it.
	var facade := Node3D.new()
	facade.name = "Axiom"
	facade.position = Vector3(cx,0,cz)
	add_child(facade)
	Sightlines.mark_box(facade,Vector3(size.x,h,size.y))
	var kit := preload("res://scripts/nightline/scenery.gd").new(facade)
	kit.box(Vector3.UP*h*.5,Vector3(size.x,h,size.y),"142636")
	for floor_index in 3:
		var y := 1.74+1.86*floor_index
		for i in 18:
			var x := (i-8.5)*1.084
			if floor_index == 0 and absf(x)<3.42: continue
			var shade: String = ["224161","3c728b","205769","35859a"][kit.rng.randi_range(0,3)]
			kit.box(Vector3(x,y,6.035),Vector3(.964,1.22,.072),shade,Vector3.ZERO,true)
			kit.box(Vector3(x,y+.326,6.12),Vector3(.981,.032,.048),"97ebeb",Vector3.ZERO,i%3==0)
		kit.box(Vector3(0,y-.76,0),Vector3(20.24,.117,12.24),"385976")
		for i in 10:
			kit.box(Vector3(10.03,y,(i-4.5)*1.18),Vector3(.08,1.19,1.04),"28657c",Vector3.ZERO,i%3!=0)
	for x in [-8.,-3.,3.,8.]:
		kit.box(Vector3(x,7.26,0),Vector3(3.1,.52,5.61),"294556")
		for i in 11:
			kit.box(Vector3(x,7.525,(i-5)*.443),Vector3(2.93,.058,.176),"1b3047")
	kit.box(Vector3(0,5.231,6.13),Vector3(6.39,1.36,.119),"0d2138")
	kit.banner("A X I O M",Vector3(0,5.24,6.209),.994,"99ecff")
	kit.finish()
	var base := preload("res://scripts/nightline/scenery.gd").new(self)
	base.box(Vector3(cx,.274,cz),Vector3(size.x,.548,size.y),"243547")
	for i in 7:
		base.box(Vector3(42+i*2.636,.564,cz),Vector3(1.61,.043,9.54),"28485a")
	base.finish()
	# The badge doors in the lobby sit flush against the glass.
	_collider(Vector2(cx,cz),Vector3(size.x,h,size.y))
