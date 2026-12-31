extends RefCounted
## The signal is always visible. No timing windows or audio recognition.
## Each instrument stores only the operator's physical control settings.
const STRIPS := ["10001000","01001010","00100001","00110100"]
const TARGET := "10101001"
const REELS := ["Rain → Bell","Glass → Steps","Bell → Glass","Steps → Lift"]
const ANTENNAS := ["10000100","11000000","00011000"]
const SKY := "11011011"
const TITLES := {"mix":"Isolate the knock", "tape":"Rewind the lift tape", "pumps":"Balance the pumps", "kite":"Tune the sky"}
const INSTRUCTIONS := {
	"mix":"Switch channels on or off. Fill each marked beat exactly once and keep the gaps quiet.",
	"tape":"Play all four cuts in order. Start with rain. The sound at the end of one cut starts the next.",
	"pumps":"Bring each gauge to 2. A valve moves one unit in the direction shown. Each tank holds four.",
	"kite":"Slide the three signals right to fill each marked beat once. A pulse at the end wraps back to the start."
}
const RESET := {"mix":[1,1,1,1], "tape":[], "pumps":[4,2,0], "kite":[0,0,0]}
const KEYS := {
	"mix":["Floor","Tunnel","Door","Rain"],
	"tape":REELS,
	"pumps":["A → B","B → C","C → A"],
	"kite":["North","West","Bay"],
}


static func valid(kind: String, data: Variant) -> bool:
	if not data is Array: return false
	if not RESET.has(kind): return data.is_empty()
	if kind == "tape":
		if data.size()>4: return false
	elif data.size()!=RESET[kind].size(): return false
	var seen := {}
	var total := 0
	var max_value: int = {"mix":1,"tape":3,"pumps":4,"kite":7}[kind]
	for n in data:
		if not (n is int or n is float) or not is_finite(n) or n<0 or n>max_value or n!=int(n): return false
		if kind=="tape" and seen.has(int(n)): return false
		seen[int(n)] = true
		total += int(n)
	return kind!="pumps" or total==6


static func turn(kind: String, data: Array, channel: int) -> Array:
	var result := data.duplicate()
	if not KEYS.has(kind) or channel<0 or channel>=KEYS[kind].size(): return result
	match kind:
		"mix": result[channel] = 1-int(result[channel])
		"tape":
			if channel in result: result.resize(result.find(channel))
			else: result.append(channel)
		"pumps":
			var dest := (channel+1)%3
			if result[channel]>0 and result[dest]<4:
				result[channel] -= 1
				result[dest] += 1
		"kite": result[channel] = (int(result[channel])+1)%8
	return result


static func pulses(kind: String, data: Array, index: int) -> String:
	if kind=="mix": return STRIPS[index]
	var row: String = ANTENNAS[index]
	var offset := 8-int(data[index])
	return row.substr(offset)+row.left(offset)


static func output(kind: String, data: Array) -> String:
	var counts := [0,0,0,0,0,0,0,0]
	for i in data.size():
		if kind=="mix" and not data[i]: continue
		var row := pulses(kind,data,i)
		for j in row.length(): counts[j] += int(row[j])
	return "".join(counts)


static func issue(kind: String, data: Array) -> String:
	if not RESET.has(kind) or not valid(kind,data): return "Check the controls."
	match kind:
		"tape":
			var edge := "Rain"
			for i in data:
				var ends: PackedStringArray = REELS[i].split(" → ")
				if ends[0]!=edge: return "Listen for %s first. Tap a cut to rewind." % edge.to_lower()
				edge = ends[1]
			if data.size()<4: return "The next cut starts with %s." % edge.to_lower()
		"pumps":
			for i in 3:
				if data[i]!=2: return "Gauge %s is %s." % ["ABC"[i],"too high" if data[i]>2 else "too low"]
		_:
			var goal := TARGET if kind=="mix" else SKY
			var out := output(kind,data)
			for i in 8:
				if out[i]==goal[i]: continue
				if out[i]=="0": return "Beat %d is missing a pulse." % (i+1)
				if goal[i]=="0": return "Beat %d should be quiet." % (i+1)
				return "Two signals overlap on beat %d." % (i+1)
	return ""


static func hint(kind: String, data: Array) -> String:
	match kind:
		"mix": return "Rain lands on beat 4. Tunnel lands on beat 2. Both should be quiet."
		"tape": return issue(kind,data)
		"pumps": return "Send the extra water from A through B to reach C. Leave two in B."
		"kite": return "Set North to +1 and West to +3. Then turn Bay until the gaps line up."
	return ""
