extends RefCounted
## Dress the same animated rig in the wardrobe, on the platform and in previews.
const M := preload("res://scripts/nightline/models.gd")
const INK := "172235"
const HAIR := "202235"
const STRAP := "382636"
const BAG := "e34a34"


static func _layer(owner: Node3D) -> Node3D:
	var old := owner.get_node_or_null("Details")
	if old:
		old.free()
	var parts := Node3D.new()
	parts.name = "Details"
	owner.add_child(parts)
	return parts


static func dress(rig: Node3D, skin: String, clothes: String, hat: String) -> void:
	var outfit: String = GameData.COSMETICS.get(clothes, {}).get("color", "3c4454")
	var hat_info: Dictionary = GameData.COSMETICS.get(hat, {})
	var shade: String = hat_info.get("color", "343957")
	var style: String = hat_info.get("style", "")
	var body: MeshInstance3D = rig.get_node("Body")
	var head: MeshInstance3D = body.get_node("Head")
	var coat := _layer(body)
	var face := _layer(head)
	M.shape(body, Vector3(.51,.48,.37), outfit, .09)
	M.shape(body.get_node("ZipStrip"), Vector3(.024,.39,.02), STRAP, .005).position.z = .19
	M.block(coat, Vector3(0,-.165,0), Vector3(.55,.14,.395), outfit, .06)
	M.block(coat, Vector3(0,.19,-.085), Vector3(.6,.19,.52), outfit, .085)
	M.block(coat, Vector3(0,.188,.095), Vector3(.54,.137,.25), "bd3b2b", .058)
	M.block(coat, Vector3(.0,.01,.217), Vector3(.072,.59,.038), STRAP, .014, -.88)
	M.block(coat, Vector3(.142,.12,.238), Vector3(.085,.062,.015), "ebb151", .005, -.88)
	M.block(coat, Vector3(.16,-.095,.197), Vector3(.112,.055,.01), "fff0cc", .003)
	M.shape(body.get_node("Backpack"), Vector3(.46,.29,.2), BAG, .05).position = Vector3(-.055,-.065,-.25)
	M.block(coat, Vector3(-.055,-.01,-.343), Vector3(.47,.15,.047), "ff6b37")
	M.block(coat, Vector3(-.055,-.083,-.369), Vector3(.066,.115,.028), STRAP)
	M.block(coat, Vector3(-.055,-.1,-.389), Vector3(.044,.045,.02), "83fff0", .007, 0, .8)
	M.shape(head, Vector3(.52,.46,.467), skin, .132)
	head.position.y = .47
	head.scale = Vector3.ONE * 1.12
	for code: String in ["L","R"]:
		var x := -1.0 if code == "L" else 1.0
		var leg: MeshInstance3D = rig.get_node("Leg" + code)
		M.shape(leg, Vector3(.18,.31,.215), "293648", .045)
		M.shape(leg.get_node("Shoe" + code), Vector3(.211,.13,.32), INK, .04)
		M.block(_layer(leg), Vector3(0,-.123,.031), Vector3(.215,.045,.323), "99614a", .02)
		var arm: MeshInstance3D = body.get_node("Arm" + code)
		arm.position.x = x * .307
		M.shape(arm, Vector3(.18,.4,.245), outfit, .077)
		M.shape(arm.get_node("Hand" + code), Vector3(.138,.14,.16), skin, .056)
		var cuff := _layer(arm)
		M.block(cuff, Vector3(0,-.155,0), Vector3(.16,.075,.22), INK, .029)
		M.block(cuff, Vector3(0,-.099,0), Vector3(.184,.038,.246), "ffe1a2", .014)
		M.shape(head.get_node("Eye" + code), Vector3(.059,.086,.029), "12182a", .02).position = Vector3(x*.122,-.031,.235)
		if clothes == "jacket_arcade":
			M.block(coat,Vector3(x*.204,.17,.114),Vector3(.158,.087,.234),"f15f81",.025)
			M.block(coat,Vector3(x*.193,.163,.233),Vector3(.136,.028,.022),"74ffe8",.009,x*-.24,.35)
			M.block(cuff,Vector3(0,-.049,0),Vector3(.19,.035,.25),"5ffae3",.012,0,.4)
			for angle in [0.,PI/4]:
				M.block(coat,Vector3(-.119,.064,.207),Vector3(.096,.096,.018),"ffba43",.004,angle,.25)
			M.block(coat,Vector3(-.119,.064,.222),Vector3(.065,.065,.016),"fff3b1",.006,PI/4,.5)
		if clothes == "coat_conductor":
			M.block(coat,Vector3(x*.2,.2,.11),Vector3(.158,.065,.249),"ffbd39",.021)
			M.block(coat,Vector3(x*.18,-.011,.2),Vector3(.118,.394,.021),"1b243f",.008,x*-.26)
			for k in 3:
				M.block(coat,Vector3(x*.124,.107-.101*k,.225),Vector3(.037,.037,.023),"ffcf53",.01,0,.4)
			M.block(cuff,Vector3(0,-.045,0),Vector3(.187,.032,.248),"ffbd39",.01)
		M.block(face, Vector3(x*.122-.008,-.01,.25), Vector3(.02,.021,.01), "fff5ce", .004, 0, .7)
		M.block(face, Vector3(x*.124,.047,.234), Vector3(.083,.022,.021), HAIR, .01, x*.14)
		M.block(face, Vector3(x*.218,.048,.092), Vector3(.085,.235,.256), HAIR, .036)
		M.block(face, Vector3(x*.265,-.019,0), Vector3(.115,.19,.18), INK, .055)
		M.block(face, Vector3(x*.318,-.019,0), Vector3(.03,.122,.115), "49efdb", .014, 0, .6)
		M.block(face, Vector3(x*.334,-.019,0), Vector3(.025,.072,.062), INK, .01)
	M.block(face, Vector3(0,-.112,.235), Vector3(.061,.012,.014), "733f3d", .006)
	M.block(face, Vector3(0,.075,-.12), Vector3(.546,.38,.32), HAIR, .114)
	M.block(face, Vector3(0,.163,-.005), Vector3(.557,.217,.535), HAIR, .083)
	M.block(face, Vector3(-.105,.124,.232), Vector3(.24,.097,.097), HAIR, .044, .36)
	M.block(face, Vector3(.124,.134,.225), Vector3(.205,.114,.112), HAIR, .044, -.38)
	for part in ["Cap","CapBrim","CapLogo","Beanie","BeanieFold","CrownBand","CrownSpikeL","CrownSpikeM","CrownSpikeR"]:
		head.get_node(part).hide()
	match style:
		"conductor":
			M.block(face, Vector3(0,.248,0), Vector3(.634,.21,.589),shade,.057)
			M.block(face, Vector3(0,.346,.019), Vector3(.695,.121,.657),"244562",.062)
			M.block(face, Vector3(0,.218,0), Vector3(.651,.057,.612),"f4b543",.022)
			M.block(face, Vector3(0,.157,.341), Vector3(.554,.052,.231),INK,.023)
			M.block(face, Vector3(0,.302,.345), Vector3(.119,.123,.036),"ffbd44",.031,.785,.3)
			M.block(face, Vector3(0,.302,.363), Vector3(.055,.058,.021),"ffe9ac",.014,.785)
		"cap":
			M.block(face, Vector3(0,.233,0), Vector3(.597,.185,.555), shade, .075)
			M.block(face, Vector3(0,.17,.312), Vector3(.52,.04,.27), shade, .02)
			M.block(face, Vector3(0,.232,.28), Vector3(.112,.06,.02), "fff8e4", .007)
		"beanie":
			M.block(face, Vector3(0,.25,0), Vector3(.586,.247,.551), shade, .121)
			M.block(face, Vector3(0,.174,0), Vector3(.62,.094,.582), shade, .041)
			M.block(face, Vector3(-.172,.169,.292), Vector3(.073,.073,.02), "ffe599", .005)
		"crown":
			M.block(face, Vector3(0,.257,0), Vector3(.56,.1,.547), shade, .04, 0, .6)
			for i in [-1,0,1]:
				M.block(face, Vector3(.17*i,.32,.222), Vector3(.117,.117,.072), shade, .012, .7854, .6)
		_:
			M.block(face, Vector3(.037,.255,-.125), Vector3(.28,.225,.25), HAIR, .105)
			M.block(face, Vector3(-.073,.226,.173), Vector3(.342,.13,.205), "302b43", .056, .15)
	M.combine(coat,"coat/"+outfit+"/"+clothes)
	M.combine(face,"hat/"+style+"/"+shade)


static func light_booth(booth: SubViewport, portrait := false) -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.12 if portrait else 1.77
	booth.add_child(cam)
	cam.position = Vector3(0,1.3,4)
	cam.look_at(Vector3(0,1.04 if portrait else .71,0))
	for data in [[Vector3(-37,28,0), "ffebd4", 1.6], [Vector3(-10,-50,0), "b3cdff", .65], [Vector3(-25,162,0), "4dffeb", 3.2]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = data[0]
		light.light_color = Color(data[1])
		light.light_energy = data[2]
		booth.add_child(light)
