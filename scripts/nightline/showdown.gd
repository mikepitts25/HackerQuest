extends Control
## The player sees the real price of a loss before committing. The same kit
## bought here is available at the same price and rank at earlier shops.
signal decided(accepted: bool)
const Print := preload("res://scripts/nightline/print.gd")
const Portrait := preload("res://scripts/nightline/fight_plate.gd")
const KEYS := {"rig":"cyber","implant":"integrity","firewall":"defense"}
const TITLES := {"rig":"attack","implant":"HP","firewall":"defense"}
const RIVALS := {
	"byte_bully":["Mara pulled me out of the bay. I spent twelve years trying to forget that voice.","Did you even listen before you sold her?"],
	"packet_jackal":["Jun used to feed us on credit. The Trunk still bills his family for keeping him alive.","You sold his last shift. I used to eat there every night."],
	"tunnel_warden":["I heard the second train too. I was the one who closed the gate.","There was a dog on that recording. He waited here for weeks."],
	"ice_barron":["You have our passenger list. Do you have any idea what it costs to keep them dreaming?","We cancel the debt. You pocket the difference. Maybe you belong here."],
	"ghost_admin":["I saw him do it too. R10T can leave his body. We can’t.","Check the receipt. He paid you to erase the witness."],
	"deep_marrow":["That train is the only home we have left.","How much did you get for her?"],
	"riot":["Those eight voices kept me standing. Can you hear what the bay sounds like without them?"],
	"r10t_final":["My body’s gone. The train is all I have. Are you sure you want to open those doors?"],
	"trunk":["Six stops. Twelve years. One last service to the surface."],
}
const ADVICE := {
	"byte_bully":"He opens with a Strike, then a Flood. Save Catch for the Flood. At 3 charge, Surge stops his move.",
	"packet_jackal":"Hijack his Lock to take no damage and gain 2 charge. Your Catch will need a turn to recover.",
	"tunnel_warden":"Catch his Flood. The very next Strike deals 80% more damage with Undertow.",
	"ice_barron":"Siphon his Shield to steal the heal. You’ll gain 1 charge but can’t catch the next hit.",
	"ghost_admin":"She fades when you Strike. Change moves to bring her back before striking again.",
	"deep_marrow":"Catch his Flood to recover up to 5 HP before the hit.",
	"riot":"Eight echoes recovered. His attack drops from 22 to 19. Catch a Drain to protect your charge.",
	"r10t_final":"Deep Marrow will cut in halfway. Bring armor and a patch kit. Your HP carries across all three rounds.",
	"trunk":"Each Surge calls two stops. Voices heal you. Fares add damage.",
}
var _key := ""
var _active := false
var _ready_to_fight := false
var _gear: VBoxContainer
var _stats: Label
var _risk: Label


func open(key: String) -> void:
	name = "Showdown"
	theme = UITheme.theme()
	_key = key
	_active = true
	GameState.lock_ui()
	_ready_to_fight = GameState.crew_boss_ready(key)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(self, Color("06141df9"))
	var body := Print.column(Print.frame(self,30,688),15)
	var enemy: Dictionary = GameData.ENEMIES[key]
	var district: String = enemy.get("district","")
	var record: String = GameState.line_history.get(district,"V")
	var top := Print.row(body)
	Print.label(top,"NIGHT  LINE     /     " + ("R10T  CREW" if enemy.get("crew","") == "r10t" else "LAST  SERVICE"),24,UITheme.CORAL,UITheme.HEAD)
	Print.space(top)
	Print.label(top,"%d HP" % enemy.integrity,26,UITheme.PAPER,UITheme.STRONG)
	var art := Portrait.new()
	art.custom_minimum_size.y = 215
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(art)
	art.pose(key,false)
	Print.label(body,enemy.name.to_upper(),62,UITheme.PAPER,UITheme.DISPLAY)
	var replies: Array = RIVALS[key]
	Print.label(body,"“%s”" % replies[1 if replies.size()>1 and record == "$" else 0],31,UITheme.PAPER,UITheme.STRONG,true)
	var advice := Print.column(Print.box(body,UITheme.GLASS,18,UITheme.MINT),6)
	if _ready_to_fight:
		_stats = Print.label(advice,"",24,UITheme.MINT,UITheme.HEAD,true)
		var hint: String = ADVICE[key]
		if key == "r10t_final" and GameState.crew_boss_defeated("deep_marrow"):
			hint = "Deep Marrow is gone. It’s just you and R10T. Catch his Drain to protect your charge."
		elif key == "deep_marrow" and not GameState.r10t_finale_won:
			hint = "Beat him here and R10T fights alone. Catch a Flood to recover up to 5 HP before the hit."
		if key == "riot" and not GameState.combat_stats().echoes_recovered:
			hint = "Catch his floods to build charge and interrupt the heavy hits."
		Print.label(advice,hint,24,UITheme.TEXT,UITheme.BODY,true)
		_gear = Print.column(body)
		_risk = Print.label(body,"",22,UITheme.MUTED,UITheme.BODY,true)
		_draw_offer()
	else:
		var tier: int = GameData.RIOT_CREW_CHALLENGE_REQ[key]
		var needed: int = GameData.STATUS_RANKS[tier].rep
		Print.label(advice,"%d  /  %d  REPUTATION" % [GameState.reputation,needed],28,UITheme.MINT,UITheme.HEAD)
		Print.label(advice,"Connect sites at your desk or finish local work to earn %d more reputation." % (needed-GameState.reputation),25,UITheme.TEXT,UITheme.BODY,true)
	var bar := Print.row(body,12)
	var cancel := Print.button(bar,"Back to city",_decide.bind(false),false,92)
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Navigation.push(self,cancel)
	if _ready_to_fight:
		var fight := Print.button(bar,"Challenge",_decide.bind(true),true,92)
		fight.name = "Challenge"
		fight.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fight.size_flags_stretch_ratio = 1.7


func _draw_offer() -> void:
	Print.clear(_gear)
	var stats := GameState.combat_stats()
	_stats.text = "YOU    /    %d HP     %d ATTACK     %d DEFENSE     $%d" % [stats.integrity,stats.attack,stats.defense,GameState.cash]
	var stakes := "one data packet" if GameState.inventory.get("stolen_data",0)>0 else "$%d" % int(GameState.cash*.25)
	var prize: String = GameData.ENEMIES[_key].loot.get("gear","")
	var win := "Win the %s." % GameData.GEAR[prize].name if prize != "" else "Win to open the next passage."
	_risk.text = "%s   A defeat costs %s." % [win,stakes]
	if GameData.ENEMIES[_key].get("practice",false):
		_risk.text = "%s   Free rematches. Used items stay spent." % win
	var pick := _best_offer()
	if pick == "": return
	var gear: Dictionary = GameData.GEAR[pick]
	var stat: String = KEYS[gear.slot]
	var gain := int(gear[stat])-int(GameState.gear_stat(gear.slot,stat))
	var action := "Equip" if GameState.owns_gear(pick) else "Buy & equip   $%d" % gear.price
	var deal := Print.button(_gear,"%s   /   +%d %s   /   %s" % [gear.name,gain,TITLES[gear.slot],action],_take.bind(pick),false,80)
	deal.name = "Prepare"
	preload("res://scripts/nightline/product.gd").on_button(deal,pick,53)


func _best_offer() -> String:
	# Owned upgrades come first. Never soft-lock a player who is low on cash.
	for free in [true,false]:
		for id in ["rig_trunkneedle","rig_ghostroot","rig_corpbreaker","rig_zeroday","rig_tunnel_splice","rig_kiosk_needle","rig_breaker","rig_sidewalk_slicer","rig_script",
				"fw_black","fw_ice","fw_foam","imp_ghost","imp_neural","imp_reflex"]:
			var g: Dictionary = GameData.GEAR[id]
			if GameState.owns_gear(id) != free: continue
			if not free:
				if g.slot == "rig" or GameState.cash < g.price or GameState.status_index() < int(g.get("status_req",0)): continue
				if _key == "byte_bully" and id not in ["fw_foam","imp_reflex"]: continue
			var stat: String = KEYS[g.slot]
			if int(g[stat]) > int(GameState.gear_stat(g.slot,stat)):
				return id
	return ""


func _take(id: String) -> void:
	if not _active or id != _best_offer(): return
	var change := func(next: Node) -> void:
		if next.owns_gear(id) or next.buy_gear(id):
			next.equip_gear(id)
	if not GameState.commit_reward(change):
		_stats.text="Couldn’t save. Nothing spent. Check free space and retry."
		return
	Audio.sfx("link")
	_draw_offer()


func _input(event: InputEvent) -> void:
	if _active and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_decide(false)


func _decide(confirmed: bool) -> void:
	if not _active: return
	_active = false
	hide()
	GameState.unlock_ui()
	decided.emit(confirmed and _ready_to_fight)
	queue_free()


func _exit_tree() -> void:
	if _active:
		GameState.unlock_ui()
