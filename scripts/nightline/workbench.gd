extends RefCounted
## Pure, seeded instruments for the field jobs. Save the actual puzzle the
## player paid for. Regenerate the artwork data only if it still describes
## that exact board. Preserve paid steps when updating an instrument.
const PARTS := ["Reader","Fan","Panel","Cell","Socket","Rail"]
const PACKETS := 4
const TAPES := ["Pearl","Moon","Fin","Sun","Reef","Wing","Star","Wave"]
const REVISION := 3


static func make(kind: String, seed_value: int, tier: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var p := {"kind":kind,"progress":0,"attempts":0,"hints_used":0,"feedback":"",
		"labels":[],"answer":[],"rule":"","clue":"","prompts":[],"version":REVISION}
	var count := 4 if tier < 2 else 6
	var order := shuffled(range(count),rng)
	match kind:
		"repair": p.instrument = _meters(p,order,tier,rng)
		"signal": p.instrument = _packets(p,order,tier,rng)
		_: p.instrument = _archive(p,order,tier,rng)
	return p


static func _saved_plan(job: Dictionary, tier: int) -> Dictionary:
	var kind: String = job.stages[int(job.step)-1].kind
	# Original numbered relays were three steps even in the final district.
	# Honour that length when translating and when reopening after a save.
	if kind=="signal" and job.puzzle.answer.size()==3: tier=0
	return make(kind,int(job.seed)+int(job.step),tier)


static func instrument(job: Dictionary, tier: int) -> Dictionary:
	var saved: Dictionary = job.puzzle
	if saved.get("version") != REVISION and saved.get("version") != PACKETS: return {}
	var plan := _saved_plan(job,tier)
	for key in ["kind","rule","labels","answer","prompts"]:
		if plan[key] != saved.get(key): return {}
	return plan.instrument


static func _meters(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var low := rng.randi_range(16,25)
	var high := low + rng.randi_range(15,25)
	var parts := shuffled(PARTS,rng)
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


static func _packets(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	p.version = PACKETS
	var steps := 3 if tier<2 else 4
	var stride := 2 if tier>=4 else 1
	var alternate := tier>=3
	var first := rng.randi_range(95,99) if tier>=5 else rng.randi_range(10,89)
	var start := rng.randi_range(0,1)
	var lane := "AB"[start]
	var frames := []
	var accepted := []
	for i in steps:
		var channel := "AB"[(start+i)%2] if alternate else lane
		var number := (first + stride*i) % 100
		frames.append([channel,number,"LIVE"])
		accepted.append("%s #%02d" % [channel,number])
		p.answer.append(order.find(i))
		p.prompts.append("Pick the first live packet." if i==0 else "What follows %s?" % accepted[i-1])
	var echo: Array = frames[rng.randi_range(0,steps-1)].duplicate()
	echo[2] = "ECHO"
	frames.append(echo)
	if tier>=2:
		var stray: Array = frames[rng.randi_range(0,steps-1)].duplicate()
		stray[0] = "B" if stray[0]=="A" else "A"
		frames.append(stray)
	p.rule = "Start at %s. Add %d each time. " % [accepted[0],stride]
	p.rule += "Switch A/B each time. " if alternate else "Stay on %s. " % lane
	if tier>=5: p.rule += "Wrap at 100. "
	p.rule += "Skip ECHO."
	p.clue = "Check the channel, packet number and LIVE tag."
	var d := {"packets":[], "accepted":accepted, "lane":lane, "first":first, "alternate":alternate, "stride":stride}
	for i in order:
		d.packets.append(frames[i])
		p.labels.append("%s  #%02d  %s" % frames[i])
	return d


# Already-paid numbered relays and cable jobs keep their progress and
# implant charges. Only the next ordinary job action saves the translation.
static func resume_signal(job: Dictionary, tier: int) -> void:
	var old: Dictionary = job.puzzle
	if old.get("kind")!="signal" or (old.has("version") and old.version!=REVISION): return
	var p := _saved_plan(job,tier)
	if p.kind!="signal" or old.answer.size()!=p.answer.size() or old.progress>=p.answer.size(): return
	p.erase("instrument")
	for field: String in ["progress","attempts","hints_used","clues"]: p[field] = old[field]
	p.feedback = "Call recovered. Continue from the saved packet."
	if old.feedback.begins_with("Clue"):
		p.feedback = "Clue    /    Choose %s next." % p.labels[p.answer[int(p.progress)]]
	job.puzzle = p


static func _archive(p: Dictionary, order: Array, tier: int, rng: RandomNumberGenerator) -> Dictionary:
	var icons := shuffled(TAPES,rng)
	var racks := ["A1","A2","B1","B2","C1","C2"]
	var sequence := shuffled(range(order.size()),rng).slice(0,3 if tier<2 else 4)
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
	if p.get("version") == PACKETS and p.get("kind") == "signal":
		var bad: String = p.labels[choice]
		var good: String = p.labels[int(p.answer[int(p.progress)])]
		if bad.ends_with("ECHO"): return "That packet is an echo. Pick a LIVE one."
		if bad.left(1)!=good.left(1): return "Packet on channel %s. Listen to %s next." % [bad.left(1),good.left(1)]
		return "%s is out of order. Check the %s number." % [bad.substr(3,3),"starting" if p.progress==0 else "last"]
	if p.get("version") != REVISION: return clue
	if p.get("kind") == "repair":
		var cold: bool = p.get("prompts",[]).size()>p.progress and p.prompts[int(p.progress)].begins_with("Reset")
		return "Check for a lower temperature first." if cold else "Check for a higher temperature first."
	return clue


static func shuffled(values: Array, rng: RandomNumberGenerator) -> Array:
	var result := values.duplicate()
	for i in range(result.size()-1,0,-1):
		var other := rng.randi_range(0,i)
		var prev: Variant = result[i]
		result[i] = result[other]
		result[other] = prev
	return result
