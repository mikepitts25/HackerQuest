extends RefCounted
## Search by the buttons available to a player. No reset, direct writes,
## private answer keys or jumps past the actual handoff checks.
const Hands := preload("res://scripts/nightline/shore/hands.gd")


static func actions(zone: String, lead: int, start: Array) -> Array:
	var queue := [start]
	var path := {str(start):[]}
	var cursor := 0
	while cursor<queue.size() and cursor<1000:
		var draft: Array = queue[cursor]
		var so_far: Array = path[str(draft)]
		cursor += 1
		for i in Hands.controls(zone).size():
			var after := Hands.turn(zone,draft,lead,i)
			var key := str(after)
			if path.has(key): continue
			path[key] = so_far+[i]
			if Hands.solved(zone,after,lead): return path[key]
			queue.append(after)
	return []
