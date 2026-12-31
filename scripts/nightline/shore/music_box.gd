extends Control
## Free, repeatable performances in the actual street. Focusing detaches
## neither the player nor the rig. The city owns its normal camera and
## the software preview keeps following it through the whole show.
const PS := preload("res://scripts/nightline/shore/postscript.gd")
const Automaton := preload("res://scripts/nightline/shore/automaton.gd")
const Paper := preload("res://scripts/nightline/shore/paper.gd")
const Print := Paper.Print
const CLICKS := ["trolley","dispense","collar","shutter","breaker","bloom","switch"]
var _city: Node3D
var _camera: Camera3D
var _saved: Dictionary
var _toy: Automaton
var _cue: Button
var _line: Label
var _name: Label
var _window: Control
var _glass: MeshInstance3D
var _voice := ""
var _active := false
var _clock := .0


func open(city: Node3D, toy: Automaton) -> void:
	name = "Postscript"
	_city = city
	_toy = toy
	_camera = city.get_node("Player/Camera3D")
	_saved = {"transform":_camera.transform,"size":_camera.size,"v":_camera.v_offset,"hud":city.hud.modulate}
	_camera.set_meta("music_box",true)
	_camera.v_offset = 0.
	_active = true
	city.player.route.stop()
	GameState.touch_vector = Vector2.ZERO
	GameState.lock_ui()
	city.hud.modulate = Color.TRANSPARENT
	toy.close_up(true)
	_voice = PS.Book.guest(toy.zone)
	_tint()
	_controls()
	_text()
	_frame()
	Navigation.push(self,_cue)
	Audio.sfx("collar",0.)
	set_process(not GameState.reduced_motion)


func _tint() -> void:
	_glass = MeshInstance3D.new()
	_glass.name = "Dusk"
	var plane := QuadMesh.new()
	plane.size = Vector2(18,23)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/nightline/shore/dusk_glass.gdshader")
	mat.set_shader_parameter("ink",Color(_toy.ink))
	# Keep the six rails, lamps and water behind the cast.
	mat.render_priority = 12
	plane.material = mat
	_glass.mesh = plane
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_toy.stage.add_child(_glass)
	_glass.position = Vector3(0,.33,-2.163)
	_glass.rotation.x = -.281


func _controls() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	theme = UITheme.theme()
	var frame := Print.frame(self,23,742)
	var body := Print.column(frame,12)
	var top := Print.row(body,12)
	var holder := Print.box(top,UITheme.GLASS,14,Color(_toy.ink))
	holder.size_flags_horizontal = SIZE_EXPAND_FILL
	Print.label(holder,PS.TITLES[_toy.zone],35,UITheme.PAPER,UITheme.DISPLAY,true)
	var stop := Print.button(top,"Back",_close,false,86)
	stop.name = "LeaveShow"
	stop.custom_minimum_size.x = 128
	_window = Print.space(body,true)
	_window.name = "StageWindow"
	_window.resized.connect(_frame)
	_window.item_rect_changed.connect(_frame)
	resized.connect(_frame)
	var card := Print.column(Print.box(body,UITheme.GLASS,19,Color(_toy.ink)),12)
	var intro := Print.row(card,18)
	var face := Print.image(intro,Print.face(_voice),Vector2(103,103))
	face.size_flags_vertical = SIZE_SHRINK_BEGIN
	var script := Print.column(intro,8)
	_name = Print.label(script,"",23,Color(_toy.ink),UITheme.HEAD,true)
	_line = Print.label(script,"",28,UITheme.PAPER,UITheme.BODY,true)
	_line.name = "Spoken"
	_line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_line.custom_minimum_size.y = 160
	_cue = Paper.button(card,"","Cue",_advance,true)


func _frame() -> void:
	if not _active or _window.size.y<32. or not is_instance_valid(_toy.stage): return
	# Keep one framing for all three lines and leave the controls outside
	# the lower edge of the disc. Use the actual safe-area composition.
	var viewport := get_viewport_rect().size
	var center := _window.get_global_rect().get_center()
	_camera.size = maxf(4.037,3.719*viewport.x/_window.size.y)
	var shift := (center-viewport*.5)*_camera.size/viewport.x
	var lens := Basis(Vector3.RIGHT,-.281)
	var eye := Vector3(0,.954,0)+lens*Vector3(-shift.x,shift.y,8.35)
	_camera.global_transform = _toy.stage.global_transform*Transform3D(lens,eye)


func _process(delta: float) -> void:
	if not _active: return
	_clock += delta
	_glass.mesh.material.set_shader_parameter("time",_clock)
	_toy.update(delta)


func _text() -> void:
	var pair: Array = PS.CUES[_toy.zone][_toy.side][_toy.cue]
	_name.text = "%s     /     %d OF 3"%[_voice.to_upper(),_toy.cue+1]
	_cue.text = pair[0]
	_line.text = pair[1]


func _advance() -> void:
	if not _active: return
	_toy.advance()
	_text()
	if _toy.cue==1:
		Audio.sfx(CLICKS[PS.TITLES.keys().find(_toy.zone)],0.)
	elif _toy.cue==0:
		Audio.sfx("collar",0.)


func _input(event: InputEvent) -> void:
	if _active and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if not _active: return
	_restore()
	hide()
	queue_free()


func _restore() -> void:
	_active = false
	if is_instance_valid(_glass):
		_glass.hide()
		_glass.queue_free()
	if is_instance_valid(_toy.stage): _toy.close_up(false)
	if is_instance_valid(_camera):
		_camera.remove_meta("music_box")
		_camera.transform = _saved.transform
		_camera.size = _saved.size
		_camera.v_offset = _saved.v
	if is_instance_valid(_city) and is_instance_valid(_city.hud): _city.hud.modulate = _saved.hud
	if is_instance_valid(GameState): GameState.unlock_ui()


func _exit_tree() -> void:
	if _active: _restore()
