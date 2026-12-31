extends "res://scripts/nightline/shore/show.gd"
## Two trams share a banked oval. One only runs after the night
## shift gets its own service. Clock hands turn above the brass flywheels.
const AMBER := "ff922b"
const PETROL := "006667"
const CREAM := "fff3d4"
var _hands: Array[Node3D] = []
var _cogs: Array[Node3D] = []
var _trams: Array[Node3D] = []


func build(k: Kit) -> void:
	var c := Vector3(0,2.994,-.317)
	Kit.contact(stage,5.67,2.349)
	for i in 3:
		k.box(Vector3(0,.1+i*.141,0),Vector3(4.927-i*.256,.194,1.8-i*.147),[INK,BRASS,PETROL][i])
	for s in [-1,1]:
		var x: float = s*1.847
		k.box(Vector3(x,1.101,-.241),Vector3(.398,1.604,.482),PETROL)
		k.box(Vector3(x,1.111,.044),Vector3(.183,1.472,.093),AMBER,Vector3.ZERO,true)
		k.line(Vector3(x,1.417,-.242),c+Vector3(s*.492,0,0),.191,BRASS)
		for j in 3:
			var u: float = x+s*j*.264
			k.box(Vector3(u,2.917-j*.127,-.48),Vector3(.348,1.78-j*.421,.437),PETROL)
			k.box(Vector3(u,2.913-j*.127,-.239),Vector3(.06,1.518-j*.42,.068),GOLD,Vector3.ZERO,true)
			k.pod(Vector3(u,3.8-j*.34,-.481),Vector3(.151,.182,.145),MILK,Vector3.ZERO,true)
		var cog := joint(stage,"Escapement",c+Vector3(1.364*s,-.141,-.124))
		var teeth := Kit.new(cog)
		wheels(teeth,Vector3.ZERO,.523,BRASS)
		teeth.finish()
		_cogs.append(cog)
	k.box(Vector3(0,1.037,-.277),Vector3(2.93,1.313,.864),INK)
	for i in 9:
		var x := -.994+.249*i
		k.box(Vector3(x,.983,.186),Vector3(.181,.729,.124),PETROL)
		k.box(Vector3(x,.988,.269),Vector3(.051,.572,.037),MINT,Vector3.ZERO,true)
	disc(k,c,1.448,PETROL)
	rim(k,c,1.526,.072,MINT,true,48)
	rim(k,c+Vector3.BACK*.034,1.362,.196,BRASS,false,48)
	disc(k,c+Vector3.BACK*.121,1.242,CREAM,true)
	rim(k,c+Vector3.BACK*.166,1.218,.066,GOLD,true,48)
	# Inset the tick marks so a silhouette remains against the backlight.
	for i in 60:
		var a := i*TAU/60.
		var at := c+Vector3(sin(a)*1.072,cos(a)*1.072,.19)
		k.box(at,Vector3(.074,.224,.036) if i%5==0 else Vector3(.031,.084,.036),INK,Vector3(0,0,-a))
	for i in 3:
		var hand := joint(stage,"Hand",c+Vector3.BACK*(.214+i*.051))
		_hands.append(hand)
		var shape := Kit.new(hand)
		var r: float = [.679,.929,1.045][i]
		shape.box(Vector3(0,r*.39,0),Vector3([.129,.09,.037][i],r*1.21,.049),INK if i!=2 else RED)
		shape.finish()
	k.pod(c+Vector3.BACK*.391,Vector3.ONE*.225,INK)
	k.pod(c+Vector3.BACK*.461,Vector3.ONE*.121,RED,Vector3.ZERO,true)
	for j in 48:
		var a := TAU*j/48.
		var b := TAU*(j+1)/48.
		var next := rail(b)
		var p := rail(a)
		k.line(p,next,.135,INK)
		k.line(p+Vector3.DOWN*.093,next+Vector3.DOWN*.093,.049,GOLD,true)
		if j%2==0: k.box(p+Vector3.UP*.026,Vector3(.056,.067,.4),BRASS,Vector3(0,a,0))
	_tram(side==1)
	if side==1: _tram(false)
	var label: String = ["FREE  SEAT","NIGHT  LINE","CLOCK  LOOP"][side]
	k.box(Vector3(0,.616,1.015),Vector3(3.96,.437,.141),PETROL)
	k.banner(label,Vector3(0,.622,1.1),.333,MILK)
	lit(Vector3(0,2.41,1.49),GOLD,3.9,1.55)


func _tram(blue: bool) -> void:
	var car := joint(stage,"Tram")
	var k := Kit.new(car)
	var paint := "1581ed" if blue else "fc7515"
	var glow := MINT if blue else GOLD
	k.box(Vector3(0,.178,0),Vector3(1.11,.204,.419),INK)
	k.box(Vector3(0,.371,0),Vector3(1.206,.342,.417),paint)
	k.box(Vector3(0,.492,0),Vector3(1.071,.213,.424),MILK)
	k.box(Vector3(0,.602,0),Vector3(1.132,.05,.471),INK)
	for s in [-1,1]:
		var front := Vector3(s*.579,.338,0)
		k.pod(front,Vector3(.282,.387,.417),paint)
		k.box(front+Vector3(s*.068,.089,0),Vector3(.068,.187,.375),INK,Vector3(0,0,s*.439))
		k.pod(front+Vector3(s*.126,-.043,.114),Vector3.ONE*.094,MILK,Vector3.ZERO,true)
		for i in 4:
			var p := Vector3(-.406+.27*i,.413,s*.218)
			if side==0 and i==1:
				k.box(p-Vector3.UP*.056,Vector3(.212,.346,.038),INK)
				k.box(p-Vector3.UP*.162,Vector3(.227,.061,.084),GOLD,Vector3.ZERO,true)
			else: k.box(p,Vector3(.207,.159,.02),glow,Vector3.ZERO,true)
		k.box(Vector3(0,.24,.209*s),Vector3(1.14,.043,.023),MILK,Vector3.ZERO,true)
	k.finish()
	_trams.append(car)


static func rail(t: float) -> Vector3:
	return Vector3(2.463*sin(t),1.361-.124*sin(t),1.116*cos(t))


func pose(beat: float) -> void:
	for i in _hands.size():
		_hands[i].rotation.z = [.977,-1.194,-3.285][i]-beat*[.0006,.0072,.432][i]
	for i in _cogs.size(): _cogs[i].rotation.z = beat*.394*(-1 if i else 1)
	for i in _trams.size():
		var a := TAU*beat/24.+PI*i
		var car := _trams[i]
		car.position = rail(a)
		car.rotation.y = atan2(1.116*sin(a),2.463*cos(a))
		car.rotation.z = -.087*cos(a)
