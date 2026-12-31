extends RefCounted
## A turn is a published intent followed by a response. Player and enemy rolls
## are fixed at the reveal, so opening the program drawer or rereading a move
## cannot reroll the turn. All damage previews are the actual resolved values.
const Team := preload("res://scripts/combat/reinforcements.gd")
const ONGOING := "ongoing"
const WIN := "win"
const LOSE := "lose"
const FLED := "fled"

var enemy_id := ""
var helper := ""
var help_used := false
var enemy: Dictionary = {}

var player_max := 20
var enemy_max := 10
var player_hp := 20
var enemy_hp := 10
var atk := 0
var def := 0
var crit := 0.0
var stealth := 0

var outcome := ONGOING
var turn := 0
var log: Array[String] = []

const FULL := 3
var charge := 0
var guarded := false
var intent := ""
var incoming := 0
var critical := false
var strike := 0
var spike := false
var recovery := 0
var action_text := ""
var reply_text := ""
# Always expose the next move in the deck, never roll while rendering.
var following := ""
var undertow := false
var faded := false
var _train := ""
var _used_tickets := 0
var _enemy_guard := false
var _cycle: Array = []
var _last_move := ""
var _mask := ""
var _flee_penalty := 0.0     # trace_lock makes the next JACK OUT harder
var _flee_bonus := 0.0       # proxy_smoke etc. make the next JACK OUT easier
var rng := RandomNumberGenerator.new()

# Final-gauntlet phases (enemy carries "gauntlet": true). One continuous fight:
# phase 0 = R10T; when he hits half integrity Deep Marrow throws himself in
# (phase 1); once the crew boss drops, R10T resumes at his stashed HP (phase 2)
# to be finished. enemy_id stays "r10t_final" throughout (loot/audio key off it);
# only `enemy` swaps. phase_banner lets the UI punch in a boss-burst + sting.
const GAUNTLET_INTERRUPT_ENEMY := "deep_marrow"
var _gauntlet := false
var _gauntlet_phase := 0
var _r10t_form: Dictionary = {}
var _r10t_stashed_hp := 0
var phase_banner: Dictionary = {}


func init(player_stats: Dictionary, p_enemy_id: String, seed_val := -1, friend := "") -> void:
	log.clear()
	helper = friend if friend in Team.LINE and p_enemy_id in ["script_kid","street_hacker"] else ""
	help_used = false
	turn = 0
	charge = clampi(int(player_stats.get("charge",0)),0,FULL)
	guarded = false
	undertow = false
	faded = false
	following = ""
	_train = str(player_stats.get("train", ""))
	_used_tickets = 0
	outcome = ONGOING
	_flee_penalty = 0.0
	_flee_bonus = 0.0
	_gauntlet_phase = 0
	_gauntlet = false
	phase_banner = {}
	_enemy_guard = false
	_cycle.clear()
	_last_move = ""
	action_text = ""
	reply_text = ""
	_mask = p_enemy_id
	enemy_id = p_enemy_id
	enemy = GameData.ENEMIES[p_enemy_id].duplicate(true)
	atk = int(player_stats.get("attack", 0))
	def = int(player_stats.get("defense", 0))
	crit = float(player_stats.get("crit", 0.0))
	stealth = int(player_stats.get("stealth", 0))
	if enemy_id == "r10t" and not bool(player_stats.get("endgame_loadout", false)):
		_empower_r10t()
	if enemy_id == "riot" and player_stats.get("echoes_recovered",false):
		enemy.attack -= 3
	player_max = maxi(1, int(player_stats.get("integrity", 20)))
	player_hp = player_max
	enemy_max = maxi(1, int(enemy.get("integrity", 10)))
	enemy_hp = enemy_max
	# Clearing the guardian on the walkway earns a shorter rematch. Beating
	# him inside this fight also retires him once the gauntlet is won.
	if enemy.get("gauntlet", false) and not player_stats.get("marrow_cleared",false):
		_gauntlet = true
		_gauntlet_phase = 0
		_r10t_form = enemy  # stashed so we can restore R10T after the interrupt
	if seed_val >= 0:
		rng.seed = seed_val
	else:
		rng.randomize()
	_log("> %s" % enemy.get("intro", "%s blocks your path." % enemy.name))
	_reveal()


func _empower_r10t() -> void:
	enemy["integrity"] = 220
	enemy["attack"] = 30
	enemy["defense"] = 24
	enemy["crit"] = 0.24
	enemy["intro"] = "R10T's avatar floods the channel, massively overclocked and already laughing."
	enemy["taunts"] = [
		"Come back when you own real gear.",
		"I could let the crew handle this, but watching you crash is fun.",
		"That deck is thrift-store noise.",
		"You haven't even bought the kit needed to stand here.",
	]


func form() -> String:
	return _mask


# At the terminus each surge calls two stops, in order. A voice gives
# integrity back. A spent fare burns hot. This only consumes combat charges.
func tickets() -> String:
	return _train.substr(_used_tickets,2) if _mask == "trunk" and _used_tickets < _train.length() else ""


func surge_damage() -> int:
	return 10 + ceili(atk*1.52) + (5 if _enemy_guard else 0) + tickets().count("$")*3


func surge_heal() -> int:
	return mini(player_max-player_hp,tickets().count("V")*2)


func siphon() -> bool:
	return _mask == "ice_barron" and intent == "firewall"


func hijack() -> bool:
	return _mask == "packet_jackal" and intent == "trace_lock"


func draining() -> bool:
	return _mask in ["riot","r10t_final"] and intent in ["exploit","ddos"] and (turn+1)%3 == 0


func can_catch() -> bool:
	return not guarded and (intent in ["exploit","ddos"] or siphon() or hijack())


func catch_damage() -> int:
	if not can_catch(): return incoming
	if siphon() or hijack(): return 0
	return maxi(1,roundi(incoming*.18))


func catch_gain() -> int:
	return 2 if intent == "ddos" or hijack() else 1


func catch_heal() -> int:
	if not can_catch(): return 0
	var heal := recovery if siphon() else (5 if _mask == "deep_marrow" and intent == "ddos" else 0)
	return mini(heal, player_max-player_hp)


func _clear_momentum() -> void:
	faded = false
	undertow = false


func escape_chance() -> float:
	if not enemy.get("flee",true): return 0.0
	return clampf(.4 + stealth*.1 + _flee_bonus - _flee_penalty, .05, .95)


func cover(who: String, expected_turn: int) -> bool:
	if who!=helper or turn!=expected_turn: return false
	var act := Team.offer(self)
	if act.is_empty() or not act.ready: return false
	help_used = true
	_clear_momentum()
	guarded = false
	_flee_penalty = 0.
	action_text = who.capitalize()+"   /   "+act.title
	_log(action_text)
	if act.get("flee",false):
		turn += 1
		outcome = FLED
		reply_text = ""
		return true
	charge += act.get("charge",0)
	player_hp += act.get("heal",0)
	atk += act.get("attack",0)
	def += act.get("defense",0)
	if act.has("reduce"): enemy.attack = maxi(1,enemy.attack-act.reduce)
	if act.has("damage"):
		enemy_hp = maxi(0,enemy_hp-act.damage)
		_enemy_guard = false
	_after_player_action(true)
	return true


func player_exploit() -> void:
	if outcome != ONGOING: return
	guarded = false
	_flee_penalty = 0.0
	_enemy_guard = false
	enemy_hp = maxi(0, enemy_hp-strike)
	charge = mini(FULL,charge+1)
	var name := "Undertow" if undertow else ("Glancing hit" if faded else ("Critical" if spike else "Strike"))
	action_text = "%s  −%d" % [name,strike]
	undertow = false
	faded = _mask == "ghost_admin"
	_log(action_text)
	_after_player_action()


func player_firewall() -> void:
	if outcome != ONGOING: return
	_flee_penalty = 0.0
	_clear_momentum()
	var able := can_catch()
	var steal := able and (hijack() or siphon())
	if able:
		var earned := mini(FULL-charge,catch_gain())
		charge += earned
		var restore := catch_heal()
		player_hp += restore
		incoming = catch_damage()
		undertow = _mask == "tunnel_warden" and intent == "ddos"
		var word := "Hijack" if hijack() else ("Siphon" if siphon() else "Caught")
		action_text = "%s  +%d charge" % [word,earned]
		if restore > 0: action_text += "  +%d HP" % restore
	else:
		# Older callers can request a guard any turn. A spent guard cannot
		# convert another hit. The player panel disables it in this state.
		action_text = "Guard exhausted"
	guarded = true
	_log(action_text)
	_after_player_action(steal)


func player_surge() -> void:
	if outcome != ONGOING or charge < FULL: return
	guarded = false
	_flee_penalty = 0.0
	_clear_momentum()
	var amount := surge_damage()
	var restore := surge_heal()
	player_hp += restore
	_used_tickets += tickets().length()
	_enemy_guard = false
	enemy_hp = maxi(0,enemy_hp-amount)
	charge = 0
	action_text = "Surge  −%d" % amount
	if restore > 0: action_text += "  +%d HP" % restore
	_log(action_text)
	_after_player_action(true)


func player_program(combat: Dictionary, item_name := "a program") -> void:
	if outcome != ONGOING: return
	_flee_penalty = 0.0
	guarded = false
	_clear_momentum()
	var dmg := int(combat.get("damage", 0))
	var heal := int(combat.get("heal", 0))
	var fb := float(combat.get("flee_bonus", 0.0))
	if dmg > 0:
		enemy_hp = maxi(0,enemy_hp-dmg)
		action_text = "%s  −%d" % [item_name,dmg]
	if heal > 0:
		var restored := mini(heal,player_max-player_hp)
		player_hp += restored
		action_text = "%s  +%d" % [item_name,restored]
	if fb > 0.0:
		_flee_bonus = fb
		action_text = "Exit chance boosted"
	_log(action_text)
	_after_player_action()


func player_jack_out() -> void:
	if outcome != ONGOING: return
	_clear_momentum()
	var chance := escape_chance()
	guarded = false
	_flee_bonus = 0.0
	_flee_penalty = 0.0
	if chance > 0.0 and rng.randf() < chance:
		outcome = FLED
		action_text = "Disconnected"
		reply_text = ""
		_log(action_text)
		return
	action_text = "Exit blocked"
	_log(action_text)
	_after_player_action()


# Items the player can run as a PROGRAM this fight: owned consumables that carry
# a combat block. Returns [{id, name, combat}], for the UI to render.
static func available_programs(inventory: Dictionary, botnet_size := 0) -> Array:
	var out: Array = []
	for id in inventory:
		if inventory[id] <= 0:
			continue
		var c: Dictionary = GameData.CONSUMABLES.get(id, {})
		if c.has("combat"):
			out.append({"id": id, "name": c.name, "combat": c.combat})
	if botnet_size >= GameData.BOTNET_FLOOD_MIN:
		out.append({"id": "botnet_flood", "name": "Botnet Flood",
			"combat": {"damage": GameData.flood_power(botnet_size)},
			"desc": "Burn half your botnet for a heavy distributed strike."})
	return out


# --- intent and resolution --------------------------------------------------

# Shuffle an enemy's authored deck without replacement. A cycle can't open
# with the same move that just closed the preceding one when alternatives exist.
func _ready_cycle() -> void:
	if _cycle.is_empty():
		_cycle = enemy.get("moveset",["exploit"]).duplicate()
		if _cycle.is_empty(): _cycle = ["exploit"]
		for i in range(_cycle.size()-1,0,-1):
			var j := rng.randi_range(0,i)
			var card: String = _cycle[j]
			_cycle[j] = _cycle[i]
			_cycle[i] = card
		# Put the teaching pair on top. The rest of the same four cards stay
		# shuffled, so holding a charged interrupt still takes judgment.
		if _last_move == "" and enemy.has("opening"):
			var pair: Array = enemy.opening.duplicate()
			for card: String in pair: _cycle.erase(card)
			pair.reverse()
			_cycle.append_array(pair)
			return
		var preferred := ""
		if _last_move == "":
			preferred = {"packet_jackal":"trace_lock","tunnel_warden":"ddos",
					"ice_barron":"firewall","ghost_admin":"ddos","trunk":"trace_lock"}.get(_mask,"")
		if _cycle.has(preferred):
			_cycle.erase(preferred)
			_cycle.push_back(preferred)
		elif _cycle.back() == _last_move:
			for i in _cycle.size():
				if _cycle[i] != _last_move:
					var pick: String = _cycle.pop_at(i)
					_cycle.push_back(pick)
					break


func _reveal() -> void:
	_ready_cycle()
	_last_move = _cycle.pop_back()
	intent = _last_move
	# The Trunk's last third accelerates. Every shield becomes a heavy hit.
	if _mask == "trunk" and enemy_hp * 3 <= enemy_max and intent == "firewall":
		intent = "ddos"
	var assault := float(enemy.attack)
	var mult := 1.0
	if intent == "ddos": mult = 1.42
	if intent == "trace_lock": mult = .57
	var opening: bool = enemy.has("opening") and turn < enemy.opening.size()
	critical = not opening and intent in ["exploit","ddos"] and rng.randf() < float(enemy.get("crit",0.0))
	var power := maxf(1.0,assault*mult*.94 - def*.44)
	incoming = maxi(1,roundi(power*rng.randf_range(.91,1.1)*(1.55 if critical else 1.0)))
	if intent == "firewall": incoming = 0
	recovery = 0
	if intent == "firewall":
		recovery = maxi(1,roundi(enemy_max*(.1 if _mask=="ice_barron" else .042)))
	var raw := maxf(1.0,4 + atk - float(enemy.defense)*.5)
	spike = rng.randf() < crit
	var bonus := 1.8 if undertow else (.45 if faded else 1.0)
	strike = maxi(1,roundi(raw*rng.randf_range(.92,1.08)*(1.7 if spike else 1.0)*(.52 if _enemy_guard else 1.0)*bonus))
	_ready_cycle()
	following = _cycle.back()
	if _mask == "trunk" and following == "firewall":
		following = "ddos" if enemy_hp * 3 <= enemy_max else "tide"


func _after_player_action(interrupt := false) -> void:
	var drain := draining() and not guarded and not interrupt
	turn += 1
	reply_text = ""
	if _gauntlet and _gauntlet_phase == 0 and enemy_hp * 2 <= enemy_max:
		_r10t_stashed_hp = maxi(1,enemy_hp)
		_gauntlet_phase = 1
		_mask = GAUNTLET_INTERRUPT_ENEMY
		enemy = GameData.ENEMIES[_mask].duplicate(true)
		enemy_max = int(enemy.integrity)
		enemy_hp = enemy_max
		phase_banner = {"title":"DEEP MARROW","subtitle":"R10T’s last defender","sting":"crew_sting"}
		_swap()
		return
	if _gauntlet and _gauntlet_phase == 1 and enemy_hp <= 0:
		_gauntlet_phase = 2
		_mask = enemy_id
		enemy = _r10t_form
		enemy_max = int(enemy.integrity)
		enemy_hp = _r10t_stashed_hp
		phase_banner = {"title":"R10T","subtitle":"The line is clear","sting":"riot_sting"}
		_swap()
		return
	if enemy_hp <= 0:
		outcome = WIN
		_log("%s disconnected." % enemy.name)
		return
	if interrupt:
		reply_text = "Interrupted"
	elif intent == "firewall":
		_enemy_guard = true
		var repair := mini(enemy_max-enemy_hp,recovery)
		enemy_hp += repair
		reply_text = "Shield up  +%d" % repair
	else:
		player_hp = maxi(0,player_hp-incoming)
		if intent == "trace_lock": _flee_penalty = .4
		var verb: String = {"ddos":"Flood","exploit":"Hit","trace_lock":"Lock"}[intent]
		reply_text = "%s  −%d" % [verb,incoming]
		if drain and charge > 0:
			charge -= 1
			reply_text += "   −1 charge"
	_log(reply_text)
	if player_hp <= 0:
		outcome = LOSE
		_log("Your connection dropped.")
		return
	_reveal()


func _swap() -> void:
	# Changes of opponent preserve charge and cost no invisible hit.
	_clear_momentum()
	_cycle.clear()
	_last_move = ""
	_enemy_guard = false
	guarded = false
	_flee_penalty = 0
	reply_text = phase_banner.title
	_log(reply_text)
	_reveal()


func _log(line: String) -> void:
	log.append(line)
