extends Control
## Used by both operator creation and the pawn shop fitting room.
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Model := preload("res://assets/iso/characters/char_player.tscn")
var _model: Node3D
var _camera: Camera3D
var _arrows: Array[Button] = []
var _close_up := false
var _finger := -1
var _dial_view: Control


func open(stack: VBoxContainer, backdrop := 0) -> void:
	var stage := self
	stage.custom_minimum_size.y = 274
	stage.size_flags_vertical = SIZE_EXPAND_FILL
	stage.clip_contents = true
	stack.add_child(stage)
	var wall := Print.image(stage, Print.scene(backdrop))
	wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wall.modulate = Color(.34,.36,.63)
	_dial_view = Control.new()
	_dial_view.mouse_filter = MOUSE_FILTER_IGNORE
	stage.add_child(_dial_view)
	_dial_view.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_dial_view.draw.connect(_dial.bind(_dial_view))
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
	_platform(booth,.064,-.048,.57,"192446",.12)
	_platform(booth,.012,-.037,.574,"16eaea",.9)
	_platform(booth,.014,-.009,.544,"2d4771",.18)
	_model = Model.instantiate()
	# The street rig normally starts its idle loop on entering the tree.
	if GameState.reduced_motion:
		_model.get_node("AnimationPlayer").autoplay = ""
	booth.add_child(_model)
	_model.rotation.y = -.37
	Art.brackets(stage, UITheme.MINT, 9.)
	stage.gui_input.connect(_spin)
	resized.connect(_frame_model)
	for sign in [-1, 1]:
		var move := Print.button(stage, "‹" if sign == -1 else "›", _turn.bind(sign), false, 82)
		move.name = "TurnLeft" if sign == -1 else "TurnRight"
		move.accessibility_name = "Turn left" if sign == -1 else "Turn right"
		move.add_theme_font_size_override("font_size", 47)
		Print.ink(move,UITheme.MINT)
		move.custom_minimum_size.x = 78
		move.set_anchors_preset(Control.PRESET_CENTER_LEFT if sign == -1 else Control.PRESET_CENTER_RIGHT)
		move.offset_left = 16. if sign == -1 else -94.
		move.offset_right = 94. if sign == -1 else -16.
		move.offset_top = -41.
		move.offset_bottom = 41.
		_arrows.append(move)


## The dial is behind the live 3D model. Its two illuminated arcs track
## rotation from drags and quarter turns, with no free-running animation.
func _dial(view: Control) -> void:
	var center := view.size * .5
	var radius := minf(view.size.x*.4,view.size.y*(.56 if _close_up else .45))
	if radius < 10.: return
	view.draw_circle(center,radius,Color(UITheme.INK,.45),true,-1,true)
	view.draw_arc(center,radius-14,0,TAU,104,Color(UITheme.MINT,.19),2.,true)
	view.draw_arc(center,radius+8,0,TAU,104,Color(UITheme.VIOLET,.24),2.,true)
	for i in 48:
		var dir := Vector2.from_angle(i * TAU / 48.)
		view.draw_line(center+dir*(radius-6),center+dir*(radius+(10. if i%4==0 else 0.)), Color(UITheme.PAPER,.38),2.,true)
	for side in 2:
		var angle := _model.rotation.y + PI * side
		var tint := UITheme.CYAN if side == 0 else UITheme.MAGENTA
		for glow: Vector2 in [Vector2(26.,.065),Vector2(11.,.18),Vector2(3.,.96)]:
			view.draw_arc(center,radius,angle-.94,angle+.94,46,Color(tint,glow.y),glow.x,true)
		var pin := center + Vector2.from_angle(angle) * radius
		view.draw_circle(pin,9.,UITheme.INK,true,-1,true)
		view.draw_circle(pin,6.,tint,true,-1,true)
	for x: float in [27.,view.size.x-27.]:
		var sign_x := 1. if x < center.x else -1.
		for i in 9:
			var start := Vector2(x,45+9*i)
			view.draw_line(start,start+Vector2(sign_x*(17 if i%4==0 else 7),0),Color(UITheme.MINT,.72),2.)


func _platform(booth: SubViewport, height: float, y: float, radius: float, pigment: String, light: float) -> void:
	var plinth := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	plinth.mesh = shape
	plinth.material_override = preload("res://scripts/nightline/models.gd").finish(pigment,light)
	plinth.position.y = y
	booth.add_child(plinth)


func close_up(enabled: bool) -> void:
	_close_up = enabled
	_frame_model()
	_dial_view.queue_redraw()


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
	elif (event is InputEventScreenDrag and event.index == _finger) or (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_model.rotation.y += event.relative.x * .012
		_dial_view.queue_redraw()


func _turn(sign: int) -> void:
	_model.rotation.y += sign * PI * .5
	_dial_view.queue_redraw()
