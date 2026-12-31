extends RefCounted
## Fill the clips at the postbox with the actual pictures a player took.
## Two static surfaces even when all ten prints and Pix's bonus are up.
const Print := preload("res://scripts/nightline/print.gd")
const Show := preload("res://scripts/nightline/shore/show.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const SHEETS := [
	"res://assets/nightline/shore/carriage.png",
	"res://assets/nightline/shore/harbour.png",
]
var _batches := {}
var _paper := {}


static func art(i: int) -> AtlasTexture:
	return Print.scene(i%6,load(SHEETS[i/6]))


# Pix's extra print goes in the centre of the sorting room clothesline.
static func image_index(slot: int) -> int:
	var photos: Dictionary = GameState.shore.get("photos",{})
	if slot==5: return 11 if photos.size()==10 else -1
	var i := slot-1 if slot>5 else slot
	return i if photos.has(Book.ZONES[i]) else -1


static func hang(stage: Node3D) -> void:
	var collection := new()
	var rack := Show.joint(stage,"PhotoRack")
	var k := Show.Kit.new(rack)
	for s in [-1,1]:
		var post := Vector3(1.307*s,.82,-.488)
		k.line(post,post+Vector3.UP*2.965,.051,Show.INK)
		k.line(post,Vector3(.51*s,.82,-.26),.058,Show.BRASS)
		k.pod(post+Vector3.UP*2.966,Vector3.ONE*.142,Show.GOLD,Vector3.ZERO,true)
	var count := 0
	for row in 2:
		var y := 3.717-.447*row
		var prev := Vector3(-1.307,y,-.485)
		for j in 6:
			var x := (j-2.)*.492 if j<5 else 1.307
			var point := Vector3(x,y-.103+.061*x*x,-.485)
			k.line(prev,point,.023,Show.BRASS)
			prev = point
			if j==5: continue
			var i := row*5+j
			if GameState.shore.photos.has(Book.ZONES[i]):
				collection.pin(k,i,point)
				count += 1
			else:
				k.pod(point,Vector3(.071,.077,.071),Book.INK[i],Vector3.ZERO,true)
	k.finish()
	collection.finish(rack)
	rack.set_meta("prints",count)


func pin(k: Show.Kit, i: int, point: Vector3) -> void:
	var p := point-Vector3.UP*.19
	var angle := .107*sin(i*3.812+.2)
	var rot := Vector3(0,0,angle)
	k.box(p,Vector3(.457,.35,.026),Show.MILK,rot,true)
	k.box(point+Vector3(0,-.013,.051),Vector3(.056,.116,.059),Show.BRASS)
	var sheet := i/6
	if not _batches.has(sheet):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[sheet] = surface
		_paper[sheet] = load(SHEETS[sheet])
	var batch: SurfaceTool = _batches[sheet]
	var tex := Print.scene(i%6,_paper[sheet])
	var size := tex.atlas.get_size()
	for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ONE,Vector2.DOWN,Vector2.ZERO]:
		var place := Vector3((corner.x-.5)*.417,(.5-corner.y)*.276+.013,.018)
		batch.set_uv((tex.region.position+tex.region.size*corner)/size)
		batch.add_vertex(p+place.rotated(Vector3.BACK,angle))


func finish(parent: Node3D) -> void:
	for key: int in _batches:
		var panel := MeshInstance3D.new()
		var surface: SurfaceTool = _batches[key]
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_texture = _paper[key]
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		surface.set_material(mat)
		panel.mesh = surface.commit()
		panel.name = "Prints%d"%key
		panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(panel)
