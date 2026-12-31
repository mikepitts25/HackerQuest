extends "res://scripts/iso/district_3d.gd"
## An old ferry transmitter above the bay. Flower beds double as windbreaks
## and the mooring wires lead the eye from the paper ray to its rigger.
const Street := preload("res://scripts/nightline/tide/street.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Ray := preload("res://scripts/nightline/tide/ray.gd")
const CENTER := Vector2(8.7,8.7)
const INK := "10293a"
const COPPER := "b45b34"
const METAL := "547788"
const CYAN := "5dffec"
const ROSE := "ff457b"
const GOLD := "ffb938"
const LEMON := "ffe69a"
var _shade := ShaderMaterial.new()
var _facade := ShaderMaterial.new()
var _manta := Ray.new()
var _antennas: Array[Node3D] = []
var _bulbs: MultiMesh
var _wind := .0
var _shared := false


func _build() -> void:
	area_size = CENTER*2.
	ambient_life_enabled = false
	_skyline()
	_garden()
	_workshop()
	_aerial()
	_exit("Low Tide",Vector2(.94,12.41),"low_tide","from_kite_pier",90)
	_mark("fast_travel",CENTER+Vector2(.11,.29))
	_mark("from_low_tide",Vector2(3.38,12.41))
	GameState.stats_changed.connect(_refresh)
	_refresh()


func _skyline() -> void:
	var water := preload("res://scripts/nightline/basin.gd").new()
	water.install(self,Vector2(-66.,-66.),Vector2(136,136),false)
	water.position.y = -10.43
	# All towers share a single window material, irrespective of floor count.
	var buildings := MultiMesh.new()
	var boxes := BoxMesh.new()
	_facade.shader = preload("res://assets/nightline/tide/skyline.gdshader")
	boxes.material = _facade
	buildings.transform_format = MultiMesh.TRANSFORM_3D
	buildings.mesh = boxes
	var instances := MultiMeshInstance3D.new()
	instances.name = "Harbour"
	instances.multimesh = buildings
	instances.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instances)
	var k := Kit.new(self,471)
	var blocks: Array[Transform3D] = []
	for row in 4:
		for col in 18:
			var width := k.rng.randf_range(1.43,3.54)
			var lateral := -34.+col*4.06+k.rng.randf_range(-.59,.59)
			var distance := -9.83-row*5.45+k.rng.randf_range(-1.,1.)
			var top := k.rng.randf_range(-9.24,-3.891)+1.61*row
			if row==0 and absf(lateral)<5.97: top = -9.83
			var foot := Vector3((distance+lateral)*.7071,-10.51,(distance-lateral)*.7071)
			var span := Vector3(width,10.51+top,width*.846)
			var position3 := foot+Vector3.UP*span.y
			blocks.append(Transform3D(Basis.from_scale(span),foot+Vector3.UP*span.y*.5))
			k.box(position3,Vector3(width*1.03,.099,width*.883),"205069" if row<2 else "266281")
			if col%3:
				k.box(position3+Vector3.UP*.082,Vector3(width*.79,.158,width*.7),INK)
				k.box(position3+Vector3.UP*.189,Vector3(width*.73,.061,width*.61),METAL)
				var high := k.rng.randf_range(.41,2.38)
				k.line(position3,position3+Vector3.UP*high,.058,INK)
				k.pod(position3+Vector3.UP*high,Vector3.ONE*.138,ROSE if col%2 else CYAN,Vector3.ZERO,true)
			if row<2:
				var p := position3+Vector3(width*.5,-.281,0.)
				k.line(p,p+Vector3.DOWN*span.y*.69,.086,CYAN if col%2 else GOLD,true)
				k.line(position3+Vector3(-width*.5,-.156,width*.423),position3+Vector3(width*.5,-.156,width*.423),.044,CYAN,true)
	for side in 2:
		for i in 12:
			var at := Vector3(-3.23-i*.23,0,9.3+i*3.1)
			if side: at = Vector3(at.z,0,at.x)
			var top := k.rng.randf_range(-8.99,-1.219)
			var location := at+Vector3.UP*top
			var size := Vector3(2.87,top+10.58,2.4)
			blocks.append(Transform3D(Basis.from_scale(size),location-Vector3.UP*size.y*.5))
			k.box(location+Vector3(.171,.15,-.112),Vector3(1.646,.31,1.18),METAL)
			k.box(location+Vector3(0,0,1.206),Vector3(2.81,.076,.084),GOLD if i%2 else CYAN,Vector3.ZERO,true)
	buildings.instance_count = blocks.size()
	for i in blocks.size(): buildings.set_instance_transform(i,blocks[i])
	k.finish()


func _garden() -> void:
	var ground := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = area_size
	_shade.shader = preload("res://assets/nightline/tide/roof.gdshader")
	floor_mesh.material = _shade
	ground.mesh = floor_mesh
	ground.position = Vector3(CENTER.x,0,CENTER.y)
	add_child(ground)
	var k := Kit.new(self,506)
	k.box(Vector3(CENTER.x,-5.27,CENTER.y),Vector3(area_size.x,10.52,area_size.y),INK)
	for side in 4:
		var at := Vector3(0,.0,0)
		var heading := Vector3.BACK if side%2 else Vector3.RIGHT
		if side>1: at = (Vector3.RIGHT if side%2 else Vector3.BACK)*area_size.x
		var end := at+heading*area_size.x
		var front := side>1
		var h := .584 if front else 1.032
		Street.solid(self,Vector3(17.4,1.,.254) if side%2==0 else Vector3(.254,1.,17.4),(at+end)*.5)
		for j in 17:
			var p := at.lerp(end,j/16.)
			k.line(p,p+Vector3.UP*h,.086,INK)
			k.pod(p+Vector3.UP*h,Vector3.ONE*.129,GOLD if j%4 else CYAN,Vector3.ZERO,true)
		for y in [.062,h*.45,h]:
			k.line(at+Vector3.UP*y,end+Vector3.UP*y,.082 if y==h else .044,METAL)
		for y in [-.29,-3.88,-7.46]:
			k.line(at+Vector3.UP*y,end+Vector3.UP*y,.155,STEEL_RIM)
			k.line(at+Vector3.UP*(y-.132),end+Vector3.UP*(y-.132),.079,CYAN,true)
	# Pools of colour and a few taller trees between the satellite platforms.
	for garden in [[2.3,3.6,4.14,1.34],[3.55,6.925,3.35,.49],[8.49,1.74,3.464,-.25],
			[13.12,7.59,3.56,-.44],[6.36,12.75,3.868,.91],[13.93,11.114,3.07,1.26],
			[10.,15.62,2.4,.15],[16.19,3.795,3.98,PI*.5],[2.,16.22,2.75,.13]]:
		_flowers(Vector2(garden[0],garden[1]),garden[2],garden[3])
	for tree in [Vector3(1.,.0,6.444),Vector3(16.561,0.,10.634),Vector3(8.71,0.,1.149),Vector3(1.,0.,16.16)]:
		var pot := Street.anchor(self,"GardenTree",Vector2(tree.x,tree.z))
		var leaves := Kit.new(pot,hash(tree))
		leaves.tree(Vector3.ZERO,.934)
		leaves.finish()
		Sightlines.mark(pot,1.38,2.911)
		_collider(Vector2(tree.x,tree.z),Vector3(.545,1.469,.545))
	for lamp in [Vector3(1.,0.,1.),Vector3(6.,0.,1.),Vector3(1.,0.,7.53),Vector3(14.708,0.,7.37),Vector3(16.062,0.,13.484)]:
		k.line(lamp,lamp+Vector3.UP*2.235,.077,INK)
		k.pod(lamp+Vector3.UP*2.239,Vector3(.213,.361,.216),LEMON,Vector3.ZERO,true)
	k.garland(Vector3(1.,2.185,1.),Vector3(6.,2.185,1.),.648,11,LEMON)
	k.garland(Vector3(1.,2.185,1.),Vector3(1.,2.185,7.53),.737,13,LEMON)
	k.garland(Vector3(14.708,2.185,7.37),Vector3(16.062,2.185,13.484),.714,12,LEMON)
	k.lamp(Vector3(2.53,1.852,4.77),GOLD,5.6,1.666)
	k.lamp(Vector3(11.98,1.861,6.22),CYAN,4.45,1.37)
	k.lamp(Vector3(6.88,1.705,12.546),ROSE,4.6,1.384)
	k.finish()
	_bay_lights()


const STEEL_RIM := "2b4d60"


func _flowers(p: Vector2, width: float, yaw: float) -> void:
	var bed := Street.anchor(self,"RoofGarden",p,yaw)
	Street.solid(bed,Vector3(width,.626,.894))
	var k := Kit.new(bed,hash(p))
	k.box(Vector3(0,.326,0),Vector3(width,.632,.929),"543942")
	for j in 3:
		k.box(Vector3(0,.155+.188*j,.473),Vector3(width,.167,.077),["a05b3e","834337","a7563b"][j])
	for s in [-1,1]:
		k.box(Vector3((width*.5-.088)*s,.357,0),Vector3(.109,.721,1.07),METAL)
		k.box(Vector3(0,.679,.452*s),Vector3(width+.033,.085,.103),COPPER)
	for i in ceili(width*3.7):
		var x := k.rng.randf_range(-width*.47,width*.47)
		var base := Vector3(x,.548,k.rng.randf_range(-.373,.378))
		var h := k.rng.randf_range(.357,.868)
		k.plant(base,h*.84)
		var head := base+Vector3(0,h,.0)
		k.line(base,head,.023,"237258")
		var hue: String = [LEMON,ROSE,"e85325","ca91ff","fff0e7"][k.rng.randi()%5]
		var size := k.rng.randf_range(.077,.151)
		for j in 5:
			var a := TAU*j/5.+i*.63
			k.pod(head+Vector3(sin(a),cos(a),-cos(a))*.63*size,Vector3(size*.74,size*1.13,size*.96),hue,Vector3(-.576,0,-a),j%3==0)
		k.pod(head+Vector3(.0,.043,.039),Vector3.ONE*.093,GOLD,Vector3.ZERO,true)
	for i in 5:
		var path := Vector3(k.rng.randf_range(-width*.45,width*.45),.724,.545)
		for j in k.rng.randi_range(2,7):
			k.pod(path,Vector3(.17,.198,.07),"218a55" if j%2 else "72a842",Vector3(.238,0,.58 if j%2 else -.584))
			path += Vector3(.054*sin(j*2.46),-.116,.005)
	# Over two thousand leaves and petals occupy just a few pixels each.
	k.finish(true)


func _workshop() -> void:
	var bench := Street.anchor(self,"KiteReel",Vector2(6.13,6.12))
	var k := Kit.new(bench,164)
	k.box(Vector3(-.896,.53,-.351),Vector3(1.133,1.027,.743),INK)
	k.box(Vector3(-.896,.23,.041),Vector3(1.12,.071,.061),CYAN,Vector3.ZERO,true)
	k.box(Vector3(-.896,.551,.043),Vector3(1.063,.337,.059),"315368")
	k.banner("KITE   /   44",Vector3(-.896,.567,.097),.138,LEMON)
	for s in [-1,1]:
		k.box(Vector3(-.896+.426*s,1.223,-.346),Vector3(.099,.693,.336),COPPER)
		k.pod(Vector3(-.896+.394*s,1.537,-.356),Vector3(.111,.74,.745),METAL)
	for j in 10:
		k.pod(Vector3(-1.215+.071*j,1.521,-.356),Vector3(.154,.543,.541),GOLD if j%3 else LEMON)
	k.lamp(Vector3(-.151,2.42,.236),GOLD,4.98,1.72)
	k.finish()
	Street.solid(bench,Vector3(1.047,1.4,.696),Vector3(-.891,0,-.335))
	Street.resident(bench,"sena",Vector3(.0,0.,-.169),.139)
	Street.contact(self,bench,"sena","Sena’s garden","The kite rigger is listening to the ferry radio.")
	_manta.fly(self,Vector3(5.193,4.735,3.986),6.202,.703)
	var reel := bench.to_global(Vector3(-.876,1.692,-.356))
	var tether := Kit.new(self)
	for s in [-1,1]:
		var pin := _manta.to_global(Vector3(.451*s,.051,0))
		tether.line(reel,pin,.0127,"ffb745",true)
	tether.finish()


func _aerial() -> void:
	var station := Street.anchor(self,"FerryArray",Vector2(11.794,4.281))
	var k := Kit.new(station,823)
	Street.solid(station,Vector3(3.99,1.,1.25),Vector3(0,0,-.599))
	for j in 3:
		var x := (j-1)*1.431
		var h := 2.691 if j==1 else 1.937
		k.box(Vector3(x,.337,-.667),Vector3(1.081,.673,.97),METAL)
		k.box(Vector3(x,.385,-.151),Vector3(.888,.457,.113),INK)
		for i in 5:
			k.box(Vector3(x-.306+i*.156,.336,-.078),Vector3(.084,.166,.057),CYAN if i<=j+1 else METAL,Vector3.ZERO,i<=j+1)
		k.line(Vector3(x,.59,-.691),Vector3(x,h,-.691),.111,INK)
		k.line(Vector3(x+.423,.576,-.82),Vector3(x,h,-.671),.072,COPPER)
		k.line(Vector3(x-.423,.576,-.822),Vector3(x,h,-.67),.063,METAL)
		var dish := Street.anchor(station,"Dish"+str(j),Vector2(x,-.69),-.22+j*.24)
		dish.position.y = h
		_dish(dish,j)
		_antennas.append(dish)
	k.box(Vector3(0,.847,.008),Vector3(2.266,.493,.214),INK)
	k.banner("BAY   /   FM",Vector3(0,.868,.13),.291,CYAN)
	k.finish()
	var area := Street.contact(self,station,"array","Ferry aerial","Three dishes keep the old return channel open.",Vector3(3.826,1.71,1.32))
	area.tap_surfaces(station,[AABB(Vector3(-2.034,0,-1.341),Vector3(4.12,3.416,1.5))])


func _dish(parent: Node3D, channel: int) -> void:
	var k := Kit.new(parent)
	var tint: String = [CYAN,GOLD,ROSE][channel]
	var size := .741 if channel==1 else .635
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var a := TAU*i/24.
		var dir := Vector3(cos(a),0,sin(a))
		for j in 6:
			var t := j*.2
			var p := size*(dir*t+Vector3.UP*.51*t*t)
			mesh.set_normal((Vector3.UP-dir*t).normalized())
			mesh.add_vertex(p)
			if i==0 or j==0: continue
			var prev := i*6+j
			for corner in [prev-7,prev-6,prev,prev-7,prev,prev-1]: mesh.add_index(corner)
		var other := Vector3(cos(a+TAU/24.),.51,sin(a+TAU/24.))*size
		var rim := size*(dir+Vector3.UP*.51)
		if i<24: k.line(rim,other,.036,tint,true)
		if i%6==0 and i<24: k.line(rim,Vector3.UP*size*1.135,.024,METAL)
	var face := MeshInstance3D.new()
	face.mesh = mesh.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("7b939e")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .492
	face.material_override = mat
	parent.add_child(face)
	k.pod(Vector3.UP*size*1.135,Vector3(.165,.226,.166),INK)
	k.pod(Vector3.UP*size*1.299,Vector3.ONE*.108,tint,Vector3.ZERO,true)
	k.finish()


func _bay_lights() -> void:
	var lights := MultiMeshInstance3D.new()
	add_child(lights)
	lights.name = "Knocks"
	_bulbs = MultiMesh.new()
	_bulbs.transform_format = MultiMesh.TRANSFORM_3D
	_bulbs.use_colors = true
	_bulbs.mesh = Kit._primitive(3)
	_bulbs.instance_count = 32
	lights.multimesh = _bulbs
	for j in 32:
		var c := .491+(j%16)*1.0875
		var p := Vector3(c,.751,.072) if j<16 else Vector3(.072,.751,c)
		_bulbs.set_instance_transform(j,Transform3D(Basis.from_scale(Vector3(.151,.234,.151)),p))


func _refresh() -> void:
	_shared = GameState.tide.get("ending","")=="broadcast"
	for m in [_shade,_facade]: m.set_shader_parameter("morning",GameState.daybreak)
	_shade.set_shader_parameter("rainfall",0. if GameState.reduced_motion else preload("res://scripts/nightline/weather.gd").intensity("kite_pier"))
	_lights(0.)
	_sweep(.53 if GameState.reduced_motion else _wind)
	set_process(not GameState.reduced_motion)


func _lights(beat: float) -> void:
	for j in _bulbs.instance_count:
		var c := Color(LEMON)
		if _shared:
			var n := j%8
			var energy := .5+.5*cos((beat-n)*.785398)
			c = Color(ROSE)*(.443+.89*energy) if n in [0,2,4,7] else Color("664159")
		_bulbs.set_instance_color(j,c)


func _sweep(wind: float) -> void:
	for m in [_shade,_facade]: m.set_shader_parameter("wind",wind)
	for j in _antennas.size():
		var dish := _antennas[j]
		dish.rotation = Vector3(.814+.18*sin(wind*.532+j),.624*(j-1)+.172*sin(wind*.317+j),.0)


func _process(delta: float) -> void:
	_wind += delta
	_sweep(_wind)
	if _shared: _lights(Audio.record_beat())
