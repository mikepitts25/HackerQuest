extends Control
## A non-timed decision inside a timed chase. All outcomes, including the
## odd-dollar split, come from the same calculation as the live penalty.
signal chosen(action: String)
const Print := preload("res://scripts/nightline/print.gd")

var _active := false
var _hud: Control
var _old_tint: Color


func open(hud: Control, zone: String) -> void:
	name = "TraceReview"
	_hud = hud
	_old_tint = hud.modulate
	hud.modulate.a = 0.
	_active = true
	GameState.lock_ui()
	add_to_group("trace_review")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self)
	var stack := Print.column(Print.frame(self,28,673),16)
	var top := Print.row(stack)
	Print.label(top,"TRACE PAUSED    /    %d SECONDS LEFT" % ceili(GameState.trace_seconds_left),26,UITheme.CORAL,UITheme.HEAD,true)
	var back := Print.button(top,"Back",_finish.bind("back"))
	back.name = "BackToChase"
	back.custom_minimum_size.x = 112
	var scroller := ScrollContainer.new()
	scroller.follow_focus = true
	scroller.size_flags_vertical = SIZE_EXPAND_FILL
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(scroller)
	var list := Print.column(scroller,16)
	var lead := Print.row(list,16)
	var face := Print.image(lead,Print.face("tracker_unit"),Vector2(204,204))
	face.size_flags_vertical = SIZE_SHRINK_BEGIN
	var info := Print.column(lead,6)
	Print.label(info,"TRACE UNIT",51,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(info,"The patrol has your signal. Cross the district line or stay and fight.",26,UITheme.TEXT,UITheme.BODY,true)
	var foe: Dictionary = GameData.ENEMIES.tracker_unit
	var player := GameState.combat_stats()
	var sheet := Print.column(Print.box(list,UITheme.GLASS,18),10)
	_line(sheet,"","HP","ATTACK","DEFENSE",UITheme.MUTED)
	_line(sheet,"You",player.integrity,player.attack,player.defense,UITheme.MINT)
	_line(sheet,"Patrol",foe.integrity,foe.attack,foe.defense,UITheme.CORAL)
	if player.attack<foe.defense:
		Print.label(sheet,"Your attack is below their defense. Travel is safer.",24,UITheme.GOLD,UITheme.STRONG,true)
	var risk := GameState.bust_cost()
	var stakes := Print.column(Print.box(list,UITheme.GLASS,16,UITheme.CORAL),9)
	Print.label(stakes,"FIGHT   /   NO RETREAT",25,UITheme.CORAL,UITheme.HEAD)
	Print.label(stakes,"Win for %d XP and clear all Heat." % foe.loot.xp,27,UITheme.MINT,UITheme.STRONG,true)
	var loss := "Lose or run out of time and the patrol takes %s. Heat falls to 50." % risk.stake
	if risk.cash==0 and risk.bots==0: loss = "Lose or run out of time and Heat falls to 50. You have no cash or bots to lose."
	Print.label(stakes,loss,25,UITheme.TEXT,UITheme.BODY,true)
	var safe := Print.column(Print.box(list,UITheme.GLASS,16,UITheme.GOLD),5)
	Print.label(safe,"TRAVEL   /   %s" % GameData.DISTRICTS[zone].name.to_upper(),25,UITheme.GOLD,UITheme.HEAD)
	Print.label(safe,"Keep your cash and bots. Leave with %d Heat." % mini(GameState.heat,GameState.trace_escape_heat()),25,UITheme.TEXT,UITheme.BODY,true)
	var fight := Print.button(stack,"Fight the unit",_finish.bind("fight"),false,82)
	fight.name = "StandGround"
	var escape := Print.button(stack,"Travel to %s" % GameData.DISTRICTS[zone].name,_finish.bind("escape"),true,90)
	escape.name = "LeaveNow"
	Navigation.push(self,escape)


func _line(list: Control, label: String, hp: Variant, attack: Variant, defense: Variant, color: Color) -> void:
	var line := Print.row(list,2)
	for value in [label,hp,attack,defense]:
		var tag := Print.label(line,str(value),23 if label.is_empty() else 31,color,UITheme.HEAD)
		tag.size_flags_horizontal = SIZE_EXPAND_FILL
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish("back")


func _finish(action: String) -> void:
	if not _active: return
	_active = false
	remove_from_group("trace_review")
	_hud.modulate = _old_tint
	hide()
	GameState.unlock_ui()
	queue_free()
	chosen.emit(action)


func _exit_tree() -> void:
	if _active and is_instance_valid(GameState):
		if is_instance_valid(_hud): _hud.modulate = _old_tint
		GameState.unlock_ui()
