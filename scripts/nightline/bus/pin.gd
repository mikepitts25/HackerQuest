extends Control
## The actual object passing between the two speakers, given one close-up
## on a lapel pin. A single render, including with reduced motion enabled.
const Parcel := preload("res://scripts/nightline/bus/parcel.gd")
var _ink: Color


func mount(on: Control, item: String, ink: Color) -> void:
	name = "StoryPin"
	_ink = ink
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(self)
	var frame := SubViewport.new()
	frame.own_world_3d = true
	frame.gui_disable_input = true
	frame.transparent_bg = true
	frame.size = Vector2i(168,168)
	frame.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(frame)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = .887
	camera.position = Vector3(0,0,2.)
	camera.near = .1
	camera.far = 4.
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = .84
	env.ambient_light_color = Color("bed6ff")
	camera.environment = env
	frame.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-37,-28,0)
	sun.light_energy = 1.24
	frame.add_child(sun)
	var token := Parcel.new()
	frame.add_child(token)
	token.make(item)
	token.rotation = Vector3(.21,-.19,-.122)
	var icon := TextureRect.new()
	icon.texture = frame.get_texture()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	on.resized.connect(_fit)
	_fit()


func _fit() -> void:
	var canvas: Vector2 = get_parent().size
	var diameter := roundf(minf(123.,canvas.y*.447))
	size = Vector2.ONE*diameter
	position = (canvas*Vector2(.47,.725)-size*.5).round()
	queue_redraw()


func _draw() -> void:
	var p := size*.5
	if p.x<1.: return
	draw_circle(p+Vector2(1,5),p.x,Color("051129ad"),true,-1.,true)
	draw_circle(p,p.x,Color("0a1226"),true,-1.,true)
	draw_circle(p,p.x-3.,_ink,false,3.,true)
	draw_circle(p,p.x-8.,Color("193352"),true,-1.,true)
	for i in 12:
		var a := i*TAU/12.
		draw_circle(p+Vector2(cos(a),sin(a))*(p.x-8.),1.56,Color("a5bfd4"),true,-1.,true)
