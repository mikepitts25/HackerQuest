extends RefCounted
## Both the arcade and the campaign read the revealed hand, never the RNG.
const Fight := preload("res://scripts/combat/combat_session.gd")


static func read(s: Fight, arcade := false) -> Dictionary:
	var intent := ""
	var upcoming := ""
	var guide := ""
	var moves := {"ddos":"FLOOD","exploit":"STRIKE","trace_lock":"LOCK","firewall":"SHIELD","tide":"SHIELD OR FLOOD"}
	upcoming = "THEN    " + moves[s.following]
	var move: String = moves[s.intent]
	if s.intent == "firewall":
		intent = "SHIELD   /   +%d HP" % s.recovery
		guide = "No hit this turn. They’ll heal up to %d HP and halve your next Strike." % s.recovery
	else:
		intent = "%s%s    /    −%d HP" % ["CRITICAL " if s.critical else "",move,s.incoming]
		if s.intent == "trace_lock":
			guide = "Lock slips through Catch and makes escape harder for one turn." if not arcade and s.enemy.get("flee",true) else "Lock slips through Catch. Strike to build charge."
		elif not s.can_catch():
			guide = "You just caught a hit. Strike or use a program to ready Catch." if not arcade else "Strike to ready Catch again."
		elif s.intent == "ddos":
			guide = "Catch the flood. Take only %d damage and build up to 2 charge." % s.catch_damage()
		else:
			guide = "Strike builds 1 charge. Catch cuts damage to %d and builds 1 charge. You can’t catch twice in a row." % s.catch_damage()
	if s.strike >= s.enemy_hp:
		guide = "A Strike will end this phase before they can move."
	elif s.charge == s.FULL:
		var pair := s.tickets()
		if "V" in pair or "$" in pair:
			guide = "Surge interrupts. Two stops add %d damage and restore up to %d HP. Bonuses included below." % [pair.count("$")*3,pair.count("V")*2]
		else:
			guide = "Surge hits through armor and cancels this move. You can save it for a heavier hit."
	elif s.enemy_id == "byte_bully" and s.turn == 0:
		guide = "Strike builds 1 charge. Save Catch for his Flood next turn. You can’t catch twice in a row."
	elif s.draining():
		guide = "Drain steals 1 charge on hit. Catch it to keep your charge." if s.can_catch() else "Drain steals 1 charge on hit. Catch is recovering."
	elif s.hijack() and s.can_catch():
		guide = "Hijack blocks his Lock and builds up to 2 charge. You can’t Catch the next move."
	elif s.siphon() and s.can_catch():
		guide = "Siphon stops his Shield, steals the repair and adds 1 charge. You can’t Catch the next move."
	elif s.undertow:
		guide = "Undertow! Your Strike hits 80% harder this turn. The bonus is included below."
	elif s.form() == "tunnel_warden" and s.intent == "ddos" and s.can_catch():
		guide = "Catch the Flood for 2 charge and a stronger Strike next turn."
	elif s.form() == "deep_marrow" and s.intent == "ddos" and s.can_catch():
		guide = "Catch restores %d HP before you take %d damage." % [s.catch_heal(),s.catch_damage()]
	elif s.faded:
		guide = "She’s fading. Another Strike only grazes her. Change moves to break the pattern."
	elif s._enemy_guard and s.can_catch():
		guide = "Shield is up. Your Strike shows reduced damage. A Surge breaks through."
	elif s.following == "tide":
		guide = "Below one third HP, the Trunk’s next Shield turns into a Flood."
	return {"intent":intent,"upcoming":upcoming,"guide":guide}
