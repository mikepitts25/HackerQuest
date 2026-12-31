extends "res://scripts/iso/district_3d.gd"
## The Drowned Quarter in 3D — flooded fiber tunnels under the bay, the
## endgame's endgame look: faintly glowing black water between walkways,
## tunnel ribs overhead, half-sunken server racks, fiber conduits tracing
## the floor, and THE TRUNK — a monolith with a floating core — at the end
## of the central walkway.

var _trunk_core: Node3D
var _trunk_action: Area3D
var _trunk_xz := Vector2(8, 16)


func _build() -> void:
	area_size = Vector2(40, 32)
	ambient_life_enabled = false
	wander_zone = Rect2(18.0, 12.3, 18.0, 7.4)

	# Recessed basin first, then dry deck patches. The water sits below the deck
	# instead of fighting the floor plane.
	_slab(Vector2.ZERO, area_size, 0.08, -0.16, Color(0.006, 0.014, 0.02))
	_patch(Vector2(0, 0), Vector2(40, 3), Color(0.03, 0.045, 0.055))
	_patch(Vector2(0, 12), Vector2(40, 9), Color(0.035, 0.047, 0.058))
	_patch(Vector2(0, 29), Vector2(40, 3), Color(0.03, 0.045, 0.055))
	_patch(Vector2(0, 3), Vector2(3, 9), Color(0.028, 0.04, 0.052))
	_patch(Vector2(17, 3), Vector2(5, 9), Color(0.028, 0.04, 0.052))
	_patch(Vector2(37, 3), Vector2(3, 9), Color(0.028, 0.04, 0.052))
	_patch(Vector2(0, 21), Vector2(3, 8), Color(0.028, 0.04, 0.052))
	_patch(Vector2(17, 21), Vector2(5, 8), Color(0.028, 0.04, 0.052))
	_patch(Vector2(37, 21), Vector2(3, 8), Color(0.028, 0.04, 0.052))
	_border()

	# Black water pools flanking the central walkway (glow faintly; collide so
	# you keep your shoes dry). The middle band (z ~12..20) stays dry for the
	# walkway out to the trunk.
	_water(Vector2(3, 3), Vector2(14, 9))
	_water(Vector2(22, 3), Vector2(15, 9))
	_water(Vector2(3, 21), Vector2(14, 8))
	_water(Vector2(22, 21), Vector2(15, 8))

	# Broken tunnel ribs at the basin edges. No full-width ceiling beams; the
	# camera needs a clean view of the final walkway.
	var ribs := preload("res://scripts/nightline/scenery.gd").new(self)
	for row in [9.0, 22.0]:
		for x in [0.4, 17.1, 22.4, 38.9]:
			# The north-east rib stands upriver of the ferry's stern.
			var z: float = 6.61 if row==9. and x==22.4 else row
			_wall(x, z, 0.7, 0.9, 2.65)
			var foot := Vector3(x+.35,0,z+.45)
			ribs.box(foot+Vector3.UP*.211,Vector3(1.05,.51,1.24),"3a5562")
			ribs.box(foot+Vector3.UP*2.612,Vector3(.941,.196,1.09),"2b4654")
			for y in [.49,.728,2.25,2.43]:
				ribs.box(foot+Vector3.UP*y,Vector3(.764,.081,.955),"cc6743" if y<1. else "76d8d1",Vector3.ZERO,y>1.)
			ribs.line(foot+Vector3(.29,.64,.48),foot+Vector3(.29,2.43,.48),.094,"aa5a40")
			ribs.line(foot+Vector3(.379,.64,.442),foot+Vector3(.379,2.43,.442),.071,"fcc865",true)
			ribs.box(foot+Vector3.UP*2.761,Vector3(.378,.164,.414),"ff9040",Vector3.ZERO,true)
			ribs.box(foot+Vector3.UP*2.87,Vector3(.481,.055,.507),"253d48")
	ribs.finish()

	_sign("DROWNED QUARTER", Vector2(9, 2.0), 2.4, 60)
	_sign("the city's spine runs below", Vector2(9, 3.4), 1.7, 28)

	# The six fiber runs meet under the living bell of the Trunk.
	var trunk_pos := Vector3(8, 0, 16)
	var tx := trunk_pos.x
	var tz := trunk_pos.z

	# Fiber conduits tracing the central walkway from the trunk to the exit.
	var run_cx := (tx + 38.0) / 2.0
	var run_len := 38.0 - tx
	_glow_box(Vector3(run_cx, 0.03, tz - 0.6), Vector3(run_len, 0.05, 0.1), Color(0.3, 0.85, 1.0), 1.6)
	_glow_box(Vector3(run_cx, 0.03, tz + 0.6), Vector3(run_len, 0.05, 0.1), Color(0.7, 0.47, 0.88), 1.6)
	for vein_z in [13.1, 14.2, 17.8, 18.9]:
		_glow_box(Vector3(20.0, 0.026, vein_z), Vector3(7.2, 0.035, 0.055), Color(0.25, 0.8, 1.0), 0.95)
		_glow_box(Vector3(31.0, 0.026, vein_z), Vector3(5.8, 0.035, 0.055), Color(0.95, 0.45, 0.95), 0.75)

	_trunk_xz = Vector2(tx,tz)
	_trunk_core = preload("res://scripts/nightline/trunk.gd").new()
	_trunk_core.install(self,trunk_pos)
	_collider(_trunk_xz, Vector3(1.7,3.2,1.7))
	_trunk_action = _interact(_trunk_core, GameState.trunk_prompt(), Vector3(1.6,2.0,1.6), _on_trunk)

	# Abyssal lighting.
	_omni(Vector3(27, 2.0, 7.0), Color(0.2, 0.7, 0.85), 1.6, 10.0)
	_omni(Vector3(30, 1.8, 25.0), Color(0.6, 0.4, 0.85), 1.5, 10.0)
	_omni(Vector3(20, 2.0, 16.0), Color(0.3, 0.7, 0.9), 1.4, 10.0)
	_omni(Vector3(13.5, 1.4, 13.0), Color(1.0, 0.32, 0.22), 0.9, 5.5)
	_omni(Vector3(30.2, 1.4, 20.48), Color(1.0, 0.32, 0.22), 0.9, 5.5)

	# Half-sunken racks, tilted where the water took them.
	for spot in [[8.0, 6.5, 0.14], [30.0, 6.8, -0.1], [31.0, 25.0, 0.18], [7.0, 25.0, -0.12]]:
		var rack := _prop(RACK_SCENE, Vector2(spot[0], spot[1]))
		rack.position.y = -0.5
		rack.rotation.z = spot[2]

	for obelisk in [Vector2(18.9, 8.6), Vector2(21.1, 8.6), Vector2(18.9, 23.0), Vector2(21.1, 23.0)]:
		_data_obelisk(obelisk)
	for beacon in [Vector2(11.16, 13.0), Vector2(30.2, 20.48)]:
		_warning_beacon(beacon)
	for rat in [Vector2(19.5, 13.5), Vector2(27.0, 14.0), Vector2(32.5, 18.0), Vector2(21.0, 18.6), Vector2(35.0, 15.5)]:
		_stray(rat, "rat", 2.6)

	# Fathom stands watch on the dry central
	# walkway between the exit and the Trunk (off the glowing conduit line).
	# Deep Marrow's legacy pixel coords convert to (10.75, 8.25) — inside the
	# top-left water pool, unreachable. Override onto the dry central walkway.
	_npc_overrides = {"fathom": Vector2(24, 13), "riot": Vector2(34, 16), "deep_marrow": Vector2(12, 16)}
	_spawn_npcs("drowned_quarter")

	# R10T fled here after the café duel: the rematch + Deep Marrow gauntlet
	# stands between you and the Trunk until you've finished him.
	if GameState.cafe_riot_beaten and not GameState.r10t_finale_won and not GameState.game_beaten:
		_spawn_drowned_r10t()

	_exit("Darknet Cafe", Vector2(35.62, 12.23), "darknet", "from_drowned")

	_mark("from_darknet", Vector2(35.62, 14.77))


func _on_trunk() -> void:
	if GameState.game_beaten:
		GameState.notify("The Trunk is wiped. Just black water and dead fiber now.", GameState.COL_INFO)
		return
	if GameState.r10t_finale_won:
		if main != null and main.has_method("show_challenge"):
			main.show_challenge("trunk")
		elif main != null and main.has_method("start_combat"):
			main.start_combat("trunk")
		return
	if GameState.cafe_riot_beaten:
		GameState.notify("R10T stands between you and the Trunk. Settle with him first.", GameState.COL_WARN)
		return
	GameState.notify(GameState.final_contract_hint(), GameState.COL_WARN)


# --- the finale (café duel → here): R10T rematch → Deep Marrow → Trunk → wipe --

# The hostile R10T waiting on the walkway. Confronting him starts the phased
# gauntlet ("r10t_final" → Deep Marrow interrupt → finish R10T). The Trunk
# is a separate choice, so even a first-try win gets to see the last platform.
func _spawn_drowned_r10t() -> void:
	_clear_r10t_avatars()  # only one R10T in the zone — drop any talkable copy
	var riot: Node3D = load(CHAR_SCENES["riot"]).instantiate()
	var pos := Vector2(28, 16)  # mid-walkway, between the entrance and the Trunk
	riot.position = Vector3(pos.x, 0, pos.y)
	riot.rotation.y = deg_to_rad(-90)
	add_child(riot)
	Wardrobe.dress(riot,"riot")
	riot.add_to_group("r10t_avatar")
	riot.set_meta("enemy_id", "r10t_final")
	var tag := Label3D.new()
	tag.text = "R10T"
	tag.font_size = 32
	tag.pixel_size = 0.01
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate = Color("ff6b6b")
	tag.outline_size = 8
	tag.position = Vector3(0, 1.95, 0)
	riot.add_child(tag)
	_say_over(riot, "You actually came. The bay's a fitting place to end this.")
	_interact(riot,"Confront R10T",Vector3(1.1,1.6,1.1),func() -> void:
		if GameState.r10t_finale_won: return
		if main.has_method("show_challenge"):
			main.show_challenge("r10t_final")
		else:
			main.start_combat("r10t_final"))


# Resolve the two encounters separately. Both are resumable after a loss.
func resolve_street_encounter(enemy_id: String, outcome: String) -> void:
	if enemy_id == "r10t_final":
		if outcome == "win":
			if GameState.crew_boss_defeated("deep_marrow"):
				super("deep_marrow", "win")
			_on_r10t_finale_won()
		return  # on a loss R10T holds the walkway — walk back to retry
	if enemy_id == "trunk":
		if outcome == "win":
			_on_trunk_defeated()
		return  # on a loss the Trunk holds — jack in again to retry
	super(enemy_id, outcome)


func _refresh_trunk_prompt() -> void:
	if is_instance_valid(_trunk_action):
		_trunk_action.prompt_text = GameState.trunk_prompt()
	if main and is_instance_valid(main.player):
		main.player.refresh_prompt()


func _on_r10t_finale_won() -> void:
	GameState.r10t_finale_won = true   # root key already granted via loot
	GameState.save_game()
	_refresh_trunk_prompt()
	_clear_r10t_avatars()              # his body is spent, pulled into the Trunk
	GameState.notify("R10T unspools into the roots. Follow the fibers to the Trunk.", GameState.COL_BAD)


func _on_trunk_defeated() -> void:
	# Settle before the player can leave, suspend or resume an old save.
	GameState.mark_game_beaten()
	_refresh_trunk_prompt()
	Audio.sfx("riot_down")
	_trunk_core.refresh()
	if main.has_method("_check_ending") and GameState.line_history.size() == 6:
		main.call_deferred("_check_ending")
	else:
		main.hud.show_dialog(["The Trunk goes dark. You hold the last key in the city.\n\nSomewhere by the water a relay starts ringing."])


# Collision follows the deck edges, not the height of the reflection.
func _water(pos: Vector2, size: Vector2) -> void:
	var basin := preload("res://scripts/nightline/basin.gd").new()
	basin.install(self,pos,size)
	_collider(pos + size / 2.0, Vector3(size.x, 0.8, size.y))


func _data_obelisk(pos: Vector2) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(pos.x, 0, pos.y)
	add_child(holder)
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(0.9, 0.22, 0.9)
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = Color(0.035, 0.045, 0.06)
	base_mat.metallic = 0.35
	base_mat.roughness = 0.55
	base_mesh.material = base_mat
	base.mesh = base_mesh
	base.position.y = 0.11
	holder.add_child(base)
	var shard := _glow_box(Vector3(pos.x, 1.05, pos.y), Vector3(0.24, 1.9, 0.24), Color(0.65, 0.35, 1.0), 1.35)
	shard.rotation.y = randf_range(-0.45, 0.45)
	shard.rotation.z = randf_range(-0.08, 0.08)
	_collider(pos, Vector3(0.75, 1.2, 0.75))


func _warning_beacon(pos: Vector2) -> void:
	var post := _glow_box(Vector3(pos.x, 0.7, pos.y), Vector3(0.16, 1.35, 0.16), Color(1.0, 0.22, 0.15), 1.1)
	post.rotation.y = randf_range(-0.25, 0.25)
	_glow_box(Vector3(pos.x, 1.45, pos.y), Vector3(0.7, 0.1, 0.7), Color(1.0, 0.22, 0.15), 1.8)
	_sign("NO HUMAN\nMAINTENANCE", pos + Vector2(0.2, -0.35), 2.1, 22)


func _glow_box(pos: Vector3, size: Vector3, color: Color, energy: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = energy
	bm.material = mat
	m.mesh = bm
	m.position = pos
	add_child(m)
	return m


func _omni(pos: Vector3, color: Color, energy: float, range_m: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	add_child(l)
