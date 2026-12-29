class_name Inbox
## The burner phone is a live list of leads. Offers use the same quotes as
## the people on the street. Opening a message never commits a transaction.
const Line := preload("res://scripts/nightline/line.gd")
const AFTER := [
	["I played Mara’s count to Mum. She joined in. She remembers every name.",
	"The conductor’s roll ends with a blank space. I keep going back to it."],
	["That sun in the steam was Lio’s signature. She put one on my lunch tin every morning.",
	"Jun’s daughter asked for his voice. I told her the line went down. I hate how easy that was."],
	["Inez heard another train. What if we’ve been listening to the reflection?",
	"The ambulance crew left the light on for Inez. It’s been twelve years."],
	["Sol was right about the bills. We got another one today. Mum opened it over the bin.",
	"Mum wants to know why they’ve stopped charging us for Sol. I didn’t know what to tell her."],
	["Ren said he saw a man step into a screen. I think I know whose face he saw.",
	"The guard’s booth is empty. His keys are still on the hook."],
	["She said she got the window seat. I had to sit down on the pavement.",
	"That was Lio’s stop. I know what the register sounds like now."],
]


static func _pix() -> String:
	var at := Line.next_stop(GameState)
	if at == 0: return "I’m at the red train in the Plaza. That jellyfish is blinking at us. Can you answer it?"
	if at == 6 and GameState.line_ending_seen:
		var kept: bool = GameState.line_history.drowned_quarter == "V"
		if GameState.line_projects.has("drowned_quarter"):
			return "Mum got up early for the first ferry. She saved the window seat for me." if kept else "I went down to see the carriage. There’s a little sun drawn on the glass."
		if kept: return "I took the long way home. I wanted to hear her say it again."
		if Line.count_voices(GameState)>0: return "I’m glad some of them made it. I’m going to sit here a while."
		return "I put the radio in the kitchen. I still switch it on every morning."
	return AFTER[at-1][0 if GameState.line_history[Line.ORDER[at-1]]=="V" else 1]


static func _glitch() -> String:
	if GameState.trace_active: return "The trackers are out. Get to another district before time runs out."
	if GameState.heat>=70:
		return "Heat’s at %d. A trace starts at 100. Sleep at home to drop it to %d." % [GameState.heat,GameState.overnight().heat]
	if not GameState.has_computer:
		if GameState.cash<100:
			return "Patch has a used laptop for $100. If you’re $%d short, ask about the router job." % (100-GameState.cash)
		return "You’ve got the $100. Head to Patch in the Plaza for that laptop."
	if not GameState.crew_boss_defeated("byte_bully"):
		if GameState.reputation<3: return "Your desk at home can get you to 3 REP. Try patching the Parking Meter file."
		return "Watch Byte’s next move. Catch a flood for two charge. Surge at three to cancel his hit."
	if GameState.line_projects.is_empty() and GameState.line_history.has("plaza"):
		return "The Plaza crew want to put a roof over the platform. Look for Reopen the line in Quests. Debug the memory yourself to save on labour."
	if GameState.night_bells.size()<6 and not GameState.line_history.is_empty():
		return "That cat was at a mailbox again. Try Null’s trail in Quests. You can follow the bells with the sound off."
	if GameState.line_projects.size()==6:
		return "I can see the pier light from my window. You should see the morning crowd."
	return "Looking for more work? The next morning brings new shifts to the city."


static func messages() -> Array:
	var out: Array = []
	if GameState.line_started or not GameState.line_history.is_empty():
		out.append(_m("pix",_pix()))
	out.append(_m("glitch",_glitch()))
	var cool := GameState.bribe_fixer_quote()
	if GameState.heat>=40 and cool.ok:
		out.append(_m("marlowe","$%d and your Heat goes from %d to %d. One favour today." % [cool.cost,cool.before,cool.after],true))
	var records := GameState.fence_stolen_data_quote()
	if records.count>0:
		var lot := "that packet" if records.count==1 else "all %d packets" % records.count
		out.append(_m("vex","I can pay $%d for %s. That’s today’s price." % [records.total,lot],true))
	var parts := GameState.bulk_sell_loot_quote()
	if parts.count>0:
		var lot := "the part" if parts.count==1 else "all %d parts" % parts.count
		out.append(_m("sparks","I’ll take %s in your bag for $%d." % [lot,parts.total],true))
	var bounty := GameState.scrap_bounty_quote()
	if bounty.ok:
		out.append(_m("ozark","Before you sell the lot, bring me %d scrap. I’ve got $%d and 2 REP for you." % [bounty.need,bounty.reward],true))
	var lesson := GameState.train_skill_quote()
	if lesson.ok and not GameState.trace_active:
		out.append(_m("tess","My next session costs $%d. You pick where the skill point goes." % lesson.cost,true))
	if GameState.status_index()>=4 and not GameState.cafe_riot_beaten and not GameState.game_beaten:
		out.append(_m("riot","You’re getting close, %s. When the doors open, count the shadows." % GameState.handle))
	var today := GameState.daily_modifier()
	out.append({"from":"CITY WIRE","id":"wire","text":"%s   /   %s" % [today.name,today.desc],"zone":"","visit":false})
	return out


static func _m(id: String, text: String, visit := false) -> Dictionary:
	return {"from":GameData.NPCS[id].name,"id":id,"text":text,"zone":GameState.npc_district(id),"visit":visit}
