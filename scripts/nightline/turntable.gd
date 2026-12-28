extends Control
## Used by both operator creation and the pawn shop fitting room.
const Print := preload("res://scripts/nightline/print.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Model := preload("res://assets/iso/characters/char_player.tscn")
var _model: Node3D
var _camera: Camera3D
var _arrows: Array[Button] = []
var _close_up := false
var _finger := -1


func open(stack: VBoxContainer, backdrop := 0) -> void:
	var stage := self
	stage.custom_minimum_size.y = 274
	stage.size_flags_vertical = SIZE_EXPAND_FILL
	stage.clip_contents = true
	stack.add_child(stage)
	var wall := Print.image(stage, Print.scene(backdrop))
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wall.modulate = Color(.34,.48,.56)
	var target := SubViewportContainer.new()
	target.stretch = true
	target.mouse_filter = MOUSE_FILTER_IGNORE
	stage.add_child(target)
	target.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var booth := SubViewport.new()
	booth.transparent_bg = true
	booth.own_world_3d = true
	booth.msaa_3d = Viewport.MSAA_4X
	target.add_child(booth)
	_camera = Operator.light_booth(booth)
	var plinth := MeshInstance3D.new()
	plinth.mesh = CylinderMesh.new()
	plinth.mesh.top_radius = .57
	plinth.mesh.bottom_radius = .57
	plinth.mesh.height = .08
	plinth.material_override = preload("res://scripts/nightline/models.gd").finish("256376", .33)
	plinth.position.y = -.049
	booth.add_child(plinth)
	_model = Model.instantiate()
	# The street rig normally starts its idle loop on entering the tree.
	if GameState.reduced_motion:
		_model.get_node("AnimationPlayer").autoplay = ""
	booth.add_child(_model)
	_model.rotation.y = -.37
	stage.gui_input.connect(_spin)
	resized.connect(_frame_model)
	for sign in [-1, 1]:
		var move := Print.button(stage, "‹" if sign == -1 else "›", _turn.bind(sign), false, 82)
		move.name = "TurnLeft" if sign == -1 else "TurnRight"
		move.accessibility_name = "Turn left" if sign == -1 else "Turn right"
		move.add_theme_font_size_override("font_size", 40)
		move.custom_minimum_size.x = 78
		move.set_anchors_preset(Control.PRESET_CENTER_LEFT if sign == -1 else Control.PRESET_CENTER_RIGHT)
		move.offset_left = 16. if sign == -1 else -94.
		move.offset_right = 94. if sign == -1 else -16.
		move.offset_top = -41.
		move.offset_bottom = 41.
		_arrows.append(move)


func close_up(enabled: bool) -> void:
	_close_up = enabled
	_frame_model()


func _frame_model() -> void:
	if size.x <= 0 or size.y <= 0: return
	# In close-up, the widest hairstyles extend past the ears. Keep the
	# arrows below the hair and leave a gap above the full-body button.
	var middle := size.y * .5
	if _close_up:
		middle = maxf(middle, minf(size.y * .70, size.y - 146.))
	for arrow in _arrows:
		arrow.position.y = roundf(middle - arrow.size.y * .5)
	_camera.size = maxf(1.045, 1.42 / size.aspect()) if _close_up else maxf(1.77, 1.25 / size.aspect())
	_camera.look_at(Vector3(0,1.04 if _close_up else .71,0))


func _spin(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch:
		if event.pressed and _finger < 0: _finger = event.index
		elif not event.pressed and event.index == _finger: _finger = -1
	elif event is InputEventScreenDrag and event.index == _finger:
		_model.rotation.y += event.relative.x * .012
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_model.rotation.y += event.relative.x * .012


func _turn(sign: int) -> void:
	_model.rotation.y += sign * PI * .5
