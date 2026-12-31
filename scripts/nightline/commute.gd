extends RefCounted
## Foot traffic follows the public streets, with stops at places people use.
## Share a single collision grid. Have the next walker use another corner.
const Footpath := preload("res://scripts/nightline/footpath.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Contacts := preload("res://scripts/nightline/job_contacts.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const CIRCUITS := {
	"plaza":[
		[Vector2(23.61,42.76),Vector2(13.13,42.71),Vector2(11.56,39.27),Vector2(14.93,42.42)],
		[Vector2(31.37,20.2),Vector2(29,12.99),Vector2(19.2,12.11),Vector2(27.5,23.75)],
		[Vector2(40.9,22.64),Vector2(50.7,20.41),Vector2(47.48,28.56),Vector2(45.33,37.19)],
		[Vector2(17.27,29.4),Vector2(19,23.19),Vector2(4.21,24.66),Vector2(11.9,31.2)],
		[Vector2(36.8,31.5),Vector2(38.1,38.67),Vector2(26.04,41.39),Vector2(29.3,30.73)],
		[Vector2(48.55,5.64),Vector2(59.3,10.46),Vector2(61.1,39.6),Vector2(54.12,26.57)],
	],
	"market":[
		[Vector2(54.41,22.67),Vector2(60.88,23.13),Vector2(58.78,13.2),Vector2(53.38,21.14)],
		[Vector2(12.,17.54),Vector2(12.66,13.1),Vector2(25.71,12.92),Vector2(23.6,22.29)],
		[Vector2(31.32,10.),Vector2(27.57,5.56),Vector2(34.85,8.48),Vector2(39.1,20.35)],
		[Vector2(28.6,31.84),Vector2(42.06,25.15),Vector2(43.71,36.31),Vector2(19.2,35.6)],
		[Vector2(43.78,16.3),Vector2(53.21,9.24),Vector2(56.13,5.36),Vector2(47.21,11.31)],
	],
	"underpass":[
		[Vector2(45.75,19.34),Vector2(46.52,16.67),Vector2(38.46,18.75),Vector2(40.34,22.28)],
		[Vector2(34.7,6.17),Vector2(28.88,8.52),Vector2(35.64,14.74),Vector2(36.87,18.37)],
		[Vector2(23.,23.4),Vector2(17.41,26.35),Vector2(24.23,31.39),Vector2(31.59,29.81)],
		[Vector2(10.03,13.6),Vector2(8.35,7.),Vector2(17.67,7.66),Vector2(13.13,21.64)],
	],
	"corp_row":[
		[Vector2(6.39,25.19),Vector2(14.72,19.48),Vector2(13.47,23.76),Vector2(18.2,21.52)],
		[Vector2(24.15,27.56),Vector2(21.22,23.8),Vector2(17.42,5.62),Vector2(29.45,12.5)],
		[Vector2(52.36,17.4),Vector2(47.65,18.31),Vector2(36.71,21.4),Vector2(49.55,27.48)],
		[Vector2(9.62,33.3),Vector2(13.41,36.04),Vector2(27.96,34.36),Vector2(5.,35.6)],
		[Vector2(45.78,32.96),Vector2(54.4,39.67),Vector2(41.58,37.76),Vector2(35.2,29.92)],
	],
	"darknet":[
		[Vector2(17.65,23.86),Vector2(9.13,24.3),Vector2(14.98,20.64),Vector2(16.81,21.63)],
		[Vector2(21.78,27.73),Vector2(16.56,26.29),Vector2(9.32,30.1),Vector2(15.86,31.67)],
		[Vector2(27.4,11.64),Vector2(24.38,9.86),Vector2(14.24,10.88),Vector2(20.37,18.97)],
		[Vector2(45.1,27.95),Vector2(49.78,32.33),Vector2(52.55,5.28),Vector2(45.38,12.34)],
		[Vector2(32.75,23.31),Vector2(29.04,33.87),Vector2(25.65,30.53),Vector2(31.44,15.1)],
	],
}
const CHAT := {
	"plaza":["Nia can get a signal through six feet of tile. I can’t even get one on the roof.",
		"They closed 4B after the flood. Last night I saw a lamp on down there.",
		"I saw that black cat pay for noodles. The cook says it has a tab."],
	"market":["Bao folds the dough into little moons. The ones with two ears are spicy.",
		"I swapped my umbrella for a radio. I’ve made wiser trades.",
		"Most people go looking for treasure in the yard. I just need a left speaker."],
	"underpass":["The pipes sing in three notes just before the pumps kick in.",
		"Bram fixes anything with a motor. He’s had my fan since April.",
		"Spot the lanterns? That’s the old repair shift. They still meet after dark."],
	"corp_row":["Fin’s fish keep swimming against the current. Even the ones on the screens.",
		"The skybridge is the best place to see the rain coming.",
		"They paint the lobby every Tuesday. Always the exact same blue."],
	"darknet":["Tempo traded me a record for my broken headphones. Both sides are rain.",
		"One of the machines here still takes coins from before the flood.",
		"If you hear the same four seconds twice, it’s time to go outside."],
}


const AFTER_POST := {
	"plaza":["My son got to ride up front. I asked what he saw. He said, ‘Everybody’s shoes.’",
		"If you hear someone singing flat on the last tram, that’s my husband. Bless him."],
	"market":["They sat me on a sack of rice for the matinee. Best seat in the kitchen.",
		"My daughter’s been making rabbits in every light we pass. Even the one in the fridge."],
	"underpass":["The nurse gets on at the bottom with an empty lunch tin. People fill it up on the way.",
		"I went to the kennels to get my glove back. I’ve got two dogs now."],
	"corp_row":["Mum’s keeping her violet crane intact. Says the ruling can wait till after tea.",
		"You’ve seen the prices? That little pause while they look up your name costs extra."],
	"darknet":["Null got a standing ovation. She was in the projection booth, asleep in my coat.",
		"First time I ever saw Leon sit through the credits. Last one out, too."],
}


static func assign(street: Node3D, zone: String) -> void:
	if not CIRCUITS.has(zone): return
	var map := Footpath.new()
	map.reset(street)
	# Have the crowds leave room for conversations and entry from the line.
	map.reserve(street.spawn_point("fast_travel"),1.52)
	# A case guard can arrive mid-shift, after this map is built.
	for guard: Dictionary in Contacts.GUARDS.values():
		if guard.zone==zone: _handoff(map,Vector3(guard.at.x,0,guard.at.y))
	for point: Area3D in street.get_tree().get_nodes_in_group("interactable"):
		if not street.is_ancestor_of(point) or point.get_parent().has_method("commute"): continue
		var place: Node = point.get_parent()
		if place.get_meta("waypoint","")=="night_bus":
			map.reserve(point.global_position,2.724)
			for lane in place.roads:
				map.reserve(place.to_global(lane[-1]),1.26)
			continue
		if place.has_meta("resident_id") or place.has_meta("tide_entry") or place.has_meta("mail_entry"):
			_handoff(map,point.global_position)
			continue
		var radius := 1.31 if place.has_meta("supplier") or place.is_in_group("night_relay") else .82
		map.reserve(point.global_position,radius)
		if place.has_meta("passage"):
			map.reserve(point.global_position+place.global_basis.z*1.527,1.51)
		if place.has_meta("supplier"):
			var front := point.global_position+Vector3(.833,0,.833)
			map.reserve(front,1.452)
			map.reserve(point.global_position+point.get_meta("approach"),1.236)
	var paths: Array = CIRCUITS[zone]
	var commuters: Array[Node3D] = []
	var i := 0
	for area: Node in street.get_tree().get_nodes_in_group("passer_by"):
		if not street.is_ancestor_of(area): continue
		var walker: Node3D = area.get_parent()
		if not walker.has_method("commute"): continue
		var loop: Array = paths[i%paths.size()]
		var offset := i/paths.size()
		var points := PackedVector3Array()
		for j in loop.size():
			var p: Vector2 = loop[(j+offset)%loop.size()]
			points.append(Vector3(p.x,0,p.y))
		walker.commute(map,points,hash(zone)+i,street.main.player)
		walker.peers = commuters
		commuters.append(walker)
		area.tap_surfaces(walker,[AABB(Vector3(-.285,.12,-.242),Vector3(.57,1.235,.484))])
		var citizen: String = area.prompt_text.trim_prefix("Talk to ").trim_prefix("Greet ")
		area.action = _chat.bind(street.main,zone,citizen,i)
		if walker.rider:
			_pack(walker)
		elif zone in ["plaza","market","corp_row"] and i%3==0 and not GameState.daybreak:
			_canopy(walker,i)
		i += 1


# A stationary commuter can't step aside under reduced motion. Leave room
# for the pair and their parcel in the fixed camera's foreground. This
# affects the crowd's grid only, never the player's routes or collision.
static func _handoff(map: RefCounted, at: Vector3) -> void:
	map.reserve(at,1.34)
	map.reserve(at+Footpath.FOREGROUND,1.82)


static func _chat(main: Node, zone: String, citizen: String, index: int) -> void:
	var words: Array = CHAT[zone]
	var line: String = words[(index+GameState.day)%words.size()]
	var reply := Mail.ending(GameState.shore,zone)
	if zone=="plaza" and GameState.platform_stage()>0 and index%3==0:
		line = "The stairwell smells like mint again. How did you do that?" if GameState.platform_stage()==3 else "You got that platform dry? I owe Nia a coffee."
	elif index==1 and reply>=0:
		line = AFTER_POST[zone][reply]
	main.hud.show_dialog([citizen+": "+line])


static func _pack(ch: Node3D) -> void:
	var bag := Kit.new(ch.get_node("Body"))
	bag.box(Vector3(.0,.052,-.253),Vector3(.51,.481,.269),"cb4926")
	bag.box(Vector3(.0,.178,-.256),Vector3(.536,.073,.27),"ffbc47")
	bag.box(Vector3(.0,.0,-.396),Vector3(.311,.132,.029),"ffeca4",Vector3.ZERO,true)
	bag.finish()


static func _canopy(ch: Node3D, index: int) -> void:
	var shade := Node3D.new()
	ch.add_child(shade)
	ch.canopy = shade
	var cloth := Kit.new(shade)
	var crown := Vector3(-.119,1.816,.017)
	var color: String = ["ea592c","188e89","bc3b6a","5181cc"][index%4]
	cloth.line(Vector3(-.311,.52,.094),crown,.028,"624230")
	cloth.pod(crown-Vector3.UP*.163,Vector3(1.421,.337,1.421),color)
	for i in 10:
		var theta := TAU*i/10.
		var edge := Vector3(cos(theta),0,sin(theta))
		var mid := crown+edge*.512-Vector3.UP*.041
		cloth.line(crown,mid,.017,"ffcd82")
		cloth.line(mid,crown+edge*.708-Vector3.UP*.179,.018,"ffcc82")
		cloth.pod(crown+edge*.685-Vector3.UP*.164,Vector3(.059,.046,.048),"ffc861")
	cloth.pod(crown,Vector3.ONE*.083,"ffdb61")
	cloth.finish()
