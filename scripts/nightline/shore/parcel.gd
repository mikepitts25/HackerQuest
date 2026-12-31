extends RefCounted
## One prop for each of the four possible encounters at every address.
const Town := preload("res://scripts/nightline/shore/lost_found.gd")
const Bay := preload("res://scripts/nightline/shore/freight.gd")
const Model := preload("res://scripts/nightline/shore/miniature.gd")
const WINDOWS := {
	"plaza":["suitcase","umbrella","glove","bench"],
	"market":["prawn","jar","pear","brush"],
	"underpass":["biscuit","bat","bird","seal"],
	"corp_row":["lift","ring","ink","paper"],
	"darknet":["boots","cats","popcorn","pencils"],
}
const WATERFRONT := {
	"drowned_quarter":["buoy","shed","telephone","lamps"],
	"home":["loaf","letter","buttons","snow"],
	"corp_datacenter":["compass","forks","moth","watch"],
	"low_tide":["disc","dance","buttons_gold","plane"],
	"kite_pier":["helmet","moon","sunglasses","kite"],
}


static func make(parent: Node3D, zone: String, card: int, reply: int) -> Model:
	var miniature: Model = Town.new() if WINDOWS.has(zone) else Bay.new()
	miniature.item = WINDOWS[zone][card] if WINDOWS.has(zone) else WATERFRONT[zone][card]
	miniature.mount(parent,reply)
	return miniature
