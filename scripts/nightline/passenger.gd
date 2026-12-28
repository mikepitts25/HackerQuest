extends Node3D
## Six small, seated models. The same objects from the archive and the lost
## property cabinet turn up in their owners' hands. Empty seats get a ticket.
const M := preload("res://scripts/nightline/models.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Speech := preload("res://scripts/nightline/speech.gd")
const INK := "172238"
const BRASS := "ffb43c"
const PAPER := "fff0ca"
const SKIN := ["c2855c","ab5b37","7d4227","e9ae82","c58965","d49373"]
const HAIR := ["e4d7bf","252138","351e29","a59aa2","162035","45294a"]
const COAT := ["b32432","f1932b","eb5034","387881","254366","6496a5"]
const TRIM := ["f6ae45","fff6d5","edffdc","f1dba0","e4aa44","ffe08c"]
const ROLES := ["Mara","Jun","Inez","Sol","Ren","Lio"]
var head: Node3D
var torso: Node3D
var _right := 0.0
var _seat := 0
var _eyes: Array[MeshInstance3D] = []
var _held: Node3D
var _lip: MeshInstance3D
var _brows: Array[MeshInstance3D] = []


func sit(index: int, side: float) -> void:
	_seat = index
	_right = side
	name = ROLES[index]
	rotation.y = -side * 1.22
	var coat: String = COAT[index]
	var band: String = TRIM[index]
	var skin: String = SKIN[index]
	var lap := Kit.new(self)
	for x: float in [-1.,1.]:
		var px := x*.123
		# The horizontal thigh and hanging shin meet at the front of the bench.
		M.block(self,Vector3(px,.56,.11),Vector3(.228,.214,.43),INK,.07)
		M.block(self,Vector3(px,.335,.268),Vector3(.182,.4,.189),"293853",.042).rotation.x=.1
		M.block(self,Vector3(px,.147,.31),Vector3(.215,.169,.284),INK,.044)
		lap.box(Vector3(px,.084,.316),Vector3(.193,.028,.245),band)
	lap.finish()
	torso = Node3D.new()
	add_child(torso)
	torso.position.y = .79
	M.block(torso,Vector3.ZERO,Vector3(.516,.483,.39),coat,.082)
	M.block(torso,Vector3(0,.202,-.04),Vector3(.54,.108,.438),band,.038)
	M.block(torso,Vector3(0,.076,.181),Vector3(.095,.28,.042),INK,.008)
	for x: float in [-1.,1.]:
		M.block(torso,Vector3(.281*x,-.01,.094),Vector3(.177,.367,.225),coat,.063).rotation.x = -.52
		M.block(torso,Vector3(.272*x,-.079,.224),Vector3(.171,.158,.216),band,.03)
		M.block(torso,Vector3(.214*x,-.066,.333),Vector3(.145,.141,.15),skin,.053)
	_held = Node3D.new()
	torso.add_child(_held)
	_held.position = Vector3(0,-.038,.336)
	_object()
	head = Node3D.new()
	torso.add_child(head)
	head.position.y = .454
	_face(skin,HAIR[index])
	pose(0.,0.,false)


func _face(skin: String, hair: String) -> void:
	M.block(head,Vector3.ZERO,Vector3(.536,.47,.461),skin,.116)
	M.block(head,Vector3(0,.07,-.118),Vector3(.576,.41,.327),hair,.096)
	M.block(head,Vector3(0,.185,0),Vector3(.588,.186,.52),hair,.084)
	for x: float in [-1.,1.]:
		M.block(head,Vector3(.225*x,.098,.026),Vector3(.123,.267,.319),hair,.048)
		M.block(head,Vector3(.263*x,-.042,.118),Vector3(.068,.108,.11),skin,.032)
		var eye := M.block(head,Vector3(.117*x,-.033,.229),Vector3(.053,.081,.027),INK,.013)
		_eyes.append(eye)
		M.block(eye,Vector3(-.007,.014,.017),Vector3(.021,.022,.01),PAPER,.004,0,.7)
		_brows.append(M.block(head,Vector3(x*.12,.04,.235),Vector3(.085,.021,.022),hair,.007,x*(.12 if _seat!=4 else -.19)))
		M.block(head,Vector3(.161*x,-.092,.218),Vector3(.076,.024,.016),"ba644e",.006)
	_lip = M.block(head,Vector3(0,-.114,.231),Vector3(.071,.014,.013),"4e2935",.005)
	var trim := Kit.new(head)
	match _seat:
		0: # Conductor's broad peaked cap, silver bun and whistle cord.
			M.block(head,Vector3(0,.253,-.27),Vector3(.36,.34,.312),hair,.12)
			M.block(head,Vector3(0,.259,0),Vector3(.624,.189,.58),"872439",.068)
			M.block(head,Vector3(0,.351,.03),Vector3(.675,.087,.59),"ca3445",.035)
			M.block(head,Vector3(0,.166,.294),Vector3(.555,.053,.233),INK,.023)
			trim.box(Vector3(0,.223,.289),Vector3(.561,.045,.02),BRASS)
			trim.box(Vector3(0,.284,.311),Vector3(.104,.104,.019),BRASS,Vector3(0,0,.785),true)
			for x: float in [-1.,1.]:
				trim.pod(Vector3(.234*x,-.073,-.123),Vector3(.212,.321,.254),hair)
				trim.pod(Vector3(.276*x,-.127,.116),Vector3(.052,.073,.047),BRASS)
		1: # Cloth headband and rolled topknot.
			M.block(head,Vector3(0,.325,-.1),Vector3(.347,.254,.281),hair,.103)
			M.block(head,Vector3(0,.213,.03),Vector3(.607,.099,.515),"fff2d6",.035)
			trim.box(Vector3(.02,.215,.296),Vector3(.072,.072,.018),"ef3c37",Vector3(0,0,.785))
			trim.box(Vector3(0,-.092,.23),Vector3(.146,.026,.026),hair)
			M.block(head,Vector3(0,-.189,.028),Vector3(.389,.13,.397),hair,.054)
		2: # Paramedic's braids and emergency stripe.
			for x: float in [-1.,1.]:
				for j in 4:
					trim.pod(Vector3(x*.267,-.09*j,-.076+.037*j),Vector3(.148,.168,.192),hair)
				trim.box(Vector3(x*.263,-.32,.031),Vector3(.115,.048,.12),BRASS)
			M.block(head,Vector3(0,.216,.037),Vector3(.586,.182,.508),"e4502e",.046)
			trim.box(Vector3(0,.22,.306),Vector3(.041,.122,.012),PAPER)
			trim.box(Vector3(0,.22,.306),Vector3(.117,.044,.012),PAPER)
		3: # Spectacles and a sweep of grey hair.
			M.block(head,Vector3(-.069,.165,.197),Vector3(.404,.134,.18),hair,.061,.17)
			trim.box(Vector3(0,-.017,.269),Vector3(.095,.019,.015),BRASS)
			for x: float in [-1.,1.]:
				for k in 10:
					var v := Vector3(.123*x,-.024,.265)
					var a := TAU*k/10.
					var b := TAU*(k+1)/10.
					trim.line(v+Vector3(cos(a),sin(a),0)*.087,v+Vector3(cos(b),sin(b),0)*.087,.015,BRASS)
		4: # Night guard's earpiece.
			M.block(head,Vector3(0,.244,0),Vector3(.612,.2,.57),"183951",.069)
			M.block(head,Vector3(0,.168,.311),Vector3(.53,.049,.218),INK,.023)
			trim.box(Vector3(0,.255,.287),Vector3(.113,.084,.015),BRASS)
			M.block(head,Vector3(.301,-.004,.043),Vector3(.1,.214,.173),INK,.04)
			trim.box(Vector3(.356,.012,.05),Vector3(.012,.068,.071),"51ffea",Vector3.ZERO,true)
			trim.line(Vector3(.32,-.064,.06),Vector3(.204,-.125,.272),.023,INK)
		5: # The folded paper boat in Lio's hair matches her keepsake.
			M.block(head,Vector3(0,-.085,-.124),Vector3(.57,.532,.283),hair,.097)
			M.block(head,Vector3(-.083,.165,.209),Vector3(.384,.157,.153),hair,.041,.3)
			M.block(head,Vector3(.124,.143,.22),Vector3(.283,.148,.122),hair,.045,-.2)
			for x: float in [-1.,1.]:
				M.block(head,Vector3(x*.255,-.077,.141),Vector3(.126,.401,.156),hair,.055,x*.04)
				trim.box(Vector3(-.229+x*.043,.139,.28),Vector3(.117,.062,.025),BRASS,Vector3(0,0,x*.58),true)
	trim.finish()


func _object() -> void:
	var p := Kit.new(_held)
	match _seat:
		0:
			p.box(Vector3.ZERO,Vector3(.3,.102,.107),BRASS,Vector3(0,0,.18))
			p.box(Vector3(.066,.047,.01),Vector3(.19,.035,.092),"82533a",Vector3(0,0,-.3))
		1:
			M.block(_held,Vector3.ZERO,Vector3(.352,.139,.236),"d75127",.031)
			p.box(Vector3(0,.05,0),Vector3(.355,.044,.238),PAPER)
			p.box(Vector3(0,.081,0),Vector3(.319,.02,.216),BRASS)
		2:
			M.block(_held,Vector3.ZERO,Vector3(.36,.224,.165),"c0292a",.04)
			p.box(Vector3(0,0,.087),Vector3(.048,.146,.011),PAPER)
			p.box(Vector3(0,0,.087),Vector3(.152,.051,.011),PAPER)
		3:
			M.block(_held,Vector3.ZERO,Vector3(.304,.204,.088),"11324e",.015)
			p.box(Vector3(0,0,.046),Vector3(.253,.153,.012),"43efe4",Vector3.ZERO,true)
		4:
			p.box(Vector3(0,0,0),Vector3(.17,.198,.119),INK)
			p.box(Vector3(.057,.124,0),Vector3(.025,.109,.032),INK)
			p.box(Vector3(0,.031,.07),Vector3(.104,.033,.025),"51ffea",Vector3.ZERO,true)
		5:
			p.box(Vector3(0,-.023,0),Vector3(.222,.074,.142),BRASS)
			for x: float in [-1.,1.]:
				p.box(Vector3(x*.11,.013,0),Vector3(.165,.079,.161),"ffc53a",Vector3(0,0,x*.64))
			p.box(Vector3(0,.05,0),Vector3(.119,.119,.149),PAPER,Vector3(0,0,.785),true)
	p.finish()


func pose(time: float, attention: float, motion: bool) -> void:
	var cycle := time*1.76+_seat*1.81
	head.rotation.y = _right*(.26+.26*attention+.061*sin(cycle))
	head.rotation.z = .033*sin(.7*cycle)
	head.rotation.x = -.085+.13*attention+.024*cos(cycle)
	torso.position.y = .79+sin(cycle)*.008
	_held.position.y = -.038+.048*attention
	var tape: String = Line.TAPES[_seat]
	_articulate(Audio.radio_time(tape) if motion else -1.)
	if motion:
		var blink := fposmod(time+_seat*1.81,3.8)
		for eye in _eyes:
			eye.scale.y = .12 if blink>.13 and blink<.227 else 1.0


func _articulate(seconds: float) -> void:
	var sound := Speech.level(Line.TAPES[_seat],seconds)
	_lip.scale = Vector3(1.-.19*sound,1.+2.65*sound,1.)
	_lip.position.y = -.114-.009*sound
	# Eyebrows lift on stressed syllables. Keep the brows clear of the cap.
	for brow in _brows:
		brow.position.y = .04+.014*sound*sound
