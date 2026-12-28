extends VBoxContainer
## Board input and narration. The switchboard owns the simulation. The
## station office owns payment. Neither a tap nor solving ever spends cash.
signal review
signal leave
const Board := preload("res://scripts/nightline/switchboard.gd")
const Tile := preload("res://scripts/nightline/switch_tile.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Works := preload("res://scripts/nightline/construction.gd")

var board: Board
var _tiles: Array[Tile] = []
var _index: int
var _footer: Label
var _progress: Label
var _hint: Button
var _reset: Button
var _ready_to_pay: Button
var _undo: Button
var _moves: Array[Array] = []


func mount(page: Control, i: int) -> void:
	_index = i
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation",12)
	board = Works.panel(GameState,i)
	var p: Dictionary = Works.PROJECTS[i]
	var top := Print.row(self,8)
	Print.label(top,"SWITCHBOARD   /   %02d" % (i+1),26,UITheme.GOLD,UITheme.HEAD)
	Print.space(top)
	var back := Print.button(top,"Plans",leave.emit)
	back.name = "BackToPlan"
	back.custom_minimum_size.x = 128
	Print.label(self,p.name.to_upper(),46,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(self,"Tap to turn a tile clockwise. Join every tile to the gold generator. The generator and crosses stay fixed.",26,UITheme.TEXT,UITheme.BODY,true)
	var line := Print.row(self)
	_progress = Print.label(line,"",26,UITheme.MINT,UITheme.HEAD)
	Print.space(line)
	Print.label(line,"SAVE   $%d" % (p.crew-p.parts),26,UITheme.GOLD,UITheme.HEAD)
	var frame := AspectRatioContainer.new()
	frame.ratio = float(board.width) / board.height
	frame.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(frame)
	var grid := GridContainer.new()
	grid.name = "Switchboard"
	grid.add_theme_constant_override("h_separation",5)
	grid.add_theme_constant_override("v_separation",5)
	grid.columns = board.width
	frame.add_child(grid)
	for n: int in board.tiles.size():
		var tile := Tile.new()
		tile.setup(board,n,_turn)
		_tiles.append(tile)
		grid.add_child(tile)
	_footer = Print.label(self,"",24,UITheme.TEXT,UITheme.STRONG,true)
	var controls := Print.row(self)
	_undo = Print.button(controls,"Undo",_rewind)
	_undo.name = "UndoSwitch"
	_reset = Print.button(controls,"Reset",_start_over)
	_reset.name = "ResetSwitch"
	_hint = Print.button(controls,"Hint",_suggest)
	_hint.name = "HintSwitch"
	for button in [_undo,_reset,_hint]: button.size_flags_horizontal = SIZE_EXPAND_FILL
	Navigation.horizontal(controls)
	_ready_to_pay = Print.button(self,"Review parts   /   $%d" % p.parts,review.emit,true,86)
	_ready_to_pay.name = "ReviewParts"
	_sync()
	_neighbors()
	Navigation.push(page,_tiles[board.hint()] if not board.solved() else back)


func _neighbors() -> void:
	for t in _tiles:
		if t.disabled: continue
		var cell := Vector2i(t.index%board.width,t.index/board.width)
		for d in 4:
			var p := cell
			while true:
				p += Board.STEPS[d]
				if p.x<0 or p.x>=board.width or p.y<0 or p.y>=board.height: break
				var next := _tiles[p.y*board.width+p.x]
				if next.disabled: continue
				t.set_focus_neighbor([SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM,SIDE_LEFT][d],t.get_path_to(next))
				break


func _turn(n: int) -> void:
	if board.solved(): return
	var old := board.tiles.duplicate()
	var count := board.live.size()
	if not board.rotate(n): return
	_moves.append(old)
	if _moves.size()>96: _moves.pop_front()
	_changed(n)
	Audio.sfx("collar" if board.solved() else ("link" if board.live.size()>count else "click"))


func _rewind() -> void:
	if _moves.is_empty() or board.solved(): return
	board.restore(_moves.pop_back())
	_changed()


func _start_over() -> void:
	if board.solved(): return
	_moves.append(board.tiles.duplicate())
	board.reset()
	_changed()


func _suggest() -> void:
	var pick := board.hint()
	if pick<0: return
	_sync(-1,pick)
	_tiles[pick].grab_focus()
	Audio.sfx("link")


func _changed(turned := -1) -> void:
	GameState.workbench_drafts[Line.ORDER[_index]] = board.tiles.duplicate()
	_sync(turned)
	if board.solved():
		GameState.save_game()
		_ready_to_pay.grab_focus()


func _sync(turned := -1, hint := -1) -> void:
	for tile in _tiles:
		tile.refresh(hint,tile.index == turned)
	var lit := board.solved()
	_progress.text = "%d OF %d   /   LIVE" % [board.live.size(),board.tiles.size()]
	_hint.disabled = lit
	_undo.disabled = lit or _moves.is_empty()
	_reset.disabled = lit or board.tiles == board._initial
	_ready_to_pay.disabled = not lit
	if lit:
		_footer.text = "All lit. Your discount is saved until you pay for parts."
		_footer.add_theme_color_override("font_color",UITheme.MINT)
	elif hint >= 0:
		_footer.text = "Turn the marked tile once. Row %d   /   column %d." % [hint/board.width+1,hint%board.width+1]
	else:
		_footer.text = "Solid dots have power. You can leave and return anytime."
