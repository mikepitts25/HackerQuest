extends RefCounted
## Two punches on one strip. Push the brass handle and the other head
## follows a linkage chosen by your partner. Both can lean against a stop.
const WIDTH := 6
const HEIGHT := 4
const ARROWS := "URDL"
const DIRS := ["Up","Right","Down","Left"]
const STEPS := [-WIDTH,1,WIDTH,-1]
const LIMIT := 96
# Cells are numbered left to right, then top to bottom. x is the operator's
# round head and y is the friend's diamond. Every legal position has a way out.
const STRIPS := {
	"bea":[Vector2i(22,2),Vector2i(17,9),[8,15],[0,1,2,3],"I’ll move with you. Catch my punch on a stop and yours can keep going."],
	"sena":[Vector2i(22,19),Vector2i(4,1),[2,3,13,16],[0,3,2,1],"Like steering two kites. My left and right are flipped."],
	"paz":[Vector2i(12,2),Vector2i(19,15),[3,7,16,20],[2,1,0,3],"My board’s upside down. You go up, I go down. Left and right still match."],
	"rook":[Vector2i(4,0),Vector2i(21,2),[7,8,15,16],[2,3,0,1],"We’re on opposite decks. I go the other way on every beat."],
	"min":[Vector2i(3,14),Vector2i(0,4),[1,2,10,16,19,20],[0,3,2,1],"I’m behind the screen. I copy you, but left and right switch places."],
	"rafi":[Vector2i(20,10),Vector2i(17,3),[1,5,9,14,18,22],[1,2,3,0],"I’m on the starboard side. My punch turns a quarter to the right."],
	"vera":[Vector2i(20,1),Vector2i(4,18),[3,9,13,14,22],[3,0,1,2],"My page is sideways. Your up is my left. A quarter turn to the left every time."],
	"kiko":[Vector2i(7,5),Vector2i(21,2),[1,3,10,13,20,22],[1,0,3,2],"Watch my reflection. Up trades places with right. Down trades with left."],
	"alma":[Vector2i(17,12),Vector2i(14,0),[2,7,10,15,19,22],[3,2,1,0],"I’m on the other tack. Up trades with left, down with right."],
	"moss":[Vector2i(2,6),Vector2i(13,10),[4,7,8,15,16,19],[2,3,0,1],"Head for the light. I’ll head for the roots. Opposite directions."],
}


static func start(who: String) -> Vector2i:
	return STRIPS[who][0]


static func goal(who: String) -> Vector2i:
	return STRIPS[who][1]


static func _step(who: String, cell: int, d: int) -> int:
	if d==1 and cell%WIDTH==WIDTH-1 or d==3 and cell%WIDTH==0: return cell
	var dest: int = cell+STEPS[d]
	return cell if dest<0 or dest>=WIDTH*HEIGHT or dest in STRIPS[who][2] else dest


static func slide(who: String, p: Vector2i, d: int) -> Vector2i:
	if d<0 or d>=4: return p
	var a := _step(who,p.x,d)
	var b := _step(who,p.y,STRIPS[who][3][d])
	if a==b or (a==p.y and b==p.x): return p
	return Vector2i(a,b)


static func replay(who: String, path: String) -> Vector2i:
	var p := start(who)
	for letter in path:
		var step := slide(who,p,ARROWS.find(letter))
		if step==p or p==goal(who): return -Vector2i.ONE
		p = step
	return p


static func valid(who: String, path: Variant) -> bool:
	if not path is String or path.length()>LIMIT: return false
	var p := replay(who,path)
	return p.x>=0 and p!=goal(who)


# Find one helpful move from the current pair, including after a detour.
# The largest search contains fewer than 24 × 24 pairs.
static func hint(who: String, pos: Vector2i) -> int:
	var queue := [pos]
	var first := {pos:-1}
	var i := 0
	while i<queue.size():
		var pair: Vector2i = queue[i]
		i += 1
		for d in 4:
			var next := slide(who,pair,d)
			if first.has(next): continue
			first[next] = d if pair==pos else first[pair]
			if next==goal(who): return first[next]
			queue.append(next)
	return -1
