extends Control
## Orthographic survey of the active district, with the same compass as the
## player's camera. Re-render only when the panel changes size. The markers,
## paths and leader lines stay sharp at the UI's native scale.
signal picked(index: int)

const Print := preload("res://scripts/nightline/print.gd")
const HERE := UITheme.MINT
const GOLD := UITheme.GOLD
const INK := UITheme.INK
const SHELL := UITheme.LINE
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _district_size: Vector2
var _origin: Vector3
var _low_res := false
var _entries: Array = []
var _selected := 0
var _points := PackedVector3Array()
var _centers := PackedVector2Array()
var _pins: Array[Button] = []
var _player := Rect2()


func mount(district: Node3D, here: Vector3, low_res: bool) -> void:
	clip_contents = true
	_origin = here
	_origin.y = 0
	_low_res = low_res
	_district_size = district.area_size
	add_child(_view)
	_view.world_3d = district.get_world_3d()
	_view.gui_disable_input = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.add_child(_camera)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	var center := Vector3(_district_size.x * .5,0,_district_size.y * .5)
	_camera.position = center + Vector3(45,76,45)
	_camera.look_at(center)
	resized.connect(_resize)
	_resize()


func survey() -> Texture2D:
	return _view.get_texture()


func _resize() -> void:
	if size.x < 10 or size.y < 10: return
	var density := .58 if _low_res else minf(1.65,1200./size.x)
	_view.size = Vector2i((size*density).round())
	var span := (_district_size.x + _district_size.y)*.707107
	_camera.size = maxf(span,span*.772*size.aspect()) * 1.096
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	_arrange()


func _project(p: Vector3) -> Vector2:
	return _camera.unproject_position(p) * size / Vector2(_view.size)


func populate(entries: Array) -> void:
	for pin in _pins:
		remove_child(pin)
		pin.queue_free()
	_pins.clear()
	_entries = entries
	for i in entries.size():
		var item: Dictionary = entries[i]
		var pin := Print.button(self,item.tag,_choose.bind(i))
		pin.name = "Pin%d" % i
		pin.accessibility_name = item.title
		pin.custom_minimum_size = Vector2(92,78)
		pin.add_theme_font_override("font",UITheme.HEAD)
		pin.add_theme_font_size_override("font_size",24)
		_pins.append(pin)
	_arrange()


func _choose(index: int) -> void:
	picked.emit(index)


func mark(index: int, steps: PackedVector3Array) -> void:
	_selected = index
	_points = steps
	for i in _pins.size():
		Print.paint(_pins[i],GOLD if i==index else UITheme.TEXT)
	_arrange()


func _arrange() -> void:
	_centers.clear()
	if size.x < 10 or size.y < 10: return
	var current := _project(_origin)
	var sign_pos := Vector2(clampf(current.x-37,6,size.x-80),current.y+18 if current.y<size.y-70 else current.y-56)
	_player = Rect2(sign_pos,Vector2(74,38))
	var taken := [_player.merge(Rect2(current-Vector2(17,17),Vector2(34,34))),
		Rect2(0,0,124,122),Rect2(0,size.y-84,174,84)]
	for i in _pins.size():
		var pin := _pins[i]
		if not is_instance_valid(_entries[i].area): continue
		var aim := _project(_entries[i].area.global_position)
		_centers.append(aim)
		var radius := pin.get_combined_minimum_size().ceil()
		var rect := _place(aim,radius,taken)
		pin.size = rect.size
		pin.position = rect.position
		taken.append(rect)
	queue_redraw()


# Use the nearest open spot around the actual location. Clamp every target
# inside the map and leave room for the visible keyboard focus ring.
func _place(aim: Vector2, dimensions: Vector2, taken: Array) -> Rect2:
	var gap := Vector2(9,9)
	var limit := size-gap-dimensions
	for r in range(62,950,14):
		var steps := maxi(8,r/6)
		for j in steps:
			var offset := Vector2.from_angle(-PI*.5+TAU*j/steps) * r
			var start := (aim+offset-dimensions*.5).clamp(gap,limit).round()
			var trial := Rect2(start,dimensions)
			var free := true
			for rect: Rect2 in taken:
				if trial.grow(10).intersects(rect):
					free = false
					break
			if free: return trial
	return Rect2(gap,dimensions)


func _draw() -> void:
	if _view.size.x<=1 or _centers.size()!=_pins.size(): return
	var box := Rect2(Vector2.ZERO,size)
	draw_texture_rect(_view.get_texture(),box,false,Color(.86,.95,1))
	draw_rect(box,Color(INK,.32))
	# Keep the orthographic survey readable without covering doors or pins.
	for i in range(1,10):
		var x := roundf(size.x * i / 10.)
		var y := roundf(size.y * i / 10.)
		draw_line(Vector2(x,0),Vector2(x,size.y),Color(HERE,.07),1.)
		draw_line(Vector2(0,y),Vector2(size.x,y),Color(HERE,.07),1.)
		draw_line(Vector2(x,0),Vector2(x,8),Color(HERE,.67),2.)
		draw_line(Vector2(size.x-8,y),Vector2(size.x,y),Color(HERE,.67),2.)
	draw_rect(box,SHELL,false,2)
	_compass()
	var me := _project(_origin)
	var route := PackedVector2Array([me])
	for corner in _points:route.append(_project(corner))
	if route.size()>1:
		draw_polyline(route,Color(INK,.95),12,true)
		draw_polyline(route,Color(GOLD,.26),12,true)
		draw_polyline(route,GOLD,5,true)
	for i in _pins.size():
		var toward := _centers[i]
		var ink := GOLD if i==_selected else UITheme.TEXT
		var anchor := _pins[i].get_rect().get_center()
		draw_line(anchor,toward,INK,7,true)
		draw_line(anchor,toward,ink,3.8,true)
		draw_circle(toward,9,INK,true,-1,true)
		draw_circle(toward,5.5,ink,true,-1,true)
	draw_circle(me,18,INK,true,-1,true)
	draw_circle(me,14,HERE,true,-1,true)
	draw_circle(me,6,INK,true,-1,true)
	var sign := UITheme.surface(6,HERE)
	sign.shadow_size = 0
	draw_style_box(sign,_player)
	draw_string(UITheme.HEAD,_player.position+Vector2(0,27),"YOU",HORIZONTAL_ALIGNMENT_CENTER,_player.size.x,24,INK)


func _compass() -> void:
	var center := Vector2(59,64)
	var north := (_project(Vector3.FORWARD) - _project(Vector3.ZERO)).normalized()
	var wing := north.orthogonal()*7.
	draw_arc(center,30,0,TAU,48,SHELL,2,true)
	for i in 12:
		var tick := Vector2.from_angle(i*PI/6.)
		draw_line(center+tick*26,center+tick*30,UITheme.MUTED,1.3,true)
	draw_colored_polygon(PackedVector2Array([center-wing,center+north*25.,center+wing]),GOLD)
	draw_colored_polygon(PackedVector2Array([center-wing,center-north*25.,center+wing]),UITheme.MUTED)
	draw_string(UITheme.HEAD,center+north*46.+Vector2(-12,7),"N",HORIZONTAL_ALIGNMENT_CENTER,24,21,GOLD)
	var length := 1 if _district_size.x<25.0 else 10
	var extent := size.x/_camera.size*length
	var from := Vector2(25,size.y-24)
	for tick in [0.,.5,1.]:
		var place: Vector2 = from+Vector2.RIGHT*extent*tick
		draw_line(place,place-Vector2(0,8),UITheme.TEXT,2,true)
	draw_line(from,from+Vector2.RIGHT*extent,UITheme.TEXT,2,true)
	draw_string(UITheme.HEAD,from-Vector2(0,16),str(length)+" m",HORIZONTAL_ALIGNMENT_LEFT,96,23,UITheme.TEXT)
