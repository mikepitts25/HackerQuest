extends RefCounted
## Dress the existing mobile noodle stall. Its chimney still runs the original
## steam animation. The static cart and the new trim share the same batches.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Sightlines := preload("res://scripts/nightline/sightlines.gd")
const INK := "111f2c"
const BRASS := "c67337"
const GOLD := "ffae34"
const CREAM := "fff1b2"
const RED := "e4492d"
const MINT := "64eed9"


static func dress(cart: Node3D, title: String, accent: Color) -> Node3D:
	# Occlusion should never hide the service volume from a customer.
	var art := Node3D.new()
	art.name = "NoodleBar"
	cart.add_child(art)
	var k := Kit.new(art)
	var color := accent.to_html(false)
	for part in cart.get_children():
		if not part is MeshInstance3D or not part.mesh is BoxMesh: continue
		if part.name.begins_with("Steam"):
			part.reparent(art,false)
			continue
		var material: StandardMaterial3D = part.mesh.material
		var base := material.albedo_color.to_html(false)
		if part.name in ["Canopy", "CanopyTrim", "FrontPanel"]: base = color
		if part.name.begins_with("Bowl"): base = RED
		k.box(part.position,part.mesh.size,base,part.rotation,material.emission_enabled)
		part.hide()
	# Standing seam roof and brass drip caps. Leave room for the chimney.
	for i in 13:
		var x := (i-6)*.204
		k.box(Vector3(x,2.127,-.06),Vector3(.191,.034,1.451),INK if i%2 else color)
	k.box(Vector3(0,2.07,-.782),Vector3(2.712,.171,.071),BRASS)
	k.box(Vector3(0,2.12,.679),Vector3(2.711,.083,.061),INK)
	k.box(Vector3(0,1.984,.703),Vector3(2.689,.038,.071),CREAM,Vector3.ZERO,true)
	k.box(Vector3(0,.633,.55),Vector3(1.776,.49,.05),INK)
	k.box(Vector3(0,.445,.58),Vector3(1.449,.021,.029),color,Vector3.ZERO,true)
	var sign: Label3D = cart.get_node("Sign29")
	sign.reparent(art,false)
	sign.position = Vector3(0,.651,.58)
	sign.text = title.to_upper()
	sign.font = UITheme.HEAD
	sign.font_size = 64
	sign.pixel_size = minf(.00391,1.58/sign.font.get_string_size(sign.text,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x)
	sign.outline_size = 0
	# A painted bowl on both end panels so the stall reads side-on.
	var bowl := Print.tile(Print.AfterHours,1,3)
	bowl.region.size.y *= .51
	for side in [-1,1]:
		var x: float = side
		k.box(Vector3(x*1.116,.623,0),Vector3(.037,.734,.881),BRASS)
		k.print_quad(bowl,Vector3(x*1.139,.623,0),Vector2(.812,.674),x*PI*.5)
		k.box(Vector3(x*1.298,2.1,-.068),Vector3(.087,.131,1.487),BRASS)
		k.box(Vector3(x*.938,.651,.532),Vector3(.049,.737,.054),BRASS)
		# Two lacquered paper lanterns hang clear of the counter.
		var p := Vector3(x*1.21,1.724,.608)
		k.pod(p,Vector3(.311,.493,.314),RED,Vector3.ZERO,true)
		for y in [-.219,.22]:
			k.box(p+Vector3.UP*y,Vector3(.157,.07,.157),INK)
		for j in 3:
			k.pod(p+Vector3.UP*(j-1)*.083,Vector3(.321,.039,.325),GOLD,Vector3.ZERO,true)
	for j in 3:
		k.pod(Vector3(.203+j*.25,1.229,.223),Vector3(.163,.041,.161),CREAM)
		k.pod(Vector3(.223+j*.25,1.254,.223),Vector3(.071,.061,.071),GOLD)
	for i in 5:
		k.box(Vector3((i-2)*.45,1.831,.573),Vector3(.299,.298,.017),"822b32" if i%2 else INK)
		k.box(Vector3((i-2)*.45,1.826,.593),Vector3(.097,.097,.012),color,Vector3(0,0,.785),true)
	_sign_bowl(k)
	k.lamp(Vector3(0,1.471,.861),color,4.23,1.43)
	k.finish()
	Kit.contact(cart,3.55,1.641)
	Sightlines.mark_box(art,Vector3(2.561,2.298,1.341))
	return art


static func _sign_bowl(k: Kit) -> void:
	# A whole bowl of ramen on the roof, with scallions, a soft egg and
	# two chopsticks silhouetted above the striped awning.
	var p := Vector3(.347,2.173,-.094)
	k.pod(p,Vector3(.733,.12,.742),INK)
	k.pod(p+Vector3.UP*.224,Vector3(1.062,.598,.963),RED)
	k.pod(p+Vector3.UP*.369,Vector3(1.236,.238,1.15),CREAM,Vector3.ZERO,true)
	k.pod(p+Vector3.UP*.451,Vector3(1.071,.137,.97),BRASS)
	k.pod(p+Vector3(-.052,.541,.154),Vector3(.456,.148,.311),CREAM,Vector3(0,.339,-.21),true)
	k.pod(p+Vector3(-.044,.607,.158),Vector3(.181,.136,.172),GOLD,Vector3.ZERO,true)
	for j in 4:
		k.box(p+Vector3(.23-.137*j,.53,-.147),Vector3(.081,.088,.16),MINT,Vector3(0,.69,j*.71))
	k.line(p+Vector3(.077,.481,-.154),p+Vector3(.46,1.064,-.324),.045,CREAM,true)
	k.line(p+Vector3(.139,.501,-.115),p+Vector3(.686,1.015,-.252),.045,CREAM,true)
