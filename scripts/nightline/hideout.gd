extends RefCounted
## Cutaway of the old line. The murals, carriage and glazed tiles use painted
## surfaces. Ribs, rails, sleepers, brasswork and all the furniture are solid.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Line := preload("res://scripts/nightline/line.gd")
const DARK := "142634"
const EDGE := "894735"
const RED := "b43b32"
const AMBER := "ffc170"
const MINT := "58e4dc"
const PAPER := "ffdeb3"
const IRON := "394e5b"
const SHADOW := "0b1725"
const PINK := "ff538e"
const TROPHIES := {"first_pwn":"7adfff","first_bot":"7ee787","black_hat":"ffd166",
	"botnet_swarm":"9be9a8","rival_down":"ff6b6b","legend":"ffe680"}

var kit: Kit
var w := 0.
var d := 0.
var tier := 0
var swept := false


func stage(district: Node3D, bed: Node3D, desk: Node3D, bench: Node3D, locker: Node3D, pieces: Dictionary) -> void:
	var model := Node3D.new()
	model.name = "Platform4B"
	district.add_child(model)
	w = district.area_size.x
	d = district.area_size.y
	tier = GameState.platform_stage()
	swept = tier > 0 or GameState.platform_clean
	kit = Kit.new(model,4582)
	_tracks()
	_station()
	_hearth()
	_bed(bed.position)
	_desk(desk.position)
	_tools(bench.position,false)
	_tools(locker.position,true)
	for holder: Node3D in [bed,desk,bench,locker]:
		Kit.contact(holder,2.1,2.45 if holder==bed else 1.22)
	if not swept: _debris()
	if tier == 0:
		preload("res://scripts/nightline/leak.gd").new().build(model,Vector3(4.137,0,2.739))
		if swept:
			# Keep a path of dry duckboards between the bunk and the desk
			# while the rest of the platform is still flooded.
			for i in 16:
				var plank := Vector3(3.127+.278*i,.031,3.763)
				kit.box(plank,Vector3(.269,.038,.887),"754d3b" if i%3 else "886046")
				for side in [-1,1]:
					kit.pod(plank+Vector3(0,.026,.354*side),Vector3(.041,.02,.041),IRON)
	if tier >= 1: _waiting_room()
	if tier >= 2: _switchboard()
	if tier == 3: _garden()
	_furniture(pieces)
	kit.finish()


func _tracks() -> void:
	# Two courses of tile, one continuous safety strip, then a drop into
	# the track bed. The running rails go on past both cut ends of the room.
	kit.box(Vector3((w+1)*.5,-1.,(d+1)*.5),Vector3(w-1,2.,d-1),DARK)
	var courses := ceili((w-1.)/8.)
	var span := (w-1.) / courses
	var depth := (d-1.)*.5
	var finish := Print.surface(3 if tier else 2)
	for x in courses:
		for z in 2:
			var slab := kit.print_quad(finish,Vector3(1.+span*(x+.5),.008,1.+depth*(z+.5)),
					Vector2(span,depth),0.,1. if tier else .75)
			slab.rotation = Vector3(-PI*.5,0,PI if (x+z)%2 else 0.)
	var center := (w+1.)*.5
	kit.box(Vector3(center,.022,d-.22),Vector3(w-1,.028,.37),"d88a28" if not tier else "ffb936")
	kit.box(Vector3(center,-.046,d),Vector3(w-1,.108,.125),"b86627")
	for i in floori((w-1.)/.21):
		var x := 1.08+i*.21
		for j in 2:
			kit.pod(Vector3(x,.041,d-.143-.145*j),Vector3(.071,.024,.071),"ffdc74")
		if i%6==0:
			kit.box(Vector3(x,-.45,d+.07),Vector3(.175,.74,.12),IRON)
			kit.box(Vector3(x,-.265,d+.142),Vector3(.087,.12,.04),AMBER,Vector3.ZERO,swept)
	kit.box(Vector3(center,-1.23,d+6.5),Vector3(w+34,.47,13.),SHADOW)
	for track in 2:
		var z := d+1.99+track*3.74
		for i in range(-13,ceili(w/.74)+15):
			var x := .74*i
			kit.box(Vector3(x,-.924,z),Vector3(.284,.157,2.54),"654235")
			for side in [-1,1]:
				kit.box(Vector3(x,-.833,z+.75*side),Vector3(.24,.09,.36),IRON)
		for side in [-1,1]:
			kit.box(Vector3(center,-.754,z+.75*side),Vector3(w+24,.22,.102),"634538")
			kit.box(Vector3(center,-.639,z+.75*side),Vector3(w+24,.07,.157),"94a5b0")
	# A stranded carriage on the siding behind the old switch room.
	for n in 4:
		var p := Vector3(12.37+n*6.92,1.34,.68)
		kit.box(p-Vector3.BACK*1.28,Vector3(6.89,3.01,2.54),RED)
		kit.print_quad(Print.surface(5 if tier>=2 else 4),p,Vector2(6.89,3.05))
		kit.box(p+Vector3(0,1.58,-1.23),Vector3(6.86,.24,2.52),IRON)
		kit.box(p+Vector3(0,1.76,-1.23),Vector3(5.34,.194,1.55),DARK)
		for vent in 14:
			kit.box(p+Vector3(vent*.36-2.37,1.875,-1.23),Vector3(.091,.088,1.33),IRON)
		kit.box(p+Vector3(0,1.24,.037),Vector3(6.88,.047,.05),AMBER,Vector3.ZERO,tier>=2)


func _station() -> void:
	kit.box(Vector3(4.8,1.8,.73),Vector3(8.44,4.,.52),DARK)
	kit.print_quad(Print.surface(1 if tier==3 else 0),Vector3(5.,1.84,1.009),Vector2(8.,3.68),0.,.76 if not swept else 1.)
	kit.box(Vector3(.81,1.68,2.7),Vector3(.38,3.8,3.76),"21404b")
	kit.box(Vector3(.81,1.62,8.94),Vector3(.38,3.76,3.72),"1a4552")
	for z in [2.78,8.91]:
		for i in 12:
			kit.box(Vector3(1.005,i*.3,z),Vector3(.025,.022,3.54),DARK)
			kit.box(Vector3(1.005,1.8,z-1.69+i*.31),Vector3(.024,3.6,.02),DARK)
		kit.box(Vector3(1.01,1.51,z),Vector3(.059,.14,3.56),"a26335")
	for i in 3:
		var p := Vector3(4.72,3.41+i*.14,1.167)
		kit.box(p,Vector3(8.6,.122,.136),[EDGE,IRON,"896340"][i])
		kit.box(Vector3(1.18,p.y,5.67),Vector3(.142,.117,10.38),IRON)
	for x: float in [1.32,4.14,8.89]:
		var root := Vector3(x,0,1.204)
		kit.box(root+Vector3.UP*1.65,Vector3(.173,3.41,.343),IRON)
		kit.box(root+Vector3.UP*1.67,Vector3(.287,3.43,.144),DARK)
		kit.box(root+Vector3.UP*.179,Vector3(.452,.35,.485),IRON)
		for j in 9:
			kit.pod(root+Vector3(0,.51+j*.327,.174),Vector3(.061,.061,.041),"bc7b46")
		# Riveted curved braces between a cast-iron column and the vault.
		for i in 10:
			var a := PI*.05*i
			var b := a+PI*.05
			var u := root+Vector3(0,2.49,.082)+Vector3(0,sin(a),1.-cos(a))*1.51
			var v := root+Vector3(0,2.49,.082)+Vector3(0,sin(b),1.-cos(b))*1.51
			kit.line(u,v,.192,IRON)
			kit.line(u+Vector3.RIGHT*.102,v+Vector3.RIGHT*.102,.036,"c38a53")
			if i%2==1: kit.line(u,Vector3(x,4.08,u.z),.067,DARK)
		kit.box(root+Vector3(0,4.08,.88),Vector3(.2,.19,2.26),DARK)
	kit.box(Vector3(5.1,3.98,.52),Vector3(9.,.32,2.75),SHADOW)
	kit.box(Vector3(4.86,3.98,2.),Vector3(8.52,.198,.14),IRON)
	kit.box(Vector3(4.86,3.887,2.07),Vector3(8.53,.036,.034),EDGE)
	# The top of the cutaway is visible from the street camera. A service
	# walkway and paired conduits follow the curved roof ribs.
	for j in 17:
		kit.box(Vector3(.909+j*.501,4.162,.559),Vector3(.452,.05,2.354),"243848" if j%3 else IRON)
	for z in [-.44,1.56]:
		kit.line(Vector3(.627,4.244,z),Vector3(9.544,4.244,z),.102,"98613c")
	for x in [1.32,4.14,8.89]:
		for i in 3:
			kit.box(Vector3(x,4.204,-.511+i*1.044),Vector3(.197,.161,.244),DARK)
	var sign := Vector3(2.762,2.268,1.331)
	kit.box(sign,Vector3(2.14,1.09,.134),DARK)
	kit.box(sign+Vector3(0,-.45,.077),Vector3(2.07,.062,.025),AMBER,Vector3.ZERO,true)
	kit.banner("4B",sign+Vector3(0,.124,.091),.776,PAPER)
	kit.banner("NIGHT LINE",sign+Vector3(0,-.296,.092),.191,AMBER)
	var stage_name := GameState.apartment_name().to_upper()
	kit.box(Vector3(1.14,2.67,8.366),Vector3(.14,.66,2.586),DARK)
	kit.banner(stage_name,Vector3(1.218,2.67,8.366),.213,AMBER,PI*.5)
	for x: float in [1.86,5.08,8.39]:
		var p := Vector3(x,2.88,1.422)
		var lit := swept or x < 2.
		kit.line(p+Vector3.UP*.651,p,.035,DARK)
		kit.pod(p,Vector3(.253,.42,.253),AMBER if lit else "6b6251",Vector3.ZERO,lit)
		for i in [-1,1]:
			kit.box(p+Vector3.UP*.183*i,Vector3(.251,.057,.245),IRON)
			kit.line(p+Vector3(i*.122,-.16,.104),p+Vector3(i*.122,.16,.104),.024,DARK)
		if lit: kit.lamp(p+Vector3.BACK*.352,"ffaa53",3.57,1.74)
	if tier >= 2:
		kit.garland(Vector3(1.45,3.73,2.27),Vector3(8.94,3.73,2.32),.62,16,AMBER)
		kit.garland(Vector3(1.21,3.82,1.71),Vector3(1.25,3.76,d-.325),.58,14,PINK if tier==3 else PAPER)
	_clock(Vector3(1.204,2.589,1.562))
	kit.lamp(Vector3(5.81,1.61,4.06),"47d0ff" if tier<2 else "ffc485",6.4,1.18 if not swept else 2.25)
	kit.lamp(Vector3(8.59,1.21,d+.87),"36bad3" if tier<3 else PINK,5.14,2.28)


func _clock(p: Vector3) -> void:
	kit.pod(p,Vector3(.218,.92,.92),EDGE)
	kit.pod(p+Vector3.RIGHT*.067,Vector3(.166,.813,.813),PAPER)
	for i in 12:
		var r := TAU*i/12.
		kit.box(p+Vector3(.139,cos(r)*.328,sin(r)*.328),Vector3(.041,.093,.027),DARK,Vector3(r,0,0))
	kit.line(p+Vector3.RIGHT*.16,p+Vector3(.16,.29,-.06),.039,DARK)
	kit.line(p+Vector3.RIGHT*.16,p+Vector3(.16,.118,.165),.04,RED)


func _tools(p: Vector3, lockers: bool) -> void:
	var paint := "205461" if lockers else "ad4a27"
	var title := "FURNISH" if lockers else "REPAIRS"
	var light := MINT if lockers else AMBER
	kit.box(p+Vector3.UP*.316,Vector3(1.11,.63,.621),paint)
	kit.box(p+Vector3.UP*.642,Vector3(1.21,.091,.731),IRON)
	for i in 3:
		kit.box(p+Vector3(.013,.149+i*.165,.309),Vector3(.963,.141,.032),DARK)
		kit.box(p+Vector3(.013,.16+i*.165,.34),Vector3(.31,.038,.057),paint)
	var plate := p+Vector3(.02,.936,-.132)
	kit.box(plate,Vector3(1.23,.598,.138),DARK)
	kit.box(plate+Vector3(.0,.28,.002),Vector3(1.25,.04,.143),light,Vector3.ZERO,true)
	kit.banner(title,plate+Vector3(0,.098,.082),.209,light)
	for j in 4:
		kit.box(plate+Vector3(-.337+.224*j,-.133,.075),Vector3(.166,.05,.04),light if lockers or j<=tier else IRON,Vector3.ZERO,lockers or j<=tier)
	for j in 4:
		kit.box(p+Vector3(-.36+j*.115,.714,.171),Vector3(.081,.059,.173),light if j==0 else paint,Vector3(.175,0,0),j==0)
	kit.pod(p+Vector3(.37,.742,.143),Vector3(.139,.139,.139),RED)
	kit.lamp(p+Vector3(.146,1.207,.423),light,2.13,1.08)


func _debris() -> void:
	for corner in [Vector3(3.71,0,3.35),Vector3(8.65,0,5.25),Vector3(2.42,0,7.53),Vector3(9.46,0,8.)]:
		for i in 3:
			var p: Vector3 = corner+Vector3(.26*i,0,kit.rng.randf_range(-.28,.22))
			var h := kit.rng.randf_range(.33,.74)
			var color := "23232c" if i%2 else "293644"
			kit.pod(p+Vector3.UP*h*.41,Vector3(.6,h,.52),color,Vector3(.18,.37,.09))
			kit.pod(p+Vector3(.057,h*.916,.01),Vector3(.18,.18,.17),color)
			kit.box(p+Vector3(.051,h*.842,.0),Vector3(.174,.03,.146),"bc8755")
		for i in 14:
			var at: Vector3 = corner+Vector3(kit.rng.randf_range(-1.,1.),.034,kit.rng.randf_range(-.8,.82))
			kit.box(at,Vector3(.151,.022,.104),["d9b786","8b7458",RED,IRON][i%4],Vector3(0,i*1.221,.067))
	# A leaky line still needs draining even after clearing the refuse.
	for i in 5:
		var tall := 1.16+i*.126
		kit.box(Vector3(5.43+i*.119,tall*.452,1.44),Vector3(.1,tall,.115),"805139",Vector3(.23,.22,.07*i))


func _waiting_room() -> void:
	var p := Vector3(12.14,0,2.38)
	_sofa(p,2.45,"ac3a2c" if tier>1 else "157476")
	kit.plant(p+Vector3(1.48,0,.03),1.358)
	for x: float in [1.35,10.19,w-.58]:
		var a := Vector3(x,0,d-.61)
		kit.box(a+Vector3.UP*.36,Vector3(.074,.72,.074),IRON)
		kit.box(a+Vector3.UP*.729,Vector3(.152,.091,.152),AMBER,Vector3.ZERO,true)
	# Guardrail only along the extension. Keep the main rail line in view.
	for i in ceili((w-10.14)/1.07):
		var x := lerpf(10.19,w-.58,float(i)/ceili((w-10.14)/1.07))
		kit.box(Vector3(x,.308,d-.609),Vector3(.049,.612,.049),IRON)
	for y in [.318,.687]:
		kit.line(Vector3(10.19,y,d-.61),Vector3(w-.58,y,d-.61),.065,AMBER)


func _sofa(p: Vector3, length: float, color: String) -> void:
	kit.box(p+Vector3.UP*.183,Vector3(length,.32,.94),EDGE)
	kit.box(p+Vector3(0,.66,-.422),Vector3(length,.854,.251),color,Vector3(-.14,0,0))
	for side in [-1,1]:
		kit.pod(p+Vector3(side*(length*.5-.064),.524,0),Vector3(.306,.413,1.08),color)
	for i in 4:
		var at := p+Vector3((i-1.5)*(length-.25)/4.,.367,.081)
		kit.pod(at,Vector3(length*.341,.25,1.06),color)
		kit.pod(at+Vector3(0,.36,-.388),Vector3(length*.318,.746,.255),color,Vector3(-.118,0,0))
		kit.pod(at+Vector3(0,.41,-.251),Vector3(.049,.055,.013),AMBER)
	kit.box(p+Vector3(-length*.316,.665,.004),Vector3(.443,.442,.196),AMBER,Vector3(-.29,.413,.225))


func _switchboard() -> void:
	for origin in [Vector3(15.43,0,2.24),Vector3(5.58,0,1.814)]:
		var large: bool = origin.x>10.
		var count := 3 if large else 1
		for i in count:
			var p: Vector3 = origin+Vector3((i-(count-1)*.5)*.81,0,0)
			kit.box(p+Vector3.UP*.527,Vector3(.788,1.053,.66),DARK)
			for k in 3:
				kit.box(p+Vector3(.002,.229+k*.28,.335),Vector3(.721,.209,.035),IRON)
				for lamp in 4:
					kit.pod(p+Vector3(-.237+.158*lamp,.23+k*.28,.374),Vector3(.083,.073,.042),MINT if k==1 else AMBER,Vector3.ZERO,true)
			for j in 2:
				var t := p+Vector3(0,1.429+j*.741,.04)
				kit.box(t,Vector3(.81,.758,.733),"274559")
				kit.box(t+Vector3(.002,.039,.384),Vector3(.681,.537,.038),"105656",Vector3.ZERO,true)
				for bar in 15:
					var v := .055+.244*absf(sin(bar*.63))
					kit.box(t+Vector3(-.288+.039*bar,.045,.412),Vector3(.021,v,.021),MINT if j==0 else AMBER,Vector3.ZERO,true)
		kit.lamp(origin+Vector3(.08,1.71,1.),"5dfdee",3.168,1.984)
	_sofa(Vector3(13.71,0,6.96),3.21,"c23836")
	_rug(Vector3(13.41,.03,4.717),Vector2(4.44,2.42))
	kit.plant(Vector3(3.29,0,3.67),.89)
	kit.plant(Vector3(7.16,0,7.06),1.22,true)
	# A cable from the breaker above the bench to the old brass light
	# conduit makes restored power visible before reaching the far bay.
	for j in 3:
		kit.line(Vector3(5.36+.137*j,2.398,1.845),Vector3(5.48+.165*j,3.368,1.409),
				.046,[PINK,MINT,AMBER][j],true)
	kit.garland(Vector3(4.22,3.09,2.184),Vector3(8.865,3.085,2.167),.305,8,MINT)
	for j in 8:
		var p := Vector3(4.971+.467*j,.032,5.935)
		kit.box(p,Vector3(.339,.021,.078),MINT,Vector3.ZERO,true)


func _rug(p: Vector3, size: Vector2) -> void:
	for j in 5:
		kit.box(p+Vector3.UP*.003*j,Vector3(size.x-.083*j,.008,size.y-.083*j),["862d2e",AMBER,RED,"ee9a51","a93235"][j])
	for j in 3:
		var point := p+Vector3(size.x*(j-1)*.232,.017,0)
		for k in 4:
			kit.box(point+Vector3.UP*.003*k,Vector3(.55-.119*k,.009,.55-.119*k),[AMBER,RED,"eca04e",DARK][k],Vector3(0,.7854,0))
	for i in 16:
		for side in [-1,1]:
			kit.box(p+Vector3((i-7.5)*(size.x-.17)/16.,0,size.y*.5*side),Vector3(.063,.012,.22),"fed689")


func _garden() -> void:
	for z: float in [2.4,6.5]:
		var p := Vector3(18.86,0,z)
		kit.box(p+Vector3.UP*.28,Vector3(2.64,.56,1.46),"723e31")
		kit.box(p+Vector3.UP*.586,Vector3(2.77,.105,1.55),AMBER)
		kit.box(p+Vector3.UP*.636,Vector3(2.58,.04,1.39),DARK)
		for i in 8: kit.plant(p+Vector3((i%4-1.5)*.58,.61,(i/4-.5)*.55),kit.rng.randf_range(.66,1.32),i%4==0)
		for side in [-1,1]:
			kit.box(p+Vector3(side*1.31,1.26,-.64),Vector3(.091,2.52,.085),IRON)
		kit.box(p+Vector3(0,2.548,-.64),Vector3(2.81,.086,.173),PINK,Vector3.ZERO,true)
		kit.lamp(p+Vector3(0,2.33,-.1),PINK,3.7,2.47)
	for i in 31:
		var p := Vector3(1.24+i*.267,3.948,2.176)
		var count := kit.rng.randi_range(1,7)
		kit.line(p,p-Vector3.UP*.148*count,.023,"27755d")
		for j in count:
			var side := 1 if j%2 else -1
			kit.pod(p+Vector3(.056*side,-.15*j,.05),Vector3(.13,.236,.081),["6ad352","1d9257","e9ba46"][i%3],Vector3(.12,.18,.51*side))
		if i%6==0: kit.pod(p-Vector3.UP*.149*count,Vector3(.162,.183,.16),PINK,Vector3.ZERO,true)
	for p in [Vector3(1.63,0,7.145),Vector3(4.39,0,7.45),Vector3(9.43,0,6.957),Vector3(4.62,0,2.327)]:
		kit.plant(p,1.267)
		kit.plant(p+Vector3(.38,0,.196),.695,true)
	kit.lamp(Vector3(6.34,2.51,1.84),PINK,4.79,1.89)
	if not GameState.owns_furniture("shag_rug"):
		_rug(Vector3(5.86,.017,4.447),Vector2(5.142,2.652))
	for i in 6:
		var pot := Vector3(1.318,3.412,7.386+.532*i)
		kit.pod(pot,Vector3(.482,.283,.428),"a85131")
		kit.line(pot+Vector3.UP*.076,pot+Vector3.UP*.317,.037,IRON)
		for j in 3:
			var leaf := pot+Vector3(.106-j*.067,-.104*j,.13-.134*j)
			kit.pod(leaf,Vector3(.416,.394,.43),"4ea449" if j%2 else "208168")
		kit.pod(pot+Vector3(.183,-.309,.047),Vector3(.115,.21,.174),PINK,Vector3.ZERO,true)


func _bed(p: Vector3) -> void:
	var upgrade := GameState.owns_furniture("smart_bed")
	if not upgrade and tier==0:
		kit.box(p+Vector3.UP*.067,Vector3(1.16,.11,2.073),"625044",Vector3(0,.039,0))
		kit.pod(p+Vector3(.012,.153,.143),Vector3(1.029,.302,1.696),"64716b")
		for i in 12:
			kit.pod(p+Vector3(.013,.169,-.496+i*.121),Vector3(.95,.239,.251),"576864" if i%4 else "65736b",Vector3(0,i*.003,0))
		kit.pod(p+Vector3(.038,.197,-.685),Vector3(.912,.277,.459),"c2a678")
		kit.box(p+Vector3(.925,.203,-.645),Vector3(.642,.41,.573),EDGE)
		var fire := p+Vector3(.935,.689,-.656)
		kit.pod(fire,Vector3(.279,.363,.279),AMBER,Vector3.ZERO,true)
		for dy in [-.185,.184]: kit.box(fire+Vector3.UP*dy,Vector3(.277,.059,.298),DARK)
		kit.lamp(fire+Vector3(.138,.259,.26),"ff8b38",3.813,3.669)
		return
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
	for side in [-1,1]:
		kit.box(p+Vector3(.609*side,.285,.002),Vector3(.285,.55,.609),IRON)
		for drawer in 3:
			kit.box(p+Vector3(.609*side,.097+.159*drawer,.319),Vector3(.232,.139,.035),DARK)
			kit.box(p+Vector3(.609*side,.097+.159*drawer,.349),Vector3(.064,.021,.022),AMBER)
		kit.box(p+Vector3(.349*side,.952,-.091),Vector3(.644,.444,.37),DARK)
		kit.box(p+Vector3(.349*side,.978,.102),Vector3(.569,.342,.03),"142e3a")
	kit.box(p+Vector3(.001,.563,.004),Vector3(1.492,.084,.646),"ac6838")
	kit.box(p+Vector3(0,.538,.328),Vector3(1.424,.033,.021),AMBER,Vector3.ZERO,true)
	kit.pod(p+Vector3(.492,.69,.127),Vector3(.165,.195,.165),"db4232")
	kit.box(p+Vector3(0,.661,.121),Vector3(.526,.025,.173),"294158")
	for j in 3:
		for i in 9:
			kit.box(p+Vector3(-.214+.053*i,.683,.069+.049*j),Vector3(.041,.02,.037),"b4ddcb")
	if GameState.has_computer:
		for j in [-1,1]:
			var q := p+Vector3(j*.349,.975,.131)
			kit.box(q,Vector3(.493,.307,.021),"11253e")
			for i in 6:
				var a := kit.rng.randf_range(.15,.435)
				kit.box(q+Vector3(-.224+a*.5,.104-i*.037,.022),Vector3(a,.012,.012),MINT if i%3 else AMBER,Vector3.ZERO,true)
		kit.lamp(p+Vector3(.01,.962,.336),"36dacd",1.872,1.275)
	kit.box(Vector3(p.x,1.284,1.39),Vector3(2.093,.096,.61),EDGE)
	var cat := Vector3(p.x-.753,1.34,1.495)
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
		var p := Vector3(1.043,y-.868*(i/3),2.487+.818*(i%3))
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

	# Keep milestone colours and saved recordings in the same home as before.
	var earned: Array = GameState.trophies()
	for i in earned.size():
		var prize := Vector3(6.943+.213*i,1.477,1.475)
		kit.box(prize-Vector3.UP*.105,Vector3(.152,.078,.147),EDGE)
		kit.pod(prize,Vector3(.152,.218,.153),TROPHIES.get(earned[i],PAPER),Vector3.ZERO,true)


func _furniture(pieces: Dictionary) -> void:
	for key in pieces:
		var holder: Node3D = pieces[key]
		var p := holder.position
		if key not in ["band_posters","shag_rug","neon_sign"]: Kit.contact(holder,1.28,1.14)
		match key:
			"shag_rug":
				_rug(p+Vector3.UP*.068,Vector2(4.31,2.338))
			"potted_palm":
				kit.plant(p,1.68)
			"band_posters":
				for j in 3:
					kit.print_quad(Print.tile(Print.AfterHours,j+3,3),p+Vector3(.028,1.596-.054*j,.699*j-.498),
							Vector2(.67,1.056),PI*.5)
			"espresso":
				kit.box(p+Vector3.UP*.262,Vector3(.476,.533,.46),EDGE)
				kit.box(p+Vector3.UP*.733,Vector3(.413,.323,.356),RED)
				kit.box(p+Vector3(0,.761,.177),Vector3(.334,.209,.081),DARK)
				kit.pod(p+Vector3(0,.595,.167),Vector3(.163,.19,.146),PAPER)
			"neon_sign":
				kit.box(p+Vector3(0,1.933,.158),Vector3(2.84,.438,.08),DARK)
				var lettering := kit.banner(GameState.handle,p+Vector3(0,1.946,.223),.329,PINK)
				lettering.pixel_size *= minf(1.,2.71/maxf(.1,lettering.get_aabb().size.x))
				kit.lamp(p+Vector3(0,1.946,.332),PINK,2.444,1.318)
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
				kit.print_quad(Print.tile(Print.Neighbors,7,3),p+Vector3(0,1.115,.357),Vector2(.613,.528),0,.87)
				kit.banner("REPLAY",p+Vector3(0,1.462,.398),.135,PAPER)
				for color in [MINT,AMBER]:
					kit.pod(p+Vector3(.158 if color==MINT else -.158,.783,.38),Vector3(.149,.15,.13),color,Vector3.ZERO,true)
			"vpn_rack","server_closet":
				if key=="vpn_rack":
					for i in [-1,1]: kit.line(p+Vector3.UP*1.35,p+Vector3(.26*i,1.844,0),.032,AMBER)
				kit.box(p+Vector3.UP*.73,Vector3(.515,1.46,.601),"172433")
				for i in 8:
					kit.box(p+Vector3(0,.172+i*.15,.307),Vector3(.451,.115,.084),DARK)
					kit.box(p+Vector3(.124,.172+i*.15,.357),Vector3(.097,.029,.045),MINT if i%4 else AMBER,Vector3.ZERO,true)
