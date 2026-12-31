extends "res://scripts/nightline/shore/show.gd"
## A skyline of secondhand CRTs on a bank of VHS decks.
## The two reels and the strip of light along the tape run together.
const PLUM := "4d235c"
const PINK := "ff398b"
const SKY := "50d3ff"
var _reels: Array[Node3D] = []
var _levels: MultiMesh


func build(k: Kit) -> void:
	var color: String = [MINT,GOLD,PINK][side]
	Kit.contact(stage,5.78,2.4)
	k.box(Vector3(0,.238,-.074),Vector3(4.843,.41,1.761),INK)
	for i in 3:
		var x := (i-1)*1.599
		for j in 3:
			var y := .509+j*.283
			k.box(Vector3(x,y,0),Vector3(1.552,.264,1.478),[PLUM,INK,STEEL][(j+i)%3])
			k.box(Vector3(x-.15,y,.744),Vector3(.929,.086,.046),INK)
			k.box(Vector3(x+.539,y,.749),Vector3(.239,.081,.044),color if i==1 else SKY,Vector3.ZERO,true)
	# Curved bezel. The screen shader has separate phosphor and deflection.
	Model.block(stage,Vector3(-.085,2.789,-.083),Vector3(3.149,2.342,1.143),"326b77",.18)
	Model.block(stage,Vector3(-.184,2.786,.436),Vector3(2.777,2.055,.33),INK,.136)
	screen(Vector3(-.184,2.788,.61),Vector2(2.557,1.784),preload("res://assets/nightline/shore/night_shift.gdshader"))
	for j in 9:
		k.box(Vector3(1.352,2.323+j*.151,.499),Vector3(.129,.051,.056),INK)
	k.pod(Vector3(1.356,2.01,.522),Vector3(.178,.174,.066),color,Vector3.ZERO,true)
	k.pod(Vector3(-.389,3.98,-.161),Vector3(.583,.325,.476),INK)
	for s in [-1,1]:
		var aim := Vector3(s*.631-.381,4.637,-.206)
		k.line(Vector3(-.393,4.,-.167),aim,.048,STEEL)
		k.pod(aim,Vector3.ONE*.121,color,Vector3.ZERO,true)
		for j in 3:
			var unit := Vector3(s*2.087,1.691+j*.839,-.191)
			if s==1 and j>1: continue
			k.box(unit,Vector3(.976,.824,.958),PLUM if j%2 else STEEL)
			k.box(unit+Vector3.BACK*.521,Vector3(.817,.703,.142),INK)
			for i in 6:
				k.box(unit+Vector3(-.313+i*.124,0,.604),Vector3(.067,.234+.28*absf(sin(i+j)),.048),
						color if (i+j)%3 else SKY,Vector3.ZERO,true)
			k.box(unit+Vector3.UP*.357,Vector3(1.035,.051,.962),color,Vector3.ZERO,true)
		var reel := joint(stage,"Reel",Vector3(1.686+s*.428,3.388,.401+s*.039))
		var hub := Kit.new(reel)
		disc(hub,Vector3.ZERO,.419,INK)
		rim(hub,Vector3.BACK*.069,.382,.041,color,true)
		for j in 5:
			var angle := TAU*j/5.
			hub.pod(Vector3(.223*cos(angle),.223*sin(angle),.061),Vector3(.134,.131,.044),STEEL)
		hub.pod(Vector3.BACK*.071,Vector3.ONE*.104,MILK,Vector3.ZERO,true)
		hub.finish()
		_reels.append(reel)
		k.line(Vector3(1.694+s*.426,3.005,.544),Vector3(1.701,2.873,.527),.037,MINT,true)
	k.box(Vector3(0,1.447,.042),Vector3(5.31,.282,1.607),INK)
	var channels := joint(stage,"Signal",Vector3(0,1.348,.889))
	var lamps := Kit.new(channels)
	for i in 33: lamps.box(Vector3(-2.409+.151*i,.097,0),Vector3(.111,.193,.047),color if i%3 else SKY,Vector3.ZERO,true)
	lamps.finish()
	_levels = channels.get_child(0).multimesh
	lit(Vector3(0,2.517,1.661),color,4.117,2.301)


func pose(beat: float) -> void:
	for arm in _reels: arm.rotation.z = -beat*.773
	for i in _levels.instance_count:
		var h := .037+.146*absf(sin(beat*PI*.52+i*.473))*absf(cos(beat*.41-i*.119))
		_levels.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(.111,h,.047)),Vector3(-2.409+.151*i,h*.5,0)))
