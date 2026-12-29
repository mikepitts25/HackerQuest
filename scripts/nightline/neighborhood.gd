extends Control
## A page above the station list. The underlying map owns the one HUD lock.
## All pin presses are previews. Only Walk asks the live player to move.
signal walk_requested(place: Area3D, key: String)
const Print := preload("res://scripts/nightline/print.gd")
const Plan := preload("res://scripts/nightline/street_plan.gd")
const Line := preload("res://scripts/nightline/line.gd")
var _scene: Node
var _zone: String
var _book := {}
var _tabs := {}
var _plan := Plan.new()
var _group := ""
var _current := {}
var _picture: TextureRect
var _title: Label
var _note: Label
var _walk: Button
var _distance: Label
var _closing := false


func open(scene: Node, book: Dictionary, task: Dictionary, stations: Control) -> void:
	name = "WalkingMap"
	add_to_group("route_preview")
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 20
	_scene = scene
	_book = book
	_zone = scene.current_district_id
	var district: Node3D = scene.world_container.get_child(0)
	Print.background(self)
	var stack := Print.column(Print.frame(self,22,810),14)
	var bar := Print.row(stack)
	Print.label(bar,GameData.DISTRICTS[_zone].name.to_upper(),46,UITheme.PAPER,UITheme.DISPLAY,true)
	var back := Print.button(bar,"Station list",_close)
	back.name = "StationList"
	var tabs := Print.row(stack)
	tabs.visible = _book.size() > 1
	_group = _book.keys()[0]
	var first := 0
	for group: String in _book:
		var btn := Print.button(tabs,group,_select.bind(group))
		btn.name = "Map"+group
		btn.size_flags_horizontal = SIZE_EXPAND_FILL
		_tabs[group] = btn
		if task.get("zone","") == _zone:
			for i in book[group].size():
				if book[group][i].key == task.get("key",""):
					first = i
					_group = group
	Navigation.horizontal(tabs)
	_plan.custom_minimum_size.y = 356.
	_plan.size_flags_vertical = SIZE_EXPAND_FILL
	stack.add_child(_plan)
	_plan.mount(district,scene.player.global_position,scene.get_node_or_null("StreetPreview")!=null)
	_plan.picked.connect(_preview)
	var line := Print.row(stack)
	Print.label(line,"Tap a place to preview the walk",24,UITheme.MUTED,UITheme.BODY,true)
	_distance = Print.label(line,"",25,UITheme.GOLD,UITheme.HEAD)
	var card := Print.row(Print.box(stack,UITheme.GLASS,14,UITheme.GOLD),14)
	_picture = Print.image(card,Print.scene(0),Vector2(103,103))
	_picture.size_flags_vertical = SIZE_SHRINK_CENTER
	var info := Print.column(card,4)
	info.custom_minimum_size.y = 107.
	_title = Print.label(info,"",31,UITheme.PAPER,UITheme.STRONG,true)
	_note = Print.label(info,"",24,UITheme.TEXT,UITheme.BODY,true)
	_walk = Print.button(stack,"Walk",_go,true,92)
	_walk.name = "StartWalk"
	_select(_group,first)
	stations.visibility_changed.connect(_close,CONNECT_ONE_SHOT)
	Navigation.push(self,_tabs[_group] if tabs.visible else _plan._pins[0])


func _select(group: String, first := 0) -> void:
	if _closing: return
	_group = group
	for k: String in _tabs:
		var button: Button = _tabs[k]
		if k==group:
			Print.paint(button, UITheme.MINT)
		else:
			for style in ["normal","hover","pressed"]: button.remove_theme_stylebox_override(style)
			for color in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
				button.remove_theme_color_override(color)
	_plan.populate(_book[group])
	_preview(first)


func _valid() -> bool:
	var place: Variant = _current.get("area")
	return is_instance_valid(place) and place.is_inside_tree() and place.is_visible_in_tree() and not place.is_queued_for_deletion() \
		and not place.get_parent().is_queued_for_deletion() and _scene.current_district_id==_zone \
		and _scene.world_container.is_ancestor_of(place) and not GameState.trace_active


func _preview(index: int) -> void:
	if _closing: return
	_current = _book[_group][index]
	if not _valid():
		_close()
		return
	var spot: Area3D = _current.area
	var player: CharacterBody3D = _scene.player
	var here: bool = player.in_reach(spot)
	var path := PackedVector3Array()
	if not here:
		path = player.route.preview(player.global_position,spot.global_position,spot)
	_plan.mark(index,path)
	var length := 0.0
	var last := player.global_position
	for point in path:
		length += point.distance_to(last)
		last = point
	_distance.text = "IN REACH" if here else ("%d M" % ceili(length) if not path.is_empty() else "NO PATH")
	_title.text = _current.title
	_note.text = _current.note
	if _zone=="home" or _current.key=="passage_home": _picture.texture = Print.tile(Print.Platform,GameState.platform_stage(),2)
	else: _picture.texture = Print.face(_current.face) if _current.face!="" else Print.scene(Line.ORDER.find(_zone))
	_walk.disabled = not here and path.is_empty()
	_walk.text = "Already here    /    Return to street" if here else "Walk here"
	if _current.key in spot.job_ids and _current.key!=GameState.tracked_job:
		_walk.text = "Track this job" if here else "Track job and walk"


func _go() -> void:
	if _closing: return
	if not _valid():
		_close()
		return
	var area: Area3D = _current.area
	_close()
	walk_requested.emit(area,_current.key)


func _input(event: InputEvent) -> void:
	if not _closing and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if _closing: return
	_closing = true
	hide()
	queue_free()
