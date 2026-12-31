extends RefCounted
## Pure, untimed street machines. A lead changes the problem itself.
## The second pair of variations is for repeat visits. Operation never
## changes the day or consumes a tool. Clues also work without colour or sound.
const CAPACITY := [5,4,7,6]
const SHOWS := [[1,0,2,3],[3,2,1,0],[2,3,0,1],[0,2,3,1]]
const VERSE := [
	"The bowl steams up a sun. Hare leaps over it. Cat takes the last bow.",
	"Cat wakes Hare. They share a bowl before the sun comes up.",
	"Hare leads Cat to the sunrise. Breakfast comes last.",
	"The sun wakes Hare, who brings Cat an empty bowl.",
]
const ECHO := [8,11,3,12]
const NAMES := ["Reed","Fox","Finch","Swift"]
# Day of last service, day billed. Same-day entries are valid.
const DATES := [[9,11],[8,8],[12,7],[4,10]]
const SKIPS := [[2,4,1],[4,1,3],[3,2,4],[1,3,2]]
const REEFS := [[1,6,8,13,16],[2,5,7,14,16],[1,8,11,12,18],[3,5,7,12,14]]
const BUOYS := [[4,15],[9,15],[4,17],[2,18]]
const SAIL := [0,0]
const PAIRS := [[5,2,4,0,3,1],[1,4,0,3,5,2],[4,0,3,2,1,5],[2,1,5,3,0,4]]
const RECIPIENTS := ["Mara","Jun","Inez","Sol","Ren","Lio"]
const TOKENS := ["Clock","Rabbit","Helmet","Crane","TV","Boat"]
const SWITCHES := [[0,3],[1,2,4],[0,2,3],[1,4]]
const STEER := ["Left","Up","Down","Right"]
const VECTORS := [Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]


static func controls(zone: String) -> Array:
	match zone:
		"plaza": return ["Solo","Pair","Trio","Four"]
		"market": return ["Sun","Bowl","Hare","Cat"]
		"underpass","drowned_quarter": return STEER
		"corp_row": return NAMES
		"darknet": return ["Ears","Eyes","Chin"]
		"home": return TOKENS
		"corp_datacenter": return ["1","2","3","4","5"]
	return []


static func fresh(zone: String, lead: int) -> Array:
	match zone:
		"underpass": return [7]
		"darknet": return SKIPS[lead].duplicate()
		"drowned_quarter": return SAIL.duplicate()
		"corp_datacenter":
			var row := [1,1,1,1,1]
			for i in SWITCHES[lead]: _flip(row,i)
			return row
	return []


static func valid(zone: String, draft: Variant, lead: int) -> bool:
	if not draft is Array or lead<0 or lead>3: return false
	for v in draft:
		if not (v is int or v is float) or not is_finite(v) or v<0 or v>19 or v!=int(v): return false
	match zone:
		"underpass": return draft.size()==1 and draft[0]<15
		"drowned_quarter":
			if draft.size()!=2 or draft[1]>3 or int(draft[0]) in REEFS[lead]: return false
			var buoy: int = BUOYS[lead].find(int(draft[0]))
			return buoy<0 or (int(draft[1]) & (1<<buoy))!=0
		"darknet": return draft.size()==3 and draft.max()<5
		"corp_datacenter": return draft.size()==5 and draft.max()<2
	if zone not in ["plaza","market","corp_row","home"]: return false
	var seen := {}
	var count := controls(zone).size()
	if draft.size()>count: return false
	for i in draft.size():
		var v := int(draft[i])
		if v>=count or seen.has(v) or (zone=="home" and PAIRS[lead][i]!=v): return false
		seen[v] = true
	return true


static func _flip(row: Array, i: int) -> void:
	for n in range(maxi(0,i-1),mini(5,i+2)): row[n] = 1-row[n]


static func seats(draft: Array) -> int:
	var count := 0
	for i in draft: count += i+1
	return count


static func range_to(a: int, b: int) -> int:
	return absi(a/5-b/5)+absi(a%5-b%5)


static func bill(i: int, lead: int) -> Array:
	return DATES[(i+lead)%4]


static func tagged(zone: String, draft: Array, i: int) -> bool:
	match zone:
		"plaza","corp_row","home","market": return i in draft
		"darknet": return draft[i]==0
		"corp_datacenter": return draft[i]==1
	return false


static func _move(pos: int, direction: int, height: int) -> int:
	var cell: Vector2i = Vector2i(pos%5,pos/5)+VECTORS[direction]
	return cell.x+5*cell.y if Rect2i(0,0,5,height).has_point(cell) else -1


static func turn(zone: String, draft: Array, lead: int, i: int) -> Array:
	if i==-1: return fresh(zone,lead)
	var next := draft.duplicate()
	if i<0 or i>=controls(zone).size(): return next
	match zone:
		"plaza","corp_row":
			if next.has(i): next.erase(i)
			else: next.append(i)
		"market":
			if next.has(i): next.resize(next.find(i))
			else: next.append(i)
		"underpass","drowned_quarter":
			var boat := zone=="drowned_quarter"
			var pos := _move(draft[0],i,4 if boat else 3)
			if pos<0 or (boat and pos in REEFS[lead]): return next
			next[0] = pos
			if boat:
				var found: int = BUOYS[lead].find(pos)
				if found>=0: next[1] |= 1<<found
		"darknet": next[i] = (next[i]+1)%5
		"home":
			if next.size()<6 and i==PAIRS[lead][next.size()]: next.append(i)
		"corp_datacenter": _flip(next,i)
	return next


static func solved(zone: String, a: Array, lead: int) -> bool:
	if not valid(zone,a,lead): return false
	match zone:
		"plaza": return a.size()==2 and seats(a)==CAPACITY[lead]
		"market": return a==SHOWS[lead]
		"underpass": return a[0]==ECHO[lead]
		"corp_row":
			for i in 4:
				var entry := bill(i,lead)
				if a.has(i)!=(entry[1]>entry[0]): return false
			return true
		"darknet": return a==[0,0,0]
		"drowned_quarter": return a==[19,3]
		"home": return a.size()==6
		"corp_datacenter": return a==[1,1,1,1,1]
	return false


static func brief(zone: String, lead: int) -> String:
	match zone:
		"plaza": return "Move two whole groups to the upper tram. Fill both trams exactly. Tap again to move a group back."
		"market": return VERSE[lead]+" Tap in order. Tap a used slide to rewind."
		"underpass": return "Steer the probe until both ranges match. Count squares across and down. A and B listen from the top corners."
		"corp_row": return "Flag charges dated after a pass ended. A charge on the last day still counts as a ride."
		"darknet": return "Slide each strip to line up the cat. The vertical bars should meet the notches at both ends."
		"drowned_quarter": return "Light both buoys, then dock at the flag. Steer around rocks. You can cross your wake."
		"home": return "Match all six letters to the objects on their stamps. A wrong pick stays in the bag."
		"corp_datacenter": return "Open all five flowers. A switch flips its flower and the ones right beside it."
	return ""


static func report(zone: String, a: Array, lead: int) -> String:
	match zone:
		"plaza": return "Upstairs   %d / %d     ·     Groups   %d / 2" % [seats(a),CAPACITY[lead],a.size()]
		"market": return "%d / 4 slides" % a.size() if a.size()<4 else "Read the verse again. Tap to rewind."
		"underpass":
			var pos: int = ECHO[lead]
			return "Aim for   A %d   ·   B %d" % [range_to(0,pos),range_to(4,pos)]
		"corp_row": return "%d marked   ·   Check each end date" % a.size()
		"darknet": return "%d / 3 strips in place" % a.count(0)
		"drowned_quarter": return "Both lit. Head for the flag." if a[1]==3 else "%d / 2 buoys lit" % mini(1,a[1])
		"home": return "Next up   /   "+RECIPIENTS[PAIRS[lead][a.size()]] if a.size()<6 else "All six sorted."
		"corp_datacenter": return "%d / 5 lilies open" % a.count(1)
	return ""


static func clue(zone: String, a: Array, lead: int) -> String:
	match zone:
		"plaza":
			var pair: Array = [[0,3],[0,2],[2,3],[1,3]][lead]
			return "Send %s and %s upstairs. Leave the others below." % [controls(zone)[pair[0]],controls(zone)[pair[1]]]
		"market":
			var film := PackedStringArray()
			for i in SHOWS[lead]: film.append(controls(zone)[i])
			return "Rewind and play   /   "+" · ".join(film)
		"underpass":
			var target: int = ECHO[lead]
			return "Listen in row %d from the top, square %d from the left." % [target/5+1,target%5+1]
		"corp_row":
			var flagged := PackedStringArray()
			for i in 4:
				var entry := bill(i,lead)
				if entry[1]>entry[0]: flagged.append(NAMES[i])
			return "Flag only %s and %s." % [flagged[0],flagged[1]]
		"darknet":
			for i in 3:
				if a[i]!=0: return "Tap %s %d more time%s." % [controls(zone)[i],5-a[i],"s" if a[i]!=4 else ""]
		"drowned_quarter": return "Next safe leg   /   "+_bearing(a,lead)
		"home":
			if a.size()<6:
				var i: int = PAIRS[lead][a.size()]
				return "%s gets the %s stamp." % [RECIPIENTS[i],TOKENS[i]]
		"corp_datacenter":
			var order := PackedStringArray()
			for i in SWITCHES[lead]: order.append(str(i+1))
			return "Reset first. Tap each once   /   "+" · ".join(order)
	return ""


# Find the next safe segment from the actual position. A player can miss
# a turn or collect the buoys in either order without stranding a hint.
static func _bearing(a: Array, lead: int) -> String:
	var goals := [19]
	if a[1]!=3:
		goals = []
		for i in 2:
			if not (a[1] & (1<<i)): goals.append(BUOYS[lead][i])
	var ahead := [a[0]]
	var courses := {a[0]:PackedStringArray()}
	while not ahead.is_empty():
		var cell: int = ahead.pop_front()
		for i in 4:
			var dest := _move(cell,i,4)
			if dest<0 or courses.has(dest) or dest in REEFS[lead]: continue
			var trail: PackedStringArray = courses[cell].duplicate()
			trail.append(STEER[i])
			if dest in goals: return " · ".join(trail)
			courses[dest] = trail
			ahead.append(dest)
	return ""
