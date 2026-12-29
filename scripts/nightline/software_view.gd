extends TextureRect
## A small, separate 3D surface for the iOS simulator's CPU rasterizer.
## Keep the normal camera current for projection and tap targeting. Scaling
## the main 3D viewport would still post-process a full-size target on GLES.
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _follow: Camera3D
var _width := 232


func install(parent: Node3D, source: Camera3D) -> void:
	_follow = source
	name = "StreetPreview"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_view)
	_view.world_3d = parent.get_world_3d()
	_view.handle_input_locally = false
	_view.gui_disable_input = true
	_camera.projection = source.projection
	_camera.keep_aspect = source.keep_aspect
	_camera.size = source.size
	_camera.far = source.far
	_camera.near = source.near
	_view.add_child(_camera)
	texture = _view.get_texture()
	_resize()
	resized.connect(_resize)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_process(0.0)
	_arrival(parent)


func _arrival(parent: Node) -> void:
	# The simulator may spend seconds compiling its first street shaders. Wait
	# for a full draw of the small camera before exposing the new texture.
	var print_tools := preload("res://scripts/nightline/print.gd")
	var veil := Control.new()
	parent.get_node("UILayer").add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# This page hides the unfinished frame from the player, but the
	# low-resolution camera still needs to draw underneath it.
	print_tools.background(veil).remove_from_group("full_page_background")
	var card := print_tools.column(print_tools.frame(veil),18)
	print_tools.space(card,true)
	print_tools.label(card,"TRAIN  09     /     NIGHT  LINE",26,UITheme.GOLD,UITheme.HEAD)
	var at := preload("res://scripts/nightline/line.gd").ORDER.find(GameState.last_district)
	var art := print_tools.scene(maxi(0,at))
	if GameState.last_district=="home":
		art = print_tools.tile(print_tools.Platform,GameState.platform_stage(),2)
	print_tools.image(card,art,Vector2(0,352))
	print_tools.label(card,"ARRIVING",60,UITheme.PAPER,UITheme.DISPLAY)
	print_tools.space(card,true)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	veil.queue_free()


func _resize() -> void:
	if size.x > 0.0:
		_view.size = Vector2i(_width,roundi(size.y*_width/size.x))


func set_covered(covered: bool) -> void:
	if visible == (not covered):
		return
	visible = not covered
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED if covered else SubViewport.UPDATE_ALWAYS


func _process(_delta: float) -> void:
	if visible:
		_camera.global_transform = _follow.global_transform
		_camera.size = _follow.size
		_camera.v_offset = _follow.v_offset
