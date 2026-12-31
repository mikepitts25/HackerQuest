extends "res://scripts/iso/district_3d.gd"
## The Corp Datacenter — the server hall that used to sprawl across Corp Row,
## now its own secured interior reached only through the datacenter doors on the
## row. Cold blue light, raised access flooring, rows of humming racks, glowing
## cable runs, and the AXIOM mainframe at the back. No street crowd (it's behind
## a badge reader), no fast-travel stop — you come in from Corp Row and leave the
## same way. Not registered in GameData.DISTRICTS; gated by the row around it.


func _build() -> void:
	area_size = Vector2(42, 30)
	ambient_life_enabled = false  # secured floor — no pedestrians, no boarders

	_ground(Color(0.05, 0.06, 0.085))
	_patch(Vector2(3, 3), Vector2(36, 16), Color(0.07, 0.085, 0.12))   # raised access floor
	_patch(Vector2(3, 21), Vector2(36, 6), Color(0.06, 0.07, 0.095))   # entrance approach
	_border()
	_access_floor()

	_sign("AXIOM DATACENTER", Vector2(8, 1.6), 2.4, 56)
	_sign("authorized access only", Vector2(8, 3.0), 1.6, 26)
	_sign("COLD AISLE", Vector2(21, 19.5), 1.4, 28)

	preload("res://scripts/nightline/shore/cold_aisle.gd").new().install(self)

	# Glowing cable runs tracing the aisles (the floor "spine" of the hall).
	for z in [7.4, 11.2, 15.0]:
		_glow_strip(Vector2(4, z), Vector2(34, 0.12), Color(0.3, 0.8, 1.0))

	# Cold overhead lighting down the aisles.
	for p in [Vector3(10, 3.4, 8), Vector3(24, 3.4, 8), Vector3(34, 3.4, 12),
			Vector3(14, 3.4, 14), Vector3(28, 3.4, 14)]:
		_cold_light(p)

	# Door back out to the row (you can only have arrived from there).
	_exit("Corp Row", Vector2(.94, 24), "corp_row", "from_datacenter", 90)

	_mark("from_corp", Vector2(3.45, 24))


func _access_floor() -> void:
	# An enclosed hall. The exterior street crowd stops at the glass doors.
	var print_shop := preload("res://scripts/nightline/print.gd")
	var k := preload("res://scripts/nightline/scenery.gd").new(self)
	var racks: Array[Vector3] = []
	for i in 10:
		var x := 2.1+i*4.2
		k.box(Vector3(x,2.025,-.32),Vector3(4.198,4.12,.92),"152942")
		racks.append(Vector3(x,2.062,.17))
		k.box(Vector3(x-2.084,1.976,.247),Vector3(.158,4.176,.181),"274461")
		k.box(Vector3(x,4.122,-.048),Vector3(4.213,.147,1.45),"345469")
		k.line(Vector3(x-2.031,4.047,.745),Vector3(x+2.031,4.047,.745),.045,"80c5ff",true)
	k.screen_row(print_shop.scene(4,print_shop.Walls),racks,Vector2(4.115,3.966),.762)
	for j in 5:
		var z := 2.064+4.105*j
		k.box(Vector3(-.386,2.037,z),Vector3(1.133,4.036,4.1),"152942")
		k.print_quad(print_shop.scene(4,print_shop.Walls),Vector3(.194,2.052,z),Vector2(4.02,3.98),PI*.5,.833)
		k.box(Vector3(.171,4.058,z),Vector3(1.62,.124,4.11),"396275")
	for i in 7:
		k.box(Vector3(1.728+i*.224,.043,23.985),Vector3(.139,.052,2.486),"384d66")
	for j in 2:
		var z := 22.621+2.78*j
		k.line(Vector3(1.316,.064,z),Vector3(13.661,.064,z),.036,"3688c1",true)
		k.line(Vector3(13.661,.064,z),Vector3(13.661,.064,19.561),.036,"3688c1",true)
		for i in 12:
			k.box(Vector3(1.771+i*.979,.043,z),Vector3(.344,.046,.183),"719fc5")
	for i in 3:
		k.line(Vector3(1.223,3.21+i*.171,.486),Vector3(1.223,3.21+i*.171,20.72),.118,
				["c45529","355977","7ac7cb"][i])
	for i in 7:
		var x := 6.+4.5*i
		for z in [4.379,8.209,11.967,15.777]:
			k.box(Vector3(x,.049,z),Vector3(1.934,.049,.491),"162230")
			for j in 13:
				k.box(Vector3(x-.868+j*.144,.078,z),Vector3(.063,.026,.441),"455c76")
	for z in [20.79,27.29]:
		var base := Vector3(1.051,0,z)
		k.box(base+Vector3.UP*.43,Vector3(.527,.857,.527),"18303b")
		for j in 4:
			k.box(base+Vector3.UP*(.24+j*.162),Vector3(.559,.065,.559),"76d4eb",Vector3.ZERO,true)
		k.lamp(base+Vector3(.632,1.112,0),"66cbe1",4.049,2.69)
	k.finish()


# A flat emissive cable run on the floor.
func _glow_strip(pos: Vector2, size: Vector2, color: Color) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x, 0.05, size.y)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.4
	bm.material = mat
	m.mesh = bm
	m.position = Vector3(pos.x + size.x / 2.0, 0.04, pos.y + size.y / 2.0)
	add_child(m)


func _cold_light(pos: Vector3) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(0.6, 0.85, 1.0)
	l.light_energy = 1.5
	l.omni_range = 9.0
	add_child(l)
