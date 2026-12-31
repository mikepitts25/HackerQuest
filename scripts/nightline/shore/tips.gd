extends RefCounted
## Each pair belongs to one incident, in the same order as the local
## deck. The quote, receipt and payment all use the same award. The first
## reply never uses energy. Supplies are bag items, usable or sellable.
const Calls := preload("res://scripts/nightline/shore/crew_calls.gd")
const GIFTS := {
	"plaza":[
		[{"xp":4},{"cash":14}],
		[{"xp":3,"mastery":1},{"item":"instant_noodles"}],
		[{"cash":5},{"cash":10,"mastery":1}],
		[{"xp":3},{"xp":9}]],
	"market":[
		[{"cash":6},{"cash":11,"mastery":1}],
		[{"xp":4},{"item":"instant_noodles"}],
		[{"xp":3,"mastery":1},{"cash":14}],
		[{"xp":4},{"cash":9,"xp":4}]],
	"underpass":[
		[{"xp":3},{"cash":11,"mastery":1}],
		[{"xp":4},{"item":"instant_noodles"}],
		[{"cash":5},{"xp":9}],
		[{"xp":3,"mastery":1},{"item":"cracked_phone"}]],
	"corp_row":[
		[{"xp":4},{"cash":17}],
		[{"cash":6},{"cash":12,"mastery":1}],
		[{"xp":4},{"item":"ram_stick"}],
		[{"xp":3,"mastery":1},{"cash":10,"xp":4}]],
	"darknet":[
		[{"xp":3},{"item":"energy_drink"}],
		[{"cash":5},{"cash":14,"mastery":1}],
		[{"xp":3,"mastery":1},{"cash":18}],
		[{"xp":4},{"cash":10,"xp":5}]],
	"drowned_quarter":[
		[{"xp":4},{"cash":18}],
		[{"cash":7},{"item":"instant_noodles"}],
		[{"xp":5},{"cash":12,"xp":4}],
		[{"xp":4},{"xp":11}]],
	"home":[
		[{"xp":3},{"item":"instant_noodles"}],
		[{"xp":4},{"cash":11,"mastery":1}],
		[{"xp":3,"mastery":1},{"item":"copper_wire","xp":3}],
		[{"cash":4},{"xp":8}]],
	"corp_datacenter":[
		[{"xp":4},{"cash":16}],
		[{"cash":6},{"item":"instant_noodles"}],
		[{"xp":5},{"cash":9,"xp":4}],
		[{"xp":4},{"item":"ram_stick"}]],
	"low_tide":[
		[{"xp":3},{"cash":14}],
		[{"xp":4},{"xp":8}],
		[{"cash":5},{"cash":10,"xp":4}],
		[{"xp":4},{"item":"instant_noodles"}]],
	"kite_pier":[
		[{"xp":4},{"cash":14}],
		[{"xp":3},{"cash":10,"xp":3}],
		[{"xp":5},{"item":"copper_wire","xp":3}],
		[{"xp":4},{"item":"instant_noodles"}]],
}


static func payment(zone: String, card: int, reply: int) -> Dictionary:
	return Calls.CALLS[zone][card][4] if reply==2 else GIFTS[zone][card][reply]


static func quote(zone: String, card: int, reply: int) -> String:
	var gift := payment(zone,card,reply)
	var parts := PackedStringArray()
	if reply==1: parts.append("−1 energy")
	if gift.has("cash"): parts.append("+$%d"%gift.cash)
	if gift.has("xp"): parts.append("+%d XP"%gift.xp)
	if gift.has("mastery"): parts.append("+1 mastery")
	if gift.has("item"):
		var data: Dictionary = GameData.CONSUMABLES.get(gift.item,GameData.ITEMS.get(gift.item,{}))
		parts.append(data.name)
	return "  ·  ".join(parts)


static func detail(state: Node, zone: String, card: int, reply: int) -> String:
	var gift := payment(zone,card,reply)
	if gift.has("mastery"):
		var rank: int = state.mastery_tier(zone)
		if rank==GameData.MASTERY_TIERS.size(): return "You already have the top mastery perk here."
		var progress := "%d of %d"%[state.mastery.get(zone,0),GameData.MASTERY_TIERS[rank]]
		return "Mastery   /   "+progress+"   ·   "+GameData.MASTERY[zone].perk+"."
	if not gift.has("item"): return ""
	match gift.item:
		"instant_noodles": return "Use noodles from your bag to restore 3 energy."
		"energy_drink": return "An energy drink restores 5 energy and raises your CPU limit by 2 until you sleep."
		_: return "Keep it in your bag or sell it for $%d."%roundi(GameData.ITEMS[gift.item].price*state.hustle_mult())


# Called only on the staged copy of a profile after checking available
# energy, address, day and previous receipt.
static func give(next: Node, zone: String, card: int, reply: int) -> void:
	var gift := payment(zone,card,reply)
	if reply==1: next.use_energy(1)
	if gift.has("cash"): next.add_cash(gift.cash)
	if gift.has("item"): next.add_item(gift.item)
	if gift.has("mastery"): next.add_mastery(zone,gift.mastery)
	if gift.has("xp"): next.add_xp(gift.xp)
	next.shift_worked = true
