extends "res://tests/navigation_test.gd"
## Real touches, keys, a save and the existing street rig. No player profile.
const Appearance := preload("res://scripts/nightline/appearance.gd")
const Models := preload("res://scripts/nightline/models.gd")
const Line := preload("res://scripts/nightline/line.gd")
const TITLE := "res://scenes/ui/title_screen.tscn"
const TARGET := {
	"gender":"woman", "frame":"slim", "hair":"buns", "dye":"rose", "eyes":"green",
	"brows":"arch", "lashes":"full", "beard":"none", "glasses":"none",
	"shadow":"plum", "blush":"rose", "lips":"berry", "marks":"freckles", "headphones":"gold",
}


func scenario() -> void:
	nav = root.get_node("Navigation")
	gs.reduced_motion = true
	change_scene_to_file(TITLE)
	await scene_changed
	await wait_n()
	await _call()
	if failures: return
	await _create()
	if failures: return
	await _edit()
	if failures: return
	await _resume()
	if failures == 0: print("OPERATOR STYLE PASSED")


func _has_copy(scope: Node, words: String) -> bool:
	for label: Label in scope.find_children("*","Label",true,false):
		if label.is_visible_in_tree() and words in label.text: return true
	return false


func _drag(points: Array[Vector2]) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = points.front()
	root.push_input(touch,true)
	await process_frame
	for i in range(1,points.size()):
		var move := InputEventScreenDrag.new()
		move.index = 0
		move.position = points[i]
		move.relative = points[i] - points[i-1]
		root.push_input(move,true)
		await process_frame
	touch.pressed = false
	touch.position = points.back()
	root.push_input(touch,true)
	await wait_n()


func _shape(rig: Node3D) -> int:
	# Cuts use both beveled pieces (Trim) and a batch of round pieces.
	var trim: MeshInstance3D = rig.get_node("Body/Head/Details/Trim")
	var points: PackedVector3Array = trim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var shape := [hash(points)]
	for child in trim.get_parent().get_children():
		if child is MultiMeshInstance3D:
			for i in child.multimesh.instance_count:
				shape.append(child.multimesh.get_instance_transform(i))
	return hash(shape)


func _phone(editor: Control) -> void:
	# Match the tall reference screen and reserve room for the sensor and
	# home indicator. Recheck the same draft after a wide desktop resize.
	var initial := root.size
	var draft: Dictionary = editor._choice.duplicate()
	root.size = Vector2i(589,1280)
	await wait_n()
	var frame: MarginContainer = editor._scroll.get_parent().get_parent()
	frame.add_theme_constant_override("margin_top",118)
	frame.add_theme_constant_override("margin_bottom",74)
	await wait_n()
	for id: String in editor.TABS:
		if not await press("Tab_"+id):return
		var bottom := button(editor,"Enter the Plaza").get_global_rect().end.y
		ok(button(editor,"Shuffle").global_position.y>=118. and bottom<=root.get_visible_rect().end.y-73., "Phone insets "+id)
		ok(editor._scroll.get_v_scroll_bar().max_value<=editor._scroll.size.y+1., "Visible phone choices "+id)
		await snap("phone_"+id)
	root.size = Vector2i(800,450)
	await wait_n()
	if not await press("Tab_features"):return
	ok(root.get_visible_rect().encloses(editor._scroll.get_global_rect()),"Wide window keeps the choices in view")
	ok(editor._choice==draft,"Changing tabs or window size keeps every selection")
	await snap("operator_wide")
	root.size = initial
	await wait_n()


func _call() -> void:
	if not await press("NewGame"):return
	var call := current_scene.get_node("Transmission")
	var rail: Control = call.rail
	var start := rail.global_position + Vector2(rail.center(4))
	ok(_has_copy(call,"CONNECT PIX TO TRAIN NINE") and _has_copy(call,Line.CALL), "First call goal and unchanged radio caption")
	ok(rail.first_call and not rail.is_processing() and call._send.disabled and call._undo.disabled, "Practice is untimed and reduced motion is static")
	await snap("first_call")
	await tap(start)
	ok("dot above" in call._guide.text and call.circuit.taps.is_empty(), "Touching the lit start explains the first move")
	await tap(rail.global_position+rail.center(5))
	await tap(rail.global_position+rail.center(9))
	ok("Undo 1 link" in call._guide.text, "Wrong branch gives a precise rewind")
	if not await press("Hint"):return
	ok("Undo 1 link" in call._guide.text and rail.hint == -1, "No false next link")
	if not await press("Undo"):return
	if not await press("Hint"):return
	ok(rail.hint == 1 and call.circuit.taps == [5], "Hint does not draw the wire")
	await tap(rail.global_position+rail.center(1))
	ok(call._count.text=="RELAY ON" and "top wire" in call._guide.text, "Power reaches the relay")
	await snap("first_relay")
	await _drag([rail.global_position+rail.center(1),rail.global_position+rail.center(3),rail.global_position+rail.center(7)])
	ok(call.circuit.done() and call._send.text=="Open the line" and not call._send.disabled,"Finish on the train by dragging")
	await snap("first_connected")
	if not await press("Send"):return
	ok(_has_copy(call,"LIO") and _has_copy(call,Line.SISTER) and _has_copy(call,"save a passenger") and _has_copy(call,"Plaza"),"Lio, stakes and destination on the same receipt")
	ok(not gs.has_save() and gs.line_history.is_empty() and gs.cash==15 and gs.heat==0,"First call never sells a voice or touches the career")
	await snap("first_reply")
	if not await press("Continue"):return
	await wait_n(10)


func _create() -> void:
	var editor := current_scene
	if not ok(editor.has_method("_select_skin"),"Creation screen"):return
	var rig: Node3D = editor._stand._model
	ok(not rig.get_node("AnimationPlayer").is_playing(),"Static operator when motion is reduced")
	editor._handle_edit.text = "Echo"
	for id: String in ["gender_woman","skin_peach","Runner"]:
		if not await press(id):return
	var profile: Dictionary = editor._choice.duplicate()
	var previous_steps: int = editor._history.size()
	await snap("operator_profile")
	if not await press("Shuffle"):return
	for field: String in ["gender","skin","frame","outfit","hat","background"]:
		ok(editor._choice[field]==profile[field],"Shuffle protects "+field)
	ok(editor._choice.hair != profile.hair, "Shuffle visibly changes the haircut")
	if not await press("Undo"):return
	ok(editor._choice==profile and editor._history.size()==previous_steps,"Undo restores the entire draft in one step")
	var before := Models._rigid.size()
	if not await press("Tab_hair"):return
	if not ok(editor._stand._close_up, "Hair gets a closer camera"):return
	var signatures := {}
	for id: String in Appearance.CHOICES.hair:
		if not await press("hair_"+id):return
		signatures[_shape(rig)] = true
	ok(signatures.size() == Appearance.CHOICES.hair.size(),"Distinct cuts on the same live rig")
	ok(Models._rigid.size()==before, "Trying cuts does not retain every combination globally")
	for id: String in ["hair_buns","dye_rose"]:
		if not await press(id):return
	await snap("operator_hair")
	var start: Vector2 = editor._stand.get_global_rect().get_center()
	var yaw := rig.rotation.y
	await _drag([start, start+Vector2.RIGHT*68])
	ok(absf(rig.rotation.y-yaw) > .5, "Turntable responds to a finger drag")
	if not await press("Zoom"):return
	ok(not editor._stand._close_up,"Zoom control returns to full rig")
	for id: String in ["Tab_features","eyes_green","brows_arch","lashes_full"]:
		if not await press(id):return
	ok(editor._stand._close_up and is_zero_approx(rig.rotation.y),"Features return to a face-on close-up")
	await snap("operator_features")
	for id: String in ["Tab_makeup","shadow_plum","blush_rose","lips_berry","marks_freckles"]:
		if not await press(id):return
	await snap("operator_makeup")
	for id: String in ["shadow_none","blush_none","lips_none","marks_none"]:
		if not await press(id):return
	ok(rig.get_node("Body/Head").material_override is StandardMaterial3D,"Removing the last tint restores the plain skin material")
	for _i in 4:
		if not await press("Undo"):return
	for id: String in ["Tab_style","frame_slim","headphones_gold","Cap"]:
		if not await press(id):return
	await snap("operator_style")
	var with_hat := _shape(rig)
	if not await press("Tab_hair"):return
	ok(_shape(rig)!=with_hat and editor._choice.hat=="hat_cap" and "Hat hidden" in editor._values.hair.text, "Show the cut without losing the hat")
	if not await press("Tab_style"):return
	ok(_shape(rig)==with_hat,"Leaving Hair restores the hat on the same cut")
	await _phone(editor)
	if failures:return
	ok(not gs.has_save() and gs.appearance==Appearance.DEFAULT,"No changes to live state before Enter")
	if not await press("Enter the Plaza"):return
	await wait_n(12)
	main=current_scene
	hud=main.hud
	ok(gs.appearance == TARGET and gs.peek_save().appearance==TARGET and gs.owned("hoverboard"),"Every option and the original perk persisted")
	ok(gs.equipped.hat=="hat_cap" and gs.equipped.outfit=="raincoat","Headgear and clothing stay separate")
	_check_live_rig()
	await snap("operator_plaza")
	if not await press("ActionButton"):return
	var board := main.get_node("UILayer/Transmission")
	ok("Go up to save" in board._guide.text and not board.rail.first_call,"First real choice explains the two routes")
	await snap("first_choice")
	await tap(board.rail.global_position+board.rail.center(8))
	ok("gold $" in board._guide.text and "cost you the voice" in board._guide.text, "Cash route explains the price before choosing")
	if not await press("Undo"):return
	await tap(board.rail.global_position+board.rail.center(0))
	ok("pink wave" in board._guide.text and "until you send" in board._guide.text, "Voice route explains when the decision becomes final")
	await solve(board,"V")
	if not await press("Back to the street"):return
	ok(gs.line_history.plaza=="V" and gs.cash==57, "Real fare rules unchanged")


func _check_live_rig() -> void:
	var body: Node3D = main.player.get_node("Visual/Body")
	var head: MeshInstance3D = body.get_node("Head")
	ok(body.scale.x<1. and is_equal_approx(head.scale.x*body.scale.x,1.12),"Slim frame preserves head proportions")
	var paint := head.material_override as ShaderMaterial
	if not ok(paint!=null,"Makeup on actual street avatar"):return
	ok(paint.get_shader_parameter("lip_tint") == Color(Appearance.COLORS.lips.berry), "Saved lipstick applied on street")


func _edit() -> void:
	var bytes := FileAccess.get_file_as_bytes(gs.SAVE_PATH)
	var original: Dictionary = gs.appearance.duplicate()
	var position: Vector3 = main.player.global_position
	if not await press("MoreButton"):return
	if not await press("EditLook"):return
	var editor := hud.get_node_or_null("EditOperator")
	if not ok(editor and in_page(editor,"Editor") and gs.is_ui_locked(),"Street input stays locked"):return
	ok(editor._choice.hair=="buns" and not editor._buttons.has("background"), "Edit opens the saved style without a new perk")
	ok(owner()==editor._buttons.skin.peach, "Focus starts on the saved skin tone")
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await joy(JOY_BUTTON_A)
	ok(editor._choice.skin=="tan" and owner().has_focus(true), "Directional selection and visible controller focus")
	await joy(JOY_BUTTON_DPAD_UP)
	await joy(JOY_BUTTON_DPAD_UP)
	if not ok(owner() in editor._tabs.values(), "Move up from the profile to the tabs"):return
	for _i in 4: await joy(JOY_BUTTON_DPAD_LEFT)
	await joy(JOY_BUTTON_DPAD_RIGHT)
	await key(KEY_ENTER)
	if not ok(editor._page=="hair" and owner()==editor._tabs.hair,"Keyboard activates the focused hair tab"):return
	await joy(JOY_BUTTON_DPAD_DOWN)
	if not ok(owner() in editor._buttons.hair.values(),"D-pad goes from tab to haircut"):return
	await joy(JOY_BUTTON_A)
	ok(owner()==editor._buttons.hair[editor._choice.hair], "Controller applies the focused cut")
	await snap("operator_focus")
	for _i in 8:
		await joy(JOY_BUTTON_RIGHT_SHOULDER)
		in_page(editor,"Shoulder traversal")
	await key(KEY_RIGHT)
	await key(KEY_E)
	ok(main.player.global_position.distance_to(position)<.001 and not main.has_node("UILayer/Transmission"), "No movement or interaction behind the editor")
	if not await press("Tab_style"):return
	ok(not button(editor,"Neon") and not button(editor,"Beanie"),"Locked wardrobe items unavailable")
	ok(not gs.save_appearance(gs.skin_tone,original,"jacket_neon","hat_cap"),"Direct save cannot grant paid apparel")
	if not await press("No hat"):return
	await joy(JOY_BUTTON_B)
	ok(owner() == button(hud,"EditLook") and nav.page() == hud._more_modal.root,"Cancel restores More focus")
	ok(FileAccess.get_file_as_bytes(gs.SAVE_PATH)==bytes and gs.appearance==original and gs.equipped.hat=="hat_cap","Cancel leaves memory and disk intact")
	if not await press("EditLook"):return
	editor=hud.get_node("EditOperator")
	for id: String in ["gender_nonbinary","skin_umber","Tab_hair","hair_braids","dye_violet","Tab_features","glasses_round","Tab_style","No hat"]:
		if not await press(id):return
	await snap("operator_edit")
	var staged: String = gs.SAVE_PATH+".new"
	if not ok(DirAccess.make_dir_absolute(staged)==OK,"Block staged write"):return
	var attempted := await press("Save changes")
	ok(DirAccess.remove_absolute(staged)==OK, "Restore writes")
	if not attempted:return
	if not ok(is_instance_valid(editor) and editor._error.visible and gs.appearance==original and FileAccess.get_file_as_bytes(gs.SAVE_PATH)==bytes,"Disk failure preserves both profiles and the editor"):return
	await snap("operator_save_error")
	if not await press("Save changes"):return
	ok(nav.page()==hud._more_modal.root and "Nonbinary" in hud._operator_summary.text,"Identity updated and More restored")
	ok(not _has_copy(hud,"Couldn’t open the save file"),"No stale error after a successful retry")
	ok(gs.appearance.hair=="braids" and gs.equipped.hat=="hat_none" and gs.skin_tone=="603626", "Retry saves current draft")
	ok(gs.cash==57 and gs.line_history.plaza=="V" and gs.owned("hoverboard") and gs.background=="runner","No rewards or story changes from editing")
	await snap("operator_more")
	if not await press("Back to city"):return
	ok(not gs.is_ui_locked() and nav.page()==hud,"Release the street input lock")
	_check_live_rig()


func _resume() -> void:
	var after: Dictionary = gs.appearance.duplicate()
	if not await press("MoreButton"):return
	if not await press("SettingsButton"):return
	if not await press("Title"):return
	await wait_n(14)
	if not await press("NewGame"):return
	var book := current_scene.get_node("Operators")
	ok(_has_copy(book,"Nonbinary") and book._entries[0].appearance==after,"Roster identity and appearance match the save")
	await snap("operator_roster")
	if not await press("ResumeSlot1"):return
	await wait_n(14)
	main=current_scene
	ok(gs.appearance==after and gs.skin_tone=="603626" and gs.equipped.hat=="hat_none","Operator survives a title reload")
	_check_live_rig()
	var partial := Appearance.normalize({"hair":"bob","eyes":"retired","gender":2,"dye":["ink"],"lashes":null})
	ok(partial.hair=="bob" and partial.eyes=="ink" and partial.gender=="unlisted" and partial.lashes=="none" and partial.dye=="ink","Unknown styling falls back independently")
