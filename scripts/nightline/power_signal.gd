extends RefCounted
## The 4B standby panel. A 1 powers a device. Editing never changes the
## live circuit until Write. The same wiring carries the return signal.
const KEY := "home:standby"
const LAMP := 8
const VENDING := 4
const RADIO := 2
const CLOCK := 1
const HOME := LAMP | RADIO
const LOG := {
	"Vending": VENDING,
	"Vending + radio": VENDING | RADIO,
	"Clock": CLOCK,
	"Clock + platform": CLOCK | LAMP,
}
const DEVICES := {LAMP:"Platform lamp", VENDING:"Vending machine", RADIO:"Radio", CLOCK:"Clock"}
# Stage numbers are persisted in operator saves.
enum Stage { ARRIVAL = 0, LOG_OPEN = 1, ONLINE = 2, BLINK = 3, REPLY = 4, PIX = 5, DONE = 6 }
var stage := Stage.ARRIVAL
var draft := VENDING
var live := 0
var written := false
var tripped := false
var selected := 0
var missed := false


# An absent draft means a returning operator, including saves made before
# Platform 4B. Never decide this from the number of passenger tickets.
static func begin(profile: Node) -> void:
	profile.line_started = true
	profile.last_district = "home"
	profile.line_drafts[KEY] = [Stage.ARRIVAL]


static func pending(profile: Node) -> bool:
	return profile.last_district == "home" and profile.line_drafts.has(KEY)


func snapshot() -> Array:
	return [stage, draft, live, written, tripped, selected, missed]


func restore(data: Array) -> void:
	stage = _number(data, 0, Stage.PIX, Stage.ARRIVAL) as Stage
	draft = _number(data, 1, 15, VENDING) if stage == Stage.LOG_OPEN else VENDING
	live = _number(data, 2, 15, 0)
	written = data.size() > 3 and is_same(data[3], true)
	tripped = written and data.size() > 4 and is_same(data[4], true) and load_of(draft) > 2
	selected = _number(data, 5, 15, 0)
	if stage != Stage.BLINK or selected not in [LAMP, RADIO]: selected = 0
	missed = stage == Stage.BLINK and selected == 0 and data.size() > 6 and is_same(data[6], true)
	if stage >= Stage.ONLINE:
		live = HOME
		draft = HOME
		written = true
		tripped = false
	elif stage == Stage.ARRIVAL or not written or tripped or load_of(live) > 2 or live == HOME:
		live = 0


static func _number(data: Array, index: int, maximum: int, fallback: int) -> int:
	if index >= data.size() or not (data[index] is int or data[index] is float):
		return fallback
	var n := float(data[index])
	return int(n) if n >= 0 and n <= maximum and floor(n) == n else fallback


static func digits(pattern: int) -> String:
	return String.num_int64(pattern, 2).pad_zeros(4)


static func load_of(pattern: int) -> int:
	return digits(pattern).count("1")


func devices() -> String:
	var names := PackedStringArray()
	for bit: int in DEVICES:
		if live & bit: names.append(DEVICES[bit])
	return " + ".join(names)


func editable(bit: int) -> bool:
	return bit in DEVICES and ((stage == Stage.LOG_OPEN and not tripped) or (stage == Stage.BLINK and (bit & live) != 0))


func tap(bit: int) -> void:
	if not editable(bit): return
	if stage == Stage.BLINK:
		selected = bit if selected != bit else 0
		missed = false
	else:
		draft ^= bit


func submit() -> void:
	match stage:
		Stage.ARRIVAL:
			stage = Stage.LOG_OPEN
		Stage.LOG_OPEN:
			if tripped:
				tripped = false
				written = false
				return
			written = true
			tripped = load_of(draft) > 2
			live = 0 if tripped else draft
			if live == HOME: stage = Stage.ONLINE
		Stage.ONLINE:
			stage = Stage.BLINK
		Stage.BLINK:
			if selected == 0: return
			missed = selected == RADIO
			if not missed: stage = Stage.REPLY
			selected = 0
		Stage.REPLY:
			stage = Stage.PIX
		Stage.PIX:
			stage = Stage.DONE
