extends Node3D
## Little public scenes live beside existing jobs and transit stops. World
## positions are authored per district. These never spend gameplay randomness.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Model := preload("res://scripts/nightline/models.gd")
const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const INK := "111a2c"
const COPPER := "984429"
const STEEL := "445773"
const MINT := "6cffe2"
const ROSE := "ff4075"
const TANGERINE := "ff723b"
const WHITE := "ffdfa7"
const GOLD := "ffbc3d"
const PAINT := ["d75d35","3d7ab4","e24266","188c83","d98320"]
const SHOPS := {
	"plaza":[[25.4,40.5,0],[35.8,20.3,1],[43.9,14.4,2],[63.2,25.4,0],[11.3,24.3,1]],
	"market":[[22.5,16.3,2],[39.3,10.4,1],[52.3,29.7,0],[13.2,34.4,1]],
	"underpass":[[18.5,13.3,0],[7.2,29.9,1],[32.5,19.1,2]],
	"corp_row":[[27.8,16.3,0],[29.8,31.7,1],[54.8,18.3,0],[5.3,10.1,2]],
	"darknet":[[24.1,23.845,2],[37.6,26.8,1],[32.,7.3,0],[6.,9.,0,"COLD BYTES"],[36.,10.,0,"CHARGE"]],
	"corp_datacenter":[[7.,22.,0]],
}
const CYCLES := {
	"plaza":[Vector3(24.2,-28,43.97),Vector3(48.47,11,7.63),Vector3(33.18,-19,17.3),Vector3(5.1,31,26.98)],
	"market":[Vector3(5.48,41,16.8),Vector3(17.7,-8,17.9),Vector3(29.35,-31,5.08),Vector3(47.94,28,34.8)],
	"underpass":[Vector3(21.3,-4,20.17),Vector3(35.,34,5.75),Vector3(38.55,20,24.85)],
	"corp_row":[Vector3(15.63,39,33.2),Vector3(21.51,12,4.49),Vector3(43.27,29,18.73)],
	"darknet":[Vector3(4.,25,24.5),Vector3(31.3,-7,37.9),Vector3(38.94,32,14.91)],
}
var _district: Node3D
var _idle: Array[AnimationPlayer] = []
var _musicians: Array[Node3D] = []
var _lobes: Array[Node3D] = []
var _gig: Area3D
var _marquee: Node3D
var _regular_music := ""
var _craft: Node3D
var _clock := 0.


func install(district: Node3D, zone: String) -> void:
	_district = district
	name = "StreetCorners"
	district.add_child(self)
	var index := 0
	for loc in CYCLES.get(zone,[]):
		_moped(loc,PAINT[index%5],index%2==0)
		index += 1
	for site in SHOPS.get(zone,[]):
		_cabinet(Vector2(site[0],site[1]),site[2],site[3] if site.size()>3 else "")
	match zone:
		"plaza":
			_busker(Vector2(32.,25.78),3)
			_supper(Vector2(15.2,14.5),TANGERINE)
			_supper(Vector2(48.6,35.9),MINT)
			_mural(Vector2(15.3,32.27),5)
			_mural(Vector2(56.3,14.92),3)
			_station_queue(Vector2(27.27,42.71))
		"market":
			_supper(Vector2(32.8,11.86),ROSE)
			_supper(Vector2(55.,24.75),TANGERINE)
			_station_queue(Vector2(21.06,9.33))
			_mural(Vector2(36.8,34.84),5)
			_mural(Vector2(15.3,23.42),3)
		"underpass":
			_mural(Vector2(25.46,13.125),4)
			_supper(Vector2(19.2,20.97),GOLD)
			_mural(Vector2(9.72,17.63),5)
			_station_queue(Vector2(29.98,7.22))
		"corp_row":
			_supper(Vector2(19.24,25.13),MINT)
			_station_queue(Vector2(6.7,30.18))
			_mural(Vector2(40.44,26.17),4)
			_courier(Vector2(28.2,21.13))
		"corp_datacenter":
			_courier(Vector2(14.55,22.74))
		"darknet":
			_busker(Vector2(26.,14.39),4)
			_supper(Vector2(19.84,8.48),ROSE)
			_mural(Vector2(22.27,25.35),3)
		"drowned_quarter":
			_skiff(Vector2(25.7,22.61))
			_skiff(Vector2(10.47,8.68))
	if not _idle.is_empty():
		GameState.stats_changed.connect(_motion)
		_motion()
	if _musicians.is_empty() and not _craft: set_process(false)


func _motion() -> void:
	# Diners and people waiting for the bus also have an autoplay idle.
	# The setting can change without loading a new neighborhood.
	for clip in _idle:
		clip.speed_scale = 0. if GameState.reduced_motion else 1.


func _place(title: String, p: Vector2, yaw: float, size := Vector3.ZERO) -> Node3D:
	var root := Node3D.new()
	root.name = title
	root.position = Vector3(p.x,0,p.y)
	root.rotation.y = deg_to_rad(yaw)
	add_child(root)
	if size != Vector3.ZERO:
		var body := StaticBody3D.new()
		var hit := CollisionShape3D.new()
		hit.shape = BoxShape3D.new()
		hit.shape.size = size
		body.position.y = size.y*.5
		body.add_child(hit)
		root.add_child(body)
		Kit.contact(root,size.x*1.52,size.z*1.93)
	return root


func _person(parent: Node3D, at: Vector3, yaw: float, look: String) -> Node3D:
	var actor: Node3D = load(_district.CITIZEN_SCENE).instantiate()
	parent.add_child(actor)
	actor.position = at
	actor.rotation.y = yaw
	actor.scale *= 1.03
	Wardrobe.dress(actor,look)
	_idle.append(actor.get_node("AnimationPlayer"))
	return actor


static func paint_machine(k: Kit, p: Vector3, which: int, live := true) -> void:
	var primary: String = ["185e69","89422b","cf3860"][which]
	var light: String = ["ff7087","ffb343","85ffd9"][which]
	k.box(p+Vector3.UP*.988,Vector3(1.24,1.976,.771),primary)
	k.box(p+Vector3(0,1.015,.39),Vector3(1.216,1.889,.036),INK)
	k.print_quad(Print.tile(Print.AfterHours,which,3),p+Vector3(0,1.024,.413),
			Vector2(1.152,1.811),0,1. if live else .42)
	for side in [-1,1]:
		k.box(p+Vector3(side*.594,1.037,.419),Vector3(.028,1.835,.027),light if live else STEEL,Vector3.ZERO,live)
		k.box(p+Vector3(side*.457,.074,0),Vector3(.18,.144,.546),INK)
		for j in 6:
			k.box(p+Vector3(side*.626,.239+.064*j,0),Vector3(.033,.039,.461),INK)
	k.box(p+Vector3(0,1.975,.013),Vector3(1.31,.119,.841),STEEL)
	k.box(p+Vector3(0,1.951,.435),Vector3(1.173,.041,.045),light if live else INK,Vector3.ZERO,live)
	if which==2:
		k.box(p+Vector3(0,.541,.498),Vector3(1.19,.084,.257),primary)
		k.pod(p+Vector3(-.328,.697,.546),Vector3(.119,.122,.123),ROSE)
		k.box(p+Vector3(-.328,.627,.546),Vector3(.04,.121,.04),STEEL)
		for j in 3:
			k.pod(p+Vector3(.117+.13*j,.593,.531),Vector3(.11,.061,.101),GOLD if j==0 else MINT,Vector3.ZERO,true)


func _cabinet(pos: Vector2, kind: int, title := "") -> void:
	var root := _place("Cabinet",pos,42.,Vector3(1.25,1.98,.792))
	root.add_to_group("street_cabinet")
	var art := Node3D.new()
	root.add_child(art)
	var k := Kit.new(art)
	paint_machine(k,Vector3.ZERO,kind)
	if title!="":
		k.box(Vector3(0,2.117,.261),Vector3(1.285,.231,.14),INK)
		k.banner(title,Vector3(0,2.129,.335),.176,MINT)
		k.lamp(Vector3(0,1.261,.527),ROSE,2.86,.77)
	k.finish()
	Sightlines.mark_box(art,Vector3(1.24,2.1,.892))
	var face: Area3D
	if kind==2:
		face = _district._interact(root,"Peek at the prizes",Vector3(1.25,1.8,.72),_prizes)
	else:
		var meal := "Peach soda" if kind==0 else "Hot noodles"
		var cost := 5 if kind==0 else 10
		var restore := 1 if kind==0 else 3
		face = _district._interact(root,"%s · $%d  +%d energy" % [meal,cost,restore],Vector3(1.24,1.8,.72),
				GameState.buy_meal.bind(meal,cost,restore,"dispense"))
	face.set_meta("approach",root.global_basis.z*1.126)
	face.tap_surfaces(art,[AABB(Vector3(-.64,0,-.41),Vector3(1.28,2.03,.916))])


func _prizes() -> void:
	if GameState.line_projects.has("darknet"):
		_district.main.open_arcade()
	else:
		_district.main.hud.show_dialog(["Every plush in the machine is a cat. One has a little orange collar. A sticker reads “Play One Credit when the Darknet Café arcade reopens.”"])


func _moped(loc: Vector3, paint: String, delivery: bool) -> void:
	var root := _place("Scooter",Vector2(loc.x,loc.z),loc.y,Vector3(1.92,.86,.54))
	var k := Kit.new(root)
	for side in [-1,1]:
		var axle := Vector3(.704*side,.353,0)
		for j in 18:
			var a := j*TAU/18.
			var b := a+TAU/18.
			var p := Vector3(cos(a),sin(a),0)
			var q := Vector3(cos(b),sin(b),0)
			k.line(axle+p*.284,axle+q*.284,.126,INK)
			k.line(axle+p*.21,axle+q*.21,.043,MINT,side<0)
			if j%3==0:
				k.line(axle,axle+p*.193,.028,STEEL)
			if j<8: k.line(axle+p*.363,axle+q*.363,.073,paint)
		k.pod(axle,Vector3(.191,.183,.22),STEEL)
	k.line(Vector3(.706,.358,.105),Vector3(.46,1.116,.104),.082,STEEL)
	k.line(Vector3(-.69,.363,.102),Vector3(-.164,.4,.102),.09,STEEL)
	k.line(Vector3(.507,.968,0),Vector3(.346,.367,0),.208,paint)
	Model.block(root,Vector3(.011,.379,.003),Vector3(.833,.164,.441),paint,.061)
	Model.block(root,Vector3(-.329,.603,0),Vector3(.816,.34,.489),paint,.121)
	Model.block(root,Vector3(-.323,.82,.001),Vector3(.787,.143,.457),INK,.07)
	k.box(Vector3(.483,1.133,0),Vector3(.127,.055,.767),INK)
	k.pod(Vector3(.596,1.018,.0),Vector3(.205,.194,.298),WHITE,Vector3.ZERO,true)
	k.pod(Vector3(-.745,.742,0),Vector3(.083,.108,.223),ROSE,Vector3.ZERO,true)
	for j in [-1,1]:
		k.line(Vector3(.498,1.157,.191*j),Vector3(.593,1.332,.323*j),.027,STEEL)
		k.pod(Vector3(.594,1.338,.324*j),Vector3(.105,.109,.154),INK)
	if delivery:
		Model.block(root,Vector3(-.762,1.091,0),Vector3(.63,.482,.631),GOLD,.071)
		k.box(Vector3(-.759,1.215,0),Vector3(.653,.083,.659),INK)
		k.box(Vector3(-.792,1.056,.322),Vector3(.392,.081,.017),WHITE,Vector3.ZERO,true)
	else:
		k.pod(Vector3(-.421,1.071,.012),Vector3(.473,.437,.415),GOLD)
		k.pod(Vector3(-.301,1.089,.018),Vector3(.336,.204,.428),INK)
	k.finish()


func _mural(pos: Vector2, art: int) -> void:
	var root := _place("Flyposters",pos,37.,Vector3(3.57,2.38,.344))
	var art_wall := Node3D.new()
	root.add_child(art_wall)
	var k := Kit.new(art_wall)
	k.box(Vector3(0,1.271,0),Vector3(3.73,2.542,.255),STEEL)
	for j in 18:
		k.box(Vector3(j*.208-1.773,1.262,.154),Vector3(.083,2.52,.083),INK)
	for j in 3:
		var ad := Print.tile(Print.AfterHours,3+(art+j-3)%3,3)
		var paper := k.print_quad(ad,Vector3(-1.166+j*1.164,1.424+.124*j,.225+.023*j),
				Vector2(1.186,1.748),0,.87)
		paper.rotation.z = .092-.086*j
	k.box(Vector3(0,2.577,0),Vector3(3.906,.153,.52),INK)
	k.box(Vector3(0,2.53,.252),Vector3(3.723,.054,.053),GOLD,Vector3.ZERO,true)
	for j in 5:
		var paint: String = PAINT[j]
		k.box(Vector3(1.093+j*.129,.19,.346),Vector3(.106,.35,.108),paint)
		k.box(Vector3(1.093+j*.129,.372,.346),Vector3(.089,.037,.089),WHITE)
	k.finish()
	Sightlines.mark_box(art_wall,Vector3(3.68,2.61,.44))


func _supper(pos: Vector2, tint: String) -> void:
	# Round corner tables, folding stools, chopsticks and one shared parasol.
	var root := _place("Supper",pos,38.,Vector3(2.28,.815,1.127))
	var k := Kit.new(root)
	k.pod(Vector3.UP*.096,Vector3(.911,.138,.903),STEEL)
	k.box(Vector3.UP*.395,Vector3(.106,.821,.106),STEEL)
	k.pod(Vector3.UP*.696,Vector3(1.519,.142,1.514),tint)
	k.pod(Vector3.UP*.748,Vector3(1.458,.067,1.451),"ad623b")
	for j in [-1,1]:
		var p := Vector3(j*.44,.797,.026)
		k.pod(p+Vector3.UP*.071,Vector3(.382,.199,.386),WHITE)
		k.pod(p+Vector3.UP*.139,Vector3(.336,.099,.346),TANGERINE)
		for i in 2:
			k.line(p+Vector3(0,.177,.054*i),p+Vector3(.184*j,.427,.054*i),.019,WHITE)
		k.pod(Vector3(j*.961,.281,0),Vector3(.529,.131,.495),tint)
		k.box(Vector3(j*.961,.137,0),Vector3(.108,.264,.108),STEEL)
		var patron := _person(root,Vector3(j*1.03,0,.03),-PI*.44*j,"patron" if j<0 else "rider")
		patron.position.y = .066
		for leg in ["LegL","LegR"]:
			patron.get_node(leg).rotation.x = -1.32
		var table: Area3D = _district._interact(patron,"Greet a diner",Vector3(.643,1.38,.614),_supper_chat.bind(j))
		table.add_to_group("passer_by")
	k.finish()
	var top := Node3D.new()
	root.add_child(top)
	top.position = Vector3(0,2.488,-.629)
	var canopy := Kit.new(top)
	canopy.line(Vector3(0,-2.49,0),Vector3(0,.097,0),.052,STEEL)
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		var theta := TAU*i/12.
		var paint := Color(WHITE if i%3==0 else tint)
		var axis := Vector3(sin(theta),0,cos(theta))
		var tip := axis*1.614-Vector3.UP*.524
		var mid := axis*1.02-Vector3.UP*.218
		canopy.line(Vector3.ZERO,mid,.027,WHITE)
		canopy.line(mid,tip,.027,WHITE)
		canopy.pod(tip,Vector3.ONE*.065,GOLD)
		# Each piece of fabric dips between its two spokes. Join the
		# scalloped valance to the same edge so the table stays in shade.
		var offset := i*16
		cloth.set_color(paint)
		for j in 5:
			var a := theta+TAU*j/48.
			var v := Vector3(sin(a),0,cos(a))
			var hem := sin(j*.25*PI)
			var rim := v*(1.614-.042*hem)-Vector3.UP*(.524+.062*hem)
			cloth.set_normal((Vector3.UP+v*.268).normalized())
			cloth.add_vertex(v*1.02-Vector3.UP*(.218+.054*hem))
			cloth.add_vertex(rim)
			cloth.set_normal(v)
			cloth.add_vertex(rim-Vector3.UP*(.046+.13*hem))
		cloth.set_normal(Vector3.UP)
		cloth.add_vertex(Vector3.ZERO)
		for j in 4:
			var n := offset+3*j
			for index in [offset+15,n,n+3,n,n+1,n+4,n,n+4,n+3,n+1,n+2,n+5,n+1,n+5,n+4]:
				cloth.add_index(index)
	var awning := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth.set_material(material)
	awning.mesh = cloth.commit()
	top.add_child(awning)
	canopy.pod(Vector3.UP*.077,Vector3(.241,.162,.241),GOLD)
	canopy.finish()
	Sightlines.mark(top,1.64,2.62,1.879)


func _supper_chat(side: int) -> void:
	var quote := "You’ve got to eat the crispy bits first. Otherwise they sink." if side==1 else "My last train left years ago. I stayed for the noodles."
	_district.main.hud.show_dialog([quote])


func _station_queue(pos: Vector2) -> void:
	var root := _place("Waiting",pos,39.)
	for i in 3:
		var passenger := _person(root,Vector3(i*.669,0,.117*absf(1.-i)),.342-.462*i,["patron","rider","regular"][i])
		var k := Kit.new(passenger)
		k.box(Vector3(.315,.43,.031),Vector3(.266,.53,.296),PAINT[i])
		k.line(Vector3(.277,.693,.027),Vector3(.277,.769,.027),.041,STEEL)
		k.box(Vector3(.315,.452,.183),Vector3(.256,.068,.018),WHITE)
		k.finish()
		var area: Area3D = _district._interact(passenger,"Greet a commuter",Vector3(.61,1.32,.56),_queue_chat.bind(i))
		area.add_to_group("passer_by")


func _queue_chat(i: int) -> void:
	var line: String = ["My pass still says Platform 4B. I like to think they might reopen it one day.",
		"If you hear a bell, follow the cat. She knows every station.",
		"I keep a seat for my brother. Just in case."][i]
	if i==0 and GameState.platform_stage()>0:
		line = "They said someone turned the lights on down at 4B. You can see them from the stairs."
	_district.main.hud.show_dialog([line])


func _busker(pos: Vector2, image: int) -> void:
	var root := _place("Live",pos,41.,Vector3(3.488,.647,1.31))
	var k := Kit.new(root)
	k.box(Vector3.UP*.092,Vector3(3.71,.172,1.471),INK)
	k.box(Vector3(0,.154,.734),Vector3(3.669,.053,.041),ROSE,Vector3.ZERO,true)
	for j in [-1,1]:
		var x: float = j*1.319
		k.box(Vector3(x,.81,-.154),Vector3(.774,1.295,.62),INK)
		for y in [.532,1.162]:
			k.pod(Vector3(x,y,.173),Vector3(.566,.566,.117),ROSE)
			k.pod(Vector3(x,y,.2),Vector3(.461,.46,.12),INK)
			k.pod(Vector3(x,y,.24),Vector3(.147,.149,.119),GOLD)
		k.box(Vector3(x,1.493,-.152),Vector3(.767,.063,.563),ROSE,Vector3.ZERO,true)
	var performer := _person(root,Vector3(0,.174,.0),.062,"player_band")
	_musicians.append(performer)
	var guitar := Kit.new(performer.get_node("Body"))
	guitar.pod(Vector3(-.171,-.062,.319),Vector3(.457,.437,.149),TANGERINE)
	guitar.pod(Vector3(.047,-.021,.319),Vector3(.228,.317,.143),TANGERINE)
	guitar.line(Vector3(-.183,-.098,.375),Vector3(.678,.241,.374),.092,INK)
	guitar.line(Vector3(-.183,-.066,.432),Vector3(.678,.272,.431),.012,WHITE)
	guitar.box(Vector3(.685,.238,.391),Vector3(.212,.108,.103),GOLD,Vector3(0,0,.389))
	guitar.finish()
	k.print_quad(Print.tile(Print.AfterHours,image,3),Vector3(0,1.412,-.526),Vector2(1.911,2.597),0,.763)
	k.lamp(Vector3(-1.14,1.532,1.),"ff547c",3.9,1.937)
	for i in 12:
		var meter := Node3D.new()
		root.add_child(meter)
		meter.position = Vector3((i-5.5)*.136,.186,.615)
		var bar := Kit.new(meter)
		bar.box(Vector3.UP*.179,Vector3(.078,.352,.039),MINT if i%2 else ROSE,Vector3.ZERO,true)
		bar.finish()
		_lobes.append(meter)
	k.finish()
	root.set_meta("waypoint","live_set")
	_marquee = Node3D.new()
	root.add_child(_marquee)
	_marquee.position = Vector3(0,2.669,-.419)
	_marquee.hide()
	var sign := Kit.new(_marquee)
	sign.box(Vector3.ZERO,Vector3(2.04,.449,.096),INK)
	sign.box(Vector3(0,-.183,.058),Vector3(1.94,.035,.038),ROSE,Vector3.ZERO,true)
	sign.banner("LIVE WIRE",Vector3(0,.026,.067),.329,MINT)
	sign.finish()
	_gig = _district._interact(root,"Talk to the guitarist",Vector3(3.52,1.68,1.37),_band_chat)
	_gig.set_meta("approach",root.global_basis.z*1.387)
	_gig.tap_surfaces(root,[AABB(Vector3(-1.75,0,-.627),Vector3(3.5,1.616,1.341)),
			AABB(Vector3(-.996,1.61,-.614),Vector3(1.992,1.181,.312))])


func _band_chat() -> void:
	if _marquee.visible:
		Audio.music(_regular_music)
		_marquee.hide()
		_gig.prompt_text = "Talk to the guitarist"
		_district.main.player.refresh_prompt()
		return
	var line := "Every station has its own sound. Try playing that first note from the Market down in the tunnels. Hear the difference?"
	_district.main.hud.show_confirm_dialog([line+"\n\nWant a song for the walk?"],"Play Live Wire","Later",_play_set)


func _play_set() -> void:
	_regular_music = Audio.current_track()
	Audio.music("live_wire",true)
	_marquee.show()
	_gig.prompt_text = "Stop live set"
	_district.main.player.refresh_prompt()


func _courier(pos: Vector2) -> void:
	_craft = _place("ServiceBot",pos,45.)
	_craft.position.y = 1.36
	var k := Kit.new(_craft)
	k.pod(Vector3.ZERO,Vector3(.73,.569,.553),WHITE)
	k.pod(Vector3(0,.054,.143),Vector3(.689,.403,.418),INK)
	for side in [-1,1]:
		k.box(Vector3(.122*side,.045,.346),Vector3(.056,.123,.039),MINT,Vector3.ZERO,true)
		k.line(Vector3(.242*side,.059,.013),Vector3(.626*side,.294,.015),.083,STEEL)
		k.pod(Vector3(.601*side,.305,.015),Vector3(.463,.164,.511),STEEL)
		k.pod(Vector3(.601*side,.291,.015),Vector3(.491,.034,.538),MINT,Vector3.ZERO,true)
		k.line(Vector3(.22*side,-.212,.0),Vector3(.279*side,-.513,.037),.059,STEEL)
	k.box(Vector3(.0,-.469,0),Vector3(.551,.363,.421),TANGERINE)
	k.box(Vector3(.0,-.385,0),Vector3(.566,.054,.429),GOLD)
	k.finish()
	var bay := _place("DeliveryRoute",pos,45.)
	_district._interact(bay,"Check the courier",Vector3(1.,1.95,.827),_courier_chat)


func _courier_chat() -> void:
	_district.main.hud.show_dialog(["Parcel for Floor 00. The little courier keeps asking the lift for a button that isn’t there."])


func _skiff(pos: Vector2) -> void:
	var boat := _place("Mooring",pos,11.)
	var k := Kit.new(boat)
	k.pod(Vector3(0,.054,0),Vector3(5.346,.923,1.717),COPPER)
	k.pod(Vector3(0,.26,.016),Vector3(5.198,.557,1.691),GOLD)
	k.pod(Vector3(0,.361,.024),Vector3(4.79,.356,1.454),INK)
	for n in 3:
		k.box(Vector3(-.361+n*.794,.561,0),Vector3(.361,.112,1.206),"855339")
	for side in [-1,1]:
		k.box(Vector3(-1.089,.878,.362*side),Vector3(.064,1.198,.057),STEEL)
	k.box(Vector3(-1.087,1.496,.01),Vector3(1.22,.138,1.09),TANGERINE)
	k.pod(Vector3(-1.089,1.71,0),Vector3(.155,.295,.165),GOLD,Vector3.ZERO,true)
	k.box(Vector3(1.067,.822,0),Vector3(.746,.449,.667),"21687a")
	k.box(Vector3(1.067,1.072,.0),Vector3(.778,.092,.683),MINT,Vector3.ZERO,true)
	k.line(Vector3(1.983,.356,0),Vector3(3.236,.134,.348),.041,"b58251")
	k.finish()


func _process(delta: float) -> void:
	if GameState.reduced_motion: return
	_clock += delta
	var phase := Audio.record_beat()*PI if _marquee and _marquee.visible else _clock*4.45
	for player in _musicians:
		player.rotation.z = .089*sin(phase)
		player.get_node("Body/ArmL").rotation.x = -1.12-.349*sin(phase*2.)
		player.get_node("Body/ArmR").rotation.x = -1.19
	for i in _lobes.size():
		_lobes[i].scale.y = .247+absf(sin(i*.761+phase))
	if _craft:
		_craft.position.y = 1.483+.149*sin(_clock*2.39)
		_craft.rotation.z = .131*sin(_clock*1.19)
		_craft.rotation.y = .779+.642*sin(_clock*1.33)
