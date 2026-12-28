extends SceneTree
## Pointer-driven route. Start a real save through the front door and use the
## same stops, decisions and HUD that ship with the game. No stat boosts.
const QA := preload("res://tests/qa_shutdown.gd")
var gs: Node
var audio: Node
var hud: Node
var main: Node
var failures := 0
var checks := 0
var cargo := "V"
var backstory := "coder"
var itinerary := "VVVVVV"
func _initialize() -> void: call_deferred("_start")
func _test_profile() -> bool:
	return str(ProjectSettings.get_setting("application/config/custom_user_dir_name","")).begins_with("HackerQuest-Fun-QA-Night-Line-")

func _start() -> void:
	if not _test_profile():
		printerr("Run tools/check_night_line.sh to protect your save.")
		quit(2)
		return
	var flags := OS.get_cmdline_user_args()
	if "--fare" in flags: itinerary = "$$$$$$"
	if "--mixed" in flags: itinerary = "$VV$V$" if "--fare" in flags else "V$$V$V"
	cargo = itinerary[0]
	for id: String in ["scrapper","runner","face"]:
		if "--"+id in flags: backstory = id
	seed(91)
	gs = root.get_node("GameState")
	audio = root.get_node("Audio")
	gs.new_game()
	# Let the OS finish activating a fresh graphical window before the first tap.
	await wait_n(18)
	await scenario()
	await finish()

func finish() -> void:
	await QA.drain(self)
	print("CHECKS ", checks, " FAILURES ",failures)
	quit(int(failures > 0))

func wait_n(n:=5)->void:
	for j in n:await process_frame
func snap(key: String) -> void:
	await wait_n(15)
	if DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw(false)
	var file := QA.output(key+".png")
	ok(root.get_texture().get_image().save_png(file) == OK,"Captured "+key)
	print("SHOT ",key)

func ok(condition:bool,what:String)->bool:
	checks+=1
	if not condition:
		print("FAIL: ",what)
		failures+=1
	return condition

func button(scope:Node,key:String)->Button:
	if scope is Button and (scope.text == key or scope.name == key) and scope.is_visible_in_tree() and not scope.disabled:
		return scope
	for c in scope.get_children():
		var b:=button(c,key)
		if b: return b
	return null

func tap(target: Vector2)->void:
	for pressed in [true,false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = target
		ev.global_position = target
		root.push_input(ev,true)
		await process_frame
	await wait_n(3)

func press(key:String,scope:Node=null)->bool:
	if scope == null:scope=current_scene
	var b:=button(scope,key)
	if not ok(b!=null,"Missing "+key):return false
	var ancestor:=b.get_parent()
	while ancestor and not ancestor is ScrollContainer:
		ancestor=ancestor.get_parent()
	if ancestor:
		ancestor.ensure_control_visible(b)
		await wait_n(2)
	var rect:=b.get_global_rect()
	if not ok(root.get_visible_rect().encloses(rect),"Button outside "+key+" "+str(rect)): return false
	await tap(rect.get_center())
	return true

func solve(call:Node,cargo:String="V")->void:
	await wait_n(5)
	for i in call.circuit.best_route(cargo):
		await tap(call.rail.global_position+call.rail.center(i))
	if not ok(call.circuit.done(),"route connected on screen"):return
	await tap(call._send.get_global_rect().get_center())
	await wait_n(9)

func follow(first:bool=false)->void:
	print("GUIDE ",hud._task.key," ",hud._task.title," ",hud._guide.text)
	if hud._guide.text != "Details": await press("FollowRoute",hud)
	await wait_n()
	if first: await snap("walk")
	var guard:=1100
	while main.player.route.walking and guard>0:
		guard-=1
		await physics_frame
	await wait_n()
	var reach:Node=main.player._current
	if hud._task.key == "trunk" and reach: await snap("last_platform")
	print("NEAR ", reach.prompt_text if reach else "none"," locked=",gs._ui_locks)
	if not gs.is_ui_locked() and reach and not main.terminal.visible and hud._task.key != "escape":
		if hud._task.key=="trunk":
			ok(hud._guide.text=="Open","Trunk ready at the top guide")
			await press("FollowRoute",hud)
			ok(main.has_node("UILayer/Showdown"),"Guide opens the final challenge directly")
		else:
			await press("ActionButton",hud)

func scenario()->void:
	change_scene_to_file("res://scenes/ui/title_screen.tscn")
	await scene_changed
	await wait_n()
	if not await press("Answer the call"):return
	var call := current_scene.get_node("Transmission")
	await solve(call,"")
	if not await press("Choose your operator"):return
	await wait_n(8)
	if backstory != "coder" and not await press(backstory.capitalize()):return
	if not await press("Enter the Plaza"):return
	await wait_n()
	ok(gs.background==backstory,"Character setup chooses "+backstory)
	main=current_scene
	hud=main.hud
	await snap("arrive")
	await press("MapButton")
	await snap("map")
	await press("Back to city")
	await press("MoreButton")
	await press("SettingsButton")
	await snap("settings")
	await press("Back to city")
	await press("ActionButton")
	await solve(main.get_node("UILayer/Transmission"),cargo)
	await snap("record")
	if not await press("Back to the street"):return
	await snap("saved")
	await press("QuestsButton")
	await snap("journal")
	await press("Back to city")
	if gs.cash < 100:
		await follow(true)
		await snap("patch")
		if not await press("ACCEPT"):return
		await follow()
		await snap("signal_job")
		if not await press("START"):return
		await snap("signal_work")
		for i in 4:
			if gs.active_jobs.is_empty():break
			var b:Dictionary=gs.active_jobs[0].puzzle
			if not await press(b.labels[b.answer[b.progress]]):return
		await snap("job_paid")
	await follow()
	await snap("shop_ready")
	if not await press("$100"):return
	await follow()
	await snap("gear")
	if not await press("EQUIP"):return
	await press("Back to city")
	await follow()
	if main.terminal.visible:
		await snap("desk")
		if not await press("DrawRoute"):return
		await snap("line1")
		await solve(main.terminal.desk._story)
		await snap("line1sent")
		if not await press("Back to desk"):return
		await snap("linked")
		if not await press("Exit",main.terminal):return
		await follow()
	await snap("challenge")
	ok(gs.reputation>=3 and gs.has_computer and gs.gear.get("rig","")=="rig_script","First crew ready")
