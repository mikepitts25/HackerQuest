extends RefCounted
## Legacy save reader for memory_bank.gd. Each old switchboard is a tree. A quarter turn preserves the number
## of terminals. Every tile is live iff all pairs are joined, with no leaks.
## The gold generator and four-way junctions do not turn.
const PANELS := [
	{"width":3,"source":4,"initial":"6c253e11c","plan":"6c453d129"},
	{"width":4,"source":6,"initial":"17e43e528839","plan":"2ee86d541139"},
	{"width":4,"source":6,"initial":"82647c552cf94ab4","plan":"42c47c5513f92ab8"},
	{"width":5,"source":7,"initial":"2a74243d4d663b9155e2","plan":"2ae8446d2d393e92aab8"},
	{"width":5,"source":12,"initial":"195819f1361bad6bb52835558","plan":"46a843f86947abc7ba813aaa8"},
	{"width":6,"source":15,"initial":"6883d9de9a8a835f18294f568fdf8a261621","plan":"6846ec7e951513af812c2fac2fef85291381"},
]
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const ENDS := ["up","right","down","left"]

var width: int
var height: int
var source: int
var tiles: Array[int] = []
var live: Dictionary = {}
var _plan: Array[int] = []
var _initial: Array[int] = []


func _init(station: int) -> void:
	var panel: Dictionary = PANELS[station]
	width = panel.width
	source = panel.source
	height = panel.plan.length() / width
	for i: int in panel.plan.length():
		_initial.append(panel.initial[i].hex_to_int())
		_plan.append(panel.plan[i].hex_to_int())
	reset()


func reset() -> void:
	tiles.assign(_initial)
	_power()


func restore(draft: Array) -> bool:
	if draft.size() != tiles.size(): return false
	var check: Array[int] = []
	for i: int in tiles.size():
		var piece: Variant = draft[i]
		if not (piece is int or piece is float) or piece < 1 or piece > 15 or int(piece) != piece:
			return false
		var m := _initial[i]
		if i != source:
			for ignored in 3:
				if m == piece: break
				m = _rotate(m)
		if m != piece: return false
		check.append(m)
	tiles = check
	_power()
	return true


static func _rotate(mask: int) -> int:
	return ((mask<<1) & 15) | (mask>>3)


func turns(i: int) -> bool:
	return i >= 0 and i < tiles.size() and i != source and tiles[i] != 15


func rotate(i: int) -> bool:
	if not turns(i) or solved(): return false
	tiles[i] = _rotate(tiles[i])
	_power()
	return true


func solved() -> bool:
	return live.size() == tiles.size()


func _power() -> void:
	live = {source: true}
	var open: Array[int] = [source]
	while not open.is_empty():
		var i: int = open.pop_back()
		var p := Vector2i(i % width, i / width)
		for d in 4:
			if not tiles[i] & (1<<d): continue
			var q: Vector2i = p + STEPS[d]
			if q.x < 0 or q.x >= width or q.y < 0 or q.y >= height: continue
			var j := q.y * width + q.x
			if not live.has(j) and tiles[j] & (1<<((d+2)%4)):
				live[j] = true
				open.append(j)


# Follow the planned line outward, starting on the live side of a break.
func hint() -> int:
	if solved(): return -1
	for i: int in live:
		if tiles[i] != _plan[i]: return i
	for i: int in tiles.size():
		if tiles[i] != _plan[i]: return i
	return -1


func describe(i: int) -> String:
	var pins := PackedStringArray()
	for d in 4:
		if tiles[i] & (1<<d): pins.append(ENDS[d])
	var role := "Generator" if i == source else ("Live" if live.has(i) else "Off")
	var effect := ". Press to rotate clockwise." if turns(i) and not solved() else ". Fixed."
	return "%s. Row %d, column %d. Leads %s%s" % [role,1+i/width,1+i%width,", ".join(pins),effect]
