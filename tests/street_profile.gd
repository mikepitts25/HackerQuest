extends SceneTree
## All ten street views, including the secured interior. Never pass a
## fixed FPS to this workload. Frame intervals include presentation and other
## load on the machine. Do not equate them with GPU time or device speed.
const QA := preload("res://tests/qa_shutdown.gd")
const SAMPLES := 180
const WARMUP := 90
const SHOTS := {
	"home":Vector3.ZERO, "plaza":Vector3(22,0,39.1), "market":Vector3(14,0,13.5),
	"underpass":Vector3(41.6,0,16), "corp_row":Vector3(8.1,0,23.5),
	"darknet":Vector3(12.6,0,23.1), "drowned_quarter":Vector3(11.24,0,16.91),
	"low_tide":Vector3(8.66,0,8.66), "kite_pier":Vector3(8.81,0,8.99),
	"corp_datacenter":Vector3(24.6,0,23.96)
}


func _initialize() -> void:
	var profile: String = ProjectSettings.get_setting("application/config/custom_user_dir_name","")
	if not profile.begins_with("HackerQuest-Fun-QA-Night-Line-") or OS.get_environment("HACKERQUEST_QA_OUTPUT").is_empty() or DisplayServer.get_name()=="headless":
		printerr("Use tools/check_night_line.sh --profile on a graphical host.")
		quit(2)
		return
	root.content_scale_size = Vector2i(720,1280)
	root.size = Vector2i(720,1280)
	call_deferred("_start")


func _start() -> void:
	var state := root.get_node("GameState")
	state.new_game()
	seed(104)
	# Keep Jin in the club and Orla on the roof in every comparison.
	state.street_seed = 13
	state.is_new_game = false
	state.reputation = 124
	state.status_seen = state.status_index()
	state.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
	state.line_started = true
	state.last_district = "home"
	state.equipped.outfit = "raincoat"
	change_scene_to_file("res://scenes/iso/iso_main.tscn")
	await scene_changed
	var game := current_scene
	var viewport := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	game.hud.close_blocking_ui()
	var report := {"adapter":RenderingServer.get_video_adapter_name(),"engine":Engine.get_version_info().string,
			"window":[root.size.x,root.size.y],"warmup":WARMUP,"samples":SAMPLES,"values":["median","p95"],"views":{}}
	for id: String in SHOTS:
		if id!="home":
			game.go_to(id,"from_corp" if id=="corp_datacenter" else "fast_travel")
			game.player.global_position = SHOTS[id]
			game.player.reset_proximity()
		if game.current_district_id!=id:
			printerr("ERROR: Could not reach "+id)
			quit(1)
			return
		for i in WARMUP: await process_frame
		var view := await _sample(viewport)
		var here: Vector3 = game.player.global_position
		view["position"] = [here.x,here.y,here.z]
		report.views[id] = view
		print("VIEW ",id," ",JSON.stringify(view))
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image.save_png(QA.output(id+".png"))!=OK:
			printerr("ERROR: Unable to write "+id)
			quit(1)
			return
	var file := FileAccess.open(QA.output("streets.json"),FileAccess.WRITE)
	if not file:
		printerr("ERROR: Unable to open the report.")
		quit(1)
		return
	file.store_string(JSON.stringify(report,"  ")+"\n")
	file.close()
	await QA.drain(self)
	print("STREET PROFILE COMPLETE")
	quit()


func _sample(viewport: RID) -> Dictionary:
	var readings := {"calls":[],"primitives":[],"objects":[],"cpu_ms":[],"gpu_ms":[],"interval_us":[],"video_mib":[]}
	var anchor := Time.get_ticks_usec()
	for i in SAMPLES:
		await process_frame
		var tick := Time.get_ticks_usec()
		readings.interval_us.append(tick-anchor)
		anchor = tick
		readings.calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		readings.primitives.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		readings.objects.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
		readings.video_mib.append(snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.,.1))
		readings.cpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		readings.gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
	var result := {}
	for key: String in readings:
		var list: Array = readings[key]
		list.sort()
		result[key] = null if key=="gpu_ms" and list.back()==0. else [list[SAMPLES/2],list[int(SAMPLES*.95)]]
	return result
