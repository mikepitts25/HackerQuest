class_name HackerQuestJoystick
extends Control
## Simple on-screen joystick. Writes its vector into GameState.touch_vector,
## which the player reads each physics frame. Works with mouse on desktop via
## touch emulation (enabled in project settings).

const STICK := preload("res://assets/ui/movement_stick.svg")
const DEAD_ZONE := 0.2

var _touch_index := -1
var _vec := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(_delta: float) -> void:
	# If a UI panel opened mid-drag we may never get the release event.
	if _touch_index != -1 and GameState.is_ui_locked():
		_release()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_vec(event.position)
		elif not event.pressed and event.index == _touch_index:
			_release()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_vec(event.position)


func _update_vec(pos: Vector2) -> void:
	var center := size / 2.0
	var v := (pos - center) / (size.x / 2.0 - 20.0)
	_vec = v.limit_length(1.0)
	GameState.touch_vector = Vector2.ZERO if _vec.length() < DEAD_ZONE else _vec
	queue_redraw()


func _release() -> void:
	_touch_index = -1
	_vec = Vector2.ZERO
	GameState.touch_vector = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	# Two regions of one sheet batch together. Only the knob follows a drag.
	var center := size * .5
	var side := minf(size.x, size.y)
	var row := STICK.get_height() * .5
	var y := row if _vec.length() > DEAD_ZONE else 0.
	var knob := center + _vec * (side * .5 - 38.)
	draw_texture_rect_region(STICK,Rect2(center-Vector2.ONE*side*.5,Vector2.ONE*side),Rect2(0,y,row,row))
	draw_texture_rect_region(STICK,Rect2(knob-Vector2.ONE*side*.2,Vector2.ONE*side*.4),Rect2(row,y+row*.3,row*.4,row*.4))
