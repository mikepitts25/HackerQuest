extends "res://scripts/nightline/shore/show.gd"
## Six window lights are a permanent receipt for the people ashore.
## The motorised pigeon is a small, working video phone for Ida.
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const SCARLET := "da2936"
const CREAM := "fff0cf"
var _bird: Node3D
var _head: Node3D
var _wings: Array[Node3D] = []
var _tram: Node3D


func build(k: Kit) -> void:
	Kit.contact(stage,1.732,1.379)
	Model.block(stage,Vector3(0,.71,0),Vector3(1.098,1.314,.729),SCARLET,.103)
	Model.block(stage,Vector3(0,1.331,0),Vector3(1.18,.297,.833),RED,.131)
	k.box(Vector3(0,.103,0),Vector3(1.198,.196,.802),INK)
	k.box(Vector3(0,.966,.377),Vector3(.951,.141,.064),INK)
	k.box(Vector3(0,1.069,.389),Vector3(.976,.049,.161),GOLD)
	k.box(Vector3(0,.568,.377),Vector3(.849,.503,.048),INK)
	k.banner("NIGHT POST",Vector3(0,1.326,.433),.128,MILK)
	for i in 6:
		var light_on := Mail.ending(GameState.shore,Book.STOPS[i])!=-1
		var point := Vector3((i%3-1)*.243,.684-(i/3)*.214,.417)
		k.box(point,Vector3(.194,.144,.045),Book.INK[i] if light_on else STEEL,Vector3.ZERO,light_on)
		k.line(point+Vector3(-.085,.054,.03),point+Vector3(0,-.013,.03),.023,INK)
		k.line(point+Vector3(.085,.054,.03),point+Vector3(0,-.013,.03),.023,INK)
	for s in [-1,1]:
		k.pod(Vector3(s*.581,.846,.059),Vector3(.25,.342,.314),BRASS)
		k.line(Vector3(s*.586,.831,0),Vector3(s*.887,1.071,0),.052,GOLD)
	if side==1:
		k.line(Vector3(.763,.984,0),Vector3(.763,2.079,0),.049,BRASS)
		k.box(Vector3(.919,1.939,0),Vector3(.398,.28,.041),SCARLET,Vector3.ZERO,true)
	if side==0:
		_tram = joint(stage,"FerryMail")
		var car := Kit.new(_tram)
		car.box(Vector3.ZERO,Vector3(.344,.171,.171),GOLD,Vector3.ZERO,true)
		for s in [-1,1]:
			for i in 3: car.box(Vector3(-.099+i*.099,.018,.087*s),Vector3(.063,.053,.025),INK)
		car.finish()
	_bird = joint(stage,"Stamp",Vector3.UP*1.824)
	var bird := Kit.new(_bird)
	bird.pod(Vector3.ZERO,Vector3(.626,.641,.579),SCARLET)
	bird.pod(Vector3(0,-.155,.054),Vector3(.536,.432,.529),CREAM)
	bird.box(Vector3(0,-.058,.285),Vector3(.367,.237,.154),BRASS,Vector3(0,0,.168))
	bird.box(Vector3(.031,-.018,.374),Vector3(.254,.071,.033),GOLD)
	for s in [-1,1]:
		bird.pod(Vector3(.115*s,-.342,.096),Vector3(.142,.088,.238),GOLD)
		var flap := joint(_bird,"Wing",Vector3(.24*s,.074,0))
		var wing := Kit.new(flap)
		for j in 5:
			var p := Vector3((.114+.052*j)*s,-.083,-.146+.067*j)
			wing.pod(p,Vector3(.394-.026*j,.138,.085),CREAM if j%2 else "decfae",Vector3(0,0,-.614*s))
		wing.pod(Vector3(s*.074,.014,0),Vector3(.306,.206,.342),CREAM)
		wing.finish()
		_wings.append(flap)
	bird.finish()
	_head = joint(_bird,"Periscope",Vector3(0,.36,.069))
	var face := Kit.new(_head)
	face.pod(Vector3.ZERO,Vector3(.573,.548,.515),CREAM)
	for s in [-1,1]:
		face.pod(Vector3(s*.139,.011,.197),Vector3(.184,.198,.142),INK)
		face.pod(Vector3(s*.139,.018,.249),Vector3(.107,.112,.069),MINT,Vector3.ZERO,true)
	face.pod(Vector3(0,.261,0),Vector3(.687,.203,.603),MILK,Vector3(0,0,.11))
	face.pod(Vector3(0,.196,.133),Vector3(.589,.057,.472),INK)
	face.pod(Vector3(0,.242,.029),Vector3(.591,.079,.595),RED)
	face.pod(Vector3(0,.258,.34),Vector3.ONE*.083,GOLD)
	triangle(Vector3(-.083,-.033,.237),Vector3(.083,-.033,.237),Vector3(0,-.095,.416),GOLD)
	triangle(Vector3(-.083,-.033,.237),Vector3(.0,-.123,.246),Vector3(0,-.095,.416),BRASS)
	triangle(Vector3(.083,-.033,.237),Vector3(.0,-.123,.246),Vector3(0,-.095,.416),BRASS)
	finish(_head)
	face.finish()
	lit(Vector3(0,2.148,.901),MILK,2.517,1.13)


func pose(beat: float) -> void:
	var a := beat*PI/4.
	var flutter := maxf(.0,sin(a*.5))
	_bird.position.y = 1.859+.33*flutter+.12*_flare
	_head.rotation = Vector3(.121*sin(a*2.),.492*sin(a),.128*cos(a))
	for i in 2: _wings[i].rotation.z = (-1. if i==0 else 1.)*(-.37+flutter*(1.021+.58*cos(4.*a)))
	if _tram:
		_tram.position = Vector3(.832*sin(a),.899,.699*cos(a))
		_tram.rotation.y = a
