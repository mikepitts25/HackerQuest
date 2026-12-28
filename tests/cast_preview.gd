extends "res://tests/route_driver.gd"
## Draw the street actors beside their actual dialogue portraits. Every joint
## stays on the source rig, including coat and cloak variants.
const Print := preload("res://scripts/nightline/print.gd")
const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const ACTORS := [
	["pix","glitch","marlowe","vex","sparks","tess"],
	["cipher","oracle","fathom","ozark","riot","tracker_unit"],
	["byte_bully","packet_jackal","tunnel_warden","ice_barron","ghost_admin","deep_marrow"]
]


func scenario() -> void:
	var district := load("res://scripts/iso/district_3d.gd")
	var stage := Control.new()
	root.add_child(stage)
	current_scene = stage
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(stage)
	var page := Print.column(Print.frame(stage,22,720),12)
	for i in ACTORS.size():
		Print.clear(page)
		Print.label(page,"NIGHT LINE    /    "+["CONTACTS","THE HARBOUR","THE CREW"][i],32,UITheme.GOLD,UITheme.HEAD)
		for y in 2:
			var row := Print.row(page)
			row.size_flags_vertical = Control.SIZE_EXPAND_FILL
			for x in 3:
				var id: String = ACTORS[i][x+3*y]
				var actor: Node3D = load(district.CHAR_SCENES.get(id,district.CITIZEN_SCENE)).instantiate()
				var rig := actor.find_child("Head",true,false) as MeshInstance3D
				var head_path := actor.get_path_to(rig)
				var hair_count: int = rig.get_child_count()
				Wardrobe.dress(actor,id)
				ok(actor.get_meta("portrait","")==id and actor.get_node(head_path)==rig,"Rig preserved "+id)
				ok(rig.mesh is ArrayMesh and rig.get_child_count()>hair_count,"Detailed head "+id)
				var card := Print.box(row,UITheme.GLASS,7)
				card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var stack := Print.column(card,4)
				Print.image(stack,Print.face(id),Vector2(0,200))
				_mount(stack,actor)
				var label := Print.label(stack,GameData.NPCS.get(id,GameData.ENEMIES.get(id,{})).get("name",id),24,UITheme.PAPER,UITheme.HEAD)
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		await snap("cast%d" % i)
	if failures==0:print("CAST PREVIEW PASSED")


func _mount(stack: Control, actor: Node3D) -> void:
	var window := SubViewportContainer.new()
	window.stretch = true
	window.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(window)
	var booth := SubViewport.new()
	booth.transparent_bg = true
	booth.own_world_3d = true
	booth.msaa_3d = Viewport.MSAA_4X
	window.add_child(booth)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 1.94
	booth.add_child(cam)
	cam.position = Vector3(0,1.67,4)
	cam.look_at(Vector3(0,.744,0))
	for data in [[Vector3(-37,28,0),"ffebd4",1.58],[Vector3(-10,-50,0),"b3cdff",.71],[Vector3(-25,162,0),"4dffeb",3.17]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = data[0]
		light.light_color = Color(data[1])
		light.light_energy = data[2]
		booth.add_child(light)
	actor.rotation.y = .34
	booth.add_child(actor)
