extends Node
## A page owns input until it is hidden or removed. The street stays in movement
## mode until Tab or the D-pad is used. Touch goes straight back to movement.
## Never acquire a GameState lock here. Pages also run during title and setup.
var _pages: Array[Control] = []
var _preferred := {}
var _remembered := {}
var _street: Control
var browsing := false
var _pointing := true
var _pending_selection: WeakRef


func _ready() -> void:
	get_viewport().gui_focus_changed.connect(_remember)


func page() -> Control:
	return null if _pages.is_empty() else _pages.back()


func push(scope: Control, entry: Control = null, street := false) -> void:
	if not scope in _pages:
		if street:
			_street = scope
			browsing = false
		if page():
			_mode(page(),false)
		_pages.append(scope)
		if not scope.visibility_changed.is_connected(_visibility.bind(scope)):
			scope.visibility_changed.connect(_visibility.bind(scope))
			scope.tree_exiting.connect(_remove.bind(scope))
		_mode(scope,true)
	if entry is Container: entry = first_action(entry)
	if entry:
		_preferred[scope] = weakref(entry)
	_restore.call_deferred()


func _mode(scope: Control, active: bool) -> void:
	var accepts_keys := active and (scope != _street or browsing)
	scope.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_ENABLED if accepts_keys else Control.FOCUS_BEHAVIOR_DISABLED
	scope.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_ENABLED if active else Control.MOUSE_BEHAVIOR_DISABLED


func _visibility(scope: Control) -> void:
	if not scope.is_visible_in_tree():
		_remove(scope)


func _remove(scope: Control) -> void:
	if scope not in _pages: return
	var current := page() == scope
	_pages.erase(scope)
	_preferred.erase(scope)
	_remembered.erase(scope)
	if scope == _street:
		browsing = false
		_street = null
	if current and page() and page().is_inside_tree():
		_mode(page(),true)
		_restore.call_deferred()


func _remember(item: Control) -> void:
	if not page() or not page().is_ancestor_of(item): return
	_remembered[page()] = weakref(item)
	if not item.focus_exited.is_connected(_lost):
		item.focus_exited.connect(_lost,CONNECT_ONE_SHOT)


func _lost() -> void:
	# Merchants, action trays and receipts replace their rows in the same frame.
	_restore.call_deferred()


func _selectable(item: Control) -> bool:
	return is_instance_valid(item) and item.is_visible_in_tree() and not item.is_queued_for_deletion() \
		and item.get_focus_mode_with_override() == Control.FOCUS_ALL \
		and not (item is BaseButton and item.disabled)


func first_action(scope: Control) -> Control:
	for child in scope.get_children():
		if child is Control and child.is_visible_in_tree() and not child.is_queued_for_deletion():
			if _selectable(child): return child
			var nested := first_action(child)
			if nested: return nested
	return null


func _restore(force := false) -> void:
	var scope := page()
	if not scope or not scope.is_inside_tree() or not scope.is_visible_in_tree(): return
	if scope == _street and not browsing: return
	var current := get_viewport().gui_get_focus_owner()
	if not force and _selectable(current) and scope.is_ancestor_of(current): return
	var item: Control
	for history: Dictionary in [_remembered,_preferred]:
		if not history.has(scope): continue
		var candidate: Control = history[scope].get_ref()
		if _selectable(candidate) and scope.is_ancestor_of(candidate):
			item = candidate
			break
	if not item: item = first_action(scope)
	if item:
		item.grab_focus(_pointing)
		# ScrollContainer can follow a tall, still-wrapping label to a
		# temporary offset. Recheck once when the containers have settled.
		_pending_selection=weakref(item)
		if not get_tree().process_frame.is_connected(_reveal):
			get_tree().process_frame.connect(_reveal,CONNECT_ONE_SHOT)


func _reveal() -> void:
	var item: Control = _pending_selection.get_ref()
	_pending_selection=null
	if not _selectable(item) or get_viewport().gui_get_focus_owner()!=item: return
	var holder := item.get_parent()
	while holder and not holder is ScrollContainer:
		holder = holder.get_parent()
	if not holder is ScrollContainer: return
	var bounds: Rect2 = holder.get_global_rect()
	var target := item.get_global_rect()
	if bounds.grow(1.).encloses(target): return
	if target.end.y+holder.scroll_vertical<=bounds.end.y: holder.scroll_vertical=0
	else: holder.ensure_control_visible(item)


func _input(event: InputEvent) -> void:
	if not page(): return
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		if event.is_pressed():
			_pointing = true
			if browsing:
				browsing = false
				if page() == _street: _mode(_street,true)
		return
	if not (event is InputEventKey or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo():
		return
	_pointing = false
	var shoulder: bool = event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]
	if page() == _street:
		if not browsing:
			if not (event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev") \
					or shoulder or (event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT])):
				return
			browsing = true
			_mode(_street,true)
			_restore()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("ui_cancel"):
			browsing = false
			_mode(_street,true)
			get_viewport().set_input_as_handled()
			return
	var next := event.is_action_pressed("ui_focus_next")
	var prev := event.is_action_pressed("ui_focus_prev")
	if shoulder or next or prev:
		_cycle(prev or (shoulder and event.button_index == JOY_BUTTON_LEFT_SHOULDER))
		get_viewport().set_input_as_handled()


func _cycle(reverse: bool) -> void:
	var item := get_viewport().gui_get_focus_owner()
	if not item:
		_restore()
		return
	# The engine considers disabled buttons valid Tab neighbours. Stop the
	# search on a loop, and never jump to a previous page under the modal.
	var visited := {}
	while item and not item in visited:
		visited[item] = true
		item = item.find_prev_valid_focus() if reverse else item.find_next_valid_focus()
		if item and page().is_ancestor_of(item) and _selectable(item):
			item.grab_focus()
			return


## Short rows can be much closer to a wide text input above or below than
## the neighbouring button. Keep left/right within that row.
func horizontal(row: HBoxContainer) -> void:
	var buttons := row.get_children().filter(func(node: Node) -> bool:
		return node is Button and not node.disabled and node.visible)
	for index in buttons.size():
		var item: Button = buttons[index]
		item.focus_neighbor_left = item.get_path_to(buttons[maxi(0,index-1)])
		item.focus_neighbor_right = item.get_path_to(buttons[mini(index+1,buttons.size()-1)])
