extends RefCounted
## A whole cabinet run is its deck seed and a short input tape. No campaign
## loadout, tickets, wallet or random sequence ever enter the simulation.
const Fight := preload("res://scripts/combat/combat_session.gd")
const RIVALS := ["byte_bully","packet_jackal","tunnel_warden","ice_barron","ghost_admin","riot"]
const JACKET := "jacket_arcade"
const MAX_HP := 54
const POWER := 4
const ARMOR := 4
const PATCH := 16
const MAX_TAPE := 256
const FORMAT := 1

var deck := 0
var tape := ""
var splits := []
var duel: Fight
var wins := 0
var moves := 0
var attack := 6
var defense := 3
var charge := 1
var hp := MAX_HP


func start(first_seed: int) -> void:
	splits.clear()
	deck = first_seed
	tape = ""
	wins = 0
	moves = 0
	attack = 6
	defense = 3
	charge = 1
	hp = MAX_HP
	_deal()


func _deal() -> void:
	duel = Fight.new()
	duel.init({"attack":attack,"defense":defense,"integrity":MAX_HP,"charge":charge,
		"crit":.05,"echoes_recovered":true},RIVALS[wins],deck + wins*997)
	duel.player_hp = hp


func finished() -> bool:
	return won() or duel.outcome == Fight.LOSE or tape.length() >= MAX_TAPE


func won() -> bool:
	return wins == RIVALS.size()


func choosing() -> bool:
	return not finished() and duel.outcome == Fight.WIN


func score() -> int:
	var points := wins * 1000
	if won(): return points + hp*5 + maxi(0,60-moves)*10
	if duel.outcome == Fight.WIN: return points
	return points + floori(1000.*(duel.enemy_max-duel.enemy_hp)/duel.enemy_max)


func act(key: String) -> bool:
	if finished(): return false
	if choosing():
		match key:
			"a": attack += POWER
			"d": defense += ARMOR
			"h": hp = mini(MAX_HP, hp+PATCH)
			_: return false
		charge = 2 if key == "h" else 1
		attack += 2
		defense += 2
		_deal()
	else:
		match key:
			"s": duel.player_exploit()
			"c":
				if not duel.can_catch(): return false
				duel.player_firewall()
			"x":
				if duel.charge != duel.FULL: return false
				duel.player_surge()
			_: return false
		moves += 1
		hp = duel.player_hp
		if duel.outcome == Fight.WIN:
			wins += 1
			splits.append({"moves":moves,"hp":hp})
	tape += key
	return true


func snapshot() -> Dictionary:
	return {"format":FORMAT,"deck":deck,"tape":tape}


func restore(saved: Dictionary) -> bool:
	if saved.get("format") != FORMAT or not saved.get("tape") is String: return false
	var record: String = saved.tape
	var number: Variant = saved.get("deck")
	if not (number is int or number is float) or number < 0 or number > 2147483647 or number != int(number): return false
	if record.length() > MAX_TAPE: return false
	start(int(number))
	for key in record:
		if not act(key): return false
	return true
