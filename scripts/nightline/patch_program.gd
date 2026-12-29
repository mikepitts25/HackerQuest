extends RefCounted
## A small, offline buffer editor. The only instructions operate on the
## displayed characters. The same replay runs in the UI and at settlement.
const Files := preload("res://scripts/nightline/patch_files.gd")
const VERSION := "patch/1"
const KEYS := "ABCDEF"
var key: String
var variant: int
var file: Dictionary
var kind: String
var source: String
var output: String
var commands: Array[String] = []
var steps: Array[int] = []
var cargo := "V"
var limit: int
var hot := -1
var alarms := 0
var passed := false


func _init(id: String, rotation: int, spare: int) -> void:
	key = id
	variant = rotation
	file = Files.FILES[key]
	kind = "write" if file.has("write") else ("flip" if file.has("flip") else "move")
	source = file.from[variant % file.from.size()]
	output = source
	var deck: Array = file[kind]
	limit = mini(deck.size(), int(file.limit) + spare)
	for i in deck.size():
		var j := (i + variant) % deck.size()
		if variant >= 4: j = deck.size() - 1 - j
		if j == file.get("alarm",-1): hot = i
		commands.append(deck[j])


func goal() -> String:
	return file.voice if cargo == "V" else file.fare


func instruction() -> String:
	if file.has("rule"): return file.rule
	match kind:
		"write": return "Tap WRITE to match the target. Dots skip slots. Later letters replace earlier ones."
		"flip": return "FLIP changes the numbered bits. Flip a bit twice to put it back."
	return "SWAP trades two slots. SHIFT moves every letter one place and wraps around."


func _operation(op: String) -> String:
	if op.begins_with("c"): return "copy"
	if "." in op: return "write"
	return kind


func command(i: int) -> String:
	var op := commands[i]
	match _operation(op):
		"copy": return "COPY  %s → %s" % [op[1],op[2]]
		"write": return "WRITE  " + op.replace(".", "·")
		"flip": return "FLIP  " + "+".join(op.split(""))
	match op:
		"<": return "SHIFT LEFT"
		">": return "SHIFT RIGHT"
		"~": return "REVERSE"
	return "SWAP  %s + %s" % [op[0], op[1]]


func apply(data: String, i: int) -> String:
	var op := commands[i]
	match _operation(op):
		"copy": data[int(op[2])-1] = data[int(op[1])-1]
		"write":
			for j in op.length():
				if op[j] != ".": data[j] = op[j]
		"flip":
			for digit in op:
				var pos := int(digit) - 1
				data[pos] = "0" if data[pos] == "1" else "1"
		"move":
			match op:
				"<": return data.substr(1) + data[0]
				">": return data[-1] + data.left(-1)
				"~": return data.reverse()
			var a := int(op[0]) - 1
			var b := int(op[1]) - 1
			var temp := data[a]
			data[a] = data[b]
			data[b] = temp
	return data


func _replay() -> void:
	output = source
	for i in steps: output = apply(output,i)
	alarms = int(hot in steps)
	passed = false


func choose(mode: String) -> void:
	if mode not in ["V","$"] or cargo == mode: return
	cargo = mode
	passed = false


func stage(i: int) -> bool:
	if i < 0 or i >= commands.size() or passed: return false
	var index := steps.find(i)
	if index >= 0:
		steps.resize(index)
	elif steps.size() >= limit:
		return false
	else:
		steps.append(i)
	_replay()
	return true


func undo() -> void:
	if not steps.is_empty(): steps.pop_back()
	_replay()


func reset() -> void:
	steps.clear()
	_replay()


func matches() -> bool:
	return steps.size() <= limit and not steps.is_empty() and output == goal()


func run() -> bool:
	passed = matches()
	return passed


func diagnosis() -> String:
	if steps.size() > limit:
		return "Over budget. Undo a command or re-equip your rig."
	for i in output.length():
		if output[i] != goal()[i]:
			return "Slot %d reads %s. It needs %s. Undo or tap a used command to rewind." % [i+1,output[i],goal()[i]]
	return ""


func record() -> Array:
	return [VERSION, key, variant, cargo, steps.duplicate(), passed]


# JSON stores numbers as floats. A draft can be over budget after a rig
# change, but cannot stay verified or pay out until the program fits again.
func restore(data: Array) -> bool:
	if data.size() != 6 or not data[0] is String or not data[1] is String: return false
	if data[0] != VERSION or data[1] != key: return false
	if not (data[2] is int or data[2] is float) or data[2] != variant: return false
	if not data[3] is String or data[3] not in ["V","$"] or not data[4] is Array or not data[5] is bool:
		return false
	var proposed: Array[int] = []
	if data[4].size() > commands.size(): return false
	for i in data[4]:
		if not (i is int or i is float) or i < 0 or i >= commands.size() or int(i) != i or int(i) in proposed:
			return false
		proposed.append(int(i))
	steps = proposed
	cargo = data[3]
	_replay()
	passed = data[5] and matches()
	return true


# At most six single-use keys. Search only for an explicit hint, preferring
# paths with no extra Heat, then fewer commands. Never switch the chosen file.
func completion() -> Array[int]:
	var result: Array[int] = []
	_search(output, steps.duplicate(), result)
	return result


func _search(data: String, path: Array[int], best: Array[int]) -> void:
	if path.size() > limit: return
	if not best.is_empty():
		var compare := int(hot in path) - int(hot in best)
		if compare > 0 or (compare == 0 and path.size() >= best.size()): return
	if data == goal():
		best.assign(path)
		return
	if path.size() == limit: return
	for i in commands.size():
		if i in path: continue
		var after := apply(data,i)
		if after == data: continue
		path.append(i)
		_search(after,path,best)
		path.pop_back()


func hint() -> Dictionary:
	var path := steps.duplicate()
	while true:
		var data := source
		for i in path: data = apply(data,i)
		var best: Array[int] = []
		_search(data,path,best)
		if not best.is_empty():
			var key_index: int = best[path.size()] if best.size() > path.size() else -1
			return {"undo":steps.size()-path.size(), "key":key_index}
		if path.is_empty(): break
		path.pop_back()
	return {"undo":steps.size(),"key":-1}
