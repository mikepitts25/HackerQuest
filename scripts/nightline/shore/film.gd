extends RefCounted
## Ten portraits from across town. Each one needs two people in the same
## place. No fee, day roll, alternate fare, combat perk or paid job.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Book := Mail.Book
const Story := Mail.Story
const Moments := preload("res://scripts/nightline/shore/moments.gd")
const PICTURES := Moments.PICTURES


static func home_of(who: String) -> String:
	return Story.POSTS[who] if Story.POSTS.has(who) else Book.hometown(who)


static func destination(who: String) -> String:
	return Book.ZONES[Book.VISITORS.find(who)] if who in Book.VISITORS else ""


static func count(data: Dictionary) -> int:
	return data.get("photos",{}).size()


static func choice(data: Dictionary, zone: String) -> int:
	return int(data.get("photos",{}).get(zone,-1))


static func active(state: Node) -> String:
	if state.tide.get("together",false): return state.tide.get("partner","")
	var address: String = state.shore.get("friend","")
	return Book.host(address) if address!="" else ""


static func can_join(state: Node, who: String) -> bool:
	return Mail.recruited(state.shore,state.tide,who)


static func bring(state: Node, who: String) -> bool:
	if not can_join(state,who): return false
	if who not in Story.CREW: return Mail.invite(state,Book.hometown(who))
	# Offer a single, named radio switch. Never make a separate charge or
	# leave the new radio partner behind if the write fails.
	return state.commit_reward(func(next: Node) -> void:
		next.shore.erase("friend")
		next.tide.partner = who
		next.tide.together = true)


static func together(state: Node, here: String) -> bool:
	if not Mail.local(state,here,here): return false
	var who := Book.visitor(here)
	return active(state)==who and can_join(state,who) and home_of(who)!=here


static func take(state: Node, here: String, zone: String, guest: String, visitor: String, answer: int) -> bool:
	if zone!=here or not together(state,here) or answer not in [0,1]: return false
	if Book.guest(here)!=guest or Book.visitor(here)!=visitor or choice(state.shore,here)!=-1: return false
	return state.commit_reward(func(next: Node) -> void:
		if not next.shore.has("photos"): next.shore.photos = {}
		next.shore.photos[zone] = answer)


static func signoff(state: Node) -> String:
	var voices: int = state.line_history.values().count("V")
	if voices==6:
		return "Six of them in the windows. Ten pictures of us. And the one I took of you, the night you found my sister’s voice. I keep that one in my pocket."
	if voices==0:
		return "I tried to write down what her voice was like. I couldn’t. Mum says we pull exactly the same face when we take a picture. So I took this one in the glass."
	if state.line_history.get("drowned_quarter","")=="V":
		return "Listen closely. After Lio says window seat, there’s a little click. I think we both took a picture at the same time. Twelve years apart."
	return "I made a place in the album for everyone I could still hear. There’s a gap next to mine. I’m going to leave it there."
