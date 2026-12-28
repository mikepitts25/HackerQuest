extends Control
## Canvas coordinates are local, including drag samples. Controls retain input
## focus during a drag. A second pointer cannot steal the first one's wire.
signal changed
const Circuit = preload("res://scripts/nightline/circuit.gd")
const MT := UITheme.MINT
const GOLD := UITheme.GOLD
const INK := UITheme.INK
const PINK := Color("f6a0fa")
const TRACK := Color("365b68")

var circuit: Circuit
var first_call := false
var hint := -1
var _time := 0.0
var _active := -1
var _last := -1
var _last_pos := Vector2.ZERO
var _animate := true
var _pulse := 0.0


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	accessibility_name = "Signal grid. Move with arrows. Press Enter to transmit. Tab for tools."
	if first_call:
		accessibility_name = "Connect Pix’s radio through the diamond relay to Train Nine. Move with arrows. Press Enter for a hint or to open the line."
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_animate = not GameState.reduced_motion
	set_process(_animate)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	_pulse = maxf(0.0, _pulse - delta * 4.0)
	queue_redraw()


func spacing() -> float:
	var height := size.y - 54.0 if first_call else size.y
	return minf(148, minf(size.x / circuit.width, height / circuit.height))


func center(i: int) -> Vector2:
	var grid := Vector2(circuit.width - 1, circuit.height - 1)
	return size * 0.5 + (Vector2(circuit.point(i)) - grid * 0.5) * spacing()


func _pick(p: Vector2) -> int:
	if spacing() < 1:
		return -1
	var d := (p - center(0)) / spacing()
	var cell := Vector2i(d.round())
	if cell.x < 0 or cell.y < 0 or cell.x >= circuit.width or cell.y >= circuit.height:
		return -1
	var i := cell.x + cell.y * circuit.width
	return i if p.distance_to(center(i)) <= spacing() * 0.46 and circuit.cells[i] != "#" else -1


func _gui_input(event: InputEvent) -> void:
	if not circuit or event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_press(event.pressed, -2, event.position)
	elif event is InputEventMouseMotion and _active == -2:
		_drag(event.position)
	elif event is InputEventScreenTouch:
		_press(event.pressed, event.index, event.position)
	elif event is InputEventScreenDrag and event.index == _active:
		_drag(event.position)


func _press(down: bool, pointer: int, p: Vector2) -> void:
	if down and _active == -1:
		_active = pointer
		_last_pos = p
		_last = _pick(p)
		if _last >= 0:
			visit(_last)
	elif not down and _active == pointer:
		_active = -1
		_last = -1


func _drag(p: Vector2) -> void:
	var steps := maxi(1, ceili(p.distance_to(_last_pos) / maxf(1, spacing() * 0.25)))
	for k in range(1, steps + 1):
		var i := _pick(_last_pos.lerp(p, float(k) / steps))
		if i >= 0 and i != _last:
			_last = i
			if circuit.can_enter(i) or (circuit.path.size() >= 2 and circuit.path[-2] == i):
				visit(i)
	_last_pos = p


func visit(i: int) -> void:
	hint = -1
	if circuit.tap(i):
		_pulse = 1.0 if _animate else 0.0
		Audio.sfx("link", 0.025)
	elif first_call and circuit.taps.is_empty():
		# The triangle is already powered. A tap on it should still help
		# a first-time player who expected to turn the radio on.
		circuit.tip = "Pix’s radio is on. Tap the dot above or to the right of the triangle, then the diamond."
	queue_redraw()
	changed.emit()


func _draw() -> void:
	if not circuit or size.x < 1 or spacing() < 1:
		return
	var spec := UITheme.surface(12, Color("081f2b"))
	spec.border_color = Color("fff7ca") if has_focus(true) else Color("214551")
	spec.set_border_width_all(4 if has_focus(true) else 1)
	spec.shadow_size = 0
	draw_style_box(spec, Rect2(Vector2.ZERO, size))
	var step := spacing()
	var r := minf(34.0, step * 0.295)
	for x in range(16, int(size.x) - 8, 24):
		for y in range(16, int(size.y) - 8, 24):
			draw_rect(Rect2(x, y, 2, 2), Color("254552", 0.65))
	for i in circuit.cells.length():
		if circuit.cells[i] == "#":
			continue
		for j: int in [i + 1, i + circuit.width]:
			if j >= circuit.cells.length() or circuit.cells[j] == "#" or (circuit.point(j)-circuit.point(i)).length_squared() != 1:
				continue
			draw_line(center(i), center(j), TRACK, 5, true)
			draw_line(center(i), center(j), INK, 1, true)
	for k in range(1, circuit.path.size()):
		var i := circuit.path[k-1]
		var j := circuit.path[k]
		var a := center(i)
		var b := center(j)
		if circuit.cells[i] == "P" and circuit.cells[j] == "P":
			draw_dashed_line(a, b, Color(PINK, 0.65), 2, 8)
			continue
		draw_line(a, b, Color(MT, 0.14), 20, true)
		draw_line(a, b, MT, 7, true)
		if _animate:
			draw_circle(a.lerp(b, fposmod(_time * 1.25, 1.0)), 4.2, Color.WHITE, true, -1, true)
	for i in circuit.cells.length():
		if circuit.cells[i] != "#":
			_draw_node(i, center(i), r)
	if first_call:
		# The first wire is a map of the call. Use the empty spaces beside
		# its three landmarks so the labels never cover a usable wire.
		_caption("PIX", center(circuit.cells.find("S")) + Vector2.DOWN * (r * 1.35 + 17), MT)
		_caption("RELAY", center(circuit.cells.find("D")) + Vector2.UP * (r * 1.35 + 17), MT)
		_caption("TRAIN", center(circuit.cells.find("E")) + Vector2.LEFT * (r * 1.35 + 37), UITheme.PAPER)


func _caption(words: String, at: Vector2, color: Color) -> void:
	var font: Font = UITheme.HEAD
	var origin := at + Vector2(-60, (font.get_ascent(22) - font.get_descent(22)) * .5)
	draw_string(font, origin, words, HORIZONTAL_ALIGNMENT_CENTER, 120, 22, color)


func _draw_node(i: int, p: Vector2, r: float) -> void:
	var key := circuit.cells[i]
	var live := i in circuit.path
	var head := circuit.path[-1] == i
	var next := circuit.can_enter(i)
	var tint: Color = {"D": MT, "V": PINK, "$": GOLD, "!": UITheme.CORAL,
		"E": UITheme.PAPER, "P": PINK, "S": MT}.get(key, Color("b2d8de"))
	if live:
		tint = MT
	var pulse := sin(_time*3.0) if _animate else 0.0
	if i == hint:
		draw_circle(p, r * 1.24, Color(GOLD, 0.23), true, -1, true)
		_ring(p, r * 1.22 + 2.0 * pulse, GOLD, 5)
	if next:
		_ring(p, r * 1.07 + 2.0*pulse, Color(MT, 0.8), 2.5)
	if head:
		_ring(p, r * (1.2 + _pulse * 0.22) + 2 * pulse, MT, 3.5)
		draw_circle(p, r * 1.16, Color(MT, 0.24), true, -1, true)
	var radius := r if key != "." or head else r * (0.72 if next else 0.59)
	draw_circle(p, radius, MT if live else Color("0d2b37"), true, -1, true)
	_ring(p, radius, tint if key != "." or live else (MT if next else TRACK), 3)
	var c := INK if live else tint
	var s := radius * 0.54
	match key:
		"D":
			var diamond := PackedVector2Array([p+Vector2.UP*s, p+Vector2.RIGHT*s, p+Vector2.DOWN*s, p+Vector2.LEFT*s])
			draw_colored_polygon(diamond,c)
			draw_circle(p, s*0.34, MT if live else INK)
		"V":
			for j in 5:
				var a := p + Vector2.RIGHT * (j-2) * s*0.44
				var unit := Vector2.DOWN * s * float([0.38,0.82,0.55,0.95,0.35][j])
				draw_line(a-unit, a+unit, c, maxf(2.5, s*0.21), true)
		"$", "!":
			var fs := int(s * 2.06)
			var font: Font = UITheme.STRONG
			draw_string(font,p+Vector2(-radius, (font.get_ascent(fs) - font.get_descent(fs))*0.5),key,HORIZONTAL_ALIGNMENT_CENTER,radius*2,fs,c)
		"E":
			# A tram windshield and two lamps, repeated on the ticket graphic.
			draw_rect(Rect2(p-Vector2(s,s), Vector2(s*2,s*1.72)),c,true)
			for side: int in [-1,1]:
				var w := Vector2(side*0.53*s, 0)
				var glass := MT if live else INK
				draw_rect(Rect2(p+w-Vector2(0.35*s,0.8*s),Vector2(s*0.7,s*0.71)),glass)
				draw_circle(p+w+Vector2.DOWN*s*0.36,s*0.16,glass,true,-1,true)
				draw_line(p+w+Vector2.DOWN*s*0.6,p+w*1.5+Vector2.DOWN*s*1.14,c,3.8,true)
		"P":
			_ring(p,s,c,3.0)
			_ring(p,s*0.5,c,2.0)
		">", "<", "v", "^":
			var dir := Vector2(Circuit.ARROWS[key])
			draw_line(p-dir*s,p+dir*s,c,4,true)
			draw_polyline(PackedVector2Array([p+dir.orthogonal()*s, p+dir*s,p-dir.orthogonal()*s]),c,4,true)
		"S":
			draw_colored_polygon(PackedVector2Array([p+Vector2(-0.6,-1)*s,p+Vector2(1,0)*s,p+Vector2(-0.6,1)*s]),c)
		_:
			draw_circle(p,5 if live or next else 3,c if live or next else TRACK,true,-1,true)


func _ring(p: Vector2, r: float, color: Color, thick: float) -> void:
	draw_arc(p, r, 0, TAU, 48, color, thick, true)
