extends RefCounted
## Face details are attached to the animated head, in its local coordinates.
## Round pieces share the same small batches as the other Night Line characters.
const Appearance := preload("res://scripts/nightline/appearance.gd")
const Hair := preload("res://scripts/nightline/operator_hair.gd")
const M := preload("res://scripts/nightline/models.gd")
const Kit := preload("res://scripts/nightline/scenery.gd")
const INK := "172235"
const LASH := "171526"


static func build(head: MeshInstance3D, face: Node3D, skin: String, hat: String, look: Dictionary) -> void:
	_makeup(head, skin, look)
	var kit := Kit.new(face)
	var locks: String = Appearance.COLORS.dye[look.dye]
	var brow := Color(locks).lerp(Color(INK), .43).to_html(false)
	for side: float in [-1., 1.]:
		var eye := head.get_node("EyeL" if side < 0 else "EyeR") as MeshInstance3D
		M.shape(eye, Vector3(.059,.086,.029), "12182a", .02).position = Vector3(side*.122,-.031,.235)
		_eye(face, look, side, brow)
		_cheek(face, kit, look, side)
		_ear(face, look, side, skin)
	_mouth(face, look, locks)
	_frames(face, kit, look.glasses)
	Hair.build(face, kit, look.hair, locks, hat)
	kit.finish()


static func _makeup(head: MeshInstance3D, skin: String, look: Dictionary) -> void:
	if look.shadow == "none" and look.blush == "none" and look.lips == "none" and look.marks != "freckles":
		return
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://assets/nightline/makeup.gdshader")
	paint.set_shader_parameter("complexion", Color(skin))
	for field: String in ["shadow", "blush", "lips"]:
		var id: String = look[field]
		var color := Color.TRANSPARENT if id == "none" else Color(Appearance.COLORS[field][id])
		var param: String = {"shadow":"shadow_tint", "blush":"cheek_tint", "lips":"lip_tint"}[field]
		paint.set_shader_parameter(param, color)
	var specks := Color("7b3a31" if Color(skin).get_luminance() > .33 else "e2986e")
	paint.set_shader_parameter("freckle_tint", specks if look.marks == "freckles" else Color.TRANSPARENT)
	head.material_override = paint


static func _eye(face: Node3D, look: Dictionary, side: float, brow: String) -> void:
	var x := side * .122
	if look.eyes != "ink":
		var iris: String = Appearance.COLORS.eyes[look.eyes]
		M.block(face, Vector3(x,-.045,.250), Vector3(.042,.039,.008), iris, .004)
		M.block(face, Vector3(x,-.035,.255), Vector3(.021,.029,.006), "101528", .003)
	M.block(face, Vector3(x-.008,-.01,.255), Vector3(.02,.021,.01), "fff5ce", .004, 0, .7)
	match look.brows:
		"arch":
			M.block(face, Vector3(side*.109,.049,.235), Vector3(.058,.018,.016), brow, .008, side*.27)
			M.block(face, Vector3(side*.15,.051,.23), Vector3(.043,.018,.018), brow, .008, side*-.31).rotate_y(side*.36)
		"bold":
			M.block(face, Vector3(x,.05,.235), Vector3(.094,.032,.024), brow, .012, side*.12)
		"straight":
			M.block(face, Vector3(x,.049,.234), Vector3(.08,.017,.021), brow, .008)
		"classic":
			M.block(face, Vector3(side*.124,.047,.234), Vector3(.083,.022,.021), brow, .01, side*.14)
	if look.lashes == "none":
		return
	var full: bool = look.lashes == "full"
	var winged: bool = look.lashes == "wing"
	M.block(face, Vector3(x,.005,.248), Vector3(.077,.018 if full else .012,.012), LASH, .005, side*.06)
	var count := 3 if full else (1 if winged else 2)
	for i in count:
		var length := .054 if winged else (.04 if full else .024)
		var angle := .48 if winged else (.45 + i * .29)
		var start := Vector3(side*(.153 - i*.015),.006,.248)
		var offset := Vector3(side*cos(angle),sin(angle),0.) * length * .5
		M.block(face, start + offset, Vector3(length,.013 if full or winged else .009,.011), LASH, .005, side*angle)


static func _cheek(face: Node3D, kit: Kit, look: Dictionary, side: float) -> void:
	match look.marks:
		"star":
			if side < 0:
				for angle: float in [0.,PI/4]:
					M.block(face, Vector3(-.155,-.095,.237), Vector3(.032,.032,.009), "ffce54", .003, angle, .4).rotate_y(-.3)
		"stripes":
			for i in 2:
				M.block(face, Vector3(side*(.143+i*.022),-.094,.238-i*.007), Vector3(.013,.041,.009), "ef4969", .004, side*-.4).rotate_y(side*.34)
		"circuit":
			if side > 0:
				kit.line(Vector3(.096,-.091,.239),Vector3(.142,-.091,.239),.008,"69ffeb",true)
				kit.line(Vector3(.142,-.091,.239),Vector3(.177,-.06,.222),.008,"69ffeb",true)
				kit.pod(Vector3(.177,-.06,.222),Vector3.ONE*.021,"69ffeb",Vector3.ZERO,true)


static func _mouth(face: Node3D, look: Dictionary, locks: String) -> void:
	if look.beard in ["goatee","beard"]:
		var wide: bool = look.beard == "beard"
		M.block(face, Vector3(0,-.183,.137), Vector3(.41 if wide else .135,.124,.168), locks, .06)
		if wide:
			for side: float in [-1.,1.]:
				M.block(face, Vector3(side*.211,-.127,.106),Vector3(.091,.165,.135), locks, .044, side*-.39)
	if look.beard in ["moustache","beard"]:
		for side: float in [-1.,1.]:
			M.block(face, Vector3(side*.041,-.09,.24), Vector3(.088,.032,.028), locks, .013, side*-.15)
	if look.lips == "none":
		M.block(face, Vector3(0,-.115,.233), Vector3(.061,.012,.014), "733f3d", .006)


static func _ear(face: Node3D, look: Dictionary, side: float, skin: String) -> void:
	if look.headphones == "none":
		M.block(face, Vector3(side*.254,-.034,.004), Vector3(.065,.105,.083), skin, .031)
		return
	var accent: String = Appearance.COLORS.headphones[look.headphones]
	M.block(face, Vector3(side*.265,-.019,0), Vector3(.115,.19,.18), INK, .055)
	M.block(face, Vector3(side*.318,-.019,0), Vector3(.03,.122,.115), accent, .014, 0, .6)
	M.block(face, Vector3(side*.334,-.019,0), Vector3(.025,.072,.062), INK, .01)


static func _frames(face: Node3D, kit: Kit, kind: String) -> void:
	if kind == "none": return
	var shade := "bd7b32" if kind == "round" else INK
	kit.line(Vector3(-.054,-.02,.273),Vector3(.054,-.02,.273),.014,shade)
	for side: float in [-1.,1.]:
		var center := Vector3(side*.12,-.027,.273)
		kit.line(center+Vector3(side*.064,.01,0), Vector3(side*.256,-.006,.05), .017, shade)
		if kind == "round":
			for i in 16:
				var a := TAU*i/16.
				var b := TAU*(i+1)/16.
				kit.line(center + Vector3(cos(a),sin(a),0)*.066, center + Vector3(cos(b),sin(b),0)*.066, .012, shade)
		elif kind == "square":
			for edge: float in [-1.,1.]:
				M.block(face, center + Vector3.UP*edge*.055, Vector3(.151,.014,.014), shade, .006)
				M.block(face, center + Vector3.RIGHT*edge*.069, Vector3(.014,.116,.014), shade, .006)
		else:
			M.block(face, center, Vector3(.159,.113,.025), "222744", .012)
			M.block(face, center+Vector3(.028,.016,.014), Vector3(.018,.064,.006), "6b79ad", .003, -.56)
