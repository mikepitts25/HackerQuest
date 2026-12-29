extends Node3D
## A narrow freight line outside Bram's workshop. Nothing on the line can
## block the player. The cart and its cargo share one moving batch.
const Kit := preload("res://scripts/nightline/scenery.gd")
const RUST := "914535"
const BEAM := "253041"
const RAIL := "758191"
const AMBER := "f59327"
const TEAL := "58efec"
const BODY := "cf4724"
const SPEED := 4.12
const RUNOUT := 22.
var _cart := Node3D.new()
var _player: Node3D
var _span := 0.
var _heard := false


func install(block: Node3D) -> void:
	name = "FreightSiding"
	block.add_child(self)
	position = Vector3(block.area_size.x+2.35,0,0)
	_span = block.area_size.y
	_player = block.main.get("player")
	_track()
	_trolley()


func _track() -> void:
	var center := Vector3(0,0,_span*.5)
	var k := Kit.new(self)
	var length := _span+RUNOUT*2.
	k.box(center+Vector3(0,-.021,0),Vector3(4.64,.034,length),"101b28")
	for j in ceili(length/.69):
		var p := Vector3(0,.039,j*.69-RUNOUT)
		k.box(p,Vector3(1.748,.093,.198),"604039" if j%3 else "614c43")
		if j%2==0:
			for side in [-1,1]:
				k.box(p+Vector3(side*.711,.058,0),Vector3(.126,.071,.11),RAIL)
	for side in [-1,1]:
		var bed := center+Vector3(.584*side,.133,0)
		k.box(bed,Vector3(.125,.138,length),RUST)
		k.box(bed+Vector3.UP*.075,Vector3(.099,.022,length),"afb5bc")
		k.box(center+Vector3(1.69*side,.046,0),Vector3(.42,.151,length),BEAM)
		k.box(center+Vector3(1.79*side,.168,0),Vector3(.15,.16,length),"ab5736")
		k.box(center+Vector3(1.56*side,.153,0),Vector3(.112,.111,length),RAIL)
		for j in ceili(_span/1.94)+10:
			var p := Vector3(1.67*side,.205,j*1.94-8.73)
			k.box(p,Vector3(.572,.099,.155),BEAM)
			if j%2==0:
				k.box(p+Vector3.UP*.077,Vector3(.422,.052,.086),AMBER if j%6 else TEAL,Vector3.ZERO,true)
	# Riveted top of the cutaway wall. Reflected light marks the track edge.
	k.box(center+Vector3(-2.475,.718,0),Vector3(.303,.051,_span),"35475c")
	for j in floori(_span/1.45):
		var p := Vector3(-2.475,.763,j*1.45+.73)
		k.box(p,Vector3(.291,.064,1.35),"435267")
		k.box(p+Vector3(.123,.025,0),Vector3(.038,.037,.73),AMBER if j%3 else TEAL,Vector3.ZERO,true)
		k.box(p+Vector3(.126,-.445,0),Vector3(.106,.678,.186),BEAM)
	# Signal boxes along the outside edge, well below the view of the street.
	for at in [3.,13.4,22.,30.4]:
		var p := Vector3(2.31,.0,at)
		k.box(p+Vector3.UP*.686,Vector3(.163,1.371,.17),RAIL)
		k.box(p+Vector3.UP*.23,Vector3(.406,.46,.452),RUST)
		k.box(p+Vector3.UP*1.316,Vector3(.465,.396,.291),BEAM)
		for side in [-1,1]:
			k.box(p+Vector3(.103*side,1.327,.149),Vector3(.171,.238,.053),
					"ff4a38" if side<0 else TEAL,Vector3.ZERO,true)
	k.finish()


func _trolley() -> void:
	_cart.name = "ScrapTrolley"
	add_child(_cart)
	_cart.position = Vector3(0,.219,8.56)
	var k := Kit.new(_cart)
	# Cab, angled windscreen, amber running lamps and an open flatbed.
	k.box(Vector3(0,.346,0),Vector3(1.497,.306,3.376),BEAM)
	k.box(Vector3(0,.453,0),Vector3(1.581,.187,3.465),AMBER)
	k.box(Vector3(0,.722,.851),Vector3(1.476,.456,1.541),BODY)
	k.box(Vector3(0,1.108,.77),Vector3(1.416,.563,1.191),"153042")
	k.box(Vector3(0,1.126,1.395),Vector3(1.36,.548,.238),"24637a",Vector3(-.25,0,0))
	k.box(Vector3(0,1.411,.762),Vector3(1.573,.133,1.408),"eddab4")
	k.box(Vector3(0,1.575,.606),Vector3(.653,.222,.452),BEAM)
	k.box(Vector3(0,1.698,.606),Vector3(.525,.072,.337),AMBER,Vector3.ZERO,true)
	k.box(Vector3(0,.833,1.655),Vector3(1.361,.07,.07),TEAL,Vector3.ZERO,true)
	k.box(Vector3(0,1.114,1.519),Vector3(.064,.531,.063),BODY,Vector3(-.25,0,0))
	for side in [-1,1]:
		for z in [-1.214,1.214]:
			k.pod(Vector3(side*.582,.212,z),Vector3(.182,.424,.424),"161d2a")
			k.pod(Vector3(side*.675,.212,z),Vector3(.042,.271,.269),RAIL)
		for z in [.196,.912,1.375]:
			k.box(Vector3(.706*side,1.133,z),Vector3(.064,.487,.074),BODY)
		k.box(Vector3(.653*side,.735,1.655),Vector3(.158,.146,.069),"fff8bc",Vector3.ZERO,true)
		k.box(Vector3(.669*side,.37,-1.709),Vector3(.152,.078,.099),"ff3939",Vector3.ZERO,true)
		k.box(Vector3(.728*side,.723,-.81),Vector3(.103,.367,1.787),BODY)
		for j in 6:
			k.box(Vector3(.786*side,.726,-.123-j*.271),Vector3(.052,.336,.103),AMBER,Vector3(.45,0,0))
	# Rescued transformers and scrap strapped across the back.
	for j in 3:
		var p := Vector3(-.37,.763,-1.366+.541*j)
		k.box(p,Vector3(.634,.494,.501),"425c68",Vector3(0,.12*j,0))
		for i in 4:
			k.box(p+Vector3(-.23+i*.153,.261,0),Vector3(.078,.049,.35),RAIL)
	for j in 4:
		var p := Vector3(.133+.148*j,.854,-.791)
		k.box(p,Vector3(.123,.124,1.531),RUST)
		for z in [-.383,.383]:
			k.box(p+Vector3(0,.045,z),Vector3(.149,.111,.066),TEAL)
	k.lamp(Vector3(0,.643,1.862),"ffb566",2.63,2.38)
	k.finish()


func _process(delta: float) -> void:
	if GameState.reduced_motion: return
	_cart.position.z += SPEED*delta
	if _cart.position.z > _span+RUNOUT:
		_cart.position.z -= _span+2.*RUNOUT
		_heard = false
	if _heard or not is_instance_valid(_player): return
	var listener := to_local(_player.global_position)
	var ahead := listener.z-_cart.position.z
	if absf(listener.x)<8.6 and ahead>1. and ahead<2.1*SPEED:
		_heard = true
		Audio.passing_vehicle(true)
