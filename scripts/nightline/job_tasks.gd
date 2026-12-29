extends RefCounted
## Two editable work surfaces. The ticket fixes the evidence for the shift.
## The player can try a complete arrangement, undo and leave mid-edit.
const Workbench := preload("res://scripts/nightline/workbench.gd")
const TYPES := ["pack","splice"]


static func make(stage: Dictionary, seed_value: int, tier: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var p := {"kind":stage.kind,"labels":[],"answer":[],"tray":[],"revision":0,
		"attempts":0,"feedback":"","progress":0,"clues":0,"hints_used":0}
	if stage.kind == "pack": _pack(p,stage.spec,rng,tier)
	else: _splice(p,stage.spec,rng,tier,stage.get("captions",[]))
	return p


# Pick one of each stock type. Distinct increments make exactly one pair
# meet the order, even when two of the same type could make the right total.
static func _pack(p: Dictionary, spec: Array, rng: RandomNumberGenerator, tier: int) -> void:
	var n := 2 if tier < 2 else 3
	var first := rng.randi_range(1,3)
	var second := rng.randi_range(1,3)
	var sizes := []
	var kinds := []
	var pick := [rng.randi_range(0,n-1),n+rng.randi_range(0,n-1)]
	for i in n*2:
		var amount: int = first+i if i<n else second+(i-n)*n
		# Two travel mugs of coffee, not two espresso shots.
		if spec[0]=="dark roast": amount = 4+2*amount
		sizes.append(amount)
		kinds.append(spec[0] if i<n else spec[1])
	var order := Workbench.shuffled(range(n*2),rng)
	p.answer = [order.find(pick[0]),order.find(pick[1])]
	p.goal = sizes[pick[0]]+sizes[pick[1]]
	p.unit = spec[2]
	p.rule = "Choose one %s and one %s. Together they must total %d %s." % [spec[0],spec[1],p.goal,p.unit]
	p.values = []
	p.types = []
	for i: int in order:
		p.labels.append("%s   ·   %d %s" % [kinds[i],sizes[i],p.unit])
		p.values.append(sizes[i])
		p.types.append(kinds[i])


# A sound at the end of one clip continues at the start of the next.
# A second coherent edit uses the wrong duration. Hard jobs add another
# junction. Neither a matching first word nor a matching seam is sufficient.
static func _splice(p: Dictionary, spec: Array, rng: RandomNumberGenerator, tier: int, captions: Array) -> void:
	var sounds := Workbench.shuffled(spec,rng)
	var count := 4 if tier>=3 else 3
	var clips := []
	var total := 0
	for i in count:
		var seconds := rng.randi_range(2,6)
		clips.append([sounds[i],sounds[i+1],seconds])
		total += seconds
	var at := rng.randi_range(0,count-2)
	var delta := 1 if rng.randi_range(0,1)==1 else -1
	clips.append([sounds[at],sounds[5],clips[at][2]+delta])
	clips.append([sounds[5],sounds[at+2],clips[at+1][2]])
	# A length-matched fragment from the wrong recorder.
	clips.append([sounds[at+1],sounds[at],clips[at+1][2]])
	var order := Workbench.shuffled(range(clips.size()),rng)
	p.goal = total
	p.unit = "s"
	p.ends = [sounds[0],sounds[count]]
	p.rule = "Make %d seconds from %s to %s. Join %d clips where the sounds match." % [total,sounds[0],sounds[count],count]
	p.edges = []
	if captions.size()==clips.size(): p.captions = []
	p.values = []
	for i in count: p.answer.append(order.find(i))
	for i: int in order:
		p.labels.append("%s → %s   ·   %d s" % clips[i])
		p.edges.append(clips[i].slice(0,2))
		if p.has("captions"): p.captions.append(captions[i])
		p.values.append(clips[i][2])


static func total(p: Dictionary) -> int:
	var sum := 0
	for id in p.tray: sum += int(p.values[int(id)])
	return sum


static func check(p: Dictionary) -> String:
	if p.tray.size() != p.answer.size(): return "Fill the empty slots first."
	if p.kind == "pack":
		if p.types[int(p.tray[0])] == p.types[int(p.tray[1])]:
			return "Both picks are the same type. Take one of each."
	else:
		var seam: String = p.ends[0]
		for i in p.tray.size():
			var clip: Array = p.edges[int(p.tray[i])]
			if clip[0] != seam: return "Clip %d starts with %s. It needs %s." % [i+1,clip[0],seam]
			seam = clip[1]
		if seam != p.ends[1]: return "The recording must end with %s." % p.ends[1]
	var diff := total(p)-int(p.goal)
	if diff != 0:
		return "%d %s over. Try a smaller total." % [diff,p.unit] if diff>0 else "%d %s short. Try a larger total." % [-diff,p.unit]
	return ""


static func revise(p: Dictionary, index: int) -> bool:
	if index == -1:
		if p.tray.is_empty(): return false
		p.tray.pop_back()
	elif index<0 or index>=p.labels.size():
		return false
	elif index in p.tray:
		p.tray.erase(index)
	elif p.tray.size() < p.answer.size():
		p.tray.append(index)
	else:
		return false
	p.feedback = ""
	p.revision = int(p.revision)+1
	return true


static func clue(p: Dictionary) -> String:
	for n in p.answer.size():
		var id: int = p.answer[n]
		if p.kind == "pack":
			if id in p.tray: continue
		elif n<p.tray.size() and int(p.tray[n])==id:
			continue
		return "Clue   /   Add "+p.labels[id] if p.kind=="pack" else "Clue   /   Clip %d is %s." % [n+1,p.labels[id]]
	return ""
