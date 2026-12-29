extends StyleBox
## The clipped silhouette of a punched ticket. Draw on the owning control's
## canvas item so decoration never creates focus stops or intercepts gestures.
enum Kind { PANEL, SHEET, BUTTON, ACTION, SELECTED, FOCUS }
var kind: Kind
var fill: Color
var edge: Color
var signal_color: Color
var pressed: bool


func _init(type := Kind.PANEL, base := Color.BLACK, outline := Color.TRANSPARENT,
		accent := Color.TRANSPARENT, padding := 10, down := false) -> void:
	kind = type
	fill = base
	edge = outline
	signal_color = accent
	pressed = down
	set_content_margin_all(padding)


func _shape(r: Rect2, bevel: float) -> PackedVector2Array:
	var a := r.position
	var b := r.end
	var cut := minf(bevel, minf(r.size.x, r.size.y) * .28)
	return PackedVector2Array([
		a + Vector2(cut, 0), Vector2(b.x, a.y), b - Vector2(0, cut),
		b - Vector2(cut, 0), Vector2(a.x, b.y), a + Vector2(0, cut)
	])


# Godot submits every antialiased polyline separately. Build one indexed
# surface when a control needs redrawing, including the translucent edges.
class Ink:
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var triangles := PackedInt32Array()

	func polygon(points: PackedVector2Array, tints: PackedColorArray) -> void:
		var start := vertices.size()
		for index in Geometry2D.triangulate_polygon(points):
			triangles.append(start + index)
		for i in points.size():
			vertices.append(points[i])
			colors.append(tints[i] if tints.size() > 1 else tints[0])

	func stroke(path: PackedVector2Array, tint: Color, width: float, closed := false) -> void:
		# Two solid inner vertices and a one-pixel alpha falloff on each side.
		# Join the segments along their angle bisector to keep a continuous rim.
		var outer := width * .5 + .5
		var inner := width * .5 - .5
		var clear := Color(tint, 0.)
		var start := vertices.size()
		var count := path.size()
		for i in count:
			var p := path[i]
			var a := (p - path[i-1]).orthogonal().normalized()
			var b := (path[(i+1) % count] - p).orthogonal().normalized()
			if not closed and i == 0: a = b
			if not closed and i == count - 1: b = a
			var normal := (a+b) / maxf(.5, 1. + a.dot(b))
			vertices.append_array(PackedVector2Array([p-normal*outer,p-normal*inner,p+normal*inner,p+normal*outer]))
			colors.append_array(PackedColorArray([clear,tint,tint,clear]))
			if i == 0 and not closed: continue
			for lane in 3:
				var previous := start + ((i + count - 1) % count) * 4 + lane
				var now := start + i * 4 + lane
				triangles.append_array(PackedInt32Array([previous,now,now+1, previous,now+1,previous+1]))

	func submit(canvas: RID) -> void:
		RenderingServer.canvas_item_add_triangle_array(canvas,triangles,vertices,colors)


func bright_edge() -> Color:
	if kind == Kind.ACTION: return fill.lightened(.11)
	return fill.lightened(.025 if kind in [Kind.PANEL,Kind.SHEET] else .052)


func dark_edge() -> Color:
	return fill.darkened(.09 if kind == Kind.ACTION else .23)


func _draw(canvas: RID, bounds: Rect2) -> void:
	if bounds.size.x < 5. or bounds.size.y < 5.: return
	var ink := Ink.new()
	var sheet := kind == Kind.SHEET
	var action := kind == Kind.ACTION
	var panel := sheet or kind == Kind.PANEL
	var cut := 22. if sheet else (17. if action else (12. if panel else 10.))
	if kind == Kind.FOCUS:
		var frame := _shape(bounds.grow(-2.5), 12.)
		ink.stroke(frame, Color("040616"), 9., true)
		ink.stroke(frame, edge, 4., true)
		ink.submit(canvas)
		return

	var rect := bounds.grow(-1.)
	var p := _shape(rect, cut)
	var bright := bright_edge()
	var shade := dark_edge()
	# Opposing bevels invert under pressure. No scaling the hit target.
	var top := shade if pressed else bright
	var bottom := bright if pressed else shade
	if sheet or action:
		var shadow := _shape(Rect2(rect.position + Vector2(0, 4), rect.size), cut)
		ink.polygon(shadow, PackedColorArray([Color("030516",.64)]))
	ink.polygon(p, PackedColorArray([top, fill, bottom, bottom, fill, top]))
	ink.stroke(p, edge, 2. if action or sheet or kind == Kind.SELECTED else 1.5, true)
	if kind == Kind.BUTTON:
		ink.stroke(PackedVector2Array([p[5], p[0], p[0]+Vector2(minf(24., rect.size.x*.25), 0)]), Color(edge.lightened(.36), .76), 2.)
	elif kind == Kind.SELECTED:
		ink.stroke(PackedVector2Array([p[4]+Vector2(7,-3), p[3]+Vector2(-1,-3)]), signal_color, 5.)
	elif action:
		# Three speed marks on the outer edge leave the full caption readable.
		ink.stroke(PackedVector2Array([p[4]+Vector2(1,-2), p[3]+Vector2(-1,-2)]), Color("080b24",.24), 4.)
		if rect.size.x > 206.:
			for i in 3:
				var pos := p[2] - Vector2(3. + i*9., 7.)
				ink.stroke(PackedVector2Array([pos, pos + Vector2(-14, 14)]), Color("080b24", .38 - .09*i), 4.)
	elif signal_color.a > 0.:
		var rail := PackedVector2Array([p[4]+Vector2(1,-5), p[5]+Vector2(1,1), p[0]+Vector2(1,1), p[0]+Vector2(minf(62., rect.size.x*.28),1)])
		ink.stroke(rail, Color(signal_color, .13), 10.)
		ink.stroke(rail, signal_color, 4.)
		if sheet:
			var corner := PackedVector2Array([p[2]-Vector2(0,33), p[2], p[3], p[3]-Vector2(81,0)])
			ink.stroke(corner, Color(signal_color,.72), 3.)
			for i in 5:
				var pos := p[1]+Vector2(-18 - 11*i, 1)
				ink.stroke(PackedVector2Array([pos, pos + Vector2(-8, 8)]), Color(signal_color, 1. - i*.15), 5.)
	ink.submit(canvas)
