extends RefCounted
## Operator identity and styling are independent of perks and paid equipment.
## Save stable IDs, never button indices or user-provided material colors.
const DEFAULT := {
	"gender": "unlisted", "frame": "classic",
	"hair": "crop", "dye": "ink", "eyes": "ink", "brows": "classic",
	"lashes": "none", "beard": "none", "glasses": "none",
	"shadow": "none", "blush": "none", "lips": "none", "marks": "none",
	"headphones": "mint",
}
const CHOICES := {
	"gender": {"unlisted":"No label", "woman":"Woman", "man":"Man", "nonbinary":"Nonbinary", "agender":"Agender", "fluid":"Genderfluid"},
	"frame": {"slim":"Slim", "classic":"Classic", "broad":"Broad"},
	"hair": {
		"crop":"Crop", "sweep":"Side sweep", "bob":"Bob", "waves":"Waves",
		"curls":"Curls", "afro":"Afro", "locs":"Locs", "braids":"Braids",
		"ponytail":"Ponytail", "buns":"Twin buns", "mohawk":"Mohawk", "bald":"Bald",
	},
	"brows": {"classic":"Classic", "straight":"Straight", "arch":"Arched", "bold":"Bold", "none":"None"},
	"lashes": {"none":"None", "soft":"Soft", "wing":"Winged", "full":"Full"},
	"beard": {"none":"None", "moustache":"Moustache", "goatee":"Goatee", "beard":"Beard"},
	"glasses": {"none":"None", "round":"Round", "square":"Square", "sun":"Shades"},
	"marks": {"none":"None", "freckles":"Freckles", "star":"Star", "stripes":"Stripes", "circuit":"Circuit"},
}
const COLORS := {
	"skin": {"porcelain":"f8d7b8", "peach":"e8b890", "tan":"c88e62", "bronze":"af704b", "sienna":"955939", "umber":"603626", "deep":"402325"},
	"dye": {
		"ink":"202235", "espresso":"472933", "chestnut":"83412e", "copper":"d3592e", "honey":"edb34d", "silver":"cdd9e7",
		"cherry":"bc2248", "rose":"ee679b", "violet":"914ee0", "blue":"3867d5", "teal":"138e94", "mint":"72e6bb",
	},
	"eyes": {"ink":"12182a", "brown":"995135", "amber":"e69c31", "green":"41a26b", "aqua":"2db7bc", "blue":"467ddb", "violet":"9b5bcc"},
	"shadow": {"none":"", "bronze":"ae6333", "rose":"ce4974", "plum":"633858", "lilac":"a07ee1", "lagoon":"137d91", "smoke":"3f485e"},
	"blush": {"none":"", "apricot":"f79768", "peach":"ec7060", "rose":"d94c68", "berry":"ad345b", "clay":"b75734", "lilac":"b86f9d"},
	"lips": {"none":"", "coral":"e56055", "red":"c92139", "pink":"f24e91", "berry":"98204c", "plum":"622850", "noir":"28213d"},
	"headphones": {"none":"", "mint":"49efdb", "gold":"ffbc37", "rose":"f55396", "lilac":"ad82ff", "ice":"92d9ff", "red":"e63633"},
}


static func normalize(data: Dictionary) -> Dictionary:
	# A legacy profile gets the original cut and headset. A missing or
	# retired choice never invalidates a whole save or another category.
	var result := DEFAULT.duplicate()
	for key: String in DEFAULT:
		var id: Variant = data.get(key)
		var options: Dictionary = CHOICES[key] if CHOICES.has(key) else COLORS[key]
		if id is String and options.has(id):
			result[key] = id
	return result


static func identity(handle: String, look: Dictionary) -> String:
	if look.gender == "unlisted":
		return handle
	return "%s   ·   %s" % [handle, CHOICES.gender[look.gender]]
