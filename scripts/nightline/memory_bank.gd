extends RefCounted
## Each device starts with a handful of overlapping memory faults. Pressing
## a cell flips its printed pattern, clipped at the edge. Flipping twice
## cancels, so even a messy edit can be recovered one hint at a time.
const Previous := preload("res://scripts/nightline/switchboard.gd")
const VERSION := "ram/1"
const BANKS := [
	{"file":"canopy.sys", "width":3, "height":3, "mask":"345", "faults":[0,5,7],
		"rule":"a bit and its left and right neighbours"},
	{"file":"boiler.sys", "width":4, "height":3, "mask":"147", "faults":[1,4,7,10],
		"rule":"a bit and the bits just above and below"},
	{"file":"fans.sys", "width":4, "height":4, "mask":"13457", "faults":[0,3,6,9,14],
		"rule":"a plus sign centred on the bit you tap"},
	{"file":"index.sys", "width":5, "height":4, "mask":"02468", "faults":[2,6,9,12,15,18],
		"rule":"an X centred on the bit you tap"},
	{"file":"cabinets.sys", "width":5, "height":5, "mask":"3457", "faults":[0,3,6,8,12,14,16,23],
		"rule":"a bit, its left and right neighbours and the one below"},
	{"file":"sunrise.sys", "width":6, "height":6, "mask":"13457", "faults":[1,4,7,10,14,15,18,23,26,33],
		"rule":"a plus sign centred on the bit you tap"},
]

var station: int
var profile: Dictionary
var width: int
var height: int
var tiles: Array[int] = []
var flips: Array[Array] = []
var changes: Array[int] = []
var ones := 0
var _booted := false


func _init(index: int) -> void:
	station = index
	profile = BANKS[index]
	width = profile.width
	height = profile.height
	tiles.resize(width*height)
	for i in tiles.size():
		var neighbourhood: Array[int] = []
		for code in profile.mask:
			var x := i%width + int(code)%3 - 1
			var y := i/width + int(code)/3 - 1
			if x>=0 and x<width and y>=0 and y<height:
				neighbourhood.append(y*width+x)
		flips.append(neighbourhood)
	reset()


func reset() -> void:
	changes.clear()
	_booted = false
	tiles.fill(0)
	ones = 0
	for i in profile.faults: _flip(i)


func address(i: int) -> String:
	return "ABCDEF"[i/width] + str(i%width+1)


func _flip(i: int) -> void:
	for cell in flips[i]:
		tiles[cell] = 1 - tiles[cell]
		ones += 1 if tiles[cell] else -1


func toggle(i: int) -> bool:
	if i<0 or i>=tiles.size() or _booted: return false
	if i in changes: changes.erase(i)
	else: changes.append(i)
	_flip(i)
	return true


func boot() -> bool:
	_booted = ones == 0
	return _booted


func solved() -> bool:
	return _booted and ones==0


func record() -> Array:
	return [VERSION,station,changes.duplicate(),_booted]


func restore(draft: Array) -> bool:
	if draft.is_empty(): return false
	if not draft[0] is String: return _recover(draft)
	if draft.size()!=4 or draft[0]!=VERSION or not (draft[1] is float or draft[1] is int) or draft[1]!=station: return false
	if not draft[2] is Array or not draft[3] is bool or draft[2].size()>tiles.size(): return false
	var seen: Array[int] = []
	for n in draft[2]:
		if not (n is int or n is float) or n<0 or n>=tiles.size() or int(n)!=n or int(n) in seen: return false
		seen.append(int(n))
	reset()
	for i in seen: toggle(i)
	if draft[3]: boot()
	return true


func _recover(draft: Array) -> bool:
	var old := Previous.new(station)
	if not old.restore(draft): return false
	reset()
	# The old board can have more than one solution. An earned parts-only
	# price always survives, even when it differs from the original plan.
	if old.solved():
		for i in profile.faults: toggle(i)
		return boot()
	var needed := 0
	var repaired := 0
	for i in old.tiles.size():
		if old._initial[i] != old._plan[i]:
			needed += 1
			if old.tiles[i] == old._plan[i]: repaired += 1
	var count := mini(profile.faults.size()-1,ceili(float(profile.faults.size())*repaired/needed))
	for i in count:
		if ones == 0: break
		toggle(hint())
	return true


func hint() -> int:
	if ones == 0: return -1
	var best := -1
	var gain := -100
	for i in tiles.size():
		if (i in changes)==(i in profile.faults): continue
		var delta := 0
		for j in flips[i]: delta += 1 if tiles[j] else -1
		if delta>gain:
			gain = delta
			best = i
	return best


func describe(i: int) -> String:
	var pins := PackedStringArray()
	for n in flips[i]: pins.append(address(n))
	return "%s, %d. Flips %s." % [address(i),tiles[i],", ".join(pins)]
