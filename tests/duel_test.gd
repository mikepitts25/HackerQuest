extends "res://tests/route_driver.gd"
## Deterministic encounter checks and reproducible estimates. The three
## simple policies are examples of play, not a model of human win rates.
const Fight := preload("res://scripts/combat/combat_session.gd")
const SAMPLES := 1000
const MATCHES := [
	# Form, Attack, Defense, HP, Crit chance, Tickets when applicable
	["byte_bully",0,0,22,0.0], ["byte_bully",3,0,24,0.0], ["byte_bully",3,0,26,0.0],
	["byte_bully",3,3,34,.05], ["packet_jackal",6,0,28,0.0], ["packet_jackal",6,3,30,.0],
	["tunnel_warden",9,3,34,0.0], ["ice_barron",12,3,39,.0],
	["ghost_admin",16,7,48,.05], ["riot",19,7,48,.05], ["riot",19,13,75,.15],
	["r10t_final",19,7,52,.05], ["r10t_final",19,13,71,.15], ["r10t_final",19,13,83,.15],
	["trunk",19,7,52,.05], ["trunk",19,13,73,.15,"$$$$$$"],
	["trunk",19,13,85,.15,"VVVVVV"], ["trunk",24,16,95,.15],
	["trunk",21,13,73,.15,"$$$$$$"], ["trunk",21,13,79,.15,"V$V$V$"],
	["trunk",21,13,85,.15,"VVVVVV"]
]

func scenario() -> void:
	_mechanics()
	var results := []
	for row in MATCHES:
		var result := _sample(row)
		print(row,"   ",result.wins)
		results.append(result)
		if row[0] == "byte_bully" and row[3] in [24,26]:
			ok(result.wins[0] <= 20, "Starting gear still needs a plan")
			ok(result.wins[1] > 100 and result.wins[2] >= 985, "A thoughtful route is viable at first contact")
		if row[0] in ["r10t_final","trunk"] and row[2] == 13:
			ok(result.wins[2] >= 600, "Campaign gear can win the finale")
			if row[0] == "trunk" and row[1] == 21:
				ok(result.wins[2] > result.wins[1] and result.wins[1] > result.wins[0], "Reading the forecast still matters with Marrow’s drop")
	var f := FileAccess.open(QA.output("night-line-balance.json"),FileAccess.WRITE)
	if not ok(f != null, "Balance report writable"): return
	f.store_string(JSON.stringify({"samples":SAMPLES,"policies":["strike","strike_surge","tactical"],"matches":results},"\t"))
	f.close()
	if failures == 0: print("DUELS PASSED • ",SAMPLES*3*results.size()," simulations")


func _mechanics() -> void:
	var s := Fight.new()
	var stats := {"attack":6,"defense":3,"integrity":88,"crit":0.0,"train":"VV$$V$"}
	var next_draws := {}
	for opening in 60:
		s.init(stats,"byte_bully",opening)
		ok(s.intent=="exploit" and not s.critical and s.following=="ddos","Consistent first forecast")
		s.player_exploit()
		ok(s.intent=="ddos" and not s.critical and s.catch_gain()==2,"Room to learn the first Catch")
		next_draws[s.following] = true
	ok(next_draws.has("firewall") and next_draws.has("exploit"),"Second decision still varies")
	s.init(stats,"packet_jackal",42)
	ok(s.hijack() and s.can_catch() and s.catch_damage() == 0 and s.catch_gain() == 2, "Hijack visible")
	var next := s.following
	s.player_firewall()
	ok(s.player_hp == 88 and s.charge == 2 and not s.can_catch() and s.intent == next, "Hijack trades next defense for two charge")
	s.init(stats,"tunnel_warden",42)
	var left := s.player_hp-s.catch_damage()
	s.player_firewall()
	ok(s.undertow and s.strike >= 9 and s.player_hp == left, "Warden grants one amplified Strike")
	var damage := s.strike
	s.player_exploit()
	ok(not s.undertow and damage > s.strike, "Undertow expires")
	s.init(stats,"ice_barron",42)
	s.player_hp -= 11
	var heal := s.catch_heal()
	s.player_firewall()
	ok(heal > 0 and s.player_hp == 77+heal and not s._enemy_guard and s.charge == 1, "Stolen shield and repair")
	s.init(stats,"ghost_admin",42)
	s.player_exploit()
	ok(s.faded and s.strike <= 2, "Faded damage visible")
	s.player_program({"heal":5})
	ok(not s.faded,"Non-Strike breaks the mirror")
	s.init(stats,"riot",42)
	s.turn = 2
	s.intent = "exploit"
	s.charge = 1
	ok(s.draining(),"Drain announced before turn three")
	s.player_exploit()
	ok(s.charge == 1,"Drain takes one unprotected charge")
	s.turn = 5
	s.intent = "ddos"
	s.player_firewall()
	ok(s.charge == 3,"A Catch prevents Drain")
	s.init(stats,"deep_marrow",42)
	s.player_hp = 46
	s.intent = "ddos"
	s.incoming = 29
	var net := s.catch_heal()-s.catch_damage()
	s.player_firewall()
	ok(s.player_hp == 46+net and net == 0,"Marrow's heal resolves before damage")
	s.init(stats,"trunk",42)
	s.player_hp = 40
	var base := s.surge_damage()
	s.player_surge()
	ok(s.turn == 0 and s.enemy_hp == s.enemy_max and s.tickets() == "VV","No warm-up skip")
	for pair in ["VV","$$","V$"]:
		s.charge = 3
		var amount := s.surge_damage()
		var restored := s.surge_heal()
		var before := s.enemy_hp
		var hp := s.player_hp
		ok(s.tickets() == pair and amount == base+3*pair.count("$") and restored == 2*pair.count("V"), "Forecast "+pair)
		s.player_surge()
		ok(s.enemy_hp == before-amount and s.player_hp == hp+restored and s.charge == 0,"Resolve "+pair)
	ok(s.tickets().is_empty() and s.surge_damage() == base and s.surge_heal() == 0,"Each stop only once per duel")
	var previous := s.enemy_hp
	s.init(stats, "trunk", 42)
	ok(s.enemy_hp > previous and s.tickets() == "VV" and not s.faded and not s.undertow, "No cross-fight state leakage")
	var alone := stats.duplicate()
	alone.marrow_cleared = true
	s.init(alone,"r10t_final", 91)
	s.enemy_hp = s.enemy_max/2
	s.player_exploit()
	ok(not s._gauntlet and s.form() == "r10t_final","An already defeated guardian cannot return")
	s.init(stats,"r10t_final",91)
	s.enemy_hp = s.enemy_max/2
	s.player_exploit()
	ok(s._gauntlet and s.form() == "deep_marrow","Undefeated guardian interrupts the rematch")
	# The forecast must not consume RNG or rely on frame frequency.
	for key: String in GameData.ENEMIES:
		s.init(stats,key,53)
		var twin := Fight.new()
		twin.init(stats,key,53)
		for turn in 12:
			if s.outcome != s.ONGOING:break
			for view in 3:
				s.catch_damage()
				s.surge_damage()
				s.can_catch()
			ok([s.intent,s.incoming,s.strike,s.enemy_hp,s.player_hp] == [twin.intent,twin.incoming,twin.strike,twin.enemy_hp,twin.player_hp], "Stable preview "+key)
			next = s.following
			var form := s.form()
			_act(s,2)
			_act(twin,2)
			if s.outcome == s.ONGOING and form == s.form() and next != "tide":
				ok(s.intent == next,"Next card matches forecast "+key)


func _act(s: Fight, policy: int) -> void:
	if policy == 0 or s.strike >= s.enemy_hp:
		s.player_exploit()
	elif s.charge == s.FULL:
		s.player_surge()
	elif policy == 2 and s.can_catch() and (s.hijack() or s.siphon() or s.draining() or s.faded or s.intent == "ddos" or s.critical or s.charge == 2 or s._enemy_guard or s.incoming >= s.player_hp):
		s.player_firewall()
	else:
		s.player_exploit()


func _sample(row: Array) -> Dictionary:
	var stats := {"attack":row[1],"defense":row[2],"integrity":row[3],"crit":row[4],
		"train":row[5] if row.size()>5 else "","echoes_recovered":true}
	var result := {"enemy":row[0],"stats":stats,"wins":[],"turns":[],"hp":[]}
	for policy in 3:
		var wins := 0
		var turns := 0
		var health := 0
		var timeouts := 0
		for i in SAMPLES:
			var s := Fight.new()
			s.init(stats,row[0],i)
			while s.outcome == s.ONGOING and s.turn < 60:
				_act(s,policy)
			if s.outcome == s.ONGOING: timeouts += 1
			wins += int(s.outcome==s.WIN)
			turns += s.turn
			health += s.player_hp
		ok(timeouts == 0, "No timeouts "+str(row))
		result.wins.append(wins)
		result.turns.append(turns/float(SAMPLES))
		result.hp.append(health/float(SAMPLES))
	return result
