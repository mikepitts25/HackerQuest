extends Node3D
## Base for a 3D travelable district — the iso cousin of district.gd, same
## contract: subclasses override _build(), the router (main_3d.gd) instances
## the scene, calls build(main), then reads area_size / spawn_point().
##
## Coordinates are METERS on the XZ ground plane, origin at the district's
## top-left corner (the 2D top-left convention; 2D y maps to 3D z). Legacy
## pixel data (GameData.NPCS positions) converts via PX.
##
## Districts are rebuilt from scratch on every visit, so any persistent state
## (searched trash, etc.) must live in GameState, not here.

const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const Passage := preload("res://scripts/nightline/passage.gd")
const Frontage := preload("res://scripts/nightline/frontage.gd")
const Architecture := preload("res://scripts/nightline/architecture.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const PX := 1.0 / 80.0  # meters per legacy 2D pixel

const InteractableScript := preload("res://scripts/iso/interactable_3d.gd")
const WandererScript := preload("res://scripts/iso/wanderer_3d.gd")
const VehicleScript := preload("res://scripts/iso/vehicle_3d.gd")
const CritterScript := preload("res://scripts/iso/critter_3d.gd")

const CHAR_SCENES := {
	"pix": "res://assets/iso/characters/char_pix.tscn",
	"riot": "res://assets/iso/characters/char_riot.tscn",
	"glitch": "res://assets/iso/characters/char_glitch.tscn",
	"marlowe": "res://assets/iso/characters/char_marlowe.tscn",
	"vex": "res://assets/iso/characters/char_vex.tscn",
	"cipher": "res://assets/iso/characters/char_cipher.tscn",
	"oracle": "res://assets/iso/characters/char_oracle.tscn",
}
const CITIZEN_SCENE := "res://assets/iso/characters/char_citizen.tscn"
const TRASH_SCENE := "res://assets/iso/props/prop_trash_pile.tscn"
const RACK_SCENE := "res://assets/iso/props/prop_server_rack.tscn"
const BED_SCENE := "res://assets/iso/props/prop_bed.tscn"
const DESK_SCENE := "res://assets/iso/props/prop_desk_terminal.tscn"
const TOWER_SCENE := "res://assets/iso/buildings/bldg_tower.tscn"
const SHOP_BLDG_SCENE := "res://assets/iso/buildings/bldg_shop.tscn"

const GROUND_COLOR := Color(0.078, 0.086, 0.118)
const WALL_COLOR := Color(0.067, 0.078, 0.102)

# Crowd variety (G7+): skin tones and hair colors the anonymous citizens draw
# from so the streets aren't a uniform clone army. Paired with a ~50/50
# male/female split and per-instance build/height jitter in _vary_citizen.
const SKIN_TONES := [
	Color(0.96, 0.80, 0.66), Color(0.89, 0.72, 0.57), Color(0.80, 0.62, 0.47),
	Color(0.66, 0.48, 0.34), Color(0.50, 0.36, 0.26), Color(0.40, 0.28, 0.20),
]
const HAIR_COLORS := [
	Color(0.07, 0.07, 0.08), Color(0.20, 0.13, 0.09), Color(0.45, 0.30, 0.16),
	Color(0.62, 0.62, 0.64), Color(0.78, 0.24, 0.36), Color(0.24, 0.52, 0.74),
	Color(0.55, 0.34, 0.66), Color(0.90, 0.78, 0.42),
]
# Distinctly girly outfit colors so female citizens read at a glance, overriding
# the district's gender-neutral tint (see _vary_citizen).
const FEMALE_OUTFITS := [
	Color(0.93, 0.42, 0.66), Color(0.96, 0.55, 0.75), Color(0.85, 0.30, 0.55),
	Color(0.72, 0.45, 0.85), Color(0.62, 0.50, 0.90), Color(0.98, 0.50, 0.55),
	Color(0.95, 0.62, 0.72), Color(0.55, 0.78, 0.92),
]

# Field-gig markers (job board v2). Archetype → action prompt + marker color.
const JOB_ARCHETYPES := {
	"wifi": {"prompt": "Crack the node", "color": Color("7ee787")},
	"drop": {"prompt": "Handle the drop", "color": Color("ffd166")},
	"meet": {"prompt": "Meet the contact", "color": Color("b277e0")},
	"heist": {"prompt": "Lift the data", "color": Color("ff6b6b")},
	"recon": {"prompt": "Case the spot", "color": Color("7adfff")},
}
var main: Node
var area_size := Vector2(12, 9)  # meters
var _streets: Array[ShaderMaterial] = []
var _paving_sun := false
var _still_pavement := false
var _rain_level := -1.
var stair_opening := Rect2()
var _spawns := {}                # spawn id -> Vector2 (x, z)
var _buildings: Array = []       # {node, tall} — for botnet LEDs

# Per-district overrides for where a HOME named NPC stands (meters), set by a
# subclass before _spawn_npcs so the enlarged maps can spread the regulars out
# (and tuck the shady ones into back corners) without touching GameData.NPCS —
# which the legacy 2D shell still reads at its original small scale.
var _npc_overrides := {}
var _active_street_hostile: Node3D
var _doors: Array[Dictionary] = []
var _street_encounter_started := false
# The district's placed R10T crew boss (one per district that has one, until
# defeated). Kept so the transit gate can run him over to the player.
var _crew_boss_node: Node3D
var _crew_boss_id := ""

# Where ambient wanderers may roam. Empty = the whole district (minus a
# margin). Districts with interiors (the station) restrict this so
# strangers stay on the street where they belong.
var wander_zone := Rect2()
var ambient_life_enabled := true

# Ambient traffic lanes (G7). Each entry: {path: PackedVector2Array (a closed
# loop of XZ waypoints in meters), count: int, speed: float, color: Color}.
# Populate in _build(), or call _ring_road() for a one-liner perimeter loop.
var traffic_lanes: Array = []


func build(p_main: Node) -> void:
	main = p_main
	_build()
	if not _doors.is_empty():
		GameState.stats_changed.connect(_refresh_exits)
	var public_street: bool = main.get("current_district_id") != "home" and not main.get("current_district_id") in GameData.SIDE_STOPS
	if public_street: _ground_apron()
	preload("res://scripts/iso/city_set_dressing.gd").populate(self, str(main.get("current_district_id")))
	var atmosphere := Node3D.new()
	atmosphere.set_script(preload("res://scripts/iso/street_atmosphere.gd"))
	add_child(atmosphere)
	atmosphere.build(self, str(main.get("current_district_id")), area_size)
	if public_street or GameState.trace_active:
		_add_heat_patrol()
		_add_police_presence()
	_add_botnet_glow()
	if ambient_life_enabled:
		_spawn_crowd(_crowd_size())
		_spawn_hoverboarders(_hoverboarder_count())
	_spawn_traffic()
	_render_work_sources()
	_render_cryptogram_clues()
	if not _streets.is_empty():
		_update_paving()
		GameState.stats_changed.connect(_update_paving)
	_spawn_street_encounter()
	_spawn_crew_boss()
	var index := preload("res://scripts/nightline/line.gd").ORDER.find(main.get("current_district_id"))
	if main.has_method("open_relay") and main.current_district_id != "home":
		preload("res://scripts/nightline/street_corners.gd").new().install(self,main.current_district_id)
	if main.has_method("open_tide"):
		preload("res://scripts/nightline/tide/street.gd").install(self,main.current_district_id)
		preload("res://scripts/nightline/tide/quayside.gd").install(self,main.current_district_id)
	if main.has_method("open_mail"):
		preload("res://scripts/nightline/shore/street.gd").install(self,main.current_district_id)
	if index >= 0 and main.has_method("open_relay"):
		preload("res://scripts/nightline/relay.gd").new().install(self, index)
		preload("res://scripts/nightline/platform.gd").new().install(self, index)
		preload("res://scripts/nightline/street_life.gd").new().install(self,main.current_district_id)
	_render_job_markers()
	if main.has_method("open_bus") and main.current_district_id in preload("res://scripts/nightline/bus/roster.gd").STOPS:
		preload("res://scripts/nightline/bus/stop.gd").new().install(self,main.current_district_id)
	if index >= 0 and main.has_method("open_relay") and ambient_life_enabled:
		preload("res://scripts/nightline/commute.gd").assign(self,main.current_district_id)
	if main.has_method("open_relay"):
		Sightlines.new().install(self,main.player)


# Override in subclasses. Set area_size, then lay out the district.
func _build() -> void:
	pass


func spawn_point(id: String) -> Vector3:
	if _spawns.has(id):
		var p: Vector2 = _spawns[id]
		return Vector3(p.x, 0, p.y)
	# Unknown spawn (e.g. the map's "fast_travel", which no district marks): land
	# at a real entrance, NEVER the raw geometric center. Center often sits inside
	# a central landmark's collider (the plaza statue), and spawning inside a
	# StaticBody depenetrates the player straight down through the floor.
	var fallback: Vector2 = _spawns.get("fast_travel", area_size / 2.0)
	if not _spawns.has("fast_travel") and not _spawns.is_empty():
		fallback = _spawns.values()[0]  # first registered entrance
	return Vector3(fallback.x, 0, fallback.y)


func _mark(id: String, pos: Vector2) -> void:
	_spawns[id] = pos


# --- layout helpers -----------------------------------------------------------

func _ground(color := GROUND_COLOR) -> void:
	_slab(Vector2.ZERO, area_size, 0.12, -0.06, color)


# Keep the street material outside the curb too. Four strips leave the
# stairs and the rest of the playable floor completely open below.
func _ground_apron(margin := 13.) -> void:
	if main.current_district_id=="drowned_quarter":
		var harbor := preload("res://scripts/nightline/basin.gd").new()
		harbor.install(self,Vector2.ONE*-margin,area_size+Vector2.ONE*margin*2.,false)
		harbor.position.y = -.21
		return
	for x: float in [-margin,area_size.x]:
		_fill_slab(Vector2(x,0),Vector2(margin,area_size.y),.1,-.114,Color("141c2b"))
	for z: float in [-margin,area_size.y]:
		_fill_slab(Vector2(-margin,z),Vector2(area_size.x+margin*2.,margin),.1,-.114,Color("141c2b"))


# Thin floor patch (pavers, room floors). pos is the top-left corner.
func _patch(pos: Vector2, size: Vector2, color: Color) -> void:
	_slab(pos, size, 0.04, 0.0, color)


func _slab(pos: Vector2, size: Vector2, thickness: float, y: float, color: Color) -> void:
	var all := Rect2(pos,size)
	var opening := all.intersection(stair_opening)
	if not opening.has_area():
		_fill_slab(pos,size,thickness,y,color)
		return
	# Split each pavement layer around the same hole, including the apron.
	var a := opening.position
	var b := opening.end
	for rect in [Rect2(pos,Vector2(size.x,a.y-pos.y)),Rect2(pos.x,b.y,size.x,all.end.y-b.y),
			Rect2(pos.x,a.y,a.x-pos.x,opening.size.y),Rect2(b.x,a.y,all.end.x-b.x,opening.size.y)]:
		if rect.has_area(): _fill_slab(rect.position,rect.size,thickness,y,color)


func _fill_slab(pos: Vector2, size: Vector2, thickness: float, y: float, color: Color) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x, thickness, size.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.95
	bm.material = mat
	if y <= 0.03 and thickness <= 0.12 and area_size.x > 20:
		var pavement := ShaderMaterial.new()
		pavement.shader = preload("res://assets/iso/street_surface.gdshader")
		pavement.set_shader_parameter("base_color", color)
		var line := preload("res://scripts/nightline/line.gd")
		var n := line.ORDER.find(main.get("current_district_id"))
		pavement.set_shader_parameter("district",6 if main.current_district_id=="corp_datacenter" else n)
		pavement.set_shader_parameter("signs", preload("res://assets/nightline/stations.png"))
		if n in [0,1,2,3] and y>-.1:
			var lanes := [Vector4(29,30.5,47,16.9),Vector4(25.8,19.5,47,32.4),
				Vector4(13,13.4,32.5,21.2),Vector4(17.2,21,36.4,35.6)]
			pavement.set_shader_parameter("avenues", lanes[n])
			pavement.set_shader_parameter("paint", Color(["ffbd55","ff8a59","a7bcfb","8ce3df"][n]))
		if n >= 0:
			pavement.set_shader_parameter("relay", line.CHAPTERS[n].at)
			pavement.set_shader_parameter("spill", Color(["ff8235","ff5539","8088ff","83efff","e34593","38ffc8"][n]))
			pavement.set_shader_parameter("panel", Vector2(n%2, floori(n/2.0)))
		pavement.set_shader_parameter("rainy", n in [0,1,2,3,5])
		_streets.append(pavement)
		bm.material = pavement
	m.mesh = bm
	m.position = Vector3(pos.x + size.x / 2.0, y, pos.y + size.y / 2.0)
	add_child(m)


func _update_paving() -> void:
	var weather := preload("res://scripts/nightline/weather.gd")
	var sun: bool = GameState.daybreak and main.current_district_id in weather.OUTDOORS
	var drops := 0. if GameState.reduced_motion else weather.intensity(main.current_district_id)
	if _still_pavement==GameState.reduced_motion and _paving_sun==sun and is_equal_approx(_rain_level,drops): return
	_paving_sun = sun
	_rain_level = drops
	_still_pavement = GameState.reduced_motion
	for pavement in _streets:
		pavement.set_shader_parameter("daybreak",_paving_sun)
		pavement.set_shader_parameter("rainfall",_rain_level)
		pavement.set_shader_parameter("still",_still_pavement)


# Walls the perimeter of area_size (low visible curbs that also collide).
func _border(thickness := 0.25) -> void:
	_wall(0, 0, area_size.x, thickness)
	_wall(0, area_size.y - thickness, area_size.x, thickness)
	_wall(0, 0, thickness, area_size.y)
	_wall(area_size.x - thickness, 0, thickness, area_size.y)


func _wall(x: float, z: float, w: float, d: float, h := 0.7) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(x + w / 2.0, h / 2.0, z + d / 2.0)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(w, h, d)
	cs.shape = shape
	body.add_child(cs)
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = WALL_COLOR
	mat.roughness = 0.9
	bm.material = mat
	m.mesh = bm
	body.add_child(m)
	add_child(body)


# Invisible static box, for props that need solidity.
func _collider(pos: Vector2, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(pos.x, size.y / 2.0, pos.y)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	add_child(body)


func _sign(text: String, pos: Vector2, height := 1.9, font_size := 48) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = UITheme.HEAD
	l.font_size = font_size
	l.pixel_size = 0.0065
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.modulate = Color(1, 1, 1, 0.8)
	l.outline_size = 5
	l.no_depth_test = false
	l.position = Vector3(pos.x, height, pos.y)
	add_child(l)
	return l


func _prop(path: String, pos: Vector2, yaw_deg := 0.0) -> Node3D:
	var p: Node3D = load(path).instantiate()
	p.position = Vector3(pos.x, 0, pos.y)
	p.rotation.y = deg_to_rad(yaw_deg)
	add_child(p)
	if path.begins_with("res://assets/iso/buildings/"):
		var tall := path.contains("tower")
		_buildings.append({"node": p, "tall": tall})
		Architecture.tenement(p,tall,main.current_district_id)
		Sightlines.mark(p,1.66 if tall else 1.43,4.52 if tall else 2.22)
	return p


# Attach an interaction volume to a visual (prop instance, character...).
func _interact(visual: Node3D, prompt: String, size: Vector3, action: Callable) -> Area3D:
	var obj: Area3D = InteractableScript.new()
	visual.add_child(obj)
	obj.configure(prompt, action, size)
	return obj


# Smaller street services and lost property share a stable interaction volume.
func _box_interactable(prompt: String, pos: Vector2, size: Vector3, color: Color, label: String, action: Callable) -> Area3D:
	var holder := Frontage.cache_or_stall(self,pos,label,color)
	return _interact(holder, prompt, size, action)


func _render_cryptogram_clues() -> void:
	var district_id := ""
	if main != null:
		var cur: Variant = main.get("current_district_id")
		if cur is String:
			district_id = cur
	for clue in GameData.CRYPTOGRAM_CLUES:
		if str(clue.get("district", "")) != district_id:
			continue
		var pos_arr: Array = clue.get("pos3d", [area_size.x / 2.0, area_size.y / 2.0])
		var pos := Vector2(float(pos_arr[0]), float(pos_arr[1]))
		var clue_id := str(clue.id)
		var marker := _box_interactable("Decode cryptogram", pos, Vector3(0.75, 0.18, 0.75),
				Color(0.12, 0.72, 0.62), "CIPHER",
				func() -> void:
					if main != null and main.has_method("show_cryptogram_clue"):
						main.show_cryptogram_clue(clue_id)
					else:
						GameState.solve_cryptogram(clue_id))
		marker.add_to_group("cryptogram_clue")


# Only the scenery and prompt change when a shutter opens. Navigation
# and input continue to refer to the same threshold.
func _exit(label: String, pos: Vector2, target: String, spawn: String, yaw_deg := 0.0) -> void:
	var door := Node3D.new()
	door.position = Vector3(pos.x,0,pos.y)
	door.rotation.y = deg_to_rad(yaw_deg)
	door.name = "Passage_"+target
	door.set_meta("passage",target)
	door.set_meta("destination",label)
	door.set_meta("waypoint","passage_"+target)
	add_child(door)
	var kind := Passage.style(main.current_district_id,target)
	var entry := {"door":door,"label":label,"target":target,"spawn":spawn,"kind":kind}
	entry.area = _interact(door,"",Vector3(1.86,2.1,.56),_try_exit.bind(door))
	entry.area.set_meta("approach",door.global_basis.z*.846)
	entry.area.tap_surfaces(door,Passage.tap_boxes(kind))
	if kind=="down":
		_collider(stair_opening.get_center(),Vector3(stair_opening.size.x,1.,stair_opening.size.y))
	elif kind!="up":
		var width: float = {"tunnel":5.77,"sluice":5.77,"bridge":3.71,"lanes":4.37,"club":5.32,"lobby":6.81}[kind]
		var depth := .69 if kind in ["club","lobby"] else 2.01
		var center := door.position+door.basis*Vector3(0,0,.203-depth*.5)
		var size := Vector3(width,1.9,depth) if is_zero_approx(yaw_deg) else Vector3(depth,1.9,width)
		_collider(Vector2(center.x,center.z),size)
	_doors.append(entry)
	_draw_exit(entry,GameState.district_unlocked(target))


func _draw_exit(entry: Dictionary, unlocked: bool) -> void:
	if entry.has("art"):
		entry.art.hide()
		entry.art.queue_free()
	entry.unlocked = unlocked
	if unlocked:
		entry.area.prompt_text = Passage.action(entry.kind,entry.label)
	else:
		var rank: int = GameData.DISTRICTS[entry.target].status_req
		entry.area.prompt_text = "Locked · %d REP" % GameData.STATUS_RANKS[rank].rep
	entry.art = Passage.new()
	entry.door.add_child(entry.art)
	entry.art.build(entry.kind,entry.label,unlocked)


func _refresh_exits() -> void:
	if is_queued_for_deletion():
		return
	var changed := false
	for entry in _doors:
		var unlocked: bool = GameState.district_unlocked(entry.target)
		if unlocked != entry.unlocked:
			_draw_exit(entry,unlocked)
			changed = true
	if changed and is_instance_valid(main.get("player")):
		main.player.refresh_prompt()


func passage_to(target: String) -> Dictionary:
	for entry in _doors:
		if entry.target == target: return entry
	return {}


func _try_exit(door: Node3D) -> void:
	for entry in _doors:
		if entry.door != door: continue
		var target: String = entry.target
		if not GameState.district_unlocked(target):
			var req: int = GameData.DISTRICTS[target].get("status_req",0)
			var rank: Dictionary = GameData.STATUS_RANKS[req]
			GameState.notify("%s opens at %d REP (%s)." % [entry.label,rank.rep,rank.title],GameState.COL_WARN)
			Audio.sfx("hack_fail")
		elif main.has_method("cross_threshold"):
			main.cross_threshold(entry)
		else:
			main.go_to(target,entry.spawn)
		return


# Spawns every NPC whose `district` matches, at its (converted) data position.
func _spawn_npcs(district_id: String) -> void:
	var visitors := 0
	for npc_id in GameData.NPCS:
		var npc: Dictionary = GameData.NPCS[npc_id]
		if npc_id == "riot" and GameState.cafe_riot_beaten:
			continue
		if GameState.npc_district(npc_id) != district_id:
			continue
		# R10T crew bosses get a dedicated, challengeable avatar (_spawn_crew_boss),
		# so don't also spawn them here as a plain talkable regular.
		if npc_id in GameData.RIOT_CREW_BY_DISTRICT.values():
			continue
		# At their home district they stand at their fixed mark; visiting a
		# different district, they loiter near the entrance plaza instead of
		# their home-local pixel coords (which could land inside a wall).
		var home: bool = npc.get("district", "") == district_id
		var pos: Vector2
		if _npc_overrides.has(npc_id):
			# Subclass override wins for both home and visiting NPCs; enlarged
			# maps sometimes have hazards near the default visitor loiter point.
			pos = _npc_overrides[npc_id]
		elif home:
			pos = Vector2(npc.pos[0] * PX, npc.pos[1] * PX)
		else:
			pos = Vector2(area_size.x * 0.4 + visitors * 2.0, area_size.y * 0.28)
			visitors += 1
		# Named NPCs without a dedicated scene spawn as a tinted citizen.
		var scene_path: String = CHAR_SCENES.get(npc_id, CITIZEN_SCENE)
		var ch: Node3D = load(scene_path).instantiate()
		if scene_path == CITIZEN_SCENE:
			_tint_body(ch, Color(npc.color))
		ch.position = Vector3(pos.x, 0, pos.y)
		ch.rotation.y = deg_to_rad(30)
		add_child(ch)
		Wardrobe.dress(ch,npc_id)
		ch.set_meta("resident_id",npc_id)
		if npc_id in ["vex","marlowe","sparks","ozark","tess"]:
			ch.set_meta("waypoint","contact_"+npc_id)
		var id: String = npc_id  # capture for the closure
		_interact(ch, "Talk to %s" % npc.name, Vector3(0.6, 1.3, 0.6),
				func() -> void: main.talk_npc(id))
		var label := "%s\n(%s)" % [npc.name, npc.get("role", "regular")]
		if not home:
			label += "\n(visiting)"
		var name_tag := _sign(label, pos, 1.75, 28)
		# Only ever one R10T in a zone: tag the talkable rival (body + name) so the
		# roaming boss / café duel can detect and replace this version (_has_r10t_
		# avatar, _clear_r10t_avatars).
		if npc_id == "riot":
			ch.add_to_group("r10t_avatar")
			name_tag.add_to_group("r10t_avatar")


# Ambient friendly NPCs currently roaming this district (see GameState.ambient).
# When the sweeps are on (heat above Clean) the streets thin out and whoever
# is left walks fast and doesn't linger; deep in the night they thin further.
func _spawn_wanderers(district_id: String) -> void:
	var margin := 1.0
	var zone := wander_zone
	if zone.size == Vector2.ZERO:
		zone = Rect2(margin, margin, area_size.x - margin * 2.0, area_size.y - margin * 2.0)
	var sweeps := GameState.heat_penalty() > 0.0
	var late := GameState.energy <= int(GameState.max_energy * 0.3)
	var skip_chance := minf(0.8, (0.55 if sweeps else 0.0) + (0.35 if late else 0.0))
	for w in GameState.ambient_in(district_id):
		if randf() < skip_chance:
			continue
		var ch: Node3D = load(CITIZEN_SCENE).instantiate()
		ch.set_script(WandererScript)
		ch.area_center = Vector3(zone.get_center().x, 0, zone.get_center().y)
		ch.area_size = zone.size
		ch.speed = randf_range(0.5, 0.9) * (1.8 if sweeps else 1.0)
		ch.position = Vector3(
			randf_range(zone.position.x, zone.end.x), 0,
			randf_range(zone.position.y, zone.end.y))
		add_child(ch)
		_tint_body(ch, Color(w.color))
		_vary_citizen(ch)
		Wardrobe.dress(ch)
		var nm: String = w.name
		_interact(ch, "Talk to %s" % nm, Vector3(0.6, 1.3, 0.6),
				func() -> void: main.talk_wanderer(nm)).add_to_group("passer_by")


# Crowd size scales with district area so the bigger districts feel busier.
# Tuned for the enlarged maps (Big City pass): sparse per square meter so the
# crowd reads as scattered passers-by rather than a clump, but a higher cap so
# the much larger plazas don't feel deserted. Named NPCs, ambient wanderers,
# and hoverboarders add to this; sweeps/night thin it via the skip rolls below.
func _crowd_size() -> int:
	return mini(8, int(area_size.x * area_size.y / 140.0))


# Anonymous pedestrians (G3) — regular people who fill the streets, roam, and
# mutter. Not from the migrating roster; respawned each visit, thinned under
# sweeps/night like the named wanderers. Respects wander_zone (keeps strangers
# out of the station).
func _spawn_crowd(n: int) -> void:
	var margin := 1.0
	var zone := wander_zone
	if zone.size == Vector2.ZERO:
		zone = Rect2(margin, margin, area_size.x - margin * 2.0, area_size.y - margin * 2.0)
	var sweeps := GameState.heat_penalty() > 0.0
	var late := GameState.energy <= int(GameState.max_energy * 0.3)
	var skip := minf(0.8, (0.5 if sweeps else 0.0) + (0.35 if late else 0.0))
	for i in n:
		if randf() < skip:
			continue
		var ch: Node3D = load(CITIZEN_SCENE).instantiate()
		ch.set_script(WandererScript)
		ch.area_center = Vector3(zone.get_center().x, 0, zone.get_center().y)
		ch.area_size = zone.size
		ch.speed = randf_range(0.5, 1.0) * (1.8 if sweeps else 1.0)
		ch.position = Vector3(
			randf_range(zone.position.x, zone.end.x), 0,
			randf_range(zone.position.y, zone.end.y))
		add_child(ch)
		_tint_body(ch, Color(GameData.CITIZEN_TINTS.pick_random()))
		_vary_citizen(ch)
		Wardrobe.dress(ch)
		var nm: String = GameData.CITIZEN_NAMES.pick_random()
		_interact(ch, "Greet %s" % nm, Vector3(0.6, 1.3, 0.6),
				func() -> void: main.talk_wanderer(nm)).add_to_group("passer_by")


# Recolors a citizen's torso so wanderers keep their GameState identity color.
# Mesh and material are shared resources, so both get duplicated per instance.
func _tint_body(ch: Node3D, color: Color) -> void:
	var body: MeshInstance3D = ch.get_node_or_null("Body")
	if body == null or body.mesh == null:
		return
	var mesh: Mesh = body.mesh.duplicate()
	var mat: StandardMaterial3D = mesh.material.duplicate()
	mat.albedo_color = color.darkened(0.35)
	mesh.material = mat
	body.mesh = mesh


# Gives a citizen instance its own look: skin tone, hair color/length, build,
# height, and a roughly even male/female split (female = narrower shoulders +
# longer hair). Keeps the anonymous crowd from reading as identical clones.
# Box meshes/materials are shared resources, so any recolored part is
# duplicated per instance (see _recolor); build/height are node-transform only.
func _vary_citizen(ch: Node3D) -> void:
	var skin: Color = SKIN_TONES.pick_random()
	_recolor(ch, "Body/Head", skin)
	_recolor(ch, "Body/ArmL/HandL", skin)
	_recolor(ch, "Body/ArmR/HandR", skin)
	var hair: MeshInstance3D = ch.get_node_or_null("Body/Head/Hair")
	if hair:
		_recolor(ch, "Body/Head/Hair", HAIR_COLORS.pick_random())
	var body: Node3D = ch.get_node_or_null("Body")
	if randf() < 0.5:  # female: girly outfit, slimmer torso, longer hair
		_recolor(ch, "Body", FEMALE_OUTFITS.pick_random())
		if body:
			body.scale.x = 0.85
		if hair:
			hair.scale = Vector3(1.08, 2.1, 1.18)
			hair.position.y = 0.14
	else:  # male: some broader builds and short crops
		if body and randf() < 0.4:
			body.scale.x = 1.08
		if hair and randf() < 0.3:
			hair.scale.y = 0.55
	ch.scale = Vector3.ONE * randf_range(0.92, 1.06)  # height variation


# Recolors one mesh part of a citizen, duplicating its shared mesh+material so
# the change is local to this instance.
func _recolor(ch: Node3D, node_path: String, color: Color) -> void:
	var mi: MeshInstance3D = ch.get_node_or_null(node_path)
	if mi == null or mi.mesh == null:
		return
	var mesh: Mesh = mi.mesh.duplicate()
	var mat: StandardMaterial3D = mesh.material.duplicate()
	mat.albedo_color = color
	mesh.material = mat
	mi.mesh = mesh


# --- street life (G7) ---------------------------------------------------------

# A few hoverboarders only in the roomier districts — they read as distinct
# fast-movers, so a couple per big district is plenty.
func _hoverboarder_count() -> int:
	return mini(2, int(area_size.x * area_size.y / 150.0))


# Citizens zipping by on boards — reuses the wanderer brain at high speed with
# a glowing deck under their feet (see wanderer_3d.rider). Thinned by sweeps
# like the rest of the crowd. Skips the station and other small interiors.
func _spawn_hoverboarders(n: int) -> void:
	if n <= 0:
		return
	var margin := 1.0
	var zone := wander_zone
	if zone.size == Vector2.ZERO:
		zone = Rect2(margin, margin, area_size.x - margin * 2.0, area_size.y - margin * 2.0)
	if zone.size.x < 4.0 or zone.size.y < 4.0:
		return  # too cramped to be worth a board (e.g. the station)
	var sweeps := GameState.heat_penalty() > 0.0
	for i in n:
		if sweeps and randf() < 0.6:
			continue  # boarders clear out fastest when the drones are up
		var ch: Node3D = load(CITIZEN_SCENE).instantiate()
		ch.set_script(WandererScript)
		ch.area_center = Vector3(zone.get_center().x, 0, zone.get_center().y)
		ch.area_size = zone.size
		ch.speed = randf_range(2.2, 3.0)
		ch.rider = true
		ch.position = Vector3(
			randf_range(zone.position.x, zone.end.x), 0,
			randf_range(zone.position.y, zone.end.y))
		add_child(ch)
		_tint_body(ch, Color(GameData.CITIZEN_TINTS.pick_random()))
		_vary_citizen(ch)
		Wardrobe.dress(ch)
		var nm: String = GameData.CITIZEN_NAMES.pick_random()
		_interact(ch, "Greet %s" % nm, Vector3(0.6, 1.3, 0.6),
				func() -> void: main.talk_wanderer(nm)).add_to_group("passer_by")


# --- one R10T per zone --------------------------------------------------------
# R10T shows up three ways — the talkable rival NPC (_spawn_npcs), a roaming
# r10t boss street encounter, and the darknet café duel (darknet_3d._summon_riot).
# All three tag their node into group "r10t_avatar"; these let each spawner make
# sure it never adds a second R10T to a district that already has one.
func _has_r10t_avatar() -> bool:
	for n in get_tree().get_nodes_in_group("r10t_avatar"):
		if is_ancestor_of(n):
			return true
	return false


func _clear_r10t_avatars() -> void:
	for n in get_tree().get_nodes_in_group("r10t_avatar"):
		if is_ancestor_of(n):
			n.queue_free()


# Hostile street encounters replace the old on-entry modal ambush. The district
# owns a visible runner; touching or interacting with them starts the fight.
func _spawn_street_encounter() -> void:
	if main == null or not main.has_method("roll_street_encounter"):
		return
	var here: String = main.current_district_id if main else ""
	if here == "":
		return
	var enemy_id: String = main.roll_street_encounter(here)
	if enemy_id == "" or not GameData.ENEMIES.has(enemy_id):
		return
	# Never a second R10T: if the rival (or a café duel) is already in this zone,
	# skip the roaming r10t ambush this time.
	if enemy_id == "r10t" and (GameState.cafe_riot_beaten or _has_r10t_avatar()):
		return
	var margin := 1.4
	var zone := wander_zone
	if zone.size == Vector2.ZERO:
		zone = Rect2(margin, margin, area_size.x - margin * 2.0, area_size.y - margin * 2.0)
	if zone.size.x <= 0.0 or zone.size.y <= 0.0:
		return
	var enemy: Dictionary = GameData.ENEMIES[enemy_id]
	var ch: Node3D = load(CITIZEN_SCENE).instantiate()
	ch.set_script(WandererScript)
	ch.name = "StreetEncounter_%s" % enemy_id
	ch.add_to_group("street_encounter")
	ch.set_meta("enemy_id", enemy_id)
	ch.area_center = Vector3(zone.get_center().x, 0, zone.get_center().y)
	ch.area_size = zone.size
	ch.speed = 1.35
	ch.position = Vector3(
		randf_range(zone.position.x, zone.end.x), 0,
		randf_range(zone.position.y, zone.end.y))
	add_child(ch)
	if enemy_id == "r10t":
		ch.add_to_group("r10t_avatar")  # one R10T per zone
	_tint_body(ch, Color("ff5a66") if enemy_id == "r10t" else Color("c84b55"))
	_vary_citizen(ch)
	Wardrobe.dress(ch,enemy_id)
	var trigger := _interact(ch, "Bump into %s" % enemy.name, Vector3(1.0, 1.5, 1.0),
			func() -> void: _begin_street_encounter(enemy_id, ch))
	trigger.add_to_group("street_encounter_trigger")
	trigger.body_entered.connect(func(body: Node3D) -> void:
		if body.is_in_group("player"):
			_begin_street_encounter(enemy_id, ch))
	var label := Label3D.new()
	label.text = "⚠ %s" % enemy.name
	label.font_size = 30
	label.pixel_size = 0.0065
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ff9b9b")
	label.outline_size = 8
	label.position = Vector3(0, 1.9, 0)
	ch.add_child(label)


func _begin_street_encounter(enemy_id: String, hostile: Node3D) -> void:
	if _street_encounter_started or GameState.is_ui_locked():
		return
	_street_encounter_started = true
	_active_street_hostile = hostile
	if is_instance_valid(hostile):
		hostile.set_process(false)
		hostile.set_meta("street_engaged", true)
	if main != null and main.has_method("start_street_combat"):
		main.start_street_combat(enemy_id)
	elif main != null and main.has_method("start_combat"):
		main.start_combat(enemy_id)


func resolve_street_encounter(enemy_id: String, outcome: String) -> void:
	if enemy_id == _crew_boss_id and outcome == "win":
		if is_instance_valid(_crew_boss_node):
			_crew_boss_node.queue_free()
		_crew_boss_id = ""
		_crew_boss_node = null
		return
	if not is_instance_valid(_active_street_hostile):
		return
	if str(_active_street_hostile.get_meta("enemy_id", "")) != enemy_id:
		return
	_active_street_hostile.set_meta("street_fleeing", true)
	_say_over(_active_street_hostile, _street_exit_line(enemy_id, outcome))
	_flee_street_hostile(_active_street_hostile)
	_active_street_hostile = null


func _street_exit_line(enemy_id: String, outcome: String) -> String:
	var enemy: Dictionary = GameData.ENEMIES.get(enemy_id, {})
	if outcome == "win":
		return ["lucky shot.", "R10T hears about this.", "not done with you."].pick_random()
	if outcome == "fled":
		return ["run then.", "yeah, keep walking.", "signal lost. coward."].pick_random()
	var taunts: Array = enemy.get("taunts", [])
	if not taunts.is_empty():
		return str(taunts.pick_random())
	return ["stay down.", "too easy.", "wrong street."].pick_random()


func _say_over(node: Node3D, line: String) -> void:
	var bubble := Label3D.new()
	bubble.text = line
	bubble.font_size = 28
	bubble.pixel_size = 0.01
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.outline_size = 8
	bubble.modulate = Color("ffd166")
	bubble.position = Vector3(0, 1.9, 0)
	node.add_child(bubble)


func _flee_street_hostile(hostile: Node3D) -> void:
	for child in hostile.get_children():
		if child is Area3D:
			(child as Area3D).monitoring = false
			(child as Area3D).monitorable = false
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var away := Vector3(1, 0, 0)
	if player != null:
		away = hostile.global_position - player.global_position
		away.y = 0.0
		if away.length() < 0.1:
			away = Vector3(1, 0, 0)
	away = away.normalized()
	hostile.rotation.y = atan2(away.x, away.z)
	var target := hostile.position + away * 7.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(hostile, "position", target, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(hostile, "scale", Vector3.ONE * 0.75, 0.75)
	_fade_meshes(hostile, tw)
	tw.finished.connect(func() -> void:
		if is_instance_valid(hostile):
			hostile.queue_free())


func _fade_meshes(node: Node, tween: Tween) -> void:
	if node is MeshInstance3D:
		tween.tween_property(node, "transparency", 0.8, 0.55).set_delay(0.2)
	for child in node.get_children():
		_fade_meshes(child, tween)


# --- district crew boss (set-trigger mini-boss) -------------------------------
# Each combat district has one R10T crew boss placed at a fixed spot. You can
# walk up and challenge them directly, and they block forward travel until
# beaten (main_3d's transit gate runs them over to you). They keep their slot
# until defeated; the random street ambush (roll_encounter) is separate filler.

func _spawn_crew_boss() -> void:
	var here: String = main.current_district_id if main else ""
	if here == "":
		return
	var crew_id: String = GameData.RIOT_CREW_BY_DISTRICT.get(here, "")
	if crew_id == "" or GameState.crew_boss_defeated(crew_id):
		return
	var enemy: Dictionary = GameData.ENEMIES.get(crew_id, {})
	if enemy.is_empty():
		return
	var npc: Dictionary = GameData.NPCS.get(crew_id, {})
	var pos: Vector2
	if _npc_overrides.has(crew_id):
		pos = _npc_overrides[crew_id]
	elif npc.has("pos"):
		pos = Vector2(npc.pos[0] * PX, npc.pos[1] * PX)
	else:
		pos = Vector2(area_size.x * 0.5, area_size.y * 0.35)
	pos.x = clampf(pos.x, 1.5, area_size.x - 1.5)
	pos.y = clampf(pos.y, 1.5, area_size.y - 1.5)

	var ch: Node3D = load(CITIZEN_SCENE).instantiate()
	ch.name = "CrewBoss_%s" % crew_id
	ch.add_to_group("crew_boss")
	ch.set_meta("enemy_id", crew_id)
	ch.position = Vector3(pos.x, 0, pos.y)
	ch.rotation.y = deg_to_rad(30)
	ch.scale = Vector3.ONE * 1.14  # reads as a heavier figure than the crowd
	add_child(ch)
	Wardrobe.dress(ch,crew_id)
	_crew_boss_node = ch
	_crew_boss_id = crew_id

	var label := Label3D.new()
	label.text = enemy.name.to_upper()
	label.font = UITheme.HEAD
	label.font_size = 42
	label.pixel_size = 0.0065
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ff8072")
	label.outline_size = 8
	label.position = Vector3(0, 2.0, 0)
	ch.add_child(label)

	var id: String = crew_id  # capture for the closure
	_interact(ch, "Confront %s" % enemy.name, Vector3(1.1, 1.6, 1.1),
			func() -> void: main.challenge_crew_boss(id))


# Run the placed crew boss over to the player, then fire on_arrive (the transit
# gate uses this to stage the forced confrontation). No-op-ish if the boss isn't
# present — calls on_arrive immediately so the caller can still react.
func run_crew_boss_to_player(on_arrive: Callable) -> void:
	if not is_instance_valid(_crew_boss_node):
		on_arrive.call()
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		on_arrive.call()
		return
	_crew_boss_node.set_process(false)
	var dir := _crew_boss_node.global_position - player.global_position
	dir.y = 0.0
	if dir.length() < 0.1:
		dir = Vector3(0, 0, 1)
	dir = dir.normalized()
	var target := player.global_position + dir * 1.6
	_crew_boss_node.rotation.y = atan2(-dir.x, -dir.z)  # face the player
	var tw := _crew_boss_node.create_tween()
	tw.tween_property(_crew_boss_node, "position", Vector3(target.x, 0, target.z), 0.6) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.finished.connect(func() -> void: on_arrive.call())


# Floating one-liner over the placed crew boss (level-up brush-off, etc.).
func crew_boss_say(line: String) -> void:
	if is_instance_valid(_crew_boss_node):
		_say_over(_crew_boss_node, line)


# Spawns the cars defined in `traffic_lanes`, evenly spaced along each loop.
func _spawn_traffic() -> void:
	for lane in traffic_lanes:
		var path: PackedVector2Array = lane.path
		if path.size() < 2:
			continue
		var count: int = lane.get("count", 2)
		var speed: float = lane.get("speed", 3.0)
		var color: Color = lane.get("color", Color(0.5, 0.55, 0.62))
		var loop_len := _path_length(path)
		for i in count:
			var v := Node3D.new()
			v.set_script(VehicleScript)
			add_child(v)
			v.setup(path, speed, color, i%3==0)
			if count > 0:
				v.skip_ahead(loop_len * float(i) / float(count))


# Convenience: a rectangular traffic loop offset from the district bounds.
# `inset` < 0 puts the ring just OUTSIDE the walls (a skirting ring road that
# never crosses pedestrians); > 0 routes it inside. One call adds traffic to a
# district. Travels clockwise from the top-left.
func _ring_road(inset := -0.9, count := 3, speed := 3.0, color := Color(0.45, 0.5, 0.6)) -> void:
	var lo := Vector2(inset, inset)
	var hi := Vector2(area_size.x - inset, area_size.y - inset)
	var loop := PackedVector2Array([
		Vector2(lo.x, lo.y), Vector2(hi.x, lo.y),
		Vector2(hi.x, hi.y), Vector2(lo.x, hi.y)])
	traffic_lanes.append({"path": loop, "count": count, "speed": speed, "color": color})


func _path_length(path: PackedVector2Array) -> float:
	var total := 0.0
	for i in path.size():
		total += path[i].distance_to(path[(i + 1) % path.size()])
	return total


# Contacts share their existing reach area. Keep the old markers only for
# already-accepted work whose saved stages predate named destinations.
func refresh_job_markers() -> void:
	for n in get_tree().get_nodes_in_group("job_marker"):
		if is_ancestor_of(n):
			n.queue_free()
	_render_job_markers()


func _render_job_markers() -> void:
	var here: String = main.current_district_id if main else ""
	if here == "":
		return
	var jobs: Array = GameState.active_jobs_in(here)
	preload("res://scripts/iso/job_visits.gd").bind_jobs(self,jobs,GameState)
	for job: Dictionary in jobs:
		if job.has("target"): continue
		var arch: Dictionary = JOB_ARCHETYPES.get(job.get("archetype", "drop"), JOB_ARCHETYPES["drop"])
		var pos_data: Array = job.get("pos", [area_size.x * 0.5, area_size.y * 0.6])
		var pos := Vector2(float(pos_data[0]), float(pos_data[1]))
		_job_marker(pos, arch.color, "%s\n%d/%d" % [job.name, job.step, job.steps_total],
				job.get("prompt", arch.prompt), job.uid, int(job.step), job.get("local_work", false))


# A glowing ground disc + light beam + floating label, interactable to do the
# job. Frees itself once the gig is completed.
func _job_marker(pos: Vector2, color: Color, label_text: String, prompt: String, jid: String, step := 1, local_work := false) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(pos.x, 0, pos.y)
	holder.add_to_group("job_marker")
	holder.set_meta("job_id", jid)
	holder.set_meta("local_work",local_work)
	add_child(holder)

	Frontage.route_marker(holder, label_text, color, GameState.reduced_motion)

	# Completing emits jobs_changed → main refreshes markers (frees this one).
	_interact(holder, prompt, Vector3(1.6, 1.6, 1.6),
			func() -> void:
				if local_work:
					var job: Dictionary = preload("res://scripts/work_system.gd").find(GameState,jid)
					if not job.is_empty() and int(job.step)==step:
						main.hud.work_ui.show_stage(jid)
				else: GameState.complete_job(jid))


# A scavengable e-waste pile. Dim state derives from GameState so it stays
# correct across district rebuilds; sleeping clears GameState.trash_searched.
func _trash_pile(id: String, pos: Vector2) -> void:
	var pile := _prop(TRASH_SCENE, pos)
	var it := _interact(pile, "Search trash", Vector3(0.9, 0.6, 0.8), Callable())
	it.action = func() -> void: _search_trash(id, it)
	if GameState.trash_searched.has(id):
		it.set_dim(true)


# --- the world reacting to you (Alive City phase 1) ---------------------------

# A police drone circles the district while your heat is above Clean.
func _add_heat_patrol() -> void:
	if GameState.heat_penalty() <= 0.0:
		return
	var drone := Node3D.new()
	drone.set_script(preload("res://scripts/iso/patrol_drone.gd"))
	drone.center = Vector3(area_size.x / 2.0, 0, area_size.y / 2.0)
	drone.radius = minf(area_size.x, area_size.y) * 0.32
	var body := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.34, 0.1, 0.34)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.06, 0.08)
	mat.metallic = 0.4
	mat.roughness = 0.4
	bm.material = mat
	body.mesh = bm
	drone.add_child(body)
	var light := OmniLight3D.new()
	light.name = "Light"
	light.position.y = -0.15
	light.light_energy = 1.8
	light.omni_range = 4.5
	drone.add_child(light)
	add_child(drone)


func add_trace_pressure() -> void:
	_clear_police_pressure()
	_add_police_presence()


func _clear_police_pressure() -> void:
	for n in get_tree().get_nodes_in_group("police_pressure"):
		if is_ancestor_of(n):
			n.queue_free()


func _add_police_presence() -> void:
	if GameState.heat_penalty() <= 0.0 and not GameState.trace_active:
		return
	var count := 1
	if GameState.heat >= 70:
		count = 2
	if GameState.trace_active:
		count = 4
	for i in count:
		_spawn_cop(i, GameState.trace_active)


func _spawn_cop(_index: int, tracker := false) -> void:
	var margin := 1.0
	var zone := wander_zone
	if zone.size == Vector2.ZERO:
		zone = Rect2(margin, margin, area_size.x - margin * 2.0, area_size.y - margin * 2.0)
	var ch: Node3D = load(CITIZEN_SCENE).instantiate()
	ch.set_script(WandererScript)
	ch.area_center = Vector3(zone.get_center().x, 0, zone.get_center().y)
	ch.area_size = zone.size
	ch.speed = 1.65 if tracker else 1.05
	ch.position = Vector3(
		randf_range(zone.position.x, zone.end.x), 0,
		randf_range(zone.position.y, zone.end.y)
	)
	ch.add_to_group("police_pressure")
	add_child(ch)
	_tint_body(ch, Color("2f5f86") if not tracker else Color("b91c2b"))
	Wardrobe.dress(ch,"tracker_unit" if tracker else "patrol")
	# During a trace you can turn and fight a tracker (G6) instead of running —
	# win and the trace ends with heat cleared; lose and they bust you.
	if tracker:
		_interact(ch, "Fight the trace unit", Vector3(0.7, 1.4, 0.7),
				func() -> void:
					if GameState.trace_active:
						main.review_trace())
	var label := Label3D.new()
	label.text = "TRACE UNIT" if tracker else "BEAT COP"
	label.font_size = 28
	label.pixel_size = 0.0065
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("ffccd2") if tracker else Color("7adfff")
	label.outline_size = 8
	label.position = Vector3(0, 1.75, 0)
	ch.add_child(label)


# One winking green LED per bot, scattered over the district's buildings —
# the city visibly becomes yours as the botnet grows.
func _add_botnet_glow() -> void:
	if _buildings.is_empty() or GameState.botnet_size <= 0:
		return
	var count := mini(GameState.botnet_size, _buildings.size() * 4)
	for i in count:
		var b: Dictionary = _buildings[i % _buildings.size()]
		var half_w: float = 1.2 if b.tall else 1.0
		var max_y: float = 3.4 if b.tall else 1.5
		var led := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.1, 0.1, 0.06)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.494, 0.906, 0.529)
		mat.emission_enabled = true
		mat.emission = Color(0.494, 0.906, 0.529)
		mat.emission_energy_multiplier = 2.0
		bm.material = mat
		led.mesh = bm
		led.position = Vector3(
			randf_range(-half_w * 0.7, half_w * 0.7),
			randf_range(0.5, max_y),
			half_w + 0.04)
		(b.node as Node3D).add_child(led)
		var wink := led.create_tween().set_loops()
		wink.tween_interval(randf_range(0.5, 2.4))
		wink.tween_property(led, "transparency", 0.9, 0.18)
		wink.tween_property(led, "transparency", 0.0, 0.18)


# --- chunk kit (Alive City phase 3) -------------------------------------------
# Stamp a row of skyline buildings along an edge with one call, so enlarging
# a district is data, not dozens of hand-placed props. `kinds` cycles through
# "tower"/"shop"; each building sits on its own ground patch.
func _skyline_row(start: Vector2, step: Vector2, n: int, kinds: Array, yaw := 0.0) -> void:
	for i in n:
		var pos := start + step * i
		_patch(pos - Vector2(1.6, 1.6), Vector2(3.2, 3.2), GROUND_COLOR)
		var scene: String = TOWER_SCENE if kinds[i % kinds.size()] == "tower" else SHOP_BLDG_SCENE
		_prop(scene, pos, yaw)


# A back-street strip: darker pavement, optionally walled on the far side.
func _back_street(pos: Vector2, size: Vector2, add_far_wall := true) -> void:
	# Sits a hair above the floor patches (top ~0.05 vs 0.02) so where it overlaps
	# them it renders cleanly on top instead of z-fighting (the flicker you'd see
	# moving the camera over the plaza promenade).
	_slab(pos, size, 0.04, 0.03, Color(0.06, 0.066, 0.082))
	if add_far_wall:
		_wall(pos.x, pos.y - 0.2, size.x, 0.2)


# --- street-dressing kit (Big City pass) --------------------------------------
# The enlarged districts need things to fill the space and react to: lit
# billboards (the "pictures"), food venues you can actually use, and quiet
# decor (planters, lamps, benches) to break up the open ground.

# Holographic ad faces for the billboards — bright slogan panels that read as
# "pictures" from across a plaza.
const AD_LIBRARY := [
	{"slogan": "SYNTH-NOODLE\nopen 25h", "color": Color(1.0, 0.45, 0.7)},
	{"slogan": "NEO-COLA\ntaste the glitch", "color": Color(0.95, 0.2, 0.3)},
	{"slogan": "RAMWORKS\noverclock your life", "color": Color(0.3, 0.8, 1.0)},
	{"slogan": "GHOST VPN\ndisappear.", "color": Color(0.5, 0.4, 0.95)},
	{"slogan": "KAGE RAMEN\nslurp loud", "color": Color(1.0, 0.7, 0.2)},
	{"slogan": "ZERO/ONE\nclub - all night", "color": Color(0.2, 1.0, 0.7)},
	{"slogan": "WIRED COFFEE\nnever sleep again", "color": Color(0.85, 0.55, 0.35)},
	{"slogan": "DERMA-INK\nget chromed", "color": Color(0.9, 0.3, 0.9)},
]

# Show the artwork and type toward the fixed camera, on both sides of town.
func _billboard(pos: Vector2, _yaw_deg := 0.0, ad := {}) -> void:
	if ad.is_empty():
		ad = AD_LIBRARY[absi(hash(pos)) % AD_LIBRARY.size()]
	var panel := Architecture.advert(self,pos,ad)
	Sightlines.mark(panel,1.97,4.73,2.52)


# A food venue you can buy a meal at: restores energy for cash (a top-up that
# isn't sleep). Renders a lit stall with an awning and a glowing sign.
func _eatery(label: String, pos: Vector2, cost: int, energy_gain: int, accent := Color(1.0, 0.55, 0.3), yaw_deg := 0.0) -> void:
	# A city vendor can be approached from any side. Keep the original cart
	# geometry for noodles and give the other stalls a staffed counter.
	var meal := [label,cost,energy_gain]
	var lower := label.to_lower()
	if "noodle" in lower or "ramen" in lower or label in ["Underpass Cart", "Zero/One Counter"]:
		var cart := _prop("res://assets/iso/props/city/prop_noodle_cart.tscn", pos, yaw_deg)
		var art := preload("res://scripts/nightline/night_cart.gd").dress(cart,label,accent)
		cart.set_meta("meal",meal)
		var buy := _interact(cart, "Eat at %s ($%d)" % [label, cost], Vector3(2.6, 1.4, 1.6),
				func() -> void: GameState.buy_meal(label, cost, energy_gain))
		buy.set_meta("approach",cart.global_basis.z*1.123)
		buy.tap_surfaces(art,[AABB(Vector3(-1.32,.08,-.78),Vector3(2.64,2.073,1.51)),
				AABB(Vector3(-.25,2.15,-.65),Vector3(1.244,.674,1.14))])
		return
	var holder := Frontage.shop(self,pos,label,accent.to_html(false))
	holder.set_meta("meal",meal)
	_collider(pos, Vector3(2.6, 1.1, 1.3))
	# Interact volume on the holder (ground origin), so the reach box sits right.
	_interact(holder, "Eat at %s ($%d)" % [label, cost], Vector3(2.6, 1.4, 1.6),
			func() -> void: GameState.buy_meal(label, cost, energy_gain))


# A planter box with foliage — quiet decor to break up open ground (no collider,
# so the crowd and player flow around it freely).
func _planter(pos: Vector2) -> void:
	Frontage.garden(self, pos)


# Batched tree crowns and fallen leaves. Keep the existing trunk collision.
func _tree(pos: Vector2, scale := 1.0) -> void:
	var crown := Node3D.new()
	crown.position = Vector3(pos.x,0,pos.y)
	add_child(crown)
	Sightlines.mark(crown,1.18*scale,3.55*scale,1.81*scale)
	var nursery := preload("res://scripts/nightline/scenery.gd").new(crown, hash(pos))
	nursery.tree(Vector3.ZERO, scale, int(pos.x + pos.y) % 3 == 0)
	nursery.finish()
	_collider(pos, Vector3(0.3 * scale, 1.2 * scale, 0.3 * scale))


func _statue(pos: Vector2, plaque: String, accent: Color) -> void:
	preload("res://scripts/nightline/landmarks.gd").build(self,pos,plaque,accent)


# A small ambient animal roaming a patch around pos: a stray "cat" or a little
# hover-drone "bird". Harmless flavor life (see critter_3d.gd).
func _stray(pos: Vector2, kind := "cat", roam := 4.0) -> void:
	var c := Node3D.new()
	c.set_script(CritterScript)
	c.kind = kind
	c.area_center = Vector3(pos.x, 0, pos.y)
	c.area_size = Vector2(roam, roam)
	c.speed = randf_range(0.8, 1.4) if kind == "cat" else randf_range(1.2, 2.0)
	c.position = Vector3(pos.x, 0, pos.y)
	add_child(c)


# A street lamp: slim post with an emissive head and a soft pool of light. Use
# sparingly (each adds a real light) to dot the larger streets at night.
func _streetlamp(pos: Vector2, color := Color(1.0, 0.85, 0.6)) -> void:
	Frontage.lamp(self, pos, color)


func _bench(pos: Vector2, yaw_deg := 0.0) -> void:
	Frontage.park_bench(self, pos, yaw_deg)


# Collision and coordinates are shared by all café stations. The art and
# the per-booth response to a returned object live with the furniture.
func _workstation(pos: Vector2, yaw_deg: float, glow: Color, occupied: bool, lit: bool, tag: String) -> Node3D:
	var holder := preload("res://scripts/nightline/cafe_booth.gd").new()
	holder.position = Vector3(pos.x,0,pos.y)
	holder.rotation.y = deg_to_rad(yaw_deg)
	add_child(holder)
	holder.assemble(glow,occupied,lit,tag)
	_collider(pos,Vector3(.95,1.2,.95))
	return holder


# A messy run of floor cabling — a dark conduit with a faint emissive data seam.
# Snakes between rigs and booths so the floor reads as wired, not bare. `yaw_deg`
# orients the run (0 = along x), `length` in meters.
func _cable_run(pos: Vector2, length := 4.0, yaw_deg := 0.0, color := Color(0.2, 0.9, 0.7)) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(pos.x, 0, pos.y)
	holder.rotation.y = deg_to_rad(yaw_deg)
	add_child(holder)
	var tray := _box(Vector3(length, 0.06, 0.2), Color(0.06, 0.065, 0.085))
	tray.position.y = 0.03
	holder.add_child(tray)
	var seam := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(length, 0.02, 0.05)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = color.darkened(0.4)
	smat.emission_enabled = true
	smat.emission = color
	smat.emission_energy_multiplier = 0.7
	sm.material = smat
	seam.mesh = sm
	seam.position.y = 0.07
	holder.add_child(seam)


# Small helper: an unshaded colored box MeshInstance3D (no collider). Keeps the
# decor builders above terse.
func _box(size: Vector3, color: Color, roughness := 0.85) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	bm.material = mat
	m.mesh = bm
	return m


# Is the city in its late-night phase? The "clock" is energy: fresh after
# sleep = day, running on fumes = deep night (matches the daylight tween).
func is_night() -> bool:
	return GameState.energy <= int(GameState.max_energy * 0.3)


# Drops a roll-down shutter + "CLOSED" sign over a stall when it's night, and
# returns whether the stall is shut (callers can gate or reflavor). Stalls
# keep working — this is schedule flavor, not a lockout.
func _night_shutter(pos: Vector2, w := 1.8) -> bool:
	if not is_night():
		return false
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, 0.9, 0.05)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.13, 0.16)
	mat.roughness = 0.6
	bm.material = mat
	m.mesh = bm
	m.position = Vector3(pos.x, 0.95, pos.y + 0.42)
	add_child(m)
	_sign("CLOSED · back at dawn", pos, 1.6, 28)
	return true


func _search_trash(id: String, pile: Area3D) -> void:
	if GameState.trash_searched.has(id):
		GameState.notify("Picked clean. Check back tomorrow.", GameState.COL_WARN)
		return
	if not GameState.use_energy(1):
		return
	Audio.sfx("search")
	GameState.trash_searched[id] = true
	var t: Dictionary = GameData.trash_table(main.current_district_id)
	var item_id: String = t.pool.pick_random()
	var scrap := int(round(randi_range(t.scrap[0], t.scrap[1]) * GameState.hustle_mult()
			* GameState.daily_mult("scrap", main.current_district_id)
			* GameState.mastery_mult("scrap") * GameState.background_scrap_mult()))
	GameState.add_mastery(main.current_district_id)
	GameState.add_item(item_id)
	GameState.add_cash(scrap)
	var msg := "Found %s! (+$%d scrap)" % [GameData.ITEMS[item_id]["name"], scrap]
	# Rare find on top — the reason to keep digging.
	if randf() < float(t.rare_chance):
		var rare_id: String = t.rare.pick_random()
		GameState.add_item(rare_id)
		msg += "   ✦ RARE: %s ($%d)!" % [GameData.ITEMS[rare_id]["name"], GameData.ITEMS[rare_id]["price"]]
	GameState.notify(msg, GameState.COL_GOOD)
	pile.set_dim(true)


func _render_work_sources() -> void:
	var catalog = preload("res://scripts/work_catalog.gd")
	for id in catalog.sources():
		var source: Dictionary = catalog.sources()[id]
		if source.district != str(main.get("current_district_id")): continue
		# Existing board geometry and interactions serve these two sources.
		if id in ["plaza_board", "corp_board"]: continue
		var pos := Vector2(source.pos[0],source.pos[1])
		var prop := Frontage.kiosk(self,pos,id,source.tier)
		prop.add_to_group("work_source")
		prop.set_meta("source_id",id)
		_interact(prop,"Work · " + source.name,Vector3(1.4,1.5,0.5),Callable(main,"show_work_source").bind(id))
