extends Control
## A rented rig plays two halves of one memory. Return the keepsake, and
## those screens shut off for the rest of the shift. Misses cost nothing.
signal closed(all_found: bool)
signal recovered
const Lost := preload("res://scripts/nightline/lost_property.gd")
const Print := preload("res://scripts/nightline/print.gd")

var _day := -1
var _up := false
var _body: VBoxContainer
var _guess := -1
var _action: Button
var _help: Label
var _items: Dictionary
var _pending: Array[String]
var _receipt := {}


func open() -> void:
	name = "LostProperty"
	theme = UITheme.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	_body = Print.column(Print.frame(self,26,690),12)
	GameState.lock_ui()
	Navigation.push(self)
	_up = true
	_day = GameState.day
	_build()


func _build() -> void:
	_guess = -1
	_items = {}
	Print.clear(_body)
	var pending := Lost.remaining(GameState)
	_pending = pending
	var bar := Print.row(_body)
	Print.label(bar,"DARKNET  CAFÉ    /    %d OF 8 ECHOES" % (8-pending.size()),24,UITheme.MINT,UITheme.HEAD)
	Print.space(bar)
	Print.label(bar,"%d ENERGY    $%d" % [GameState.energy,GameState.cash],23,UITheme.PAPER,UITheme.STRONG)
	if not _receipt.is_empty():
		_after()
	elif pending.is_empty():
		_done()
	elif not GameState.cafe_rig_rented:
		_offer()
	else:
		_prompt()


func _photo(tex: Texture2D, height: int, fit := false) -> void:
	var image := Print.image(_body,tex,Vector2(0,height),TextureRect.STRETCH_KEEP_ASPECT_CENTERED if fit else TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	image.size_flags_vertical = Control.SIZE_EXPAND_FILL


func _offer() -> void:
	_photo(Print.scene(4),250)
	Print.label(_body,"LOST & FOUND",57,UITheme.PAPER,UITheme.DISPLAY)
	Print.label(_body,"Eight booths are playing fragments of the last ride on Train Nine. Each pair is looking for something they left behind.",29,UITheme.PAPER,UITheme.BODY,true)
	var details := Print.column(Print.box(_body,UITheme.GLASS,18,UITheme.MINT),10)
	Print.label(details,"ONE RENTAL   /   $5 UNTIL SLEEP",26,UITheme.MINT,UITheme.HEAD)
	Print.label(details,"Return the object that fits both clues. Each echo costs 1 energy and pays $35. Wrong guesses are free. Sleeping resets the booths.",24,UITheme.TEXT,UITheme.BODY,true)
	Print.label(details,"Clear all eight to cut R10T’s attack by 3. He’ll appear once Oracle’s last contract is complete.",23,UITheme.TEXT,UITheme.BODY,true)
	var low := GameState.energy < _pending.size()
	var enough := GameState.cash >= Lost.RENT
	var label := "Rent rig   /   $5"
	if low: label = "Refill to %d energy first" % _pending.size()
	elif not enough: label = "You need $5 to rent"
	var b := Print.button(_body,label,_rent,true,85)
	b.disabled = low or not enough
	b.name = "Rent"
	Print.button(_body,"Back to city",_close)


func _rent() -> void:
	if not _up: return
	if Lost.rent(GameState):
		Audio.sfx("cash")
		_build()
	else:
		var choose := _body.find_child("Rent",true,false) as Button
		if choose: choose.text = "Rental failed   /   Retry $5"


func _prompt() -> void:
	Print.label(_body,"WHAT DID THEY LOSE?",42,UITheme.PAPER,UITheme.DISPLAY)
	var request: Array = Lost.OBJECTS[Lost.answer(GameState)]
	for i in 2:
		var block := Print.row(Print.box(_body,UITheme.GLASS,12,UITheme.MINT if i == 0 else UITheme.GOLD),14)
		var n := int(_pending[i%_pending.size()].get_slice("_",2))+1
		Print.label(block,"%02d" % n,30,UITheme.MINT if i == 0 else UITheme.GOLD,UITheme.HEAD)
		Print.label(block,"“%s”" % request[i+1],25,UITheme.PAPER,UITheme.BODY,true)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	_body.add_child(grid)
	for n: int in Lost.shuffle_for(_day,79):
		var b := Button.new()
		b.name = "Object_%d" % n
		b.custom_minimum_size.y = 121
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_ALL
		b.accessibility_name = Lost.OBJECTS[n][0]
		grid.add_child(b)
		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(margin)
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge in ["top","bottom","left","right"]:
			margin.add_theme_constant_override("margin_"+edge,6)
		var tile := Print.column(margin,0)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art := Print.image(tile,Print.keepsake(n),Vector2.ZERO,TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var label := Print.label(tile,Lost.OBJECTS[n][0],21,UITheme.PAPER,UITheme.STRONG)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items[n] = {"tile":b,"name":label}
		b.pressed.connect(_select.bind(n))
	_help = Print.label(_body,"Match both clues to one object. A miss costs nothing.",22,UITheme.MUTED,UITheme.BODY,true)
	_help.custom_minimum_size.y = 54
	var bottom := Print.row(_body)
	var back := Print.button(bottom,"Leave",_close,false,84)
	back.custom_minimum_size.x = 143
	_action = Print.button(bottom,"Choose an object",_guess_item,true,84)
	_action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action.name = "ReturnObject"
	_action.disabled = true
	_colorize()


func _colorize() -> void:
	for i: int in _items:
		var on := i == _guess
		Print.paint(_items[i].tile,UITheme.MINT if on else Color("102934"))
		_items[i].name.add_theme_color_override("font_color",UITheme.INK if on else UITheme.PAPER)


func _select(n: int) -> void:
	if not _up or _items[n].tile.disabled: return
	_guess = n
	_colorize()
	_action.text = "Return   /   %d energy" % mini(2,_pending.size())
	_action.disabled = false
	_help.text = "%s selected. Return it to the booths?" % Lost.OBJECTS[n][0]
	_help.add_theme_color_override("font_color",UITheme.MINT)


func _guess_item() -> void:
	if not _up or _guess < 0: return
	var check := Lost.return_item(GameState,_day,_guess)
	if check.has("error"):
		_help.text = check.error
		_help.add_theme_color_override("font_color",UITheme.CORAL)
		if check.get("retry",false): return
		_items[_guess].tile.disabled = true
		_items[_guess].tile.modulate = Color("7a8896")
		_action.disabled = true
		_action.text = "Try another"
		_guess = -1
		_colorize()
		return
	_receipt = check
	_receipt.item = _guess
	recovered.emit()
	Audio.sfx("link")
	_build()


func _after() -> void:
	var i: int = _receipt.item
	_photo(Print.keepsake(i),245,true)
	Print.label(_body,"%s   /   RETURNED" % Lost.OBJECTS[i][0].to_upper(),36,UITheme.MINT,UITheme.DISPLAY,true)
	Print.label(_body,"“%s”" % Lost.OBJECTS[i][3],33,UITheme.PAPER,UITheme.STRONG,true)
	Print.label(_body,"+$%d      +%d XP" % [_receipt.gain,_receipt.xp],26,UITheme.GOLD,UITheme.HEAD)
	if _receipt.done:
		_done()
	else:
		Print.button(_body,"Next recording",_next,true,84)
		Print.button(_body,"Back to city",_close)


func _next() -> void:
	if not _up: return
	_receipt.clear()
	_build()


func _done() -> void:
	if _receipt.is_empty():_photo(Print.scene(4),245)
	var detail := "Every screen is quiet. R10T’s attack drops from 22 to 19. He’s waiting on the café floor."
	if GameState.cafe_riot_beaten: detail = "It’s quiet enough to hear the cat purr."
	elif not GameState.final_contract_complete(): detail = "The booths go dark. Complete Oracle’s last contract before R10T will face you."
	Print.label(_body,detail,26,UITheme.TEXT,UITheme.BODY,true)
	Print.button(_body,"Back to the café",_close,true,84)


func _input(event: InputEvent) -> void:
	if _up and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	if not _up: return
	_up = false
	hide()
	GameState.unlock_ui()
	closed.emit(Lost.remaining(GameState).is_empty())
	queue_free()


func _exit_tree() -> void:
	if _up: GameState.unlock_ui()
