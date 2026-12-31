extends RefCounted
## A small harbour ferry moored in the upper flood chamber. The flared hull,
## boot stripe and teak deck share a mesh. The mooring lines stay on shore.
const Kit := preload("res://scripts/nightline/scenery.gd")
const NAVY := "14213a"
const VARNISH := "b75a36"
const RED := "d93535"
const CREAM := "ffe6a9"
const GOLD := "ffaf3b"
const MINT := "3debd4"
const STEEL := "456176"
const SLICES := 40
# Between the end of the pier at x=22 and the sluice wall at x=29.
const BERTH := Vector2(-1.505,-2.974)
const LENGTH_SCALE := .855
const RINGS := [[-.37,.82,"1d2535"],[.08,.923,"dc3e28"],[.451,1.,"fff0bc"],[.528,1.025,"20374c"],[.595,1.017,"a9623b"]]
static var _skin: ArrayMesh


static func _edge(i: int, y: float, flare: float) -> Vector3:
	var t := TAU*float(i)/SLICES
	var c := cos(t)
	var s := sin(t)
	var x := signf(c)*pow(absf(c),.68)
	var z := signf(s)*pow(absf(s),.52+.66*maxf(0.,c))*(1.-.139*c)
	return Vector3(3.64*x*flare,y+.092*pow(maxf(0.,c),6.),1.284*z*flare)


static func _hull() -> ArrayMesh:
	if _skin: return _skin
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in RINGS.size():
		var band: Array = RINGS[row]
		var below: Array = RINGS[mini(row+1,RINGS.size()-1)]
		var deck := row==RINGS.size()-1
		var ink := Color(band[2]).srgb_to_linear()
		for i in SLICES:
			var a := _edge(i,band[0],band[1])
			var b := _edge(i+1,band[0],band[1])
			var c := _edge(i,below[0],below[1])
			var d := _edge(i+1,below[0],below[1])
			var surface: Array = [a,Vector3(0,.595,0),b] if deck else [a,c,b,c,d,b]
			var normal := Vector3.UP if deck else (b-a).cross(c-a).normalized()*-1.
			builder.set_color(ink)
			builder.set_normal(normal)
			for vertex: Vector3 in surface: builder.add_vertex(vertex)
	_skin = builder.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .43
	_skin.surface_set_material(0,mat)
	return _skin


static func build(boat: Node3D) -> void:
	boat.scale.x = LENGTH_SCALE
	var hull := MeshInstance3D.new()
	hull.mesh = _hull()
	boat.add_child(hull)
	var k := Kit.new(boat,481)
	for i in SLICES:
		var a := _edge(i,.58,1.014)
		var b := _edge(i+1,.58,1.014)
		k.line(a,b,.092,NAVY)
		if i in [3,4,5]: continue
		k.line(a+Vector3.UP*.43,b+Vector3.UP*.43,.047,CREAM)
		k.line(a+Vector3.UP*.207,b+Vector3.UP*.207,.028,STEEL)
		if not i%2: k.line(a,a+Vector3.UP*.43,.038,STEEL)
		if not i%4: k.pod(a+Vector3.UP*.44,Vector3.ONE*.115,GOLD,Vector3.ZERO,true)
	for j in 17:
		var x := -2.63+j*.311
		k.box(Vector3(x,.612,.0),Vector3(.289,.031,1.79 if x>1.82 else 2.055),"aa593b" if j%2 else "c67442")
	# Covered saloon, wheelhouse, brass portholes and fenders.
	k.box(Vector3(-.69,.963,-.026),Vector3(4.187,.708,1.959),CREAM)
	k.box(Vector3(-.69,1.516,-.026),Vector3(4.142,.747,1.917),NAVY)
	for side in [-1,1]:
		for i in 7:
			var p := Vector3(-2.446+.582*i,1.57,.96*side)
			k.box(p,Vector3(.493,.519,.096),VARNISH)
			k.box(p+Vector3.BACK*side*.051,Vector3(.414,.438,.039),GOLD if i%3 else CREAM,Vector3.ZERO,true)
			k.box(p+Vector3.BACK*side*.083+Vector3.UP*.038,Vector3(.427,.026,.034),NAVY)
			if not i%2:
				var at := p+Vector3(.0,-1.062,.364*side)
				k.pod(at,Vector3(.391,.446,.173),NAVY)
				k.pod(at+Vector3.BACK*side*.083,Vector3(.19,.203,.069),STEEL)
		if side==1: k.box(Vector3(-.69,1.958,0),Vector3(4.473,.151,2.13),RED)
		k.box(Vector3(-.72,1.874,side*1.059),Vector3(4.426,.046,.048),GOLD,Vector3.ZERO,true)
		var x: float = -.69+2.106*side
		for i in 3:
			k.box(Vector3(x,1.589,-.632+.595*i),Vector3(.048,.437,.502),GOLD,Vector3.ZERO,true)
	k.box(Vector3(.19,2.254,-.007),Vector3(1.926,.521,1.533),CREAM)
	for i in 5:
		k.box(Vector3(-.525+.36*i,2.331,.768),Vector3(.297,.276,.042),MINT if i==3 else STEEL,Vector3.ZERO,i==3)
	for i in 3:
		k.box(Vector3(1.16,2.329,-.487+.482*i),Vector3(.055,.269,.407),MINT if i==1 else STEEL,Vector3.ZERO,i==1)
	k.box(Vector3(.211,2.572,0),Vector3(2.139,.143,1.73),NAVY)
	k.box(Vector3(.215,2.597,0),Vector3(2.163,.044,1.743),MINT,Vector3.ZERO,true)
	k.box(Vector3(-.613,1.08,1.101),Vector3(2.181,.356,.072),NAVY)
	k.banner("S K Y L A R K",Vector3(-.616,1.083,1.148),.26,CREAM)
	for side in [-1,1]:
		var flue := Vector3(-1.85,2.379,.42*side)
		k.box(flue,Vector3(.625,.854,.585),RED,Vector3(.0,.0,.124))
		k.box(flue+Vector3(-.053,.386,0),Vector3(.686,.167,.648),NAVY,Vector3(.0,.0,.124))
		k.box(flue+Vector3(.001,.132,0),Vector3(.638,.132,.608),CREAM,Vector3(.0,.0,.124))
	k.box(Vector3(.167,3.102,0),Vector3(.065,1.289,.067),STEEL)
	k.box(Vector3(.167,3.313,0),Vector3(1.118,.052,.059),CREAM)
	k.pod(Vector3(.167,3.746,0),Vector3.ONE*.137,GOLD,Vector3.ZERO,true)
	k.garland(Vector3(.167,3.598,0),Vector3(3.373,1.477,0),.35,8,GOLD)
	k.line(Vector3(3.373,.658,0),Vector3(3.373,1.527,0),.058,STEEL)
	k.garland(Vector3(.167,3.598,0),Vector3(-3.351,2.383,0),.296,7,CREAM)
	k.line(Vector3(-3.351,.64,0),Vector3(-3.351,2.446,0),.051,STEEL)
	var buoy := Vector3(1.58,1.044,.362)
	for i in 16:
		var phi := i*TAU/16.
		var dir := Vector3(0,sin(phi),cos(phi))
		k.pod(buoy+dir*.238,Vector3.ONE*.144,CREAM if i%4==0 else RED)
	k.box(Vector3(1.452,1.577,.04),Vector3(.09,.259,1.056),NAVY)
	k.lamp(Vector3(-.71,2.224,1.381),GOLD,4.66,1.96)
	k.finish()


static func moor(k: Kit) -> void:
	# Two coils on dock bollards and a sloping timber gangway.
	var ramp := BERTH.x + 1.745*LENGTH_SCALE
	for side in [-1,1]:
		var post := Vector3(side*3.1*LENGTH_SCALE+BERTH.x,.177,-.506)
		k.box(post,Vector3(.261,.356,.253),NAVY)
		k.box(post+Vector3.UP*.172,Vector3(.376,.083,.392),GOLD)
		k.line(post,Vector3(2.24*side*LENGTH_SCALE+BERTH.x,.634,-1.7),.043,CREAM)
		for j in 4: k.pod(post+Vector3.UP*(.121-.054*j),Vector3(.338,.081,.338),VARNISH)
		k.line(Vector3(ramp+.54*side,.062,-.483),Vector3(ramp+.54*side,.586,-1.981),.115,STEEL)
	for j in 9:
		var p := Vector3(ramp,.08+.066*j,-.487-.188*j)
		k.box(p,Vector3(1.133,.118,.181),VARNISH if j%2 else "e5a56a",Vector3(.335,0,0))
		if j%4==0: k.box(p+Vector3.UP*.079,Vector3(1.145,.052,.048),GOLD,Vector3(.335,0,0),true)
