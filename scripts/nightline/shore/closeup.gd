extends TextureRect
## A small, transparent insert over the illustrated postcard. Never grab
## a scroll or run another camera once the player has turned this page.
const Parcel := preload("res://scripts/nightline/shore/parcel.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
var prop: Parcel.Model
var view := SubViewport.new()


func place(frame: Control, zone: String, card: int, reply: int) -> void:
	name = "Tonight"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# A plain wrapper keeps this out of the PanelContainer's size negotiation.
	var border := Control.new()
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(border)
	border.add_child(self)
	set_anchor(SIDE_LEFT,.543)
	set_anchor(SIDE_RIGHT,.977)
	set_anchor(SIDE_TOP,.012)
	set_anchor(SIDE_BOTTOM,.541)
	paint(zone,card,reply)


func paint(zone: String, card: int, reply: int) -> void:
	var still: bool = GameState.reduced_motion
	view.own_world_3d = true
	view.size = Vector2i(264,168)
	view.gui_disable_input = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE if still else SubViewport.UPDATE_WHEN_VISIBLE
	if RenderingServer.get_current_rendering_method()=="mobile": view.msaa_3d = Viewport.MSAA_2X
	add_child(view)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.94
	camera.position = Vector3(0,1.53,7.)
	camera.look_at(Vector3.ZERO)
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bed2ff")
	env.ambient_light_energy = .681
	camera.environment = env
	for j in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-36,-21,0) if not j else Vector3(-17,139,0)
		light.light_color = Color("fff0d3") if not j else Book.ink(zone)
		light.light_energy = 1.382 if not j else 1.829
		view.add_child(light)
	var pivot := Node3D.new()
	view.add_child(pivot)
	prop = Parcel.make(pivot,zone,card,reply)
	texture = view.get_texture()
	prop.play(1.63 if still else Audio.record_beat())
	set_process(not still)


func _process(_delta: float) -> void:
	if is_visible_in_tree(): prop.play(Audio.record_beat())
