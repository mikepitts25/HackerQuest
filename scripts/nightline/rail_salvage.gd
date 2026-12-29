extends RefCounted
## Each shopkeeper can contribute one part to a particular repair.
## Station keys and the old housing IDs are stable across operator saves.
const NEIGHBORS := {
	"plaza": {"id":"nia", "name":"Nia", "role":"Radio repair", "portrait":0,
		"part":"Bilge pump", "stage":"studio_loft", "saving":350,
		"offer":"I found this pump under the ticket office. Take it before the tide comes back.",
		"later":"I keep a radio at the top of your stairs. Some nights the trains whistle back.",
		"done":"No more puddles? Good. I was running out of dry socks."},
	"market": {"id":"bao", "name":"Bao", "role":"Dumpling cook", "portrait":1,
		"part":"Tile sealant", "stage":"studio_loft", "saving":350,
		"offer":"This tin kept my kitchen dry through two floods. There’s enough left for your platform.",
		"later":"The trick with dumplings is to leave room for the steam. Same goes for a home.",
		"done":"The old stop smells like fresh tiles. I can finally bring soup down there."},
	"underpass": {"id":"bram", "name":"Bram", "role":"Tunnel mechanic", "portrait":2,
		"part":"Circuit breaker", "stage":"safehouse", "saving":900,
		"offer":"That lever used to start the whole line. Reckon it can still run one little workshop.",
		"later":"I marked the live cables in red. Don’t trust the ones the rats painted.",
		"done":"I saw a lamp come on at 4B. Thought I’d imagined it until the second one lit up."},
	"corp_row": {"id":"fin", "name":"Fin", "role":"Koi engineer", "portrait":3,
		"part":"Copper coil", "stage":"safehouse", "saving":900,
		"offer":"They wanted this copper melted down. I thought you might prefer it wound.",
		"later":"My fish have all learned the timetable. The company still thinks they swim at random.",
		"done":"Your signal carries all the way up here. Even the koi are picking it up."},
	"darknet": {"id":"tempo", "name":"Tempo", "role":"Record dealer", "portrait":4,
		"part":"Grow lamps", "stage":"penthouse", "saving":2700,
		"offer":"Spare lights from my last gig. Your basil won’t care that they’re pink.",
		"later":"The last record I played down there was for a crowd of three and a cat. Cat stayed till dawn.",
		"done":"A garden under the tracks. That’s the cover of my next record."},
	"drowned_quarter": {"id":"sula", "name":"Sula", "role":"Salvage diver", "portrait":5,
		"part":"Seed jar", "stage":"penthouse", "saving":2700,
		"offer":"Found this in a lunchbox below the pier. Twelve years sealed up and it’s still growing.",
		"later":"Down there, everything reaches for the light. Even me.",
		"done":"I can smell the mint from the stairs. Bring me a cutting sometime."},
}


static func installed(state: Node, zone: String) -> bool:
	return GameData.PLATFORM_STAGES.find(state.apartment) >= GameData.PLATFORM_STAGES.find(NEIGHBORS[zone].stage)


static func price(state: Node, stage: String) -> int:
	var total: int = GameData.APARTMENTS[stage].price
	for zone: String in NEIGHBORS:
		if NEIGHBORS[zone].stage == stage and state.rail_parts.has(zone):
			total -= int(NEIGHBORS[zone].saving)
	return total
