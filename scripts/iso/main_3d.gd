extends Node3D
## 3D main shell — the isometric counterpart of main.gd. Persistent root that
## owns the Player, lighting, and the SAME UI panels as the 2D game (HUD,
## Terminal, Shop), and routes between 3D districts. World interactions call
## back into here, which forwards them to the right UI panel — districts and
## interactables can't tell which shell they're running under.

const Journey := preload("res://scripts/nightline/journey.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Transmission := preload("res://scripts/nightline/transmission.gd")
const Weather := preload("res://scripts/nightline/weather.gd")
var rain := Weather.new()

const DISTRICT_SCENES := {
	"home": "res://scenes/iso/districts/home_3d.tscn",
	"plaza": "res://scenes/iso/districts/plaza_3d.tscn",
	"low_tide": "res://scenes/iso/districts/low_tide_3d.tscn",
	"kite_pier": "res://scenes/iso/districts/kite_pier_3d.tscn",
	"market": "res://scenes/iso/districts/market_3d.tscn",
	"underpass": "res://scenes/iso/districts/underpass_3d.tscn",
	"corp_row": "res://scenes/iso/districts/corp_row_3d.tscn",
	"darknet": "res://scenes/iso/districts/darknet_3d.tscn",
	"drowned_quarter": "res://scenes/iso/districts/drowned_quarter_3d.tscn",
	# Interior reached only via the door inside Corp Row — not a fast-travel
	# stop (absent from DISTRICT_MAP) and not in GameData.DISTRICTS.
	"corp_datacenter": "res://scenes/iso/districts/corp_datacenter_3d.tscn",
}

@onready var world_container: Node3D = $WorldContainer
@onready var player: CharacterBody3D = $Player
@onready var _street_camera: Camera3D = $Player/Camera3D
@onready var _street_width: float = _street_camera.size
var _terminus: Node3D
@onready var hud: Control = $UILayer/HUD
@onready var terminal: Panel = $UILayer/Terminal
@onready var shop: Panel = $UILayer/Shop
@onready var combat: Panel = $UILayer/Combat

# Day/night ambience. The "clock" is your energy: fresh after sleep = warm
# dusk; running on fumes = dead of night. Sleeping resets it to dusk.
const DUSK := {
	"amb": Color(0.25, 0.39, 0.50), "amb_e": 1.37,
	"sun": Color(1.0, 0.81, 0.63), "sun_e": 1.04,
	"bg": Color(0.024, 0.092, 0.132),
}
const DAYBREAK := {
	"amb": Color(.68,.68,.78), "amb_e": 1.53,
	"sun": Color(1.,.75,.42), "sun_e": 1.46,
	"bg": Color(.89,.54,.35),
}
const NIGHT := {
	"amb": Color(0.2, 0.23, 0.38), "amb_e": 1.05,
	"sun": Color(0.68, 0.76, 1.0), "sun_e": 0.75,
	"bg": Color(0.025, 0.035, 0.06),
}
const BLUE_HOUR := {
	"amb":Color(.23,.39,.62), "amb_e":1.12,
	"sun":Color(.47,.67,1.), "sun_e":.852,
	"bg":Color(.044,.094,.184)
}

const Service := preload("res://scripts/nightline/bus/service.gd")
var bus_stop: Node3D
# One guided interview. An unrelated trip or later run drops the shortcut.
var bus_interview := {}
var _on_bus := false
var current_district_id := ""
var trail := preload("res://scripts/nightline/night_bells.gd").new()
var _day_t := -1.0
var _weather_day := -1
var _sunrise := false
var _day_tween: Tween
var _news_day := -1
var _software_view: TextureRect


func _ready() -> void:
	# The iOS simulator falls back to software OpenGL ES on some hosts.
	# Keep its full 2D hit regions, but avoid rasterizing millions of samples
	# and shadow taps per frame. Metal devices keep the full city.
	if _software_renderer():
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		get_viewport().disable_3d = true
		_software_view = preload("res://scripts/nightline/software_view.gd").new()
		_software_view.install(self, $Player/Camera3D)
		$Sun.shadow_enabled = false
		$WorldEnvironment.environment.glow_enabled = false
	GameState.busted.connect(_on_busted)
	GameState.trace_started.connect(_on_trace_started)
	GameState.trace_cleared.connect(_on_trace_cleared)
	GameState.jobs_changed.connect(_on_jobs_changed)
	GameState.platform_changed.connect(_refit_platform)
	GameState.stats_changed.connect(_update_daylight)
	GameState.stats_changed.connect(_check_morning_news)
	get_viewport().size_changed.connect(frame_side_stop)
	combat.closed.connect(_on_combat_closed)
	_news_day = GameState.day
	_enc_rng.randomize()
	Audio.apply_volumes()  # a loaded save may carry custom volumes
	$UILayer.add_child(rain)
	$UILayer.move_child(rain, 0)
	trail.install(self)
	var first: String = GameState.last_district
	if (not GameData.DISTRICTS.has(first) and not GameData.SIDE_STOPS.has(first)) or not GameState.district_unlocked(first):
		first = "home"
	go_to(first, "start" if first == "home" else "night_line")
	GameState.is_new_game = false
	GameState.autosave_enabled = true
	_update_daylight()
	call_deferred("_check_ending")


static func _software_renderer() -> bool:
	if OS.has_feature("ios") and OS.has_feature("x86_64"):
		return true
	return "Software Renderer" in RenderingServer.get_video_adapter_name()


func _exit_tree() -> void:
	if _on_bus or (is_instance_valid(player) and player.crossing):
		_on_bus = false
		if is_instance_valid(player): player.crossing = false
		GameState.unlock_ui()
	var view := get_viewport()
	if view:
		view.disable_3d = false
		if _software_view:
			get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS


func frame_side_stop() -> void:
	if not is_inside_tree() or not GameData.SIDE_STOPS.has(current_district_id): return
	# The dance floor owns the lens until the player steps off the stage.
	if _street_camera.projection!=Camera3D.PROJECTION_ORTHOGONAL: return
	var wide := smoothstep(.54,.77,get_viewport().get_visible_rect().size.aspect())
	_street_camera.size = (12.2 if current_district_id=="low_tide" else 12.7)+wide*2.35
	_street_camera.v_offset = 2.19+wide*.77


func _frame_terminus() -> void:
	# Leave room between the route card and the top of the five-metre bell.
	# Wider screens see less vertical space. Keep a fixed composition for
	# reduced motion and return to normal framing when leaving the bay.
	var distance := player.global_position.distance_to(_terminus.global_position)
	var weight := 1.0 if GameState.reduced_motion else 1.0 - smoothstep(2.6,8.0,distance)
	var ratio := get_viewport().get_visible_rect().size.aspect()
	var wide := smoothstep(.54,.77,ratio)
	_street_camera.size = _street_width + weight * (.35 + 1.64 * wide)
	_street_camera.v_offset = weight * (1.14 + .46 * wide)


func _physics_process(delta: float) -> void:
	# Start the timetable on the street. Platform 4B and the secured
	# interior have no stop, so a private visit never spends a run.
	if not bus_stop or player.crossing or GameState.is_ui_locked(): return
	if bus_stop.waiting(delta): return
	Service.advance(GameState,delta)
	if not bus_interview.is_empty() and bus_interview.shift!=Service.run(GameState):
		bus_interview.clear()


func _process(delta: float) -> void:
	if not _on_bus and is_instance_valid(_terminus) and not _street_camera.has_meta("music_box"): _frame_terminus()
	# A solid page covers the entire 3D view. Keep simulating, skip the
	# offscreen draws, and restore the camera as soon as the page is gone.
	var covered := combat.visible or terminal.visible or shop.visible
	if not covered:
		for screen: CanvasItem in get_tree().get_nodes_in_group("full_page_background"):
			if screen.is_visible_in_tree():
				covered = true
				break
	if _software_view:
		_software_view.set_covered(covered)
	elif get_viewport().disable_3d != covered:
		get_viewport().disable_3d = covered
	# A combat turn or reading a hot delivery must never cost escape time.
	if GameState.trace_active and not combat.visible and not get_tree().has_group("line_receipt") and not get_tree().has_group("trace_review"):
		GameState.tick_trace(delta)


# A new day = one CITY WIRE headline + today's district modifier.
func _check_morning_news() -> void:
	if GameState.day == _news_day:
		return
	_news_day = GameState.day
	var m: Dictionary = GameState.daily_modifier()
	_on_toast("%s  /  %s" % [m.name, m.desc], UITheme.GOLD)


func open_relay(i: int) -> void:
	if GameState.is_ui_locked() or Line.ORDER[i] != current_district_id:
		return
	if GameState.trace_active:
		GameState.notify("Lose the trace before making a call.", GameState.COL_WARN)
		return
	var choice: String = GameState.line_history.get(current_district_id, "")
	if not choice.is_empty():
		open_projects(i)
		return
	var reason := Line.block(GameState, i)
	if not reason.is_empty():
		hud.show_dialog([reason])
		return
	var screen := Transmission.new()
	$UILayer.add_child(screen)
	screen.closed.connect(_on_relay_closed)
	screen.visit.connect(follow)
	screen.open(Line.ticket(GameState, i))


func open_projects(i := -1) -> void:
	if GameState.is_ui_locked() or GameState.trace_active: return
	var sheet := preload("res://scripts/nightline/station_office.gd").new()
	$UILayer.add_child(sheet)
	sheet.visit.connect(_visit_station)
	sheet.play_arcade.connect(open_arcade)
	sheet.open(i,hud)


func open_arcade() -> void:
	if GameState.is_ui_locked() or GameState.trace_active or not GameState.line_projects.has("darknet"): return
	var cabinet := preload("res://scripts/nightline/cabinet.gd").new()
	$UILayer.add_child(cabinet)
	cabinet.open()


func open_tide(key := "") -> void:
	if GameState.is_ui_locked(): return
	if GameState.trace_active:
		GameState.notify("Lose the patrol first.",GameState.COL_WARN)
		return
	player.route.stop()
	var page := preload("res://scripts/nightline/tide/backstage.gd").new()
	$UILayer.add_child(page)
	page.visit.connect(follow)
	page.tracking.connect(trail.cancel)
	page.open(current_district_id,key)


func open_bus(point: Area3D = null) -> void:
	if GameState.is_ui_locked() or player.crossing: return
	if GameState.trace_active:
		GameState.notify("Lose the patrol first.",GameState.COL_WARN)
		return
	if point and (not bus_stop or not bus_stop.is_ancestor_of(point) or not player.in_reach(point)): return
	player.route.stop()
	# Stay facing the person we approached. A nearby shop has a larger
	# reach box and would otherwise take their place while we read.
	if point and point.has_meta("bus_rider"): player.route.focus = point
	var page := preload("res://scripts/nightline/bus/timetable.gd").new()
	$UILayer.add_child(page)
	var interview := ""
	if point and point==bus_stop.target and bus_interview.get("zone","")==current_district_id and bus_interview.get("shift",-1)==Service.run(GameState):
		interview = bus_interview.subject
	bus_interview.clear()
	page.open(self,point,"",interview)


func ride_bus(who: String, dest: String) -> void:
	if _on_bus or not bus_stop or not bus_stop.boarding or GameState.last_district!=dest: return
	_on_bus = true
	GameState.lock_ui()
	Audio.sfx("carriage",0.)
	var veil := ColorRect.new()
	veil.name = "NightRide"
	veil.color = Color("071525")
	veil.modulate.a = 0.
	$UILayer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Keep controller input out of the street as well as blocking touch.
	Navigation.push(veil)
	var route: Control
	var old_ink: Color = hud.modulate
	if not GameState.reduced_motion:
		hud.modulate = Color.TRANSPARENT
		route = preload("res://scripts/nightline/bus/ride_strip.gd").new()
		$UILayer.add_child(route)
		route.announce(current_district_id,dest,who)
		await bus_stop.board(player,veil)
		if not _on_bus: return
	player.crossing = false
	go_to(dest,Service.KEY,true)
	Audio.sfx("turnstile",0.)
	if route:
		route.next_stop()
		await bus_stop.land(player,veil)
	else:
		# Enter the new reach volume before enabling crew actions at the stop.
		await get_tree().physics_frame
		if not _on_bus: return
		await get_tree().physics_frame
	if not _on_bus: return
	_on_bus = false
	player.crossing = false
	if route:
		route.queue_free()
		hud.modulate = old_ink
	veil.queue_free()
	GameState.unlock_ui()
	var page := preload("res://scripts/nightline/bus/timetable.gd").new()
	$UILayer.add_child(page)
	page.open(self,null,who)


func open_mail(key := "") -> void:
	if GameState.is_ui_locked() or player.crossing: return
	if GameState.trace_active:
		GameState.notify("Lose the patrol first.",GameState.COL_WARN)
		return
	if key!="" and not player.in_reach(Journey.find(world_container.get_child(0),key)): return
	player.route.stop()
	var page := preload("res://scripts/nightline/shore/post_office.gd").new()
	$UILayer.add_child(page)
	page.visit.connect(follow)
	page.tracking.connect(trail.cancel)
	page.open(self,key)


func _visit_station(zone: String) -> void:
	go_to(zone,"night_line")


func _on_relay_closed(sent: bool) -> void:
	if sent:
		player.refresh_prompt()
		_check_ending.call_deferred()


func _check_ending(replay := false) -> void:
	if GameState.game_beaten and (replay or not GameState.line_ending_seen) and Line.next_stop(GameState) == 6:
		if not GameState.is_ui_locked() and not GameState.trace_active:
			var page := preload("res://scripts/nightline/last_train.gd").new()
			$UILayer.add_child(page)
			page.open()


# Swap the active district, repositioning the player at the named spawn.
# Physical passages require the same explicit action as other fixtures.
# Let the existing router handle challenges and time-critical escapes immediately.
func cross_threshold(entry: Dictionary, arrival := "") -> void:
	if GameState.is_ui_locked() or player.crossing: return
	var origin := current_district_id
	var target: String = entry.target
	var spawn: String = entry.spawn if arrival.is_empty() else arrival
	if not GameState.district_unlocked(target) or crew_boss_blocks_transit(current_district_id,target,GameState.defeated_crew_bosses):
		go_to(target,spawn)
		return
	Audio.sfx(entry.art.cue(),0.)
	if GameState.reduced_motion or GameState.trace_active:
		go_to(target,spawn,true)
		return
	GameState.lock_ui()
	var veil := ColorRect.new()
	veil.name = "Doorway"
	veil.color = Color("071525")
	veil.modulate.a = 0.
	$UILayer.add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await entry.art.enter(player,veil)
	player.crossing = false
	go_to(target,spawn,true)
	var destination := world_container.get_child(0)
	var back: Dictionary = destination.passage_to(origin)
	if not back.is_empty():
		await back.art.emerge(player,veil,destination.spawn_point(entry.spawn))
	player.crossing = false
	veil.queue_free()
	GameState.unlock_ui()


func go_to(district_id: String, spawn_id: String, on_foot := false) -> void:
	if player.crossing: return
	if not DISTRICT_SCENES.has(district_id):
		push_warning("Unknown district: %s" % district_id)
		return
	if not GameState.district_unlocked(district_id):
		GameState.notify("That district is locked.", GameState.COL_WARN)
		return
	# The district's R10T crew boss gates forward travel: you can't leave for a
	# higher-tier district until you've beaten them. They run over and confront
	# you instead of letting you slip out (fight if you're ready, banter if not).
	if crew_boss_blocks_transit(current_district_id, district_id, GameState.defeated_crew_bosses):
		_confront_crew_boss_for_transit(district_id, spawn_id)
		return
	var escaped_trace := GameState.trace_active and current_district_id != "" and district_id != current_district_id
	if escaped_trace:
		GameState.escape_trace()
	if not on_foot and current_district_id != "" and current_district_id != district_id:
		Audio.sfx("travel")
	_load_world(district_id,spawn_id)
	GameState.last_district = "corp_row" if district_id == "corp_datacenter" else district_id
	GameState.quest_changed.emit()
	if GameState.has_save():
		GameState.save_game()


func _refit_platform() -> void:
	# The purchase already committed the profile. Reassemble the new bay
	# around the operator without travelling, spending time or saving twice.
	if current_district_id == "home":
		_load_world("home","",true)


func _load_world(district_id: String, spawn_id: String, refit := false) -> void:
	var keep_record := false
	for child in world_container.get_children():
		if refit and district_id=="home" and child.restored==GameState.platform_stage():
			keep_record = Audio.current_track() in Audio.SCORES
		world_container.remove_child(child)
		child.queue_free()

	var district: Node3D = load(DISTRICT_SCENES[district_id]).instantiate()
	$Player/FillLight.light_color = Color("ac7bd1") if district_id=="low_tide" else Color(.75,.8,1.)
	$Player/FillLight.light_energy = .49 if district_id=="low_tide" else 1.01
	current_district_id = district_id  # set before build() so it can place gig markers
	world_container.add_child(district)
	district.build(self)
	bus_stop = district.get_node_or_null("NightBus")
	if bus_interview.get("zone","")!=district_id: bus_interview.clear()

	if not refit: player.global_position = district.spawn_point(spawn_id)
	_terminus = district.get_node_or_null("TheTrunk")
	if _terminus:
		_frame_terminus()
	elif district_id == "home":
		_street_camera.size = 11.8
		_street_camera.v_offset = .54
	elif district_id in GameData.SIDE_STOPS:
		frame_side_stop()
	else:
		_street_camera.size = _street_width
		_street_camera.v_offset = 0.
	player.reset_proximity()
	player.route.reset(district)
	preload("res://scripts/nightline/tide/company.gd").new().join_street(district,player,district_id)
	trail.enter(district,district_id)
	GameState.touch_vector = Vector2.ZERO
	var score: String = DISTRICT_MUSIC.get(district_id,"city")
	var room: String = DISTRICT_AMBIENCE.get(district_id,"")
	if district_id == "home":
		if GameState.platform_stage() >= 1: room = "rectifier"
		# The restored platform gets its celebratory record on refit.
		# On arrival, the post office always has its own theme.
		if refit and GameState.platform_stage() >= 2: score = "orchid"
		if keep_record: score = Audio.current_track()
		if district.deck: district.deck.display(score)
	Audio.music(score)
	Audio.ambience(room)
	_day_t = -1.
	_update_daylight()


func follow(task: Dictionary) -> void:
	if GameState.is_ui_locked() or task.is_empty():
		return
	if task.key!=Service.KEY: bus_interview.clear()
	match task.key:
		"projects":
			open_projects()
			return
		"bells":
			trail.book()
			return
		"bell":
			trail.listen()
			return
		"loadout":
			hud.show_loadout()
			return
		"ending":
			_check_ending(true)
			return
		"escape":
			go_to(task.zone, "fast_travel")
			return
	if current_district_id != task.zone:
		go_to(task.zone, "fast_travel")
		if current_district_id != task.zone:
			return
		# Let reach volumes settle on arrival. A cross-town trip never
		# activates a purchase, confrontation or job on arrival.
		await get_tree().physics_frame
		await get_tree().physics_frame
		if GameState.is_ui_locked() or current_district_id != task.zone:
			return
		_guide(task.key, false)
	else:
		_guide(task.key, true)


func _guide(key: String, may_open: bool) -> void:
	var dest := Journey.find(world_container.get_child(0),key)
	if not dest:
		GameState.notify("That destination has changed. Check the map.", GameState.COL_WARN)
		return
	if dest == player._current:
		if may_open and not player.route.walking:
			# The objective and action share an exact target. Opening a menu
			# never accepts a job or spends money on the player's behalf.
			if Journey.opens_menu(key,dest):
				player.try_interact()
			else:
				player.refresh_prompt()
		return
	if not player.walk_to(dest):
		GameState.notify("Path blocked. Move a step and try again.",GameState.COL_WARN)


func do_sleep() -> void:
	if GameState.is_ui_locked(): return
	if GameState.trace_active:
		GameState.notify("Leave the district before you sleep.",GameState.COL_BAD)
		return
	var page := preload("res://scripts/nightline/nightstand.gd").new()
	$UILayer.add_child(page)
	page.open(hud)


func use_desk() -> void:
	if GameState.has_computer:
		terminal.open()
	else:
		hud.show_dialog([
			"An empty desk with a laptop-shaped hole in your life.",
			"Patch in the Plaza and the Market pawn shop both sell a used laptop for $%d." % GameData.UPGRADES["used_laptop"]["price"],
		])


func open_shop() -> void:
	shop.open()


func open_pet_shop() -> void:
	hud.show_pet_shop()


# Drop into a turn-based fight against a GameData.ENEMIES id (G6).
func start_combat(enemy_id: String) -> void:
	combat.start(enemy_id)


func start_street_combat(enemy_id: String) -> void:
	if enemy_id == "r10t":
		_on_toast("// UNKNOWN SIGNAL converging on your position...", GameState.COL_BAD)
	else:
		_on_toast("AMBUSH — %s makes contact." % GameData.ENEMIES[enemy_id].name, GameState.COL_BAD)
	var friend := preload("res://scripts/nightline/shore/rounds.gd").companion(GameState,current_district_id)
	combat.start(enemy_id,friend)


# --- district crew bosses (set-trigger mini-bosses) ---------------------------

# Challenge from within reach. Even when a rival intercepts a trip, the
# player can review a new loadout and back out before risking anything.
func challenge_crew_boss(crew_id: String) -> void:
	if GameState.crew_boss_defeated(crew_id):
		return
	show_challenge(crew_id)


func show_challenge(id: String, pending: Dictionary = {}) -> void:
	if GameState.is_ui_locked() or not GameData.ENEMIES.has(id):
		return
	if GameState.trace_active:
		GameState.notify("Lose the trace before a duel.",GameState.COL_WARN)
		return
	player.route.stop()
	var screen := preload("res://scripts/nightline/showdown.gd").new()
	$UILayer.add_child(screen)
	screen.decided.connect(func(accepted: bool) -> void:
		if accepted:
			_pending_transit = pending
			start_combat(id))
	screen.open(id)


# Whether `from`'s undefeated crew boss should block travel to `to`. Pure so the
# rule (boss alive + moving to a strictly higher-tier district) is unit-testable.
static func crew_boss_blocks_transit(from: String, to: String, defeated_crew_bosses: Array = []) -> bool:
	var crew := GameData.transit_guard(from,to)
	return crew!="" and crew not in defeated_crew_bosses


# Stage the forced exit confrontation: the boss runs to the player, then either
# the fight starts (with the attempted trip queued to resume on a win) or they
# block the exit with level-up banter if the player isn't ready yet.
func _confront_crew_boss_for_transit(to: String, spawn_id: String) -> void:
	var crew := GameData.transit_guard(current_district_id,to)
	if crew == "":
		return
	if GameState.is_ui_locked() or GameState.trace_active:
		return
	var district: Node = world_container.get_child(0) if world_container.get_child_count() > 0 else null
	var pending := {"to":to,"spawn":spawn_id}
	if district != null and district.has_method("run_crew_boss_to_player") and not GameState.reduced_motion:
		player.route.stop()
		GameState.lock_ui()
		district.run_crew_boss_to_player(func() -> void:
			GameState.unlock_ui()
			show_challenge(crew,pending))
	else:
		show_challenge(crew,pending)


func _on_combat_closed(enemy_id: String, outcome: String) -> void:
	var district := world_container.get_child(0) if world_container.get_child_count() > 0 else null
	if district != null and district.has_method("resolve_street_encounter"):
		district.resolve_street_encounter(enemy_id, outcome)
	GameState.quest_changed.emit()
	# A forced exit fight: on a win, resume the trip the boss interrupted; any
	# other result drops it (you stay put until you beat them).
	if not _pending_transit.is_empty():
		var pending: Dictionary = _pending_transit
		_pending_transit = {}
		var blocker := GameData.transit_guard(current_district_id,pending.to)
		if outcome == "win" and enemy_id == blocker:
			call_deferred("go_to", pending.to, pending.spawn)


# --- street encounters (G6 phase 3) -------------------------------------------

const NO_ENCOUNTER_DISTRICTS := ["home", "corp_datacenter", "low_tide", "kite_pier"]
const ENCOUNTER_COOLDOWN := 2  # safe travels after any fight

# Background music per district (track files in assets/audio/music/).
const DISTRICT_MUSIC := {
	"home":"postmark", "plaza":"turnstiles", "market":"red_envelopes", "underpass":"undertow",
	"corp_row":"carbon_copy", "darknet":"phosphor", "drowned_quarter":"float_lights",
	"corp_datacenter":"cold_storage",
	"low_tide":"afterimage", "kite_pier":"skywire",
}

const DISTRICT_AMBIENCE := {
	"home":"seep", "plaza":"bazaar", "market":"bazaar", "underpass":"seep",
	"corp_row":"rectifier", "darknet":"bazaar", "drowned_quarter":"seep",
	"corp_datacenter":"rectifier",
}

var _enc_rng := RandomNumberGenerator.new()
var _travels_since_combat := 99  # high so the first trip out can spring one
# A trip a crew boss interrupted at the exit ({to, spawn}); resumed on a win.
var _pending_transit := {}


# Roll for a hostile street NPC to spawn in the district. The fight itself only
# starts when the player collides with/touches that NPC.
func roll_street_encounter(district_id: String) -> String:
	_travels_since_combat += 1
	if GameState.line_started and (not GameState.crew_boss_defeated("byte_bully") or district_id in ["darknet", "drowned_quarter"]):
		return ""
	if district_id in NO_ENCOUNTER_DISTRICTS or GameState.trace_active or GameState.is_ui_locked():
		return ""
	if _travels_since_combat < ENCOUNTER_COOLDOWN:
		return ""
	var enemy_id := roll_encounter(
		GameState.status_index(), GameState.heat, GameState.r10t_beaten,
		GameState.combat_stats().attack, _enc_rng)
	if enemy_id == "":
		return ""
	_travels_since_combat = 0
	return enemy_id


# Pure encounter decision (no node/GameState deps, so it's unit-testable).
# Returns a GameData.ENEMIES id, or "" for no fight. Crew bosses are NOT rolled
# here — each district places its boss as a set-trigger encounter and gates
# forward travel on them (see _spawn_crew_boss / crew_boss_blocks_transit). This
# rolls the generic street filler (script kiddies, corner crackers) only.
static func roll_encounter(status_idx: int, heat: int, r10t_beaten: bool, attack: int,
		rng: RandomNumberGenerator) -> String:
	if attack < 3 or status_idx < 1:
		return ""  # no real offense, or too green to be worth ambushing
	# R10T no longer roams as a random street boss — his whole arc is the café
	# duel (Darknet) → the rematch + Deep Marrow gauntlet (Drowned Quarter), which
	# is where the R10T Root Key drops now. See darknet_3d / drowned_quarter_3d.
	var chance := 0.10 + 0.20 * (heat / 100.0)  # heat makes the street meaner
	if rng.randf() > chance:
		return ""
	var pool := ["script_kid"]
	if status_idx >= 2:  # the tougher runner shows up once you're climbing
		pool.append("street_hacker")
		pool.append("street_hacker")
	return pool[rng.randi() % pool.size()]


func show_work_source(source_id: String) -> void:
	hud.work_ui.show_source(source_id)


func show_jobs(board: String = "plaza") -> void:
	hud.show_jobs(board)


func open_apartments() -> void:
	hud.show_apartments()


func open_furnish() -> void:
	hud.show_furnish()


func open_contracts() -> void:
	hud.show_contracts()


func show_cryptogram_clue(id: String) -> void:
	var clue := GameData.cryptogram_clue(id)
	if clue.is_empty():
		return
	GameState.solve_cryptogram(id)
	hud.show_dialog([
		str(clue.title),
		"CIPHER: %s" % str(clue.encoded),
		"HINT: %s" % str(clue.hint),
		"DECODED: %s" % str(clue.plain),
		"Fragments decoded: %d/%d" % [GameState.solved_cryptograms.size(), GameData.CRYPTOGRAM_CLUES.size()],
	])


func open_quests() -> void:
	hud.show_quests()


func open_favors() -> void:
	hud.show_favors()


func open_goods() -> void:
	hud.show_goods()


func talk_wanderer(npc_name: String) -> void:
	hud.show_dialog([NpcDialogs.wanderer_line(npc_name)])


func talk_npc(id: String) -> void:
	if NpcDialogs.needs_confirmation(id):
		var accept: String = {"vex":"Sell data","tess":"Train","marlowe":"Pay","ozark":"Deliver","sparks":"Sell parts"}.get(id,"Accept")
		hud.show_confirm_dialog(NpcDialogs.lines_for(id), accept, "Back",
				func() -> void: hud.show_dialog(NpcDialogs.confirm_lines_for(id)))
	else:
		hud.show_dialog(NpcDialogs.lines_for(id))


# Hard jolt when you get TRACED — the one moment that deserves violence.
func _shake_camera() -> void:
	if GameState.reduced_motion:
		return
	var cam: Camera3D = player.get_node("Camera3D")
	var base := cam.position
	var shake := create_tween()
	for i in 6:
		shake.tween_property(cam, "position",
				base + Vector3(randf_range(-0.2, 0.2), randf_range(-0.14, 0.14), 0), 0.04)
	shake.tween_property(cam, "position", base, 0.07)


func _weather() -> void:
	rain.strength = Weather.intensity(current_district_id)
	rain.sunrise(GameState.daybreak and current_district_id in Weather.OUTDOORS)
	Audio.rainfall(rain.strength > 0,rain.strength)


func _update_daylight() -> void:
	var t := 1.0 - float(GameState.energy) / maxf(1.0, float(GameState.max_energy))
	if absf(t - _day_t)<.01 and _sunrise == GameState.daybreak and _weather_day==GameState.day:
		if _sunrise: _weather()
		return
	var arriving := _day_t < 0.
	_day_t = t
	_weather_day = GameState.day
	_sunrise = GameState.daybreak
	_weather()
	var start := DAYBREAK if _sunrise else DUSK
	var finish := NIGHT
	if _sunrise: t = 0.
	elif t>.69:
		start = NIGHT
		finish = BLUE_HOUR
		t = smoothstep(.69,1.,t)
	else: t = smoothstep(0.,.69,t)
	var env: Environment = $WorldEnvironment.environment
	var sun: DirectionalLight3D = $Sun
	if _day_tween and _day_tween.is_valid():
		_day_tween.kill()
	if current_district_id=="low_tide":
		env.background_color = Color("07071b")
		env.ambient_light_color = Color("867aff")
		env.ambient_light_energy = .635
		sun.light_color = Color("cd8cff")
		sun.light_energy = .384
		return
	if current_district_id == "home":
		var tier := GameState.platform_stage()
		env.background_color = Color("050e1d")
		env.ambient_light_color = Color("538299") if not tier else Color("8ba3bf")
		env.ambient_light_energy = 1.18 if not tier else 1.42
		sun.light_color = Color("90caea") if not tier else Color("ffce94")
		sun.light_energy = .84 if not tier else 1.18
		return
	_day_tween = create_tween().set_parallel(true)
	var duration := 0. if GameState.reduced_motion or arriving else 1.2
	_day_tween.tween_property(env, "ambient_light_color", start.amb.lerp(finish.amb, t), duration)
	_day_tween.tween_property(env, "ambient_light_energy", lerpf(start.amb_e, finish.amb_e, t), duration)
	_day_tween.tween_property(env, "background_color", start.bg.lerp(finish.bg, t), duration)
	_day_tween.tween_property(sun, "light_color", start.sun.lerp(finish.sun, t), duration)
	_day_tween.tween_property(sun, "light_energy", lerpf(start.sun_e, finish.sun_e, t), duration)


func _on_toast(text: String, color: Color) -> void:
	if hud.has_method("add_feed_message"):
		hud.add_feed_message(text, color)


func review_trace() -> void:
	if not GameState.trace_active or GameState.is_ui_locked(): return
	player.route.stop()
	var out := "plaza" if current_district_id=="home" else "home"
	var page := preload("res://scripts/nightline/trace_review.gd").new()
	$UILayer.add_child(page)
	page.chosen.connect(func(action: String) -> void:
		if not GameState.trace_active or GameState.is_ui_locked(): return
		if action == "fight": start_combat("tracker_unit")
		elif action == "escape": go_to(out,"fast_travel"))
	page.open(hud,out)


func _on_trace_started(_reason: String, _seconds: float) -> void:
	player.route.stop()
	var receipt := get_tree().get_first_node_in_group("line_receipt")
	if receipt:
		await receipt.closed
		if not GameState.trace_active or not is_inside_tree():
			return
	_shake_camera()
	if terminal.visible:
		terminal.close_terminal()
	if shop.visible:
		shop.close_shop()
	if hud.has_method("close_blocking_ui"):
		hud.close_blocking_ui()
	_on_toast("TRACE ACTIVE — LEAVE THE DISTRICT", GameState.COL_BAD)
	var district := world_container.get_child(0) if world_container.get_child_count() > 0 else null
	if district != null and district.has_method("add_trace_pressure"):
		district.add_trace_pressure()


# Trace over (escaped, fought off, or busted) — pull the cop pressure from the
# current district so the streets settle.
func _on_trace_cleared(_escaped: bool) -> void:
	_check_ending.call_deferred()
	var district := world_container.get_child(0) if world_container.get_child_count() > 0 else null
	if district != null and district.has_method("_clear_police_pressure"):
		district._clear_police_pressure()


# Refresh a resident's job and ordinary conversation without leaving town.
func _on_jobs_changed() -> void:
	var district := world_container.get_child(0) if world_container.get_child_count() > 0 else null
	if district != null and district.has_method("refresh_job_markers"):
		district.refresh_job_markers()
		player.refresh_prompt()


func _on_busted() -> void:
	# A tracker loss is already explained and settled in the result panel.
	if combat.visible: return
	_shake_camera()
	if terminal.visible:
		terminal.close_terminal()
	if shop.visible:
		shop.close_shop()
	if hud.has_method("close_blocking_ui"):
		hud.close_blocking_ui()
	hud.show_dialog([
		"CARRIER LOST — you got traced.",
		"The patrol took half your cash and bots. You have $%d and %d bots left." % [GameState.cash,GameState.botnet_size],
		"Lay low. Sleeping lowers your Heat.",
	])
