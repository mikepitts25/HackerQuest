extends RefCounted
## Cutaway apartment. Furnishings keep their original interaction footprints.
## Everything here is batched, non-colliding set dressing or framed artwork.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const Bay := preload("res://assets/nightline/bay.png")
const DARK := "142634"
const EDGE := "894735"
const RED := "b43b32"
const AMBER := "ffc170"
const MINT := "58e4dc"
const PAPER := "ffdeb3"
var kit: Kit
var shell: Rect2
var w := 0.0
var d := 0.0


func stage(district: Node3D, layout: Dictionary) -> void:
	var model := Node3D.new()
	model.name = "Hideout"
	district.add_child(model)
	shell = layout.shell
	w = shell.end.x
	d = shell.end.y
	kit = Kit.new(model,4582)
	_floor(layout)
	_walls(layout)
	_bed(Vector3(layout.bed.x,0,layout.bed.y))
	_desk(Vector3(layout.desk.x,0,layout.desk.y))
	_hearth()
	_hallway(layout)
	_furniture(district,layout)
	kit.finish()


func _floor(layout: Dictionary) -> void:
	var hues := ["95573d","874936","9c5941","824a3e","a95c3e"]
	if GameState.apartment == "penthouse":hues = ["b2a28f","aa9685","8a7064"]
	if GameState.apartment == "safehouse":hues = ["3e4c54","3e5860","3e515d"]
	# Staggered boards with a 6 mm seam so it reads even at extreme zoom.
	var rows := ceili((d-1)/.32)
	var width := (d-1)/rows
	for j in rows:
		var x := 1.0
		var z := 1.0+(j+.5)*width
		while x < w-.02:
			var length := minf(w-x,kit.rng.randf_range(1.37,3.8))
			kit.box(Vector3(x+length*.5,.022,z),Vector3(maxf(.01,length-.008),.021,width-.006),hues[kit.rng.randi_range(0,hues.size()-1)])
			x += length
	# Woven stair-step pattern on the default runner. A bought rug replaces it.
	var bought := GameState.owns_furniture("shag_rug")
	var c := Vector3((w+1)*.5,.043,(d+1)*.5+.35)
	if bought and layout.furniture.has("shag_rug"):
		c = Vector3(layout.furniture.shag_rug.x,.043,layout.furniture.shag_rug.y)
	var scale := minf(1.62,shell.size.x/8.4)
	for k in 5:
		var dims := Vector3((3.05-.115*k)*scale,.012,(1.93-.115*k)*scale)
		var pattern := ["321f2a","e9a155","7b3135","da5832","8b3033"] if not bought else ["311a35","d17252","843851","fab95b","32385c"]
		kit.box(c+Vector3.UP*.004*k,dims,pattern[k])
	for i in range(-4,5):
		for j in range(-2,3):
			if (i+j)%2==0:
				kit.box(c+Vector3(i*.268*scale,.024,j*.24*scale),Vector3(.158*scale,.008,.158*scale),("ce7240" if j else "e49454") if not bought else ("dc666e" if j else "ffc54d"),Vector3(0,PI*.25,0))
	for side: int in [-1,1]:
		for i in range(-10,11):
			kit.box(c+Vector3(side*1.56*scale,.003,i*.083*scale),Vector3(.12,.012,.033),"b88e66")
	for ground in layout.get("interior_walls",[]):
		var mid: Vector2 = ground.get_center()
		kit.box(Vector3(mid.x,.72,mid.y),Vector3(ground.size.x+.035,.064,ground.size.y+.035),EDGE)


func _walls(layout: Dictionary) -> void:
	# Two tall cutaway faces. Side-by-side mullioned windows look out on the bay.
	kit.box(Vector3((w+1)*.5,1.53,.845),Vector3(w-.88,3.06,.286),"203746")
	kit.box(Vector3(.835,1.53,(d+1)*.5),Vector3(.29,3.06,d-.81),"1b3043")
	kit.box(Vector3((w+1)*.5,.51,1.034),Vector3(w-1,1.02,.08),"543528")
	kit.box(Vector3(1.017,.51,(d+1)*.5),Vector3(.08,1.02,d-1),"543528")
	for y in [.18,.87,2.95]:
		kit.box(Vector3((w+1)*.5,y,1.05),Vector3(w-.96,.122,.14),EDGE)
		kit.box(Vector3(1.05,y,(d+1)*.5),Vector3(.14,.122,d-.96),EDGE)
	for j in 3:
		var xx: float = [1.035,3.961,w-.106][j]
		kit.box(Vector3(xx,1.56,1.02),Vector3(.177,3.133,.216),DARK)
		kit.box(Vector3(xx,2.84,1.155),Vector3(.076,.109,.052),AMBER,Vector3.ZERO,true)
	var window_width := w-4.33
	var focus := Vector3(w-window_width*.5-.20,1.971,1.024)
	var pane := Print._region(Bay,Rect2(Vector2.ZERO,Bay.get_size()))
	kit.print_quad(pane,focus,Vector2(window_width,1.941),0,.87)
	var divs := roundi(window_width/1.26)
	for i in range(divs+1):
		var x := focus.x+window_width*(float(i)/divs-.5)
		kit.box(Vector3(x,1.986,1.073),Vector3(.067,2.0,.085),DARK)
	kit.box(Vector3(focus.x,2.55,1.082),Vector3(window_width,.061,.095),DARK)
	kit.box(Vector3(focus.x,1.042,1.106),Vector3(window_width+.11,.132,.231),"a66c43")
	kit.box(Vector3(focus.x,.979,1.123),Vector3(window_width,.032,.029),AMBER,Vector3.ZERO,true)
	kit.garland(Vector3(1.19,2.84,1.261),Vector3(4.05,2.826,1.315),.404,9,"ffab47")
	kit.garland(Vector3(4.05,2.826,1.315),Vector3(w-.184,2.837,1.281),.376,maxi(8,int(window_width*2.7)),"ffce86")
	# Flat screenprints from the stations. The main sign is legible in-world.
	kit.poster(0,Vector3(2.56,1.642,1.013),Vector2(2.45,1.36),0,.72)
	kit.box(Vector3(2.52,2.48,1.214),Vector3(2.48,.387,.057),DARK)
	kit.banner(layout.sign,Vector3(2.52,2.51,1.257),.292,AMBER)
	# The outer walls end in a lit cut edge, with no solid roof blocking play.
	kit.box(Vector3(w+.088,.732,(d+1)*.5),Vector3(.226,.081,d-.97),EDGE)
	kit.box(Vector3(w-.012,.764,(d+1)*.5),Vector3(.038,.03,d-.97),AMBER,Vector3.ZERO,true)
	for section in [[1.0,layout.door.x],[layout.door.y,w]]:
		var span: float = section[1]-section[0]
		var x: float = (section[0]+section[1])*.5
		kit.box(Vector3(x,.725,d+.11),Vector3(span,.085,.244),EDGE)
		kit.box(Vector3(x,.757,d+.204),Vector3(span,.02,.026),AMBER,Vector3.ZERO,true)
	kit.lamp(focus+Vector3(0,.15,1.35),"50e9ff",4.1,2.5)


func _bed(p: Vector3) -> void:
	var upgrade := GameState.owns_furniture("smart_bed")
	kit.box(p+Vector3.UP*.163,Vector3(1.07,.26,1.94),"7e4432")
	kit.box(p+Vector3.UP*.331,Vector3(1.025,.18,1.87),"ded8ac")
	kit.box(p+Vector3(0,.53,-.926),Vector3(1.11,1.01,.087),"ac6539")
	kit.box(p+Vector3(0,.955,-.867),Vector3(1.18,.088,.09),MINT if upgrade else "f39648",Vector3.ZERO,upgrade)
	kit.pod(p+Vector3(.02,.492,-.581),Vector3(.89,.232,.483),PAPER,Vector3(0,.108,0))
	kit.box(p+Vector3(0,.415,.315),Vector3(1.067,.155,1.252),"1b6678" if upgrade else "b33533")
	for j in 6:
		kit.box(p+Vector3(.002,.49,-.247+j*.201),Vector3(1.067,.022,.028),"ed9d52" if not upgrade else "78bab8")
	for j in 4:
		kit.box(p+Vector3(.002,.174,.192+j*.175),Vector3(1.087,.051,.041),DARK)
	kit.box(p+Vector3(0,.537,-.303),Vector3(1.08,.12,.167),PAPER)
	var table := p+Vector3(.96,0,-.565)
	kit.box(table+Vector3.UP*.292,Vector3(.591,.58,.506),"6f4334")
	kit.box(table+Vector3.UP*.608,Vector3(.64,.066,.553),"e59150")
	kit.box(table+Vector3(0,.43,.259),Vector3(.173,.061,.07),AMBER)
	kit.line(table+Vector3.UP*.654,table+Vector3.UP*1.312,.051,EDGE)
	kit.pod(table+Vector3.UP*1.17,Vector3(.442,.426,.442),"ffb649",Vector3.ZERO,true)
	kit.lamp(table+Vector3(0,1.35,.405),"ff9d42",3.9,3.15)


func _desk(p: Vector3) -> void:
	kit.box(p+Vector3(.001,.563,.004),Vector3(1.492,.084,.646),"ac6838")
	kit.box(p+Vector3(0,.538,.328),Vector3(1.424,.033,.021),AMBER,Vector3.ZERO,true)
	kit.pod(p+Vector3(.492,.69,.127),Vector3(.165,.195,.165),"db4232")
	kit.box(p+Vector3(0,.661,.121),Vector3(.526,.025,.173),"294158")
	for j in 3:
		for i in 9:
			kit.box(p+Vector3(-.214+.053*i,.683,.069+.049*j),Vector3(.041,.02,.037),"b4ddcb")
	if GameState.has_computer:
		for j in [-1,1]:
			var q := p+Vector3(j*.29,.871,-.091)
			kit.box(q,Vector3(.493,.307,.021),"11253e")
			for i in 6:
				var a := kit.rng.randf_range(.15,.435)
				kit.box(q+Vector3(-.224+a*.5,.104-i*.037,.022),Vector3(a,.012,.012),MINT if i%3 else AMBER,Vector3.ZERO,true)
		kit.lamp(p+Vector3(.01,.962,.336),"36dacd",1.872,1.275)
	# Towers, clock, chipped plant pots and the cat occupy the ends of the sill.
	kit.plant(Vector3(w-.491,.06,1.474),1.441)
	kit.plant(Vector3(4.416,1.1,1.206),.6)
	var cat := Vector3(p.x-.947,1.169,1.222)
	kit.pod(cat+Vector3(0,.147,0),Vector3(.497,.318,.355),"171924")
	kit.pod(cat+Vector3(.211,.32,0),Vector3(.321,.343,.315),"1b1721")
	for i in [-1,1]:
		kit.box(cat+Vector3(.211+i*.092,.448,.05),Vector3(.127,.151,.117),"1b1721",Vector3(0,0,.54*i))
		kit.pod(cat+Vector3(.258+i*.066,.326,.131),Vector3(.049,.044,.036),AMBER,Vector3.ZERO,true)
	kit.line(cat+Vector3(-.113,.13,0),cat+Vector3(-.385,.145,.248),.08,DARK)
	kit.line(cat+Vector3(-.385,.145,.248),cat+Vector3(-.36,-.21,.273),.072,DARK)


func _hearth() -> void:
	# Two rows of framed objects. Dark sockets mark recordings the player sold.
	var y := 2.626
	for i in 6:
		var p := Vector3(1.043,y-.868*(i/3),2.394+.861*(i%3))
		kit.box(p,Vector3(.108,.753,.729),"935329")
		kit.box(p+Vector3.RIGHT*.054,Vector3(.031,.647,.603),"142532")
		var choice: String = GameState.line_history.get(Line.ORDER[i],"")
		if choice == "V":
			kit.print_quad(Print.keepsake(i),p+Vector3.RIGHT*.073,Vector2(.613,.613),PI*.5)
		else:
			kit.banner("×" if choice=="$" else "%02d" % (i+1),p+Vector3.RIGHT*.087,.225,"976d56",PI*.5)
		kit.box(p+Vector3(.092,-.325,0),Vector3(.042,.038,.284),MINT if choice=="V" else "98614c",Vector3.ZERO,choice=="V")
	kit.box(Vector3(1.221,1.321,3.257),Vector3(.326,.081,2.748),"c58950")
	for j in 17:
		var h := kit.rng.randf_range(.179,.372)
		kit.box(Vector3(1.235,.931+h*.5,2.037+j*.083),Vector3(.207,h,.077),[RED,DARK,AMBER,"2f7076","ecbb7d"][j%5])
	kit.plant(Vector3(1.28,1.393,4.418),.658)
	kit.lamp(Vector3(2.139,2.155,4.295),"ffc283",3.422,1.881)
	if d > 7:
		var length := d-5.73
		var point := Vector3(1.061,1.951,5.06+length*.5)
		var scenery := Print._region(Bay,Rect2(Vector2.ZERO,Bay.get_size()))
		kit.print_quad(scenery,point,Vector2(length,1.823),PI*.5,.92)
		for j in ceili(length/1.26):
			kit.box(Vector3(1.093,1.982,5.086+j*1.26),Vector3(.068,1.885,.056),DARK)
		kit.garland(Vector3(1.21,2.844,5.023),Vector3(1.21,2.84,d-.566),.299,8,"ffba57")
		kit.lamp(Vector3(2,2,point.z),"36aac1",4.35,1.99)


func _hallway(layout: Dictionary) -> void:
	var start := Vector3(layout.exit.x,0,layout.exit.y)
	var x := start.x
	# Carpet, painted threshold and floor lights lead back out.
	kit.box(Vector3(x,.026,d+.739),Vector3(1.225,.046,1.39),"28455d")
	for i in range(-1,2):
		kit.box(Vector3(x+i*.292,.046,d+.123),Vector3(.19,.012,.2),MINT,Vector3.ZERO,true)
	for j in [d,1.114]:
		kit.box(Vector3(w-.15,1.098,j),Vector3(.13,1.003,.139),DARK)
		kit.box(Vector3(w-.15,1.645,j),Vector3(.156,.173,.166),AMBER,Vector3.ZERO,true)
	# Rooftops and lit windows continue below the cutaway. They are behind
	# the play area and do not participate in the street pathfinding.
	var center := Vector3(w*.5,-4.78,d*.5)
	var view := kit.print_quad(Print._region(Bay,Rect2(Vector2.ZERO,Bay.get_size())),center,Vector2(48,24),0,.41)
	var view_axis := Vector3(.612372,.50,.612372)
	view.position = Vector3(w*.5,0,d*.5)-view_axis*34.0
	view.rotation = Vector3(-PI/6,PI*.25,0)
	# Mounted catalogs either side of the door.
	for key in ["furnish","rentals"]:
		var here: Vector2 = layout[key]
		var mount := Vector3(here.x,0,here.y)
		kit.box(mount+Vector3.UP*.296,Vector3(.923,.579,.443),"623b2f")
		kit.box(mount+Vector3.UP*.594,Vector3(1,.08,.51),"c37242")
		kit.box(mount+Vector3(0,1.01,0),Vector3(.862,.816,.091),DARK)
		kit.poster(4 if key=="furnish" else 3,mount+Vector3(0,.943,.052),Vector2(.791,.558))
		kit.banner("FURNISH" if key=="furnish" else "RENTALS",mount+Vector3(0,1.334,.061),.177,AMBER)
		for j in 3:
			kit.box(mount+Vector3(.172+j*.084,.646,.123),Vector3(.057,.03,.067),MINT if j<2 else AMBER,Vector3.ZERO,true)

	kit.box(Vector3(w*.5+.5,-1.882,d*.5+1),Vector3(w+1,3.708,d+2),"142338")
	for i in range(-9,12):
		for axis in 2:
			var height := kit.rng.randf_range(1.15,5.16)
			var base := Vector3(i*2.35,0,-kit.rng.randf_range(3.0,6.8))
			if axis == 1: base = Vector3(base.z,0,base.x)
			base.y = height*.5-4.4
			kit.box(base,Vector3(1.783,height,1.976),"122435")
			for iy in floori(height/.469):
				var t := base+Vector3.UP*(height*.5-.325-iy*.469)
				for k in range(-1,2):
					if kit.rng.randf() > .44:
						kit.box(t+Vector3(0.464*k,0,.993),Vector3(.222,.196,.035),"3d7586" if i%2 else "aa6239",Vector3.ZERO,true)
					if kit.rng.randf() > .44:
						kit.box(t+Vector3(.893,0,.464*k),Vector3(.034,.191,.19),"38abb7" if i%2 else "bc7046",Vector3.ZERO,true)
	kit.lamp(start+Vector3.UP*1.48,"4ddcce",3.2,1.41)


func _furniture(district: Node3D, layout: Dictionary) -> void:
	for key in GameState.owned_furniture:
		if not district.FURNITURE_VISUALS.has(key): continue
		var item: Dictionary = district.FURNITURE_VISUALS[key]
		var at: Vector2 = layout.furniture.get(key,item.pos)
		var p := Vector3(at.x,0,at.y)
		match key:
			"potted_palm":
				kit.plant(p,1.68)
			"band_posters":
				kit.poster(4,p+Vector3(0,1.574,.172),Vector2(1.43,1.174))
			"espresso":
				kit.box(p+Vector3.UP*.262,Vector3(.476,.533,.46),EDGE)
				kit.box(p+Vector3.UP*.733,Vector3(.413,.323,.356),RED)
				kit.box(p+Vector3(0,.761,.177),Vector3(.334,.209,.081),DARK)
				kit.pod(p+Vector3(0,.595,.167),Vector3(.163,.19,.146),PAPER)
			"neon_sign":
				kit.box(p+Vector3(0,1.652,.158),Vector3(1.37,.36,.039),DARK)
				kit.banner("OPEN  LATE",p+Vector3(0,1.67,.184),.25,"ff72a1")
			"jelly_tank":
				kit.box(p+Vector3.UP*.58,Vector3(.514,1.134,.925),"152e3b")
				kit.box(p+Vector3(.253,.59,0),Vector3(.012,.842,.85),"147b96",Vector3.ZERO,true)
				kit.box(p+Vector3(.008,.59,.46),Vector3(.438,.842,.016),"105c81",Vector3.ZERO,true)
				kit.box(p+Vector3(0,1.066,.008),Vector3(.535,.04,.947),MINT,Vector3.ZERO,true)
				for k in 5:
					var f := p+Vector3(.277,.485+.124*k,kit.rng.randf_range(-.332,.332))
					kit.pod(f,Vector3(.098,.086,.165),MINT,Vector3.ZERO,true)
					kit.line(f,f-Vector3.UP*.13,.023,"57acc8")
				kit.lamp(p+Vector3(.636,1.07,0),"36f3ef",2.5,1.28)
			"arcade_cab":
				kit.box(p+Vector3.UP*.76,Vector3(.713,1.516,.705),"352f45")
				kit.box(p+Vector3(0,1.453,.363),Vector3(.695,.105,.034),"bd4266",Vector3.ZERO,true)
				kit.box(p+Vector3(0,.761,.383),Vector3(.702,.127,.225),DARK)
				kit.poster(1,p+Vector3(0,1.115,.357),Vector2(.613,.528),0,.87)
				for color in [MINT,AMBER]:
					kit.pod(p+Vector3(.158 if color==MINT else -.158,.783,.38),Vector3(.149,.15,.13),color,Vector3.ZERO,true)
			"vpn_rack","server_closet":
				kit.box(p+Vector3.UP*.73,Vector3(.515,1.46,.601),"172433")
				for i in 8:
					kit.box(p+Vector3(0,.172+i*.15,.307),Vector3(.451,.115,.084),DARK)
					kit.box(p+Vector3(.124,.172+i*.15,.357),Vector3(.097,.029,.045),MINT if i%4 else AMBER,Vector3.ZERO,true)
