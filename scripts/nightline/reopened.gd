extends Node3D
## Second life of the six stations. Static work joins each platform’s
## batches. Moving parts run only while visible, with motion enabled.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Ink := "112437"
const Amber := "ffb448"
const White := "ffecc9"
const Mint := "45e6d9"
const Tile := "207981"
const Wood := "ac5732"
const Red := "a7272e"

var k: Kit
var _turns: Array[Node3D] = []
var _steam: Array[Node3D] = []
var _time := 0.0


func install(batch: Kit, station: int) -> void:
	k = batch
	match station:
		0: _canopy()
		1: _kitchen()
		2: _fans()
		3: _library()
		4: _arcade()
		5: _beacon()
	set_process(not (_turns.is_empty() and _steam.is_empty()))
	k = null


func _process(dt: float) -> void:
	if GameState.reduced_motion or not is_visible_in_tree(): return
	_time += dt
	for node in _turns:
		if node.name=="Prism": node.rotation.y+=dt
		else: node.rotation.z+=dt*1.52
	for i in _steam.size():
		var w := _steam[i]
		var t := fmod(_time*.52+i*.314,1.)
		w.position.y = 1.33+t*.95
		w.position.z = 1.3+sin(i+5.0*t)*.115
		w.scale = Vector3.ONE*(.035 + sin(PI*t)*.26)


func _sign(title: String, w: float, color: String, height := 2.71, z := 1.48) -> void:
	k.box(Vector3(0,height,z),Vector3(w,.624,.211),Ink)
	for side in [-1,1]:
		k.box(Vector3(0,height+side*.303,z+.123),Vector3(w,.046,.09),color,Vector3.ZERO,true)
	k.banner(title,Vector3(0,height,z+.115),.402,color)


func _canopy() -> void:
	for i in 20:
		var x := i*.56-5.32
		k.box(Vector3(x,2.77,1.63),Vector3(.548,.117,2.11),"318b89" if i%2 else "96cbc1",Vector3(.19,0,0))
		k.box(Vector3(x,2.512,2.633),Vector3(.561,.241,.124),Tile if i%2 else White)
	k.box(Vector3(0,2.332,2.589),Vector3(11.25,.04,.12),White,Vector3.ZERO,true)
	for j in [-1,1]:
		for px in [1.73,4.7]:
			var x: float = px*j
			k.box(Vector3(x,1.254,1.659),Vector3(.14,2.523,.14),Tile)
			k.box(Vector3(x,.41,1.66),Vector3(.264,.78,.26),Ink)
			k.line(Vector3(x,1.928,1.66),Vector3(x-.53*j,2.505,2.281),.089,Tile)
			k.line(Vector3(x,1.928,1.66),Vector3(x+.53*j,2.505,2.281),.089,Tile)
			for y in [.801,1.875,2.02]:
				k.box(Vector3(x,y,1.66),Vector3(.185,.078,.19),Amber,Vector3.ZERO,true)
		var bx: float = j*3.13
		for leg in [-1,1]:
			k.box(Vector3(bx+.792*leg,.239,1.37),Vector3(.17,.48,.512),Ink)
		for slat in 4:
			k.box(Vector3(bx,.47,1.186+slat*.134),Vector3(2.14,.079,.12),Wood)
			k.box(Vector3(bx,.556+slat*.117,1.131),Vector3(2.14,.093,.092),Wood)
		k.box(Vector3(bx,1.86,1.357),Vector3(.941,.52,.085),Ink)
		k.banner("23:45",Vector3(bx,1.864,1.411),.32,Amber)
		k.lamp(Vector3(bx,2.053,2.2),Mint,3.8,2.16)
	k.garland(Vector3(-5.4,2.388,2.57),Vector3(5.4,2.388,2.57),.48,21,Amber)
	_sign("PLAZA    /    LAST FERRY",4.45,White,2.66,2.752)


func _kitchen() -> void:
	k.box(Vector3(0,1.31,-.364),Vector3(11.65,2.69,1.05),Red)
	k.box(Vector3(0,.52,1.17),Vector3(11.63,.98,.753),Tile)
	k.box(Vector3(0,1.03,1.18),Vector3(11.712,.143,.94),White)
	k.box(Vector3(0,2.7,.352),Vector3(11.761,.303,2.41),Red)
	for i in 10:
		var x := (i-4.5)*1.12
		k.poster(1,Vector3(x,1.74,.19),Vector2(1.09,1.47),0,1.22)
		k.box(Vector3(x,.559,1.564),Vector3(.84,.655,.041),"1d5962")
		k.pod(Vector3(x,1.171,1.365),Vector3(.56,.263,.47),White)
		k.pod(Vector3(x,1.261,1.37),Vector3(.481,.09,.443),Amber,Vector3.ZERO,true)
		for sign in [-1,1]:
			k.line(Vector3(x+.092,1.247,1.37),Vector3(x+.34+.054*sign,1.596,1.292),.032,Ink)
		if i%2:
			for n in 3:
				var cloud := Node3D.new()
				add_child(cloud)
				cloud.position = Vector3(x-.14+.07*n,1.511+n*.121,1.33)
				cloud.scale = Vector3.ONE*.15
				var mist := Kit.new(cloud)
				mist.pod(Vector3.ZERO,Vector3(1,.667,1),White)
				mist.finish()
				_steam.append(cloud)
	for j in 17:
		var x := (j-8)*.662
		k.box(Vector3(x,2.459,1.343),Vector3(.632,.54,.055),"b1282d" if j%2 else "d83d2b")
		if j%2==0:
			k.box(Vector3(x,2.389,1.49),Vector3(.023,.87,.023),Ink)
			k.pod(Vector3(x,1.992,1.523),Vector3(.558,.601,.558),Amber,Vector3.ZERO,true)
			for y in [1.675,1.801,2.173,2.293]:
				k.box(Vector3(x,y,1.546),Vector3(.289,.044,.289),Red)
			k.banner("9",Vector3(x,2.0,1.825),.238,Red)
	_sign("JUN’S     /     MIDNIGHT KITCHEN",5.69,Amber)
	for s in [-1,1]: k.lamp(Vector3(s*2.88,1.784,2.525),"ff8b43",5.6,3.76)


func _fans() -> void:
	k.box(Vector3(0,1.35,-.181),Vector3(6.76,2.7,1.621),"254553")
	for j in 17:
		k.box(Vector3(0,.154+.14*j,.651),Vector3(6.64,.077,.124),Tile)
	for s in [-1,1]:
		var origin := Vector3(s*1.43,1.426,.96)
		k.pod(origin,Vector3(2.26,2.26,.519),Ink)
		for j in 30:
			var a := TAU*j/30.0
			var ring := origin+Vector3(cos(a),sin(a),.21)
			k.box(ring,Vector3(.069,.233,.159),Mint,Vector3(0,0,a),true)
			if j%3==0:
				k.line(origin+Vector3(0,0,.489),ring+Vector3(0,0,.268),.027,"77888a")
		var rotor := Node3D.new()
		add_child(rotor)
		rotor.position = origin+Vector3(0,0,.327)
		_turns.append(rotor)
		var blades := Kit.new(rotor)
		for j in 6:
			var a := TAU*j/6.
			blades.box(Vector3(cos(a),sin(a),0)*.56,Vector3(.67,.264,.098),"bbdfd6",Vector3(.19,0,a+.28))
			blades.box(Vector3(cos(a),sin(a),.055)*.84,Vector3(.1,.272,.144),Amber,Vector3(0,0,a+.28))
		blades.finish()
		k.pod(origin+Vector3(0,0,.488),Vector3(.48,.48,.366),Tile)
		k.pod(origin+Vector3(0,0,.671),Vector3(.16,.16,.045),Mint,Vector3.ZERO,true)
		k.box(Vector3(s*2.914,1.35,.86),Vector3(.47,2.68,.388),Amber)
		k.lamp(origin+Vector3(0,.59,1.56),Mint,4.2,3.54)
	_sign("03    /    AIR EXCHANGE",6.66,Mint)


func _library() -> void:
	k.box(Vector3(0,1.59,0),Vector3(6.73,3.18,1.57),"4e3035")
	for shelf in 5:
		var y := .117+shelf*.496
		k.box(Vector3(0,y,1.05),Vector3(6.62,.078,.469),Wood)
		k.box(Vector3(0,y-.06,1.205),Vector3(6.45,.024,.044),White,Vector3.ZERO,true)
		for j in 40:
			if j in [7,15,23,31]: continue
			var x := (j-19.5)*.156
			var h := k.rng.randf_range(.27,.397)
			var color: String = [Tile,White,Wood,"ba332e","8ca841","72b2c2","53303c"][k.rng.randi_range(0,6)]
			k.box(Vector3(x,y+.046+h*.5,1.01),Vector3(.139,h,.332),color)
			k.box(Vector3(x,y+.147,1.182),Vector3(.106,.022,.021),Amber)
	for j in 6:
		k.box(Vector3((j-2.5)*1.259,1.341,1.165),Vector3(.086,2.65,.33),Wood)
	k.box(Vector3(0,.405,1.366),Vector3(2.29,.781,.469),Tile)
	k.box(Vector3(0,.848,1.369),Vector3(2.41,.127,.517),Wood)
	for i in 3:
		k.box(Vector3(-.69,.955+i*.097,1.44),Vector3(.561,.088,.367),White if i==1 else Red,Vector3(0,i*.16,0))
	for x in [-2.4,.616,2.4]:
		k.box(Vector3(x,2.062,1.513),Vector3(.036,.797,.03),Amber)
		k.pod(Vector3(x,1.671,1.513),Vector3(.457,.458,.439),White,Vector3.ZERO,true)
		k.lamp(Vector3(x,1.719,2.147),Amber,3.5,2.8)
	_sign("PUBLIC ARCHIVE   /   OPEN",6.644,White)


func _arcade() -> void:
	k.box(Vector3(0,1.37,-.25),Vector3(6.732,2.789,1.453),"371d46")
	for i in 5:
		var x := (i-2)*1.229
		var hue: String = ["fe476a","74eeff","ffb445","c780ff","60ffad"][i]
		k.box(Vector3(x,1.328,.78),Vector3(1.19,2.37,1.079),Ink)
		k.box(Vector3(x,.523,1.26),Vector3(1.15,.88,.236),"362648")
		for s in [-1,1]:
			k.box(Vector3(x+s*.551,1.62,1.321),Vector3(.059,1.725,.193),hue,Vector3.ZERO,true)
		k.poster([3,5,1,6,8][i],Vector3(x,1.681,1.349),Vector2(.957,.848),0,1.22,true)
		k.box(Vector3(x,2.269,1.36),Vector3(1.054,.253,.225),hue,Vector3.ZERO,true)
		k.box(Vector3(x,1.078,1.396),Vector3(1.195,.239,.53),"634073",Vector3(.213,0,0))
		k.line(Vector3(x-.305,1.136,1.482),Vector3(x-.305,1.349,1.536),.046,Ink)
		k.pod(Vector3(x-.305,1.354,1.532),Vector3.ONE*.142,hue,Vector3.ZERO,true)
		for j in 3:
			k.pod(Vector3(x+.034+j*.161,1.205,1.462),Vector3(.125,.078,.127),hue,Vector3.ZERO,true)
		k.box(Vector3(x,.607,1.398),Vector3(.137,.139,.043),Red)
		k.box(Vector3(x,.602,1.432),Vector3(.02,.086,.021),Amber,Vector3.ZERO,true)
	k.lamp(Vector3(0,1.241,2.346),"fd51ba",4.81,3.78)
	_sign("EXTRA LIFE    /    ARCADE",6.71,"ff849c")


func _beacon() -> void:
	# The camera is offset towards this end of the pier.
	var x := 4.318
	k.box(Vector3(x,.313,.194),Vector3(1.497,.626,1.54),Ink)
	for j in 5:
		var w := 1.091-.101*j
		k.box(Vector3(x,.771+j*.425,.27),Vector3(w,.448,w),Red if j%2==0 else White)
	k.box(Vector3(x,2.784,.27),Vector3(1.381,.124,1.341),Ink)
	k.box(Vector3(x,3.332,.27),Vector3(.786,.967,.787),Amber,Vector3.ZERO,true)
	for i in [-1,1]:
		for j in [-1,1]:
			k.box(Vector3(x+i*.473,3.261,.27+j*.472),Vector3(.073,.986,.074),Ink)
	k.box(Vector3(x,3.797,.27),Vector3(1.283,.2,1.325),Ink)
	k.pod(Vector3(x,3.933,.27),Vector3(1.02,.746,1.079),Red)
	k.lamp(Vector3(x,3.218,1.177),Amber,6.2,4.2)
	var prism := Node3D.new()
	prism.name = "Prism"
	add_child(prism)
	prism.position = Vector3(x,3.288,.27)
	_turns.append(prism)
	var mirror := Kit.new(prism)
	for side in [-1,1]:
		mirror.box(Vector3(side*.447,0,0),Vector3(.067,.864,.388),Ink)
		mirror.pod(Vector3(0,0,side*.493),Vector3(.535,.579,.117),White,Vector3.ZERO,true)
	mirror.finish()
