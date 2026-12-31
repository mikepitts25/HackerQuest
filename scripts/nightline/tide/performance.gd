extends Control
## Free play under the arch. The street camera doubles as the club camera
## so the software viewport and native renderer frame exactly the same shot.
## A dressed stage double leaves cargo, animal, board and physics untouched.
signal changed(move: int, warm: String, cool: String, guests: int)
signal stopped
const Print := preload("res://scripts/nightline/print.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Story := preload("res://scripts/nightline/tide/story.gd")
const Street := preload("res://scripts/nightline/tide/street.gd")
const Dancers := preload("res://scripts/nightline/tide/dancers.gd")
const PLAYER := preload("res://assets/iso/characters/char_player.tscn")
const SET := ["afterimage","skywire"]
const STEPS := ["Side step","Glide","Hands up"]
const LIGHTS := [
	[["ff298a","31dbff"],["ffc150","45ffe3"]],
	[["369bff","2affd1"],["12eaf9","c373ff"]],
	[["ff5135","ffd460"],["d646ff","ffa13d"]],
]
var _active := false
var _street: Node3D
var _camera: Camera3D
var _before: Dictionary
var _pool: Node3D
var _lead: Node3D
var _hero: Dictionary
var _friends: Array[Dictionary] = []
var _move := 0
var _steps: Array[Button] = []
var _records: Array[Button] = []
var _invite: Button
var _together := false
var _light: OmniLight3D
var _box: MarginContainer


func open(street: Node3D, floor_node: Node3D, pattern: int) -> void:
	name = "Performance"
	_street = street
	_camera = street.get_node("Player/Camera3D")
	_before = {"transform":_camera.transform,"projection":_camera.projection,"fov":_camera.fov,
		"height":_camera.v_offset,"hud":street.hud.modulate,"visible":street.player.visible}
	_active = true
	_move = pattern
	street.player.route.stop()
	GameState.touch_vector = Vector2.ZERO
	GameState.lock_ui()
	# Leave the HUD registered with Navigation. The top page takes over
	# pointer and key events and restores the previous focus on exit.
	street.hud.modulate = Color.TRANSPARENT
	street.player.hide()
	_pool = Street.anchor(floor_node,"Spotlight",Vector2.ZERO,0.)
	_cast()
	_frame()
	resized.connect(_frame)
	_controls()
	_program()
	Navigation.push(self,_steps[pattern])


func _frame() -> void:
	if not _active: return
	var aspect := get_viewport_rect().size.aspect()
	_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera.fov = 43.8+smoothstep(.59,.79,aspect)*8.8
	_camera.v_offset = 0.
	_camera.global_transform = _pool.global_transform*Transform3D(Basis(Vector3.RIGHT,-.152),Vector3(0,1.681,4.81))


func _cast() -> void:
	_lead = PLAYER.instantiate()
	_lead.get_node("AnimationPlayer").autoplay = ""
	_pool.add_child(_lead)
	Operator.dress(_lead,GameState.skin_tone,GameState.equipped.get("outfit",""),GameState.equipped.get("hat",""),GameState.appearance)
	_lead.scale = Vector3.ONE*1.164
	Kit.contact(_lead,1.28,1.14)
	_hero = Dancers.rig(_lead,0)
	# Rook is already up on the decks. The two other recruits can come
	# down to the floor without changing who's on the player's radio.
	for i in 2:
		var id := "paz" if not i else "sena"
		if not Story.recruited(GameState.tide,id): continue
		var side := -1. if not i else 1.
		var friend := Street.resident(_pool,id,Vector3(side*1.22,0,-1.62),-side*.291,false)
		friend.hide()
		_friends.append(Dancers.rig(friend,1+i))
	_light = OmniLight3D.new()
	_light.position = Vector3(0,2.52,1.89)
	_light.omni_range = 5.29
	_light.omni_attenuation = 1.28
	_light.light_energy = 2.4
	_pool.add_child(_light)


func _controls() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	theme = UITheme.theme()
	_box = Print.frame(self,23,742)
	var body := Print.column(_box,12)
	var top := Print.row(body)
	var ticket := Print.box(top,UITheme.GLASS,13,UITheme.MAGENTA)
	ticket.size_flags_horizontal = SIZE_EXPAND_FILL
	var marque := "LOW TIDE    /    "+("MUSIC OFF" if GameState.music_vol<=0 else "DJ ROOK")
	Print.label(ticket,marque,27,UITheme.PAPER,UITheme.HEAD)
	var stop := Print.button(top,"Leave floor",_close,false,82)
	stop.name = "LeaveFloor"
	stop.custom_minimum_size.x = 178
	Print.space(body,true)
	var table := Print.column(Print.box(body,UITheme.GLASS,14,UITheme.MINT),10)
	var line := Print.row(table)
	Print.label(line,"DANCE FLOOR",25,UITheme.GOLD,UITheme.HEAD)
	if not _friends.is_empty():
		Print.space(line)
		_invite = Print.button(line,"",_group)
		_invite.name = "Invite"
		_invite.custom_minimum_size.x = 236
	var steps := Print.row(table)
	for i in STEPS.size():
		var b := Print.button(steps,STEPS[i],_change.bind(i),false,86)
		b.name = "Move"+str(i)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		_steps.append(b)
	Navigation.horizontal(steps)
	var tracks := Print.row(table)
	for song: String in SET:
		var label := "%s   /   %d BPM" % [song.capitalize(),Audio.SCORES[song]]
		var b := Print.button(tracks,label,_play.bind(song),false,86)
		b.name = "Spin_"+song
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		_records.append(b)
	Navigation.horizontal(tracks)


func _group() -> void:
	_together = not _together
	for dancer in _friends: dancer.body.get_parent().visible = _together
	_program()


func _play(song: String) -> void:
	Audio.music(song,true)
	_program()


func _change(index: int) -> void:
	_move = index
	_program()


func _program() -> void:
	var record := maxi(0,SET.find(Audio.current_track()))
	var palette: Array = LIGHTS[_move][record]
	_light.light_color = Color(palette[1]).lerp(Color("ffdeb5"),.72)
	changed.emit(_move,palette[0],palette[1],_friends.size() if _together else 0)
	for i in _steps.size():
		Print.select(_steps[i],i==_move,UITheme.MINT)
		_steps[i].accessibility_name = _steps[i].text+(", current dance" if i==_move else "")
	for i in _records.size():
		Print.select(_records[i],i==record,UITheme.GOLD)
		_records[i].accessibility_name = _records[i].text+(", on deck" if i==record else "")
	if _invite:
		if _friends.size()==1: _invite.text = "Let Paz rest" if _together else "Invite Paz"
		else: _invite.text = "Let them rest" if _together else "Invite Paz + Sena"
		Print.select(_invite,_together,UITheme.MAGENTA)


func pose(beat: float) -> void:
	if not _active: return
	Dancers.lead(_hero,beat,_move)
	if _together:
		for guest in _friends: Dancers.lead(guest,beat,_move)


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
	if is_instance_valid(_pool):
		_pool.hide()
		_pool.queue_free()
	if is_instance_valid(_camera):
		_camera.projection = _before.projection
		_camera.fov = _before.fov
		_camera.v_offset = _before.height
		_camera.transform = _before.transform
	if is_instance_valid(_street.hud): _street.hud.modulate = _before.hud
	if is_instance_valid(_street.player): _street.player.visible = _before.visible
	if is_instance_valid(GameState): GameState.unlock_ui()
	stopped.emit()


func _exit_tree() -> void:
	if _active: _restore()
