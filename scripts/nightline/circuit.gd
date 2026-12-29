extends RefCounted
## Compatibility model for validating numeric tap arrays from older saves.
## Current relays and desk files use patch_program.gd exclusively.
## Store each tap (including the entry, never the exit, of a pair of tunnels).
## This makes undo, hints and re-validation of a saved line identical.

const ARROWS := {">": Vector2i.RIGHT, "<": Vector2i.LEFT, "^": Vector2i.UP, "v": Vector2i.DOWN}
const STOPS := [
	[[".V.#", "S#DE", ".$.#"], 5],
	[["$...V", "..DDE", "#S..#", "#.!##"], 9],
	[["#vD..", "V.^DE", "..!.$", "#S!>.", "##..."], 11],
	[["#..!#", "#.D.E", ".P..$", ".S#.D", "...VP"], 12],
	[["##D>..", "##.v.E", "#P.<!#", "..#D!P", ".SV.v#", "!..D$#"], 16],
	[[".<..$#", ">>.^.E", "P.D!!D", "##V.#.", "#S#DD.", "#...P!"], 17],
]
# The first preview assigned one of eight layouts by difficulty. Only a
# partially wired job carried across that update can still ask for one.
const PREVIEW_SITES := [
	[[".V..", "SD.E", "#.$."], 5],
	[["..D..", ".V#.$", "S.!.E", "##..."], 8],
	[["$...V", "..DDE", "#S..#", "#.!##"], 8],
	[["#vD..", "V.^DE", "..!.$", "#S!>.", "##..."], 10],
	[["#..!#", "#.D.E", ".P..$", ".S#.D", "...VP"], 11],
	[["###!..", ".$.!VE", "D>.!D^", ".S.D..", "#.##^."], 13],
	[["##D>..", "##.v.E", "#P.<!#", "..#D!P", ".SV.v#", "!..D$#"], 16],
	[[".<..$#", ">>.^.E", "P.D!!D", "##V.#.", "#S#DD.", "#...P!"], 17],
]

# New jobs have their own junctions, independent of the passenger stations.
# Shortcuts across alarms are tempting. A compatible rig can buy enough
# extra wiring for the detour. The daily reflection swaps arrows and cargo.
const SITES := {
	"parking_meter_node": PREVIEW_SITES[0],
	"coffee_shop_router": [[".S.V","$#E.","..D."],6],
	"old_nas_box": [["..V##","S!.D.","...DE","#.#$."],7],
	"smart_billboard": [["#..S.","$..!.",".D.D.","#E!^V"],9],
	"crypto_kiosk": [["V.E.#","..###",".!.<#","^.S..","!DD$."],9],
	"corp_mail_relay": [["P$#.!","D.#DE",".S!.<",".#..P","...V#"],11],
	"city_power_grid": [["#.D.v#","S..#..","P$D#!P","D...!!","..VE.."],13],
	"bank_core": [[".>$E..",".!D.D.","^.D#P#","#P.#.!",".V.!.S"],14],
	"satellite_uplink": [["E!D.##",".V....","^..>..","#..DPD",".P$.S!","#.#.!#"],16],
	"darknet_market": [["#E..v!","#P$#.v","..D>P.","S..#..","#V#.DD","#...!!"],16],
	"ai_datacenter": [["##D..D","#..##D","#..$..",".vD!P#","E...V.",">P!S.!"],17],
	"motherlode_vault": [[".!.#DS",".#E#D.",".!.D#.","$..D..",">P..!v",".V.#P."],18],
}

var cells := ""
var width := 0
var height := 0
var budget := 0
var taps: Array[int] = []
var path: Array[int] = []
var switches := 0
var collected := 0
var cargo := ""
var alarms := 0
var tip := ""
var _tunnels := {}
var _solutions: Array = []


func setup(layout: Array, flip := 0, spare := 0) -> void:
	var rows: Array = layout[0]
	height = rows.size()
	width = rows[0].length()
	budget = int(layout[1]) + spare
	cells = ""
	_tunnels.clear()
	for y in height:
		for x in width:
			var code: String = rows[height - 1 - y if flip & 2 else y][width - 1 - x if flip & 1 else x]
			if flip & 1 and code in ["<", ">"]:
				code = "<" if code == ">" else ">"
			if flip & 2 and code in ["^", "v"]:
				code = "^" if code == "v" else "v"
			if flip & 4 and code in ["$", "V"]:
				code = "V" if code == "$" else "$"
			cells += code
	if "P" in cells:
		var a := cells.find("P")
		var b := cells.rfind("P")
		_tunnels[a] = b
		_tunnels[b] = a
	switches = cells.count("D")
	reset()
	_solutions.clear()
	_search()
	reset()


func point(i: int) -> Vector2i:
	return Vector2i(i % width, i / width)


func reset() -> void:
	path.assign([cells.find("S")])
	taps.clear()
	cargo = ""
	alarms = 0
	collected = 0
	tip = ""


func done() -> bool:
	return cells[path[-1]] == "E"


func ready_for_exit() -> bool:
	return collected == switches and ("V" not in cells or cargo != "")


func can_enter(i: int) -> bool:
	if i < 0 or i >= cells.length() or done() or i in path or taps.size() >= budget:
		return false
	var code := cells[i]
	if code == "#" or (code == "E" and not ready_for_exit()):
		return false
	if code in ["$", "V"] and cargo != "":
		return false
	var origin := cells[path[-1]]
	var d := point(i) - point(path[-1])
	return d.length_squared() == 1 and (not ARROWS.has(origin) or d == ARROWS[origin])


func tap(i: int) -> bool:
	if i < 0 or i >= cells.length() or cells[i] == "#":
		return false
	tip = ""
	if i in path:
		if i == path[-1] or (i == taps.back() and cells[i] == "P"):
			return false
		while taps.size() > 0 and i != path[-1] and i != taps.back():
			undo()
		return true
	if can_enter(i):
		_add(i)
		return true
	if done():
		tip = "Send this route or tap an earlier point to change it."
	elif taps.size() >= budget:
		tip = "Out of links. Tap an earlier point to rewind."
	elif cells[i] == "E" and not ready_for_exit():
		tip = "Light every diamond first." if collected < switches else "Pick the voice or the cash first."
	elif cells[i] in ["$", "V"] and cargo != "":
		tip = "Only one fits. Rewind to switch cargo."
	elif cells[path[-1]] in ARROWS:
		tip = "Leave this switch in the arrow’s direction."
	else:
		tip = "Follow one wire at a time. Tap a lit point to rewind."
	return false


func _add(i: int) -> void:
	taps.append(i)
	path.append(i)
	match cells[i]:
		"P": path.append(_tunnels[i])
		"D": collected += 1
		"!": alarms += 1
		"$", "V": cargo = cells[i]


func undo() -> void:
	tip = ""
	if taps.is_empty():
		return
	var i: int = taps.pop_back()
	path.pop_back()
	match cells[i]:
		"P": path.pop_back()
		"D": collected -= 1
		"!": alarms -= 1
		"$", "V": cargo = ""


func restore(steps: Array) -> bool:
	reset()
	for raw in steps:
		if not (raw is int or raw is float) or float(raw) != float(int(raw)) or not can_enter(int(raw)):
			reset()
			return false
		_add(int(raw))
	return true


# These tiny authored layouts have a bounded search space. Enumerate once,
# only on open, to provide an opt-in hint that respects either desired cargo.
func _search() -> void:
	if done():
		_solutions.append({"steps": taps.duplicate(), "alarms": alarms, "cargo": cargo})
		return
	var origin := path[-1]
	for i: int in [origin + 1, origin - width, origin + width, origin - 1]:
		if can_enter(i):
			_add(i)
			_search()
			undo()


func best_route(want := "") -> Array:
	var result: Array = []
	var cost := 9999
	for line: Dictionary in _solutions:
		if want != "" and line.cargo != want:
			continue
		var candidate: Array = line.steps
		var score := int(line.alarms) * 100 + candidate.size()
		if score < cost and candidate.size() >= taps.size() and candidate.slice(0, taps.size()) == taps:
			result = candidate
			cost = score
	return result


# The smallest undo count that still lets the player get their preferred
# cargo. An unreachable hint never changes a wire or silently switches sides.
func rewind_count(want: String) -> int:
	var longest := -1
	for line: Dictionary in _solutions:
		if line.cargo != want: continue
		var candidate: Array = line.steps
		var common := 0
		while common < mini(taps.size(),candidate.size()) and taps[common] == candidate[common]:
			common += 1
		longest = maxi(longest,common)
	return -1 if longest < 0 else taps.size() - longest


func suggest(want := "") -> int:
	if done():
		return -1
	var line := best_route(want)
	if line.is_empty():
		tip = "No route from here. Undo a link or reset."
		return -1
	tip = "The ring marks a possible next link."
	return int(line[taps.size()])
