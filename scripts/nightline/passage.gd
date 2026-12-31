extends Node3D
## Street entrances are short sections of the adjoining architecture.
## Local +Z points into the playable street. The way through is always -Z.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const INK := "0d1b28"
const BLUE := "234154"
const STEEL := "496279"
const COPPER := "b75932"
const GOLD := "ffb342"
const WHITE := "ffe9b6"
const CYAN := "5affde"
const PINK := "ff448a"
const WALL := "344551"
const TREAD := .304
const RISE := .18
const LEAF := .553

var _kit: Kit
var _leaves: Array[Node3D] = []
var _tone := GOLD
var kind := ""


static func style(origin: String, target: String) -> String:
	if target == "home": return "down"
	if origin == "home": return "up"
	if "kite_pier" in [origin,target]: return "lobby"
	if "low_tide" in [origin,target]: return "club"
	if "corp_datacenter" in [origin,target]: return "lobby"
	if "drowned_quarter" in [origin,target]: return "sluice"
	if "darknet" in [origin,target]: return "club"
	if "underpass" in [origin,target]: return "tunnel"
	if "corp_row" in [origin,target]: return "bridge"
	return "lanes"


static func action(which: String, label: String) -> String:
	if which=="lobby" and label in ["Kite Pier","Low Tide"]: return "Lift to "+label
	if label=="Low Tide": return "Enter Low Tide"
	match which:
		"down": return "Down to Platform 4B"
		"up": return "Climb to the Plaza"
		"lobby": return "Enter the datacenter" if label=="Datacenter" else "Back to Corp Row"
		"tunnel","sluice": return "Tunnel to "+label
		"lanes": return "Walk to "+label
		"bridge": return "Cross to "+label
		_: return "Enter "+label if label.begins_with("Darknet") else "Exit to "+label


static func tap_boxes(which: String) -> Array[AABB]:
	if which == "down":
		# Glass lamps, the opening in the pavement and the angled sign.
		return [AABB(Vector3(-1.35,-.06,-3.45),Vector3(2.7,1.18,3.69)),
				AABB(Vector3(1.109,1.414,-2.841),Vector3(.254,.716,2.761))]
	if which == "up":
		return [AABB(Vector3(-1.34,0,-.55),Vector3(2.68,2.89,.84)),
				AABB(Vector3(-1.29,.21,-3.34),Vector3(2.58,2.12,2.79))]
	var depth := 1.064 if which=="lanes" else .571
	return [AABB(Vector3(-1.42,0,-.619),Vector3(2.84,2.95,depth+.619))]


func build(which: String, label: String, unlocked: bool) -> void:
	kind = which
	_kit = Kit.new(self,903)
	_tone = {"lobby":"82e8ff","club":PINK,"bridge":CYAN,"tunnel":"f78938","sluice":"4cd7ec"}.get(kind,GOLD)
	if kind=="lobby" and label in ["Kite Pier","Low Tide"]: _tone = GOLD
	if not unlocked: _tone = "ff7355"
	if kind in ["up","down"]:
		_stairs(kind=="down")
	else:
		_surrounds(label)
		match kind:
			"lanes": _alley()
			"tunnel","sluice": _culvert(kind=="sluice")
			"bridge": _bridge()
			"lobby","club": _lobby(kind=="club",label)
		if not unlocked: _barrier()
		_marquee(label.to_upper() if unlocked else "CLOSED   /   "+label.to_upper())
		_kit.lamp(Vector3(0,2.1,.47),_tone,3.98,2.25)
	_kit.finish()


func cue() -> String:
	match kind:
		"up","down","bridge","tunnel": return "treads"
		"lobby","club","sluice": return "shutter"
		_: return "turnstile"


func _doors(opening: bool, delay := 0.) -> void:
	if _leaves.is_empty(): return
	var motion := create_tween().set_parallel(true)
	motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for leaf in _leaves:
		var stop := signf(leaf.position.x)*LEAF
		if not opening: leaf.position.x = stop*2.85
		motion.tween_property(leaf,"position:x",stop*2.85 if opening else stop,.26).set_delay(delay)


func _inside(steps: int) -> Vector3:
	if kind in ["up","down"]:
		return to_global(Vector3(0,steps*RISE*(1. if kind=="up" else -1.),-steps*TREAD))
	return to_global(Vector3(0,.176 if kind=="bridge" else 0.,-.964))


func enter(player: CharacterBody3D, veil: ColorRect) -> void:
	# Walk past seven tread edges before cutting to the matching flight.
	# The camera rides the incline smoothly instead of bobbing on every step.
	player.approach_door(-global_basis.z)
	_doors(true)
	var stairs := kind in ["up","down"]
	var lip := to_global(Vector3.BACK*(.039 if stairs else .35))
	var duration := .615 if stairs else .35
	var t := create_tween()
	t.tween_property(player,"global_position",lip,clampf(player.global_position.distance_to(lip)/5.,.13,.37))
	t.tween_property(player,"global_position",_inside(7),duration)
	t.parallel().tween_property(veil,"modulate:a",1.,.165).set_delay(duration-.165)
	await t.finished


func emerge(player: CharacterBody3D, veil: ColorRect, landing: Vector3) -> void:
	var goal := player.global_position
	var continue_walk := not goal.is_equal_approx(landing)
	if continue_walk:
		# Turn as soon as the operator clears the handrail. Walking all
		# the way to the usual landing would mean doubling back.
		landing = global_position + global_basis.z*maxf(1.,(goal-global_position).dot(global_basis.z))
	player.approach_door(global_basis.z)
	player.global_position = _inside(3)
	_doors(false,.32)
	var t := create_tween()
	t.tween_property(player,"global_position",global_position,.205)
	t.parallel().tween_property(veil,"modulate:a",0.,.158)
	t.tween_property(player,"global_position",landing,minf(.364,landing.distance_to(global_position)/5.))
	if continue_walk:
		# On the first visit follow the promenade around to the relay.
		t.tween_callback(player.approach_door.bind((goal-landing).normalized()))
		t.tween_property(player,"global_position",goal,goal.distance_to(landing)/5.)
	await t.finished


func _stairs(descending: bool) -> void:
	# The Plaza has an actual hole in its pavement. From below you can see
	# the return flight beside the wall of recordings.
	var step := -RISE if descending else RISE
	var rim := .04 if descending else 0.
	var label := "PLATFORM   4B" if descending else "PLAZA"
	var paint := "175453" if descending else "244753"
	var height := 1.77 if descending else 2.49
	var y := .43 if descending else .97
	for j in 11:
		var at := Vector3(0,rim+step*(j+.5),-(j+.5)*TREAD)
		_kit.box(at,Vector3(2.373,RISE,TREAD),"334454" if j%2 else "3b5261")
		_kit.box(at+Vector3(0,.098,.123),Vector3(2.372,.017,.056),
				"e3b257" if j%3==0 else "8fa5a4",Vector3.ZERO,j%3==0 and j<9)
		if j in [1,4,7]:
			for side in [-1,1]:
				_kit.box(at+Vector3(side*1.133,.26,0),Vector3(.127,.071,.088),WHITE,Vector3.ZERO,true)
	for side in [-1,1]:
		var x: float = side*1.23
		_kit.box(Vector3(x,-.815 if descending else .02,-1.69),Vector3(.176,2.178 if descending else 1.89,3.41),paint)
		for j in 4:
			var p := Vector3(x,.38+(0. if descending else j*.48),-.097-j*1.054)
			_kit.box(p,Vector3(.088,.793,.094),INK)
		_kit.line(Vector3(x,.826,-.033),Vector3(x,.826 if descending else 2.31,-3.36),.086,GOLD)
		var a := Vector3(x*.869,.842,.011)
		var b := Vector3(x*.869,.842+step*10.,-3.261)
		_kit.line(a,b,.059,"e3a966")
		for t in [0.,.333,.666,1.]:
			var p := a.lerp(b,t)
			_kit.line(p,p-Vector3.UP*.747,.042,STEEL)
		# Two white glass globes identify the stairway from the street.
		var pole := Vector3(x,.02,.081)
		_kit.box(pole+Vector3.UP*y,Vector3(.157,2.*y,.16),paint)
		_kit.box(pole+Vector3.UP*.229,Vector3(.267,.45,.282),INK)
		_kit.pod(pole+Vector3.UP*(2.*y+.14),Vector3(.287,.316,.291),WHITE,Vector3.ZERO,true)
		if descending:
			_kit.box(Vector3(x,.193,-1.685),Vector3(.243,.068,3.48),GOLD)
			_kit.box(Vector3(x,.5,-2.61),Vector3(.115,1.013,.105),paint)
	# Mounted on the far rail so the entry stays visible from the street.
	var sign_at := Vector3(1.238 if descending else .0,height,-1.461 if descending else -.418)
	var rot := -PI*.5 if descending else 0.
	var yaw := Vector3(0,rot,0)
	var front := Vector3(sin(rot),0,cos(rot))
	_kit.box(sign_at,Vector3(2.69,.697,.175),INK,yaw)
	_kit.box(sign_at+front*.09,Vector3(2.57,.601,.024),paint,yaw)
	_kit.banner(label,sign_at+front*.121,.312,WHITE,rot)
	_kit.box(sign_at+Vector3.UP*.327,Vector3(2.69,.033,.195),GOLD,yaw,true)
	for side in [-1,1]:
		var foot: Vector3 = sign_at+Vector3(cos(rot),0,-sin(rot))*side*1.175
		_kit.line(foot,foot-Vector3.UP*(height-.082),.094,paint)
	_kit.lamp(Vector3(0,1.7,-.688),GOLD,3.89,2.395)
	if descending:
		_kit.box(Vector3(0,-.959,-3.349),Vector3(2.492,2.35,.124),INK)
		_kit.box(Vector3(0,.087,-3.312),Vector3(2.613,.31,.255),paint)
		_kit.line(Vector3(-1.22,.81,-3.312),Vector3(1.22,.81,-3.312),.083,GOLD)
		_kit.banner("4B",Vector3(0,.49,-3.264),.476,WHITE)
		_kit.lamp(Vector3(0,-.4,-2.654),"ff6a34",2.32,1.77)
	else:
		_kit.box(Vector3(.0,1.162,-3.383),Vector3(2.64,4.352,.167),INK)
		_kit.box(Vector3(.0,2.731,-3.282),Vector3(2.18,1.32,.058),"2c5570",Vector3.ZERO,true)
		_kit.box(Vector3(.0,3.288,-1.912),Vector3(2.622,.13,3.211),INK)
		# Carry the ribs of the vaulted roof over the stair cutaway.
		for i in 7:
			_kit.box(Vector3(0,3.371,-.546-i*.456),Vector3(2.558,.046,.414),
					"243848" if i%3 else BLUE)
		for side in [-1,1]:
			_kit.box(Vector3(side*1.082,3.439,-1.923),Vector3(.069,.075,3.236),"98613c")
		_kit.box(Vector3(.0,3.151,-2.649),Vector3(1.418,.077,.171),WHITE,Vector3.ZERO,true)


func _marquee(word: String) -> void:
	var p := Vector3(0,2.687,.861 if kind=="lanes" else .346)
	_kit.box(p,Vector3(3.229,.516,.189),INK)
	for side in [-1,1]:
		_kit.box(p+Vector3(0,.231*side,.088),Vector3(3.212,.032,.064),_tone,Vector3.ZERO,true)
	var letters := _kit.banner(word,p+Vector3.BACK*.116,.326,_tone)
	letters.pixel_size *= minf(1.,2.96/maxf(.1,letters.get_aabb().size.x))


func _surrounds(label: String) -> void:
	# All of these pieces sit on the far side of the district boundary.
	# Leave the ends of the bridge open so its span is visible in profile.
	match kind:
		"lanes":
			_wall(-3.744,-2.36,4.27,5.51,0)
			_wall(3.41,-2.42,3.763,4.228,1)
			_kit.garland(Vector3(-4.232,4.76,-1.936),Vector3(3.96,4.116,-1.936),.67,15,GOLD)
			for j in 3:
				var x := -5.15+j*1.229
				_kit.box(Vector3(x,2.411,-2.169),Vector3(1.176,.108,.54),COPPER)
				_kit.plant(Vector3(x,2.476,-2.189),.807+j*.138)
		"tunnel","sluice":
			var sea := kind=="sluice"
			_wall(-4.391,-2.326,4.467,4.422,2 if sea else 1)
			# The return mouth of the sluice backs onto a second dry path.
			if not sea or not label.begins_with("Darknet"):
				_wall(4.542,-2.396,4.673,3.982,1 if sea else 2)
			for j in 3:
				var y := 3.433+j*.177
				_kit.line(Vector3(-6.753,y,-1.682),Vector3(2.94 if sea else 6.98,y,-1.682),
						.129,STEEL if j==0 else COPPER)
				for x in [-5.821,-3.3,-1.739,1.739,2.874]:
					_kit.box(Vector3(x,y,-1.689),Vector3(.095,.165,.183),BLUE)
		"bridge":
			_wall(-4.47,-3.33,4.75,6.114,5)
			_wall(4.619,-3.369,5.185,5.251,0)
			for i in 12:
				var x := i*1.14-6.282
				_kit.box(Vector3(x,.359,-2.472),Vector3(.074,.801,.073),BLUE)
				_kit.pod(Vector3(x,.767,-2.472),Vector3.ONE*.138,_tone,Vector3.ZERO,true)
			_kit.line(Vector3(-7.,.669,-2.472),Vector3(7.,.669,-2.472),.067,STEEL)
		"club":
			if label!="Plaza":
				_wall(-4.813,-1.124,4.791,4.522,3)
				_wall(4.752,-1.134,4.639,5.517,5)
			for i in 3:
				var p := Vector3(0,3.511+.181*i,-1.026)
				_kit.line(p+Vector3.LEFT*3.23,p+Vector3.RIGHT*3.33,.092,PINK if i==0 else STEEL,i==0)
		"lobby":
			if label in ["Datacenter","Kite Pier","Low Tide"]: return
			_wall(-5.544,-1.028,4.369,4.727,4)
			_wall(5.545,-1.038,4.372,4.094,4)


func _wall(x: float, z: float, width: float, height: float, plate: int) -> void:
	var at := Vector3(x,height*.5,z)
	_kit.box(at+Vector3.FORWARD*.926,Vector3(width,height,1.851),INK)
	_kit.print_quad(Print.scene(plate,Print.Walls),at+Vector3.BACK*.019,Vector2(width-.059,height-.09),0.,.892)
	for side in [-1,1]:
		var edge := at+Vector3(side*width*.5,0,.077)
		_kit.box(edge,Vector3(.139,height+.135,.31),BLUE)
		_kit.box(edge+Vector3.BACK*.172,Vector3(.036,height*.927,.048),COPPER if plate!=5 else GOLD)
		_kit.box(at+Vector3(0,side*(height*.5-.045),-.795),Vector3(width+.263,.208,2.133),STEEL)
	for i in 5:
		_kit.box(Vector3(x+(.496*i-.989),height+.135,z-.758),Vector3(.235,.121,1.161),BLUE)


func _alley() -> void:
	# Red canvas, carved timber uprights and a glimpse of the night stalls.
	_kit.print_quad(Print.scene(1,Print.Lanes),Vector3(0,1.2,-1.183),Vector2(3.017,2.462),0,.76)
	for side in [-1,1]:
		var x: float = side*1.413
		_kit.box(Vector3(x,1.234,-.952),Vector3(.318,2.52,2.05),"67342b")
		_kit.box(Vector3(x,1.142,.031),Vector3(.234,2.538,.264),COPPER)
		for y in [.201,.611,2.167,2.311]:
			_kit.box(Vector3(x,y,.031),Vector3(.291,.072,.301),GOLD)
		for j in 3:
			var base := Vector3(x*.753,1.911,-.697*j+.367)
			_kit.line(base,base+Vector3.UP*.641,.026,INK)
			_kit.pod(base,Vector3(.332,.522,.33),"ff6839",Vector3.ZERO,true)
			for y in [-.246,.244]:
				_kit.box(base+Vector3.UP*y,Vector3(.184,.057,.183),INK)
	for i in 17:
		var p := Vector3((i-8)*.262,3.184,-.694)
		var hue := "b53c29" if i%4<3 else "ffe0a2"
		_kit.box(p,Vector3(.264,.094,2.713),hue,Vector3(.197,0,0))
		_kit.pod(p+Vector3(0,-.32,1.318),Vector3(.287,.283,.113),hue)
	for n in 2:
		_kit.box(Vector3(1.882,.263+n*.528,.018),Vector3(.714,.515,.66),COPPER)
		for i in 4:
			_kit.box(Vector3(1.882,.087+i*.12+n*.528,.356),Vector3(.697,.016,.028),INK)
	_kit.plant(Vector3(-1.933,0,.196),1.296)


func _culvert(water: bool) -> void:
	# Perspective ribs recede into an actual short vaulted tunnel.
	_kit.box(Vector3(0,1.495,-1.997),Vector3(4.844,3.174,.159),"060c1a")
	for layer in 4:
		var radius := 1.4-layer*.082
		var z := .02-.56*layer
		for i in 16:
			var a := PI*i/16.
			var b := PI*(i+1)/16.
			var p := Vector3(cos(a)*radius,1.395+sin(a)*radius,z)
			var q := Vector3(cos(b)*radius,1.395+sin(b)*radius,z)
			_kit.line(p,q,.32,STEEL if layer==0 and i%2 else BLUE)
			if layer%2==0:
				_kit.line(p+Vector3.BACK*.193,q+Vector3.BACK*.193,.043,_tone,true)
		for side in [-1,1]:
			var x: float = side*radius
			_kit.box(Vector3(x,.718,z),Vector3(.32,1.447,.323),WALL)
			_kit.box(Vector3(x,.647,z+.182),Vector3(.045,1.294,.047),_tone,Vector3.ZERO,layer%2==0)
	for side in [-1,1]:
		var x: float = side*2.226
		_kit.box(Vector3(x,1.497,-.915),Vector3(1.268,3.233,1.765),WALL)
		for y in [.52,.79,1.062]:
			_kit.line(Vector3(x*.73,y,.059),Vector3(x*1.413,y,.059),.158,COPPER if not water else "286479")
		for j in 2:
			_kit.box(Vector3(x+.71*j*side,1.687,-.31),Vector3(.099,3.451,.876),BLUE)
		_kit.box(Vector3(x,1.838,.023),Vector3(.718,.939,.213),INK)
		for j in 7:
			_kit.box(Vector3(x,1.502+j*.107,.145),Vector3(.647,.06,.076),STEEL)
		if water:
			_lifebelt(Vector3(x,1.891,.293))
		else:
			_kit.print_quad(Print.scene(2,Print.Lanes),Vector3(x,1.879,.199),Vector2(.843,.739),0.,.85)
	_kit.box(Vector3(0,3.194,-.864),Vector3(6.251,.313,2.336),BLUE)
	_kit.box(Vector3(0,3.068,.289),Vector3(6.27,.1,.152),_tone,Vector3.ZERO,true)
	for n in 7:
		var at := Vector3(0,.083,-.278*n)
		_kit.box(at,Vector3(2.647,.11,.266),"685039" if water else WALL)
		for side in [-1,1]:
			_kit.box(at+Vector3(1.012*side,.104,0),Vector3(.08,.053,.18),_tone,Vector3.ZERO,true)


func _lifebelt(p: Vector3) -> void:
	for i in 20:
		var a := TAU*i/20.
		var b := TAU*(i+1)/20.
		_kit.line(p+Vector3(cos(a),sin(a),0)*.313,p+Vector3(cos(b),sin(b),0)*.313,.113,WHITE if i%5==0 else "fa5126")


func _bridge() -> void:
	for n in 4:
		var z := -.566*n
		_kit.box(Vector3(0,.062+n*.094,z),Vector3(3.52,.118,.582),WALL)
		_kit.box(Vector3(0,.115+n*.094,z+.242),Vector3(3.441,.061,.061),_tone,Vector3.ZERO,true)
		_kit.box(Vector3(0,3.5,z),Vector3(3.741,.137,.121),STEEL)
		for side in [-1,1]:
			var x: float = 1.796*side
			_kit.box(Vector3(x,1.729,z),Vector3(.136,3.54,.136),BLUE)
			_kit.line(Vector3(x,0,z),Vector3(x*.647,3.432,z-.21),.106,STEEL)
			_kit.box(Vector3(x,1.168,z),Vector3(.087,.073,.596),_tone,Vector3.ZERO,true)
	_kit.print_quad(Print.scene(3),Vector3(0,1.674,-1.927),Vector2(3.71,3.333),0,.711)
	_kit.box(Vector3(0,3.601,-.885),Vector3(4.057,.162,2.256),INK)
	_kit.box(Vector3(0,3.497,.286),Vector3(4.072,.141,.227),_tone,Vector3.ZERO,true)


func _lobby(club: bool, label: String) -> void:
	var span := 2.66 if club else 3.415
	_kit.box(Vector3(0,1.44,-1.331),Vector3(span*2.,3.057,.181),INK)
	_kit.print_quad(Print.scene(3 if club else 4,Print.Walls),Vector3(0,1.188,-1.202),Vector2(2.39,2.37),0.,.57)
	_kit.box(Vector3(0,.026,-.426),Vector3(2.437,.067,1.629),STEEL)
	for side in [-1,1]:
		_kit.box(Vector3(1.223*side,1.273,-.694),Vector3(.155,2.534,1.327),BLUE)
		var x: float = side*(.596+span*.5)
		_kit.box(Vector3(x,1.247,-.041),Vector3(span-1.17,2.54,.2),BLUE)
		if club:
			var poster := Print.tile(Print.Venues,2,2) if label in ["Low Tide","Plaza"] else Print.scene(4,Print.Lanes)
			_kit.print_quad(poster,Vector3(x,1.274,.072),Vector2(span-1.17,2.5),0,.842)
			for i in 3:
				_kit.box(Vector3(x,2.98+.141*i,.032),Vector3(1.589,.058,.17),PINK,Vector3.ZERO,true)
		else:
			for n in 6:
				_kit.box(Vector3(x,.274+n*.321,.092),Vector3(span-1.17,.142,.06),STEEL)
			_kit.box(Vector3(x,1.467,.153),Vector3(1.746,.731,.093),INK)
			var deck: String = {"Low Tide":"B2","Kite Pier":"R  /  44"}.get(label,"AXIOM")
			_kit.banner(deck,Vector3(x,1.468,.226),.364,_tone)
		for post in [1.207,span]:
			_kit.box(Vector3(side*post,1.48,.127),Vector3(.176,2.96,.237),STEEL)
			_kit.box(Vector3(side*post,1.466,.249),Vector3(.049,2.857,.042),_tone,Vector3.ZERO,true)
		var leaf := Node3D.new()
		leaf.name = "SlidingLeft" if side<0 else "SlidingRight"
		add_child(leaf)
		_leaves.append(leaf)
		leaf.position = Vector3(side*LEAF,0,.128)
		var piece := Kit.new(leaf)
		piece.box(Vector3(0,1.183,0),Vector3(1.088,2.404,.111),"422642" if club else "265170")
		for i in 2:
			piece.box(Vector3(-.14+.213*i,1.61,.062),Vector3(.09,.713,.041),"77496d" if club else "4a8199",Vector3(0,0,-.445))
		piece.box(Vector3(0,1.103,.066),Vector3(1.072,.086,.038),_tone,Vector3.ZERO,true)
		piece.box(Vector3(-.523*side,1.19,.062),Vector3(.056,2.341,.091),INK)
		piece.finish()
	_kit.box(Vector3(0,3.041,-.044),Vector3(span*2.119,.235,1.154),BLUE)
	_kit.box(Vector3(0,2.96,.551),Vector3(span*2.123,.067,.041),_tone,Vector3.ZERO,true)
	_kit.box(Vector3(1.343,1.301,.28),Vector3(.296,.48,.12),INK)
	_kit.box(Vector3(1.343,1.384,.362),Vector3(.216,.187,.047),_tone,Vector3.ZERO,true)


func _barrier() -> void:
	for i in 13:
		var p := Vector3(0,.158+.183*i,.351)
		_kit.box(p,Vector3(2.89,.18,.083),STEEL if i%2 else BLUE)
	_kit.box(Vector3(0,1.384,.417),Vector3(2.886,.273,.075),INK)
	for i in 10:
		_kit.box(Vector3(-1.287+i*.286,1.384,.466),Vector3(.127,.286,.043),_tone,Vector3(0,0,.432),true)
