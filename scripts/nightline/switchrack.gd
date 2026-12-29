extends VBoxContainer
## Station-office firmware. Previewing a stencil, editing RAM or test
## booting is free. The separate parts quote still owns the purchase.
signal review
signal leave
const Bank := preload("res://scripts/nightline/memory_bank.gd")
const Tile := preload("res://scripts/nightline/switch_tile.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Works := preload("res://scripts/nightline/construction.gd")

var board: Bank
var _tiles: Array[Tile] = []
var _index: int
var _footer: Label
var _progress: Label
var _hint: Button
var _reset: Button
var _ready_to_pay: Button
var _boot: Button
var _undo: Button
var _moves: Array[Array] = []


func mount(page: Control, i: int) -> void:
	_index = i
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation",10)
	board = Works.panel(GameState,i)
	var p: Dictionary = Works.PROJECTS[i]
	var top := Print.row(self,8)
	Print.label(top,">_  "+board.profile.file,26,UITheme.MINT,UITheme.mono_font())
	Print.space(top)
	var back := Print.button(top,"Plans",leave.emit)
	back.name = "BackToPlan"
	back.custom_minimum_size.x = 128
	Print.label(self,p.name.to_upper(),46,UITheme.PAPER,UITheme.DISPLAY,true)
	var manual := Print.row(Print.box(self,UITheme.GLASS,12),16)
	var shape := Control.new()
	shape.custom_minimum_size = Vector2(76,76)
	shape.mouse_filter = MOUSE_FILTER_IGNORE
	manual.add_child(shape)
	shape.draw.connect(_mask.bind(shape))
	Print.label(manual,"Clear every 1. Each tap flips %s. Hold to preview." % board.profile.rule,24,UITheme.TEXT,UITheme.BODY,true)
	var line := Print.row(self)
	_progress = Print.label(line,"",25,UITheme.MINT,UITheme.HEAD)
	Print.space(line)
	Print.label(line,"SAVE   $%d" % (p.crew-p.parts),25,UITheme.GOLD,UITheme.HEAD)
	var frame := AspectRatioContainer.new()
	frame.ratio = float(board.width) / board.height
	frame.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(frame)
	var grid := GridContainer.new()
	grid.name = "Memory"
	grid.add_theme_constant_override("h_separation",5)
	grid.add_theme_constant_override("v_separation",5)
	grid.columns = board.width
	frame.add_child(grid)
	for n: int in board.tiles.size():
		var tile := Tile.new()
		tile.setup(board,n,_turn)
		tile.button_down.connect(_preview.bind(n))
		tile.button_up.connect(_preview.bind(-1))
		_tiles.append(tile)
		grid.add_child(tile)
	_footer = Print.label(self,"",24,UITheme.TEXT,UITheme.STRONG,true)
	_footer.custom_minimum_size.y = 62
	var controls := Print.row(self)
	_undo = Print.button(controls,"Undo",_rewind)
	_undo.name = "UndoSwitch"
	_reset = Print.button(controls,"Reset",_start_over)
	_reset.name = "ResetSwitch"
	_hint = Print.button(controls,"Hint",_suggest)
	_hint.name = "HintSwitch"
	for button in [_undo,_reset,_hint]: button.size_flags_horizontal = SIZE_EXPAND_FILL
	_boot = Print.button(self,"Test boot",_verify,true,86)
	_boot.name = "Boot"
	_ready_to_pay = Print.button(self,"Review parts   /   $%d" % p.parts,review.emit,true,86)
	_ready_to_pay.name = "ReviewParts"
	_sync()
	for tile in _tiles:
		var col := tile.index % board.width
		if col>0: tile.focus_neighbor_left = tile.get_path_to(_tiles[tile.index-1])
		if col+1<board.width: tile.focus_neighbor_right = tile.get_path_to(_tiles[tile.index+1])
		if tile.index>=board.width: tile.focus_neighbor_top = tile.get_path_to(_tiles[tile.index-board.width])
		if tile.index+board.width<_tiles.size(): tile.focus_neighbor_bottom = tile.get_path_to(_tiles[tile.index+board.width])
	Navigation.push(page,_tiles[0] if board.ones else _boot)


func _mask(shape: Control) -> void:
	var start := (shape.size-Vector2(70,70))*.5
	for i in 9:
		var cell := Rect2(start+Vector2(i%3,i/3)*25,Vector2(20,20))
		shape.draw_rect(cell,UITheme.GOLD if i==4 else (UITheme.MINT if str(i) in board.profile.mask else UITheme.LINE))


func _preview(n: int) -> void:
	for tile in _tiles: tile.preview(n>=0 and tile.index in board.flips[n])


func _turn(n: int) -> void:
	if board.solved(): return
	var old := board.record()
	var count := board.ones
	if not board.toggle(n): return
	_remember(old)
	_changed()
	Audio.sfx("link" if board.ones<count else "click")


func _remember(before: Array) -> void:
	_moves.append(before)
	if _moves.size()>96: _moves.pop_front()


func _rewind() -> void:
	if _moves.is_empty() or board.solved(): return
	board.restore(_moves.pop_back())
	_changed()
	if _undo.disabled: _tiles[0].grab_focus()


func _start_over() -> void:
	if board.solved(): return
	_remember(board.record())
	board.reset()
	_changed()
	_tiles[0].grab_focus()


func _suggest() -> void:
	var pick := board.hint()
	if pick<0: return
	_sync(pick)
	_preview(pick)
	_tiles[pick].grab_focus()
	Audio.sfx("link")


func _changed() -> void:
	GameState.workbench_drafts[Line.ORDER[_index]] = board.record()
	_sync()
	if not board.ones and not board.solved(): _boot.grab_focus()


func _verify() -> void:
	if board.solved(): return
	var pending := board.record()
	if not board.boot():
		var first := board.tiles.find(1)
		_sync(-1,first)
		_tiles[first].grab_focus()
		Audio.sfx("hack_fail")
		return
	_changed()
	if not GameState.save_game():
		board.restore(pending)
		_changed()
		_footer.text = "Couldn’t save. Your edits are here. Test the boot again."
		_footer.add_theme_color_override("font_color",UITheme.CORAL)
		return
	_ready_to_pay.grab_focus()
	Audio.sfx("hack_ok")


func _sync(hint := -1, failure := -1) -> void:
	_preview(-1)
	for tile in _tiles: tile.refresh(hint,failure)
	var ready := board.solved()
	_progress.text = "BOOT OK" if ready else "RAM    /    %d BAD BIT%s" % [board.ones,"" if board.ones==1 else "S"]
	_hint.disabled = board.ones == 0
	_undo.disabled = ready or _moves.is_empty()
	_reset.disabled = ready or board.changes.is_empty()
	Navigation.horizontal(_undo.get_parent())
	_ready_to_pay.visible = ready
	_boot.visible = not ready
	_footer.add_theme_color_override("font_color",UITheme.TEXT)
	if ready:
		_footer.text = "Boot complete. The parts discount is saved until you pay."
		_footer.add_theme_color_override("font_color",UITheme.MINT)
	elif failure>=0:
		_footer.text = "Boot failed at %s. Bring every bit to 0 and try again for free." % board.address(failure)
		_footer.add_theme_color_override("font_color",UITheme.CORAL)
	elif hint>=0:
		_footer.text = "Tap %s once. The outlined bits will flip." % board.address(hint)
		_footer.add_theme_color_override("font_color",UITheme.GOLD)
	elif not board.ones:
		_footer.text = "Memory clear. Test the boot to unlock the discount."
		_footer.add_theme_color_override("font_color",UITheme.MINT)
	else:
		_footer.text = "You can tap a 0 too. Tap the same bit twice to undo its effect."
