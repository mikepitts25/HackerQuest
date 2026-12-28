class_name NpcDialogs
## NPC dialogue lines, shared by the 2D shell (main.gd) and the 3D shell
## (scripts/iso/main_3d.gd). Moved out of main.gd verbatim so both worlds
## speak with one voice. All state comes from GameState/GameData autoloads.


static func wanderer_line(npc_name: String) -> String:
	var lines := [
		"%s: \"Nice night for it, huh?\"" % npc_name,
		"%s: \"You look like you know your way around a terminal.\"" % npc_name,
		"%s: \"Did you hear something? ...Nah, probably nothing.\"" % npc_name,
		"%s: \"This city never sleeps. Neither do I, apparently.\"" % npc_name,
		"%s: \"Spare a thought for the little networks, yeah?\"" % npc_name,
	]
	return lines.pick_random()


static func lines_for(id: String) -> Array:
	match id:
		"pix":
			return pix_lines()
		"riot":
			return riot_lines()
		"glitch":
			return glitch_lines()
		"vex":
			return vex_lines()
		"marlowe":
			return marlowe_lines()
		"cipher":
			return cipher_lines()
		"oracle":
			return oracle_lines()
		"sparks":
			return sparks_lines()
		"tess":
			return tess_lines()
		"ozark":
			return ozark_lines()
		"fathom":
			return fathom_lines()
	if id in GameData.RIOT_CREW_BY_DISTRICT.values():
		return riot_crew_lines(id)
	return []


static func needs_confirmation(id: String) -> bool:
	match id:
		"sparks":
			return GameState.bulk_sell_loot_quote().count > 0
		"tess":
			return GameState.train_skill_quote().ok
		"ozark":
			return GameState.scrap_bounty_quote().ok
		"vex":
			return GameState.fence_stolen_data_quote().count > 0
		"marlowe":
			return GameState.bribe_fixer_quote().ok
	return false


static func confirm_lines_for(id: String) -> Array:
	match id:
		"sparks":
			return sparks_confirm_lines()
		"tess":
			return tess_confirm_lines()
		"ozark":
			return ozark_confirm_lines()
		"vex":
			return vex_confirm_lines()
		"marlowe":
			return marlowe_confirm_lines()
	return []


# Sparks — parts dealer. Talking dumps your whole loot bag for a premium.
static func sparks_lines() -> Array:
	var r := GameState.bulk_sell_loot_quote()
	if r.count <= 0:
		return [
			"Sparks: \"Bring me a bag of parts and I'll make it worth the walk.\"",
			"Sparks: \"Wire, drives, boards — I pay 10% over the counter for the lot.\"",
		]
	return [
		"Sparks: \"I can take the whole parts bag off you.\"",
		"Sparks: $%d for %s. Say yes and I move it now." % [r.total, "one part" if r.count==1 else "all %d parts" % r.count],
	]


static func sparks_confirm_lines() -> Array:
	var r := GameState.bulk_sell_loot()
	if r.count <= 0:
		return sparks_lines()
	return [
		"Sparks: \"Now THAT's a haul.\"",
		"Sparks: $%d, as promised. Pleasure doing business." % r.total,
	]


# Tess — trainer. Talking buys a skill point if you can pay.
static func tess_lines() -> Array:
	var r := GameState.train_skill_quote()
	if r.ok:
		return [
			"Tess: \"I can sharpen you up right now.\"",
			"Tess: \"A session runs $%d. Say yes and the skill point's yours.\"" % r.cost,
		]
	return [
		"Tess: \"I can teach you a thing or two. A session runs $%d.\"" % r.cost,
		"Tess: \"Come back when your wallet's as sharp as you think you are.\"",
	]


static func tess_confirm_lines() -> Array:
	var r := GameState.train_skill()
	if not r.ok:
		return tess_lines()
	return [
		"Tess: \"Sit. Watch. Don't blink.\"",
		"Tess: \"That'll stick. Cost you $%d — a skill point's yours.\"" % r.cost,
	]


# Ozark — scrap boss. Daily bounty: bring him parts for cash + REP.
static func ozark_lines() -> Array:
	var r := GameState.scrap_bounty_quote()
	if r.ok:
		return [
			"Ozark: \"Quota's %d parts. You've got enough.\"" % GameState.SCRAP_BOUNTY_NEED,
			"Ozark: \"Say yes and I'll take %d parts for $%d plus REP.\"" % [GameState.SCRAP_BOUNTY_NEED, r.reward],
		]
	if r.get("reason", "") == "done":
		return ["Ozark: \"You filled the quota today. Rest those hands.\""]
	return [
		"Ozark: \"Bring me %d parts and I'll pay cash AND put your name around.\"" % GameState.SCRAP_BOUNTY_NEED,
		"Ozark: \"You've got %d. Dig up the rest.\"" % r.get("have", 0),
	]


static func ozark_confirm_lines() -> Array:
	var r := GameState.scrap_bounty()
	if not r.ok:
		return ozark_lines()
	return [
		"Ozark: \"Good. The yard always needs more.\"",
		"Ozark: \"Here — $%d and a word in the right ears. Back tomorrow.\"" % r.reward,
	]


static func cipher_lines() -> Array:
	return [
		"Cipher: \"Corp Row. Took you long enough, %s.\"" % GameState.status_title(),
		"Cipher: \"The datacenters here run hot and careless. Sniff the air — the WiFi's dense.\"",
		"Cipher: \"Bring a real rig. The boxes up here don't fall to a toy.\"",
		"Cipher: \"Old procurement logs say a sentient trunk core was discarded under the bay, then someone re-keyed it as R10T.\"",
	]


static func oracle_lines() -> Array:
	if GameState.game_beaten:
		return ["Oracle: A thousand screens, and the one thing everyone wants to see is the sky."]
	if GameState.final_contract_complete():
		return ["Oracle: The shelves are full of things from the train. Match the lost property at a café booth.",
			"Oracle: The ghosts are powering his body. Keep eight echoes quiet and watch him get weaker."]
	return ["Oracle: The city discarded the Trunk when it became sentient. Then an implant gave it a human form.",
		"Oracle: You’ve met him. He calls himself R10T.",
		"Oracle: Take my last contract and link the AI datacenter at home. You’ll need 80 REP and 16 CPU."]


# Fathom — the drowned quarter's keeper. The last human voice before THE TRUNK;
# her lines track the endgame so she reads as the guide to the final contract.
static func fathom_lines() -> Array:
	if GameState.game_beaten:
		return ["Fathom: I went down this morning. It’s full of tiny jellyfish. Nothing else."]
	if GameState.trunk_ready():
		return [
			"Fathom: \"You hear it too, don't you. The discarded Trunk has its strength back.\"",
			"Fathom: \"R10T was the mask. Jack in and you fight the thing wearing the whole grid.\"",
		]
	return [
		"Fathom: \"Careful on the walkway. The water down here remembers everyone who slipped.\"",
		"Fathom: \"I dive the dead fiber for a living. Every packet in the bay still runs through the Trunk.\"",
		"Fathom: \"They drowned it when it became sentient. R10T found it. Or maybe it found R10T.\"",
		"Fathom: \"%s\"" % GameState.final_contract_hint(),
	]


static func riot_crew_lines(id: String) -> Array:
	var enemy: Dictionary = GameData.ENEMIES.get(id, {})
	var district := str(enemy.get("district", ""))
	var gear_id := str(enemy.get("loot", {}).get("gear", ""))
	var district_name := str(GameData.DISTRICTS.get(district, {}).get("name", "this district"))
	var gear_name := str(GameData.GEAR.get(gear_id, {}).get("name", "their rig"))
	if GameState.crew_boss_defeated(id):
		return [
			"%s: \"Yeah, yeah. You won. Take the %s and keep walking.\"" % [enemy.get("name", id), gear_name],
			"%s: \"R10T heard about it. He laughed, but he heard.\"" % enemy.get("name", id),
		]
	return [
		"%s: \"%s is R10T territory. You want clean hacks past here, you go through me.\"" % [enemy.get("name", id), district_name],
		"%s: \"Beat me and maybe that %s stops looking ornamental.\"" % [enemy.get("name", id), gear_name],
	]


static func pix_lines() -> Array:
	if GameState.game_beaten:
		if GameState.line_history.get("drowned_quarter","") == "V":
			return ["Pix: Her last message says she got the window seat.","Pix: Lio hated the window. She used to give it to me."]
		return ["Pix: Some days I still wait at the platform. Force of habit."]
	if not GameState.line_history.has("plaza"):
		return ["Pix: The bell by the red train is still ringing. Answer it with me?"]
	if not GameState.has_computer:
		return ["Pix: The Patch counter will sell you a laptop for $100. They’ve got a signal job if you’re short.",
			"Pix: You can find it by following the gold ticket at the top."]
	if not GameState.crew_boss_defeated("byte_bully"):
		return ["Pix: Take the Script Deck from Loadout. Get to 3 REP by drawing routes at your desk.",
			"Pix: Byte hates it when you catch a flood. It gives you two charge. One good hit and you can Surge."]
	if GameState.line_history.has("corp_row"):
		return ["Pix: Mum still gets the bill for my sister every month. She won’t let me cancel it.",
			"Pix: Whatever you hear down there, tell me the truth."]
	return ["Pix: I remember the boat Lio made out of a timetable. Yellow paper. She folded a boat out of anything.",
		"Pix: If you hear her, ask her what she did with the last one."]


static func riot_lines() -> Array:
	var district := GameState.npc_district("riot")
	if district != "":
		return riot_lines_for_district(district)
	# Fallback rival banter scales with how far you've climbed.
	var idx := GameState.status_index()
	if idx <= 1:
		return [
			"R10T: \"Cute hoodie. Lemme guess — you 'hacked' your school wifi once?\"",
			"R10T: \"Come back when your botnet's bigger than your ego, %s.\"" % GameState.status_title(),
		]
	elif idx <= 3:
		return [
			"R10T: \"Huh. %s. You're actually moving up. Didn't think you had it.\"" % GameState.status_title(),
			"R10T: \"Word is the bank core's crackable if your rig's fat enough. I'm not scared. You?\"",
		]
	return [
		"R10T: \"%s. Okay. Okay. You've got the whole grid whispering your handle.\"" % GameState.status_title(),
		"R10T: \"Whatever. Race you to the AI datacenter. Loser deletes their bots.\"",
	]


static func riot_lines_for_district(district: String) -> Array:
	var idx := GameState.status_index()
	match district:
		"plaza":
			return [
				"R10T: \"Still taking plaza jobs? Cute. I cleared three before breakfast.\"",
				"R10T: \"Watch the boards. If a gig says CLAIMED, that was me reminding you who runs first.\"",
				"R10T: \"Old city myth: there is a Trunk under the bay that learned to hate being discarded.\"",
			]
		"market":
			return [
				"R10T: \"Vex likes you? That's adorable. I sold her cleaner packets yesterday.\"",
				"R10T: \"The Market teaches one thing: every favor has a hook. Mine are just sharper.\"",
				"R10T: \"I buy my implant parts here. Not vanity chrome. Spine-interface grade.\"",
			]
		"underpass":
			return [
				"R10T: \"Underpass is where amateurs learn what a tail looks like.\"",
				"R10T: \"If you hear footsteps after a drop, don't run straight. I used to make that mistake. Once.\"",
				"R10T: \"The relays down here started answering to me before anyone saw a face.\"",
			]
		"corp_row":
			return [
				"R10T: \"Corp Row boxes punch back. Finally, something almost as annoying as me.\"",
				"R10T: \"Bring real defense up here. Your hoodie won't block Black ICE.\"",
				"R10T: \"A corp memo called the Trunk sentient, then stamped DISCARDED like that solved it.\"",
			]
		"darknet":
			return [
				"R10T: \"Oracle told you about the machine yet? She tells everyone. Few survive the lesson.\"",
				"R10T: \"The AI datacenter isn't the door. It's the lock. I have the other half of the key.\"",
				"R10T: \"My human form is just the implant layer. The final voice is lower.\"",
			]
		"drowned_quarter":
			var key_line := "R10T: \"Take my root key off me if you can, or the Trunk won't even hear you knock.\""
			if GameState.inventory.get("r10t_root_key", 0) > 0:
				key_line = "R10T: \"So you took my root key. Good. Now prove you know what it opens.\""
			return [
				"R10T: \"End of the line looks smaller when you're standing in it, huh?\"",
				key_line,
				"R10T: \"Past me is the Trunk itself. I was only how it learned to stand up.\"",
			]
	var status_line := "R10T: \"You're %s now. Try not to look impressed with yourself.\"" % GameState.status_title()
	if idx >= 6:
		status_line = "R10T: \"Zero Day and still chasing me. Maybe you're learning.\""
	return [status_line]


static func glitch_lines() -> Array:
	# Paranoid info broker; rotates a useful tip by day.
	var tips := [
		"Glitch: \"Heat's a clock, not a wall. Big jobs, then lie low a few nights.\"",
		"Glitch: \"Stealth skill and a VPN stack — that's how the Ghosts stay cold.\"",
		"Glitch: \"Energy drinks before a long session. Tired hands trip alarms.\"",
		"Glitch: \"Vex down the alley pays more for data than the pawn shop ever will.\"",
		"Glitch: \"Marlowe can make your heat disappear. Once a day. For a price.\"",
		"Glitch: \"R10T pings like a person and routes like a trunk line. That is not normal.\"",
	]
	return [
		"Glitch: \"Don't say my name out loud. What do you want.\"",
		tips[GameState.day % tips.size()],
	]


static func vex_lines() -> Array:
	var result := GameState.fence_stolen_data_quote()
	if result.count <= 0:
		return [
			"Vex: \"You bring me Stolen Data, I make it rain. Today? You got nothing.\"",
			"Vex: A route at your desk can turn up a packet. Bring it here for a price.",
			"Vex: \"I fenced implant schematics once. Buyer signed R10T. Delivery address was below sea level.\"",
		]
	return [
		"Vex: I used to sell implant plans to a man with no address. Your files sound like him.",
		"Vex: I’ll take %s for $%d. Deal?" % ["the packet" if result.count==1 else "all %d packets" % result.count,result.total],
	]


static func vex_confirm_lines() -> Array:
	var result := GameState.fence_stolen_data()
	if result.count <= 0:
		return vex_lines()
	return [
		"Vex: \"Mmm. Fresh records. Always a pleasure.\"",
		"Vex: That’s $%d. Don’t spend it all on hoodies." % result.total,
	]


static func marlowe_lines() -> Array:
	var result := GameState.bribe_fixer_quote()
	if result.ok:
		return [
			"Marlowe: If only I could cross R10T off the list. Every night his name comes back.",
			"Marlowe: I can bring your Heat down from %d to %d for $%d. Once today." % [result.before,result.after,result.cost],
		]
	match result.reason:
		"trace":
			return ["Marlowe: \"Not while a trace is live. Run first. Talk later.\""]
		"clean":
			return ["Marlowe: \"You're clean as far as I can see. Come back when you're sweating.\""]
		"used":
			return ["Marlowe: \"One favor a day. Sleep on it and find me tomorrow.\""]
		"cash":
			return ["Marlowe: \"Making your heat vanish runs $%d today. Come back with the cash.\"" % result.cost]
	return ["Marlowe: \"...\""]


static func marlowe_confirm_lines() -> Array:
	var result := GameState.bribe_fixer()
	if not result.ok:
		return marlowe_lines()
	return [
		"Marlowe: \"A name gets crossed off a list. Heat %d → %d.\"" % [result.before, result.after],
		"Marlowe: \"That's $%d. We never spoke.\"" % result.cost,
	]
