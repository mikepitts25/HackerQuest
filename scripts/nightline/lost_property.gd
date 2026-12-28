extends RefCounted
## Each object has two independent half-recordings. One comes from each side
## of the café. Keep the eight old booth identifiers, even on a partial save.
const OBJECTS := [
	["Ticket punch","I used to take one tiny moon out of every fare.","She kept the little paper circles for confetti.","My last passenger made it through without a ticket."],
	["Rice tin","My window was a mirror until I held it up to the glass.","I could draw on the window after that. I drew a sun.","It’s still warm. Here, have half."],
	["First aid kit","I took every clean strip of cloth out of it.","We used the empty case to bail water out.","One more dry bandage. One more person on their feet."],
	["Glasses","Dad was always losing these. He’d have me read the signs.","He needed both hands to stop them steaming up.","He’s reading the timetable on his own now."],
	["Receiver","It kept whispering my name even after I unplugged it.","The guard wore it just behind his ear.","It’s quiet. I can hear the ocean."],
	["Paper boat","We made it from the timetable on the way home.","My sister said the folds would keep it afloat.","Our first trip together. I was captain. She was the wind."],
	["Mitten","Mum knitted the whole night before my birthday.","We found the left one. The star took her an hour.","Still fits. It feels like she’s holding my hand."],
	["Compass","The needle started spinning when the lights went out.","The driver couldn’t tell which way was north.","Steady now. The shore’s that way."],
	["Cat bowl","She sat in the guard’s lap all the way to the bay.","She hasn’t eaten since the flood. Listen to her purr.","She licked it clean. I think she’ll stay with us."],
]
const RENT := 5
const PER_BOOTH := 35


static func remaining(state: Node) -> Array[String]:
	var ids: Array[String] = []
	for n in [0,4,1,5,2,6,3,7]:
		var key := "cafe_patron_%d" % n
		if not state.cafe_hacked.has(key): ids.append(key)
	return ids


static func shuffle_for(day: int, salt: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = day*1033 + salt
	var ids := range(OBJECTS.size())
	for i in range(ids.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var prev: int = ids[j]
		ids[j] = ids[i]
		ids[i] = prev
	return ids


static func answer(state: Node) -> int:
	var pending := remaining(state)
	if pending.is_empty(): return -1
	return shuffle_for(state.day,921)[floori((8-pending.size())*.5)]


static func rent(state: Node) -> bool:
	if state.trace_active or state.cafe_rig_rented or state.cash < RENT: return false
	if state.energy < remaining(state).size(): return false
	return state.commit_reward(func(next: Node) -> void:
		next.cafe_rig_rented = true
		next.shift_worked = true
		next.add_cash(-RENT))


static func return_item(state: Node, day: int, found: int) -> Dictionary:
	if not state.cafe_rig_rented or state.trace_active or day != state.day:
		return {"error":"The rental has ended."}
	var ids := remaining(state)
	var cost := mini(2,ids.size())
	if cost == 0: return {"error":"Every booth is clear."}
	if state.energy < cost: return {"error":"Refuel before finishing this pair."}
	if found != answer(state): return {"error":"That belongs to someone else. Try another object."}
	var ok: bool = state.commit_reward(func(next: Node) -> void:
		for i in cost:
			next.cafe_hacked[ids[i]] = true
		next.drain_energy(cost)
		next.add_cash(PER_BOOTH*cost)
		next.add_xp(8*cost))
	if not ok:
		return {"error":"Couldn’t save. Free some space and try again.","retry":true}
	return {"gain":PER_BOOTH*cost,"xp":8*cost,"done":cost==ids.size()}
