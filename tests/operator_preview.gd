extends "res://tests/route_driver.gd"
## Render the actual player rig, including several operators wearing the
## same hat at once. A shared mesh keyed only by headgear fails this case.
const Appearance := preload("res://scripts/nightline/appearance.gd")
const Operator := preload("res://scripts/nightline/operator.gd")
const Print := preload("res://scripts/nightline/print.gd")
const Model := preload("res://assets/iso/characters/char_player.tscn")
const SAMPLES := [
	{"skin":"peach"},
	{"skin":"sienna","dye":"silver","brows":"bold","eyes":"brown","beard":"goatee","marks":"stripes"},
	{"skin":"porcelain","dye":"teal","eyes":"amber","brows":"arch","lips":"berry","lashes":"wing","headphones":"gold"},
	{"skin":"bronze","dye":"copper","eyes":"green","blush":"peach","lashes":"soft","marks":"freckles","headphones":"none"},
	{"skin":"tan","dye":"chestnut","eyes":"green","brows":"straight","glasses":"round","marks":"freckles"},
	{"skin":"deep","dye":"espresso","eyes":"aqua","lips":"coral","lashes":"full","shadow":"lilac","marks":"star","headphones":"gold"},
	{"skin":"umber","dye":"ink","brows":"bold","beard":"beard","eyes":"amber","headphones":"gold"},
	{"skin":"sienna","dye":"honey","lips":"red","shadow":"lagoon","brows":"arch","lashes":"wing","headphones":"rose"},
	{"skin":"peach","dye":"violet","brows":"straight","glasses":"square","eyes":"blue","marks":"circuit"},
	{"skin":"porcelain","dye":"rose","brows":"arch","eyes":"green","lashes":"full","blush":"rose","lips":"berry","headphones":"gold"},
	{"skin":"bronze","dye":"cherry","glasses":"sun","marks":"circuit","headphones":"ice"},
	{"skin":"umber","dye":"silver","beard":"moustache","eyes":"violet","brows":"bold","headphones":"none"},
]


func scenario() -> void:
	root.content_scale_size = Vector2i(1080,1440)
	root.size = root.content_scale_size
	var stage := Control.new()
	root.add_child(stage)
	current_scene = stage
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Print.background(stage)
	var page := Print.column(Print.frame(stage,30,1020),14)
	var bar := Print.row(page)
	Print.label(bar, "YOUR OPERATOR", 58, UITheme.PAPER, UITheme.DISPLAY)
	Print.space(bar)
	var caption := Print.label(bar, "NIGHT LINE", 27, UITheme.MINT, UITheme.HEAD)
	var models: Array[Node3D] = []
	for row_index in 4:
		var row := Print.row(page,14)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		for col in 3:
			var card := Print.box(row,UITheme.GLASS,9)
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var stack := Print.column(card,8)
			var art := Control.new()
			art.clip_contents = true
			art.size_flags_vertical = Control.SIZE_EXPAND_FILL
			stack.add_child(art)
			var photo := Print.image(art, Print.scene(row_index))
			photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			photo.modulate = Color(.27,.40,.48)
			var pane := SubViewportContainer.new()
			pane.stretch = true
			art.add_child(pane)
			pane.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			var view := SubViewport.new()
			view.transparent_bg = true
			view.own_world_3d = true
			view.msaa_3d = Viewport.MSAA_4X
			pane.add_child(view)
			Operator.light_booth(view,true)
			var rig: Node3D = Model.instantiate()
			view.add_child(rig)
			models.append(rig)
			var id: String = Appearance.CHOICES.hair.keys()[row_index*3+col]
			var label := Print.label(stack,Appearance.CHOICES.hair[id],26,UITheme.PAPER,UITheme.STRONG)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for hat: String in ["hat_none","hat_cap","hat_beanie","hat_crown","hat_conductor","rear"]:
		caption.text = "NIGHT LINE" if hat == "hat_none" else ("BACK VIEW" if hat == "rear" else GameData.COSMETICS[hat].name.to_upper())
		for i in models.size():
			var rig := models[i]
			var look := Appearance.normalize(SAMPLES[i])
			look.hair = Appearance.CHOICES.hair.keys()[i]
			var skin: String = Appearance.COLORS.skin[SAMPLES[i].skin]
			var coat: String = ["raincoat","jacket_neon","hoodie_red","hoodie_gray"][i%4]
			rig.rotation.y = PI-.45 if hat == "rear" else [.3,0.,-.34][i%3]
			Operator.dress(rig,skin,coat,"hat_none" if hat=="rear" else hat,look)
			ok(rig.has_node("Body/Head/Details/Trim"),"Dressed "+look.hair+" with "+hat)
		await snap("operators_"+hat)
	if failures==0:print("OPERATOR PREVIEW PASSED")
