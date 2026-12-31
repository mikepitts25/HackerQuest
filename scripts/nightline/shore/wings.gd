extends RefCounted
## Each little stage has a second plane of scenery, as if you had walked
## through the print on its stamp. Everything is behind the moving parts.
const Show := preload("res://scripts/nightline/shore/show.gd")
const Pictures := preload("res://scripts/nightline/shore/clothesline.gd")
const Kit := Show.Kit
const INK := "11152c"
const BRASS := "c76a30"
const GOLD := "ffbf47"
const MINT := "52ffe2"
const MILK := "ffe6ba"
const STEEL := "445875"
const RED := "ed3e48"


static func dress(k: Kit, zone: String) -> void:
	match zone:
		"plaza": _station(k)
		"market": _eaves(k)
		"underpass": _tunnel(k)
		"corp_row": _roof(k)
		"darknet": _cafe(k)
		"drowned_quarter": _beacons(k)
		"home": _sorting(k)
		"corp_datacenter": _glasshouse(k)


static func _station(k: Kit) -> void:
	for s in [-1,1]:
		var p := Vector3(s*3.23,3.951,-2.889)
		k.line(p,p*Vector3(1,0,1),.072,BRASS)
		k.pod(p,Vector3(.218,.291,.229),GOLD,Vector3.ZERO,true)
		k.garland(p,Vector3(5.*s,2.71,-.25),.59,6,GOLD)
		k.garland(p,Vector3(1.36*s,2.611,-3.647),.45,7,GOLD)
		k.box(p-Vector3.UP*.681,Vector3(.371,1.015,.187),INK)
		for j in 3: k.pod(p+Vector3(0,-.389-j*.291,.111),Vector3(.245,.241,.124),[RED,GOLD,MINT][j],Vector3.ZERO,j==(1 if s==1 else 2))


static func _eaves(k: Kit) -> void:
	for s in [-1,1]:
		for i in 3:
			var x: float = (2.99+.592*i)*s
			var h := 4.77+i*.309
			k.box(Vector3(x,h*.5,-4.),Vector3(.152,h,.173),"8b2530")
			k.box(Vector3(x,h,-4.),Vector3(1.,.165,1.726),INK)
			k.box(Vector3(x,h,-3.141),Vector3(.681,.057,.032),GOLD,Vector3.ZERO,true)
			for j in 5:
				var p := Vector3(x,h-.433-.762*j,-3.493)
				k.pod(p,Vector3(.573,.632,.519),RED if j%2 else "fc7625",Vector3.ZERO,true)
				for u in [-1,1]: k.box(p+Vector3.UP*.288*u,Vector3(.319,.081,.311),INK)
				k.box(p+Vector3.DOWN*.357,Vector3(.049,.139,.043),GOLD,Vector3.ZERO,true)
		k.garland(Vector3(s*3.571,5.534,-3.6),Vector3(0,5.788,-3.9),.681,12,"ffbe5e")
		k.tree(Vector3(s*3.561,0,-1.978),.726,true)


static func _tunnel(k: Kit) -> void:
	for i in 4:
		var r := 4.017-i*.414
		var c := Vector3(0,1.697,-2.613-i*1.521)
		Show.rim(k,c,r,.333,"112a42",false,32,0.,PI)
		Show.rim(k,c+Vector3.BACK*.152,r-.088,.051,"24c7e9",true,32,0.,PI)
		for s in [-1,1]:
			k.box(c+Vector3(s*r,-.925,0),Vector3(.44,1.949,.426),"163d5a")
			for j in 3:
				var t := .234+j*.294
				var p := c+Vector3(s*r*cos(t),r*sin(t),.163)
				k.box(p,Vector3(.233,.413,.094),INK,Vector3(0,0,t*s))
				k.box(p+Vector3.BACK*.081,Vector3(.113,.292,.061),GOLD,Vector3(0,0,t*s),true)
	for s in [-1,1]:
		for i in 23:
			k.box(Vector3(s*3.371,-.026,7.-.68*i),Vector3(.961,.084,.173),INK)
		for j in 3:
			var p := Vector3(s*(3.627-.278*j),0.,0.)
			k.line(p+Vector3(0,0,10),p+Vector3(0,0,-9),.083,BRASS)


static func _roof(k: Kit) -> void:
	for s in [-1,1]:
		for i in 3:
			var x: float = (3.61-.748*i)*s
			var y := 6.43-1.42*i
			var z := -5.93-i*.83
			k.box(Vector3(x,y*.5,z),Vector3(1.04,y,.72),"232445")
			for j in 18:
				var p := Vector3(x,y-.24-j*.33,z+.369)
				k.box(p,Vector3(.917,.214,.041),INK)
				for n in 4:
					if sin(n*1.48+j*1.615+i)>.32: k.box(p+Vector3(-.337+.219*n,0,.027),Vector3(.184,.117,.017),"d489ff" if j%3 else MILK,Vector3.ZERO,true)
			k.box(Vector3(x,y,z),Vector3(.642,.28,.544),INK)
			k.line(Vector3(x,y,z),Vector3(x,y+.882,z),.027,GOLD,true)
			for j in [-1,1]: k.box(Vector3(x+j*.5,y*.5,z+.371),Vector3(.032,y,.029),"c894ff",Vector3.ZERO,true)
		k.line(Vector3(s*3.551,.057,0),Vector3(s*3.551,.057,-6),.033,MILK,true)


static func _cafe(k: Kit) -> void:
	for j in 8:
		var y := .221+j*.794
		for i in 11:
			var x := (i-5)*.873
			if absf(x)<2.751 and y>3.64: continue
			var p := Vector3(x,y,-4.245)
			var hue := "4b1f5a" if j%2 else "48102e"
			k.box(p,Vector3(.842,.763,.583),hue)
			k.box(p+Vector3.BACK*.309,Vector3(.723,.596,.039),INK)
			var lit := cos(i*2.345+j*4.07)
			var color := "ff47a6" if lit>0. else "009fe0"
			if absf(lit)<.41:
				Show.rim(k,p+Vector3.BACK*.349,.205,.048,color,true,12)
				k.pod(p+Vector3.BACK*.366,Vector3(.151,.151,.033),color,Vector3.ZERO,true)
			else:
				for n in 5:
					var v := p+Vector3(-.257+n*.129,0,.35)
					k.box(v,Vector3(.065,.106+.347*absf(sin(i+j+n)*lit),.026),color,Vector3.ZERO,true)
	for j in 2:
		var a := Vector3(-4.501,4.728+j*.472,-3.)
		k.garland(a,Vector3(-a.x,a.y,a.z),.472,22,"62b6ff" if j==0 else "ff6699")


static func _beacons(k: Kit) -> void:
	for s in [-1,1]:
		var x: float = s*3.21
		var a := Vector3(x,0,-5.172)
		var h := 3.08 if s<0 else 2.178
		for j in 6:
			var width := .721-.055*j
			k.box(a+Vector3.UP*h*(j+.5)/6.,Vector3(width,h/6.+.009,width),MILK if j%2==0 else RED)
		var tip := a+Vector3.UP*h
		k.box(tip,Vector3(.812,.154,.791),INK)
		k.pod(tip+Vector3.UP*.266,Vector3(.4,.507,.405),GOLD,Vector3.ZERO,true)
		k.box(tip+Vector3.UP*.54,Vector3(.591,.124,.618),INK)
		k.line(tip+Vector3.UP*.601,tip+Vector3.UP*1.04,.046,MILK)
		for j in 17:
			k.box(a+Vector3(.364*sin(j*2.45),.02,.37*j),Vector3(.126+.164*sin(j)*sin(j),.014,.06),GOLD if j%2 else RED,Vector3.ZERO,true)


static func _sorting(k: Kit) -> void:
	for s in [-1,1]:
		var x: float = s*3.012
		k.box(Vector3(x,1.871,-4.424),Vector3(1.639,3.892,1.),"6e382e")
		for i in 3:
			for j in 8:
				var p := Vector3(x+(i-1)*.507,.24+.464*j,-3.881)
				k.box(p,Vector3(.442,.417,.14),INK)
				if sin(i*8+j*4.07+s)>.1:
					k.box(p+Vector3.BACK*.077,Vector3(.407,.391,.052),BRASS)
					k.box(p+Vector3.BACK*.111,Vector3(.26,.114,.046),GOLD)
				else:
					for n in 3:
						k.box(p+Vector3(0,-.143+n*.062,.1),Vector3(.34,.048,.193),MILK,Vector3(0,n*.097,0))
		k.line(Vector3(x,3.84,-4.27),Vector3(x,5.51,-4.27),.062,BRASS)
	var prev := Vector3(-3.013,5.382,-4.27)
	var photos := Pictures.new()
	for j in 11:
		var x := (j-5)*.546
		var point := Vector3(x,4.739+.073*x*x,-4.27)
		k.line(prev,point,.032,INK)
		prev = point
		var card := Pictures.image_index(j)
		if card>=0:
			photos.pin(k,card,point)
			continue
		var clip := point-Vector3.UP*.203
		k.box(clip,Vector3(.465,.298,.034),[RED,MILK,GOLD][j%3],Vector3(0,0,.148*sin(j)),true)
		for s in [-1,1]: k.line(clip+Vector3(.183*s,.106,.028),clip+Vector3(0,-.023,.028),.02,INK)
		k.box(point,Vector3(.058,.171,.089),BRASS)
	photos.finish(k.host)


static func _glasshouse(k: Kit) -> void:
	for j in 7:
		var x := 3.761-.404*j
		var h := 4.187+j*.384
		for s in [-1,1]:
			var p := Vector3(s*x,h,-3.643-j*.71)
			var foot := Vector3(p.x,0,p.z)
			k.line(foot,p,.124,"204641")
			k.line(foot+Vector3.BACK*.053,p+Vector3.BACK*.053,.042,MINT,true)
			k.line(p,Vector3(0,h+1.689,p.z),.089,BRASS)
			k.line(p+Vector3.DOWN*.072,Vector3(.0,h+1.617,p.z),.029,"69fcaf",true)
			k.pod(p,Vector3.ONE*.224,GOLD,Vector3.ZERO,true)
			for i in 5:
				k.line(foot+Vector3.UP*.97*i,foot+Vector3(-.351*s,.97*i+.531,-.711),.039,STEEL)
	for s in [-1,1]:
		for i in 9:
			k.plant(Vector3(s*(2.635+.881*sin(i*1.83)),.02,-1.77-.451*i),.411+.921*k.rng.randf(),i%4==0)
