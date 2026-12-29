extends Panel
## The case on the counter. Never change equipment when browsing.
const Print := preload("res://scripts/nightline/print.gd")
const Art := preload("res://scripts/ui/signal_art.gd")
const Product := preload("res://scripts/nightline/product.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Turntable := preload("res://scripts/nightline/turntable.gd")
var item := ""
var _alert: Label
var _action: Button
var _comparison: Label
var _stand: Control
var _back: Button


func open(id: String, catalog: Dictionary, description: String, action: String, price: int, perform: Callable) -> void:
	item=id
	name="Inspection"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var col := Print.column(Print.frame(self,28,710),15)
	var title := Print.row(col)
	Art.badge(title,"bag",35,UITheme.MAGENTA)
	Print.label(title,"PAWN SHOP    /    "+("FITTING ROOM" if id in GameData.COSMETICS else "INSPECT"),25,UITheme.MUTED,UITheme.HEAD,true)
	Print.label(title,"$%d" % GameState.cash,31,UITheme.MINT,UITheme.STRONG)
	Print.label(col,catalog.name.to_upper(),45,UITheme.PAPER,UITheme.DISPLAY,true)
	var scroll := ScrollContainer.new()
	scroll.name="DetailScroll"
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.follow_focus=true
	scroll.scroll_deadzone=14
	col.add_child(scroll)
	var sheet := Print.column(scroll,14)
	sheet.size_flags_vertical=SIZE_EXPAND_FILL
	if id in GameData.COSMETICS:
		_stand=Turntable.new()
		_stand.name="FittingRoom"
		_stand.open(sheet,1)
		_stand.custom_minimum_size.y=380.
		var proposed := GameState.equipped.duplicate()
		proposed[catalog.slot]=id
		Operator.dress(_stand._model,GameState.skin_tone,proposed.outfit,proposed.hat,GameState.appearance)
	else:
		var photo := Print.image(sheet,Product.illustration(id),Vector2(0,268),TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		photo.name="ItemPhoto"
		photo.size_flags_vertical=SIZE_EXPAND_FILL
		Art.brackets(photo,UITheme.MAGENTA,8.)
	var gear := id in GameData.GEAR
	var detail: String = catalog.desc
	if gear:
		var source := description.get_slice("\n",0)
		if source.begins_with("Defeat") or source.begins_with("Earned"):
			detail = source+". "+detail
	Print.label(sheet,detail,26,UITheme.TEXT,UITheme.BODY,true)
	var box := Print.column(Print.box(sheet,UITheme.GLASS,18,UITheme.MINT),6)
	var heading := "EFFECT"
	if gear: heading="YOUR STATS    /    WHEN EQUIPPED"
	elif id in GameData.COSMETICS: heading="STYLE"
	Print.label(box,heading,22,UITheme.MINT,UITheme.HEAD,true)
	_comparison=Print.label(box,Product.forecast(id,GameState),26,UITheme.PAPER,UITheme.STRONG,true)
	var alert := ""
	if price>=0:
		if price>GameState.cash: alert="You need $%d more." % (price-GameState.cash)
		else: alert="$%d left after purchase." % (GameState.cash-price)
		if catalog.get("status_req",0)>GameState.status_index():
			alert="Requires %d REP." % GameData.STATUS_RANKS[catalog.status_req].rep
	_alert=Print.label(col,alert,24,UITheme.GOLD,UITheme.STRONG,true)
	_alert.visible=alert!=""
	var steps := Print.row(col,12)
	_back=Print.button(steps,"Back",close)
	Art.button(_back,"back",32,UITheme.MAGENTA)
	_back.name="BackToShelf"
	_back.custom_minimum_size.x=168
	_action=Print.button(steps,action,perform if perform.is_valid() else close,true,88)
	_action.name="UseOffer"
	_action.disabled=not perform.is_valid()
	_action.size_flags_horizontal=SIZE_EXPAND_FILL
	Navigation.horizontal(steps)
	Navigation.push(self,_back)


func warning(text: String) -> void:
	_alert.text=text
	_alert.add_theme_color_override("font_color",UITheme.CORAL)
	_alert.visible=true


func _input(event: InputEvent) -> void:
	if visible and Navigation.page()==self and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if not visible:return
	hide()
	queue_free()
