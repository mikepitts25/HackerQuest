extends RefCounted
## Pure, seeded instruments for the field jobs. Save the actual puzzle the
## player paid for. Regenerate the artwork data only if it still describes
## that exact board. Older boards keep their original text and controls.
const PARTS := ["Reader","Fan","Panel","Cell","Socket","Rail"]
const STOPS := ["Bell","Pier","Rail","Fog","Kite","Tide","Lake","Dock"]
const TAPES := ["Pearl","Moon","Fin","Sun","Reef","Wing","Star","Wave"]
const REVISION := 3


static func make(kind: String, seed_value: int, tier: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var p := {"kind":kind,"progress":0,"attempts":0,"hints_used":0,"feedback":"",
		"labels":[],"answer":[],"rule":"","clue":"","prompts":[],"version":REVISION}
	var count := 4 if tier < 2 else 6
	var order := _mix(range(count),rng)
	match kind:
		"repair": p.instrument = _meters(p,order,tier,rng)
		"signal": p.instrument = _cables(p,order,tier,rng)
		_: p.instrument = _archive(p,order,tier,rng)
	return p


static func instrument(job: Dictionary, tier: int) -> Dictionary:
	var saved: Dictionary = job.puzzle
	if saved.get("version") != REVISION: return {}
	var kind: String = job.stages[int(job.step)-1].kind
	var plan := make(kind,int(job.seed)+int(job.step),tier)
	for key in ["kind","rule","labels","answer","prompts"]:
		if plan[key] != saved.get(key): return {}
	return plan.instrument


static func _meters(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var low := rng.randi_range(16,25)
	var high := low + rng.randi_range(15,25)
	var parts := _mix(PARTS,rng)
	var readings := [low-rng.randi_range(6,10),high+rng.randi_range(8,14),
			rng.randi_range(low,high-7),rng.randi_range(high-6,high)]
	var sequence := [0,1]
	var hot_first := tier>0 and rng.randf()<.5
	if tier>=2:
		# Each side has a unique extreme. Medium boards only need one
		# extra part, so an opposite-side inspection can be useful.
		readings.append(low-rng.randi_range(1,5))
		readings.append(high+rng.randi_range(1,7) if tier>=4 else rng.randi_range(low+1,high-1))
		sequence = [0,4,1,5] if tier>=4 else [0,4,1]
	if hot_first: sequence = ([1,5,0,4] if tier>=4 else ([1,0,4] if tier>=2 else [1,0]))
	p.rule = "Safe range %d–%d °C. " % [low,high]
	if tier<2:
		p.rule += "Unplug the hot part, then restart the cold one." if hot_first else "Restart the cold part, then unplug the hot one."
	else:
		p.rule += "Isolate hot parts first, then cold. Start with the worst on each side." if hot_first else "Fix cold parts first, then hot. Start with the worst on each side."
	var d := {"low":low,"high":high,"parts":[],"values":[]}
	for i in order.size():
		var value: int = readings[order[i]]
		d.values.append(value)
		d.parts.append(parts[i])
		p.labels.append("%s    /    %d °C" % [parts[i],value])
	for index in sequence:
		p.answer.append(order.find(index))
		p.prompts.append("Reset the coldest part below %d °C." % low if readings[index]<low else "Cut power to the hottest part above %d °C." % high)
	p.clue = "Read the needles. Ignore anything inside the safe band."
	return d


static func _cables(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var stops := _mix(STOPS,rng)
	var steps := 3 if tier<2 else 4
	var pairs := []
	var fork := rng.randi_range(0,steps-2)
	for i in steps:
		pairs.append([stops[i],stops[i+1]])
		p.answer.append(order.find(i))
		p.prompts.append("Pick the wire that starts at %s." % stops[i])
	if tier < 2:
		pairs.append([stops[4],stops[5]])
	else:
		pairs.append([stops[fork],stops[5]])
		# A tempting cable can return to an earlier jack or dead-end.
		pairs.append([stops[5],stops[fork] if tier>=4 else stops[6]])
		p.prompts[fork] = "Two wires start at %s. Which one leads to %s?" % [stops[fork],stops[steps]]
	p.rule = "Carry the call from %s to %s. " % [stops[0],stops[steps]]
	if tier<2: p.rule += "Match each wire’s start to the last wire’s end."
	elif tier<4: p.rule += "Use only four wires. Watch for a dead end."
	else: p.rule += "Use only four wires. Avoid the loop."
	p.clue = "Read each wire from left to right."
	var d := {"route":stops.slice(0,steps+1),"cables":[]}
	for i in order:
		d.cables.append(pairs[i])
		p.labels.append("%s    →    %s" % pairs[i])
	return d


static func _archive(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var icons := _mix(TAPES,rng)
	var racks := ["A1","A2","B1","B2","C1","C2"]
	var sequence := _mix(range(order.size()),rng).slice(0,3 if tier<2 else 4)
	var d := {"racks":[],"pulls":[]}
	var rows: Array[String] = []
	for i in order.size():
		d.racks.append([racks[i],icons[i]])
		p.labels.append(icons[order[i]])
		if i%2==1:
			rows.append("%s   %s       %s   %s" % [racks[i-1],icons[i-1],racks[i],icons[i]])
	var mirrored := tier>=4
	for j in sequence:
		# A sheet seen from behind reverses left and right in every drawer.
		var tag: String = racks[j ^ 1] if mirrored else racks[j]
		d.pulls.append(tag)
		p.prompts.append("Take the opposite slot in row %s for %s." % [tag[0],tag] if mirrored else "Pull the tape in slot %s." % tag)
		p.answer.append(order.find(j))
	d.mirrored = mirrored
	p.rule = ("Read from the back. Swap 1 and 2 in each row. " if mirrored else "") + "Pull files " + ", then ".join(d.pulls) + ".\n" + "\n".join(rows)
	p.clue = "For A1 take A2, for B2 take B1. Stay in the same row." if mirrored else "The letter picks a drawer. The number picks its left or right slot."
	return d


static func correction(p: Dictionary, choice: int) -> String:
	# Explain the missed relationship without replying with the answer.
	var clue: String = p.get("clue","Check the requested order.")
	if p.get("version") != REVISION: return clue
	var next: int = p.answer[int(p.progress)]
	if p.get("kind") == "signal":
		var bad: PackedStringArray = p.labels[choice].split("    →    ")
		var good: PackedStringArray = p.labels[next].split("    →    ")
		if bad.size()==2 and good.size()==2:
			if bad[0]==good[0]: return "Follow the other wire. The %s branch takes you off route." % bad[1]
			return "The line is at %s. That wire starts at %s." % [good[0],bad[0]]
	if p.get("kind") == "repair":
		var cold: bool = p.get("prompts",[]).size()>p.progress and p.prompts[int(p.progress)].begins_with("Reset")
		return "Check for a lower temperature first." if cold else "Check for a higher temperature first."
	return clue


static func _mix(values: Array, rng: RandomNumberGenerator) -> Array:
	var result := values.duplicate()
	for i in range(result.size()-1,0,-1):
		var other := rng.randi_range(0,i)
		var prev: Variant = result[i]
		result[i] = result[other]
		result[other] = prev
	return result
