extends Control
## Hold the line across the cut, so both street doors read as one ride.
## No interaction or extra delay. The arrival page repeats the destination.
const Bus := preload("res://scripts/nightline/bus/service.gd")
const Book := Bus.Film.Book
const Print := preload("res://scripts/nightline/print.gd")

var _track: Control
var _source: Label
var _target: Label
var _ink: Color
var _progress := .0


func announce(here: String, zone: String, rider: String) -> void:
	name = "RideStrip"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UITheme.theme()
	_ink = Book.ink(zone)
	var layout := Print.column(Print.frame(self,27,733))
	var panel := Print.column(Print.box(layout,Color("071325ed"),19,_ink),8)
	var who := Bus.Film.active(GameState)
	var row := Print.row(panel,11)
	var rolling := "NIGHT BUS   /   "+rider.to_upper()
	if who!="": rolling += " & "+who.to_upper()
	Print.label(row,rolling,25,UITheme.GOLD,UITheme.HEAD,true)
	Print.space(row)
	Print.image(row,Print.face(rider),Vector2(59,59))
	if who!="": Print.image(row,Print.face(who),Vector2(59,59))
	var stops := Print.row(panel,18)
	_source = Print.label(stops,Book.name_of(here),33,UITheme.PAPER,UITheme.DISPLAY,true)
	_target = Print.label(stops,Book.name_of(zone),33,UITheme.MUTED,UITheme.DISPLAY,true)
	_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_track = Control.new()
	_track.custom_minimum_size.y = 25.
	_track.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_child(_track)
	_track.draw.connect(_rail)
	create_tween().tween_method(_ride,.0,.73,1.695).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func next_stop() -> void:
	_source.add_theme_color_override("font_color",UITheme.MUTED)
	_target.add_theme_color_override("font_color",_ink)
	create_tween().tween_method(_ride,.73,1.,.452).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _ride(value: float) -> void:
	_progress = value
	_track.queue_redraw()


func _rail() -> void:
	if _track.size.x<=34.: return
	var a := Vector2(15,13)
	var b := Vector2(_track.size.x-15.,13)
	var p := a.lerp(b,_progress)
	_track.draw_line(a,b,Color("50688c"),5.)
	if _progress>.001: _track.draw_line(a,p,_ink,5.)
	for stop in [a,b]:
		_track.draw_circle(stop,9.,UITheme.PAPER,true,-1.,true)
		_track.draw_circle(stop,5.,UITheme.INK,true,-1.,true)
	_track.draw_circle(p,12.,UITheme.GOLD,true,-1.,true)
	_track.draw_circle(p,6.,UITheme.INK,true,-1.,true)
