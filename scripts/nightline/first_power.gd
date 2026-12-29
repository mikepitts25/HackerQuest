extends Control
## Opening director. Lives only for an operator with a pending 4B draft.
## Use the same waypoints, route planner and saves as normal street play.
const Power := preload("res://scripts/nightline/power_signal.gd")
const Page := preload("res://scripts/nightline/power_screen.gd")
const Journey := preload("res://scripts/nightline/journey.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Stage := Power.Stage
var power := Power.new()
var page: Page
var _world: Node
var _camera: Camera3D
var _offset := 0.
var _hud_color: Color
var _owns_lock := false
var _busy := false
var _walking := false
var _target: Area3D
var _menu: Control


func _ready() -> void:
	set_physics_process(false)
	if not Power.pending(GameState):
		hide()
		queue_free()
		return
	theme = UITheme.theme()
	z_index = 24
	power.restore(GameState.line_drafts[Power.KEY])
	_world = get_parent().get_parent()
	_world.ready.connect(_open, CONNECT_ONE_SHOT)


func _open() -> void:
	_camera = _world.player.get_node("Camera3D")
	_offset = _camera.v_offset
	_hud_color = _world.hud.modulate
	_world.hud.modulate = Color.TRANSPARENT
	_lock(true)
	_show_page()


func _lock(active: bool) -> void:
	if active == _owns_lock: return
	_owns_lock = active
	if active: GameState.lock_ui()
	else: GameState.unlock_ui()


func _show_page() -> void:
	if page:
		page.hide()
		page.queue_free()
		Audio.stop_radio()
	page = Page.new()
	add_child(page)
	page.build(power)
	page.menu.connect(_pause)
	page.action.connect(_act)
	page.edit.connect(_edit)
	if power.stage in [Stage.ARRIVAL, Stage.PIX]:
		var district: Node3D = _world.world_container.get_child(0)
		_target = Journey.find(district, "repairs" if power.stage == Stage.ARRIVAL else "passage_plaza")
		page.room_tapped.connect(_room_tap)
		page.room.item_rect_changed.connect(_frame_room)
		if _target and power.stage == Stage.ARRIVAL:
			page.room.draw.connect(_bench_lights)
		_frame_room()


func _frame_room() -> void:
	# Place the live operator halfway up the space above the story card.
	if not is_instance_valid(_camera) or size.x < 1.: return
	var y := page.room.get_global_rect().get_center().y
	_camera.v_offset = _offset + (y - size.y * .5) * _camera.size / size.x
	page.room.queue_redraw()


func _bench_lights() -> void:
	# Echo the 0100 capture above the existing repairs waypoint. No changes
	# to the fixture, its interaction, or the later restoration projects.
	var view := page.room
	var at := _camera.unproject_position(_target.global_position + Vector3.UP * 1.65) - view.global_position
	if not Rect2(Vector2.ZERO,view.size).grow(-46.).has_point(at): return
	var skin := UITheme.surface(8, UITheme.INK)
	skin.shadow_size = 0
	skin.border_color = UITheme.LINE
	view.draw_style_box(skin, Rect2(at - Vector2(43,14), Vector2(86,28)))
	for i in 4:
		var dot := at + Vector2.RIGHT * (i - 1.5) * 19.
		if i == 1: view.draw_circle(dot, 12, Color(UITheme.MAGENTA, .26))
		view.draw_circle(dot, 5.5, Color("ff9ec8") if i == 1 else UITheme.LINE, true, -1, true)


func _room_tap(point: Vector2) -> void:
	if _busy or _menu or not is_instance_valid(_target): return
	var foot := _camera.unproject_position(_target.global_position)
	var top := _camera.unproject_position(_target.global_position + Vector3.UP * (1.65 if power.stage == Stage.ARRIVAL else 2.66))
	if point.distance_to(Geometry2D.get_closest_point_to_segment(point, foot, top)) <= 67.:
		_act()
		return
	# Tapping elsewhere moves the operator. Other fixtures keep their usual
	# actions for later, once this first call is complete.
	var aim: Variant = Plane(Vector3.UP, 0).intersects_ray(_camera.project_ray_origin(point), _camera.project_ray_normal(point))
	if aim != null and _world.player.route.plot(_world.player.global_position, aim):
		_walk(_world.player.route.walking)


func _edit(bit: int) -> void:
	if _busy or _menu or not power.editable(bit): return
	power.tap(bit)
	GameState.line_drafts[Power.KEY] = power.snapshot()
	page.refresh()
	Audio.sfx("link", .025)


func _act() -> void:
	if _busy or _menu or page.submit.disabled: return
	_busy = true
	if power.stage in [Stage.ARRIVAL, Stage.PIX] and is_instance_valid(_target):
		if _world.player.walk_to(_target) and _world.player.route.walking:
			_walk(true)
			return
		_walk(false)
	_commit()


func _walk(active: bool) -> void:
	_walking = active
	_lock(not active)
	set_physics_process(active)
	if not active: _world.player.route.stop()


func _physics_process(_delta: float) -> void:
	if power.stage == Stage.ARRIVAL: page.room.queue_redraw()
	if _world.player.route.walking: return
	var reached: bool = _world.player.route.focus == _target or _world.player.in_reach(_target)
	_walk(false)
	if _busy and reached:
		_commit()
	else:
		_busy = false


func _commit() -> void:
	var previous := power.snapshot()
	var before := power.stage
	var blink := power.selected
	power.submit()
	# Publish a transition only after the corresponding save succeeds. A
	# failed write leaves the same switches, reply and action ready to retry.
	if not GameState.commit_reward(_record):
		power.restore(previous)
		page.failed_save()
		_busy = false
		return
	if power.stage == Stage.DONE:
		_depart()
		return
	if before == Stage.BLINK and not GameState.reduced_motion:
		Audio.sfx("link")
		await page.dip(blink)
	if before == power.stage:
		page.refresh()
		if power.tripped:
			Audio.sfx("breaker")
			page.submit.grab_focus(not page.submit.has_focus(true))
		elif not power.written and power.stage == Stage.LOG_OPEN:
			Audio.sfx("breaker")
			page.console.keys[0].grab_focus(not page.submit.has_focus(true))
		else:
			Audio.sfx("hack_fail")
			if before == Stage.BLINK:
				page.console.keys[0].grab_focus()
	else:
		if power.stage == Stage.ONLINE: Audio.sfx("hack_ok")
		elif power.stage == Stage.REPLY: Audio.sfx("carriage")
		elif power.stage == Stage.LOG_OPEN: Audio.sfx("ui_open")
		_show_page()
	_busy = false


func _record(next: Node) -> void:
	if power.stage == Stage.DONE:
		next.line_drafts.erase(Power.KEY)
		next.last_district = "plaza"
	else:
		next.line_drafts[Power.KEY] = power.snapshot()


func _depart() -> void:
	Audio.stop_radio()
	_camera.v_offset = _offset
	_lock(false)
	hide()
	var stairs: Dictionary = _world.world_container.get_child(0).passage_to("plaza")
	await _world.cross_threshold(stairs, "night_line")
	_world.hud.modulate = _hud_color
	queue_free()


func _pause() -> void:
	if _busy or _menu: return
	if _walking: _walk(false)
	_menu = Control.new()
	_menu.name = "PowerPause"
	add_child(_menu)
	_menu.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	Print.background(_menu, Color("03111afa"))
	var stack := Print.column(Print.frame(_menu, 36, 620), 17)
	Print.space(stack, true)
	Print.label(stack, "PLATFORM 4B", 48, UITheme.PAPER, UITheme.DISPLAY)
	Print.label(stack, "You can pick up here, with the same switches and the same signal.", 28, UITheme.TEXT, UITheme.BODY, true)
	var resume := Print.button(stack, "Resume", _resume, true, 88)
	Print.button(stack, "Save and return to title", _leave)
	Print.space(stack, true)
	Navigation.push(_menu, resume)


func _resume() -> void:
	if not _menu: return
	_menu.hide()
	_menu.queue_free()
	_menu = null


func _leave() -> void:
	if _busy: return
	if not GameState.save_game():
		_resume()
		page.failed_save()
		return
	_busy = true
	get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if not page: return
	if _walking and event.is_action("interact"):
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _menu: _resume()
		else: _pause()


func _exit_tree() -> void:
	if not page: return
	_lock(false)
	if is_instance_valid(Audio) and Audio.on_air in ["call", "sister"]: Audio.stop_radio()
