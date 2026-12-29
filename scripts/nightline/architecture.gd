extends RefCounted
## Harbor buildings run on a private seed, so a change of scenery can't change
## the next wage, passenger or encounter. One lit and one solid batch per roof.
const Kit := preload("res://scripts/nightline/scenery.gd")
const Print := preload("res://scripts/nightline/print.gd")
const INK := "0e1e2d"
const TRIM := "344b60"
const LIGHTS := ["ffb452","70c9d6","f39372","8bdac8","df8991","7eaadd"]


static func tenement(host: Node3D, tower: bool, district: String) -> void:
	var k := Kit.new(host, hash(host.position))
	var roof := 4.0 if tower else 1.8
	var r := 1.2 if tower else 1.0
	var tint: String = LIGHTS[k.rng.randi_range(0,LIGHTS.size()-1)]
	# Retain the main volume, replace the single neon strips and window decals.
	for part in host.get_children():
		if part.name != "Body" and part is MeshInstance3D:
			part.hide()
	var elevation: int = {"corp_row":7,"underpass":8,"darknet":8,"market":6}.get(district,6)
	var printed := posmod(hash(host.position),5) if tower else 5
	var front := posmod(roundi(-host.rotation.y/(PI*.5))+printed%2,4)
	for face in 4:
		var rot := Vector3(0,face*PI*.5,0)
		var d := Vector3(sin(rot.y),0,cos(rot.y))
		var tangent := Vector3(d.z,0,-d.x)
		k.box(d*(r-.031)+Vector3.UP*(roof+.057),Vector3(r*2+.054,.145,.12),TRIM,rot)
		k.box(d*(r+.062)+Vector3.UP*(roof-.226),Vector3(r*2,.056,.079),tint,rot,true)
		var mural := face==front and printed<4
		if mural:
			var region := Print.tile(Print.AfterHours,elevation,3)
			k.print_quad(region,d*(r+.006)+Vector3.UP*1.936,Vector2(2*r-.046,3.713),rot.y,.916)
			for side in [-1,1]:
				var corner: Vector3 = d*(r+.073)+tangent*side*(r-.033)
				k.box(corner+Vector3.UP*1.949,Vector3(.099,3.896,.128),INK,rot)
				k.box(corner+Vector3.UP*1.23+d*.068,Vector3(.036,2.14,.026),tint,rot,true)
			k.box(d*(r+.136)+Vector3.UP*.176,Vector3(2*r-.012,.216,.302),TRIM,rot)
		var rows := 0 if mural else (4 if tower else 1)
		for row in rows:
			var base := d*r + Vector3.UP*(roof-.725-row*.881)
			k.box(base,Vector3(2*r-.21,.561,.097),INK,rot)
			for col in 4:
				var p := base+d*.055+tangent*(col-1.5)*(r*.418)
				var occupied := k.rng.randf() > .47
				var c: String = ("ffd589" if k.rng.randf() < .32 else tint) if occupied else "29485d"
				k.box(p,Vector3(r*.322,.432,.054),c,rot,occupied)
				if k.rng.randf() < .36:
					k.box(p+Vector3.UP*.13+d*.04,Vector3(r*.332,.183,.022),TRIM,rot)
			# Some apartments have external catwalks and rain gutters.
			if k.rng.randf() < .37:
				k.box(base+d*.088+Vector3.DOWN*.312,Vector3(r*1.86,.062,.27),TRIM,rot)
				k.box(base+d*.223+Vector3.DOWN*.067,Vector3(r*1.86,.046,.048),INK,rot)
				for s in [-1,0,1]:
					k.box(base+d*.223+Vector3.DOWN*.18+tangent*(s*r*.889),Vector3(.048,.236,.05),INK,rot)
		# Distinct water stains and drainpipes down the corner of each facade.
		var edge := d*(r-.021) + tangent*(r-.007)
		k.box(edge+Vector3.UP*(roof*.5), Vector3(.121,roof,.12),TRIM)
		k.box(edge+d*.079+Vector3.UP*(roof*.484),Vector3(.056,roof*.968,.083),"a16551",rot)
	k.box(Vector3(0,roof+.017,0),Vector3(r*1.85,.061,r*1.85),"142a3b")
	var h := Vector3(-.368,roof,.329)
	k.box(h+Vector3.UP*.24,Vector3(.737,.491,.742),TRIM)
	k.box(h+Vector3.UP*.495,Vector3(.671,.037,.666),INK)
	for i in 6:
		k.box(h+Vector3(i*.11-.279,.527,0),Vector3(.044,.025,.64),"5a7880")
	var vent := Vector3(.53,roof,-.45)
	k.box(vent+Vector3.UP*.19,Vector3(.27,.44,.28),"7e4c40")
	k.box(vent+Vector3.UP*.466,Vector3(.322,.132,.332),TRIM)
	if k.rng.randf() > .45:
		k.box(vent+Vector3.UP*.91,Vector3(.041,1.386,.047),INK)
		for j in 3:
			k.box(vent+Vector3.UP*(1.09+j*.137),Vector3(.481-j*.062,.031,.047),TRIM)
		k.box(vent+Vector3.UP*1.647,Vector3(.057,.092,.057),"ff6b4a",Vector3.ZERO,true)
	else:
		var a := Vector3(-.341,roof+.18,-.457)
		k.box(a, Vector3(.813,.286,.413), "5d6466")
		k.box(a+Vector3.UP*.136,Vector3(.878,.074,.468),INK)
		k.box(a+Vector3.UP*.174,Vector3(.678,.042,.318),"305475")
	k.finish()


static func advert(parent: Node3D, pos: Vector2, ad: Dictionary) -> Node3D:
	var host := Node3D.new()
	parent.add_child(host)
	host.position = Vector3(pos.x,0,pos.y)
	host.rotation.y = PI / 4
	var k := Kit.new(host,hash(pos))
	var c: Color = ad.color
	var ink := c.lerp(Color("ffecb4"),.35).to_html(false)
	for s in [-1,1]:
		var x: float = 1.444*s
		k.box(Vector3(x,1.892,0),Vector3(.121,3.8,.164),INK)
		k.box(Vector3(x,.253,0),Vector3(.294,.472,.301),TRIM)
		k.box(Vector3(x,.422,0),Vector3(.316,.068,.317),ink,Vector3.ZERO,true)
		k.line(Vector3(x,1.83,0),Vector3(x*.61,2.77,0),.074,TRIM)
	k.box(Vector3(0,3.591,.012),Vector3(3.91,2.175,.247),INK)
	k.box(Vector3(0,3.591,.139),Vector3(3.77,2.024,.055),ink,Vector3.ZERO,true)
	k.box(Vector3(0,3.591,.199),Vector3(3.704,1.957,.08),INK)
	var print_id := 3+posmod(hash(pos),3)
	k.print_quad(Print.tile(Print.AfterHours,print_id,3),Vector3(-1.06,3.61,.251),Vector2(1.329,1.838),0,.972)
	var lines: PackedStringArray = ad.slogan.split("\n",false)
	k.banner(lines[0],Vector3(.755,3.879,.252),minf(.404,3.79/maxi(1,lines[0].length())),ink)
	k.box(Vector3(.753,3.646,.245),Vector3(1.823,.038,.033),TRIM)
	if lines.size()>1:
		k.banner(lines[1],Vector3(.755,3.425,.255),minf(.286,4./maxi(1,lines[1].length())),"fff3cc")
	for i in 15:
		k.box(Vector3(-.113+i*.126,2.895,.251),Vector3(.068,.057,.019),ink if i<6 else TRIM,Vector3.ZERO,true)
	k.finish()
	return host
