extends "res://scripts/nightline/shore/show.gd"
## Things people carried through the city tonight. A single miniature
## lives in the window. A second copy appears in the conversation.
const NAVY := "142345"
const SKY := "75dfff"
const PINK := "ff5898"
const LILAC := "bb93ff"
const CREAM := "fff3c9"
const GRASS := "86ef7b"
const JADE := "128989"
const VERMILION := "ff682f"
const FRONT := Vector3.BACK
const UP := Vector3.UP
const LEFT := Vector3.LEFT
const RIGHT := Vector3.RIGHT

var item := ""
var shell: Node3D
var part: Node3D
var hand: Node3D
var _hinge := Vector3.ZERO
var _other := Vector3.ZERO
var trim := GOLD


func build(_base: Kit) -> void:
	shell = joint(stage,"Body")
	part = joint(shell,"Pivot")
	hand = joint(shell,"Detail")
	var k := Kit.new(shell)
	var a := Kit.new(part)
	var b := Kit.new(hand)
	if side!=-1: trim = MINT if side==0 else PINK
	assemble(k,a,b)
	for group: Kit in [k,a,b]:
		group.finish()
		Model.combine(group.host)
	_hinge = part.position
	_other = hand.position


func assemble(_k: Kit, _a: Kit, _b: Kit) -> void:
	pass


static func eyes(k: Kit, p: Vector3, r: float, w: float, tint := NAVY) -> void:
	for s in [-1,1]:
		var at: Vector3 = p+RIGHT*s*w
		k.pod(at,Vector3.ONE*r,tint)
		k.pod(at+Vector3(-.2,.23,.385)*r,Vector3.ONE*.293*r,CREAM,Vector3.ZERO,true)


static func wheel(k: Kit, at: Vector3, r: float, tint := NAVY) -> void:
	disc(k,at,r,tint)
	disc(k,at+FRONT*.049,r*.5,MILK)
	k.pod(at+Vector3(0,.27*r,.096),Vector3.ONE*r*.361,JADE,Vector3.ZERO,true)


static func wings(a: Kit, b: Kit, radius: float, tint: String, outer: String) -> void:
	for s in [-1,1]:
		var k := b if s==1 else a
		k.pod(Vector3(s*.54,.167,0)*radius,Vector3(1.194,.539,.199)*radius,outer,Vector3(0,0,s*.439))
		k.pod(Vector3(s*.461,-.11,.041)*radius,Vector3(.899,.446,.173)*radius,tint,Vector3(0,0,-s*.178))
		k.pod(Vector3(s*.727,.237,.106)*radius,Vector3(.279,.241,.077)*radius,CREAM,Vector3.ZERO,true)


static func bow(k: Kit, at: Vector3, tint: String) -> void:
	for s in [-1,1]:
		k.pod(at+Vector3(s*.138,.068,.017),Vector3(.271,.136,.099),tint,Vector3(0,0,s*.556))
		k.box(at+Vector3(s*.081,-.099,0),Vector3(.087,.217,.037),tint,Vector3(0,0,s*.524))
	k.pod(at+FRONT*.094,Vector3.ONE*.115,GOLD,Vector3.ZERO,true)


static func button(k: Kit, at: Vector3, r: float, tint: String) -> void:
	disc(k,at,r,tint)
	rim(k,at+FRONT*.035,r*.822,r*.097,CREAM,false,20)
	for s in [-1,1]:
		for t in [-1,1]:
			k.pod(at+Vector3(.207*r*s,.207*r*t,.047),Vector3(.222*r,.222*r,.034),INK)


func pose(beat: float) -> void:
	var angle := beat*PI*.5
	var wave := sin(angle)
	var slow := sin(angle*.5)
	var step := cos(angle*2.)
	shell.rotation = Vector3(-.082+.052*wave,.264*slow,.052*step)
	shell.position = UP*.061*wave
	part.position = _hinge
	hand.position = _other
	match item:
		"suitcase":
			part.rotation.z = angle*2.
			hand.rotation.z = angle*2.
			shell.position.x = slow*.237
			shell.position.y += .068*absf(step)
		"umbrella","jar","helmet","watch","buoy","telephone","moon","lift","lamps","seal","plane":
			mechanism(angle,wave,slow,step)
		"bat","moth","bird":
			var flutter := .656*sin(angle*2.)
			part.rotation.y = flutter
			hand.rotation.y = -flutter
			if item=="moth": shell.position.x = .169*cos(angle*.5)
		"glove","brush","boots","dance","forks","pencils","sunglasses":
			part.rotation.z = .149+.248*wave
			hand.rotation.z = -.149-.248*wave
			part.position.y += step*.056
			hand.position.y -= step*.056
		"buttons","ring","ink","compass","buttons_gold":
			part.rotation.z = angle*.58
			hand.rotation.z = -angle*.514
		_:
			part.position.y += .061*slow
			part.rotation.z = .161*wave
			hand.position.y += .107*wave


func mechanism(_angle: float, _wave: float, _slow: float, _step: float) -> void:
	pass
