extends SceneTree
## Read-only smoke test of the exported PCK. Boots the configured main scene
## and sends the same close event as the Mac title bar. Does not start a run.
func _initialize() -> void:
	_check.call_deferred()


func _check() -> void:
	if ProjectSettings.get_setting("application/config/custom_user_dir_name","") != "HackerQuest-Night-Line-Preview":
		printerr("ERROR: Launch profile is not isolated.")
		quit(1)
		return
	for k: String in ProjectSettings.get_property_list().map(func(p: Dictionary) -> String:return p.name):
		if k.begins_with("autoload/MCP"):
			printerr("ERROR: Editor service in build.")
			quit(1)
			return
	var before := _save_bytes()
	for old in ["icon.svg","assets/audio/sfx/click.mp3","assets/nightline/harbor.png","assets/nightline/bay.png",
			"scripts/iso/starter_hint.gd","scripts/ui/city_backdrop.gd",
			"scenes/proto/iso_playground.gd","scripts/iso/iso_playground.gd"]:
		if ResourceLoader.exists("res://"+old):
			printerr("ERROR: Unused resource in export ",old)
			quit(1)
			return
	for entry in ["assets/nightline/bell.svg","assets/nightline/stations.png",
			"assets/nightline/night_signal.png","assets/nightline/poster.gdshader","assets/nightline/wordmark.gdshader",
			"assets/nightline/backplane.gdshader","assets/ui/line_icons.svg","assets/ui/movement_stick.svg",
			"scripts/ui/rail_plate.gd","scripts/ui/signal_art.gd",
			"assets/nightline/arcade.png","assets/nightline/stock.png","assets/nightline/gear.png","assets/nightline/trades.png",
			"scripts/nightline/cabinet.gd","scripts/nightline/dispatch.gd","scripts/nightline/inspection.gd",
			"assets/nightline/keepsakes.png","assets/nightline/endings.png","assets/nightline/locals.png",
			"assets/audio/voice/call.mp3","assets/audio/voice/lio.mp3","assets/audio/voice/waiting.mp3",
			"assets/audio/voice/rook_intro.mp3","assets/audio/voice/rook_mix.mp3",
			"assets/audio/voice/paz_board.mp3","assets/audio/voice/paz_reply.mp3",
			"assets/audio/voice/sena_string.mp3","assets/audio/voice/sena_ray.mp3",
			"assets/audio/sfx/quay.wav","assets/audio/sfx/carriage.wav","assets/audio/sfx/switch.wav",
			"assets/nightline/weather.gdshader","scenes/iso/iso_main.tscn",
			"assets/nightline/tide/crew.png","assets/nightline/tide/venues.png",
			"assets/nightline/tide/kitchen.png","assets/nightline/tide/steam.gdshader",
			"scripts/nightline/tide/performance.gd","scripts/nightline/tide/skylark.gd",
			"scripts/nightline/tide/company.gd","scripts/nightline/tide/asides.gd",
			"scripts/nightline/tide/quayside.gd","scripts/nightline/tide/supper.gd",
			"assets/audio/music/afterimage.ogg","assets/audio/music/skywire.ogg",
			"assets/audio/music/postmark.ogg","assets/audio/music/turnstiles.ogg",
			"assets/audio/music/red_envelopes.ogg","assets/audio/music/undertow.ogg",
			"assets/audio/music/carbon_copy.ogg","assets/audio/music/cold_storage.ogg",
			"assets/audio/music/phosphor.ogg","assets/audio/music/float_lights.ogg",
			"assets/audio/music/night_bus.ogg","scripts/nightline/bus/stop.gd","scripts/nightline/bus/timetable.gd",
			"scripts/nightline/bus/salon.gd","scripts/nightline/bus/punch_desk.gd","scripts/nightline/bus/casebook.gd",
			"scripts/nightline/shore/crew_calls.gd","scripts/combat/reinforcements.gd",
			"assets/nightline/bus/riders.png","assets/nightline/bus/runs.png","assets/nightline/bus/weather.png",
			"assets/nightline/bus/couplet.gdshader","assets/nightline/bus/window.gdshader",
			"assets/audio/voice/shelter_oona.mp3","assets/audio/voice/shelter_kit.mp3",
			"assets/audio/voice/shelter_del.mp3","assets/audio/voice/shelter_yuzu.mp3",
			"assets/audio/voice/shelter_nils.mp3","assets/audio/voice/shelter_saff.mp3",
			"assets/audio/voice/shelter_remy.mp3","assets/audio/voice/shelter_han.mp3",
			"assets/audio/voice/shelter_zia.mp3","assets/audio/voice/shelter_walt.mp3",
			"assets/audio/voice/shelter_fern.mp3","assets/audio/voice/shelter_dot.mp3",
			"assets/audio/voice/shelter_dex.mp3","assets/audio/voice/shelter_punch.mp3",
			"assets/audio/voice/bea_find.mp3","assets/audio/voice/min_find.mp3",
			"assets/audio/voice/rafi_find.mp3","assets/audio/voice/vera_find.mp3",
			"assets/audio/voice/kiko_find.mp3","assets/audio/voice/alma_find.mp3",
			"assets/audio/voice/ida_find.mp3","assets/audio/voice/moss_find.mp3",
			"assets/nightline/shore/keepers.png","assets/nightline/shore/witnesses.png",
			"assets/nightline/shore/carriage.png","assets/nightline/shore/harbour.png","assets/nightline/shore/stamps.png",
			"scripts/nightline/shore/post_office.gd","scripts/nightline/shore/album.gd",
			"scripts/nightline/shore/street.gd","scripts/nightline/shore/showcase.gd",
			"scripts/nightline/shore/music_box.gd","scripts/nightline/shore/cold_aisle.gd",
			"assets/nightline/shore/dusk_glass.gdshader","assets/nightline/shore/read_light.gdshader",
			"assets/audio/tide/floor.wav","assets/audio/tide/tunnel.wav",
			"assets/audio/tide/door.wav","assets/audio/tide/rain.wav",
			"assets/audio/sfx/induction.wav",
			"scenes/iso/districts/low_tide_3d.tscn","scenes/iso/districts/kite_pier_3d.tscn",
			"scripts/nightline/tide/backstage.gd","scripts/nightline/tide/glider.gd",
			"assets/nightline/tide/backline.gdshader","assets/nightline/tide/manta.gdshader",
			"scripts/nightline/station_office.gd","scripts/nightline/last_train.gd","scripts/nightline/trace_review.gd",
			"scripts/nightline/operators.gd","scripts/nightline/neighborhood.gd","scripts/nightline/street_plan.gd",
			"scripts/nightline/appearance.gd","scripts/nightline/operator_hair.gd","scripts/nightline/operator_portrait.gd",
			"assets/nightline/makeup.gdshader","assets/ui/icons/operator.svg",
			"scripts/nightline/preferences.gd","scripts/nightline/credits.gd","assets/ui/icons/fader.svg",
			"scripts/nightline/passenger.gd","scripts/nightline/speech.gd","scripts/nightline/cafe_booth.gd"]:
		if not load("res://"+entry):
			printerr("ERROR: Missing resource ",entry)
			quit(1)
			return
	if not FileAccess.file_exists("res://assets/fonts/OFL.txt") or ResourceLoader.exists("res://tests/campaign_test.gd") or ResourceLoader.exists("res://tests/bus_driver.gd"):
		printerr("ERROR: Export filters failed.")
		quit(1)
		return
	if change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene")) != OK:
		printerr("ERROR: Cannot boot.")
		quit(1)
		return
	await scene_changed
	for frame in 12: await process_frame
	if auto_accept_quit or root.get_node("Audio").current_track()!="title" or not current_scene.find_child("NewGame",true,false):
		printerr("ERROR: Title was not ready.")
		quit(1)
		return
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	if before!=_save_bytes():
		printerr("ERROR: Title screen changed the save.")
		quit(1)
		return
	print("NIGHT LINE PACK PASSED")
	await create_timer(2.).timeout
	printerr("ERROR: Close timed out.")
	quit(1)


func _save_bytes() -> Dictionary:
	var slots := {}
	for path: String in root.get_node("GameState").SAVE_SLOTS:
		if FileAccess.file_exists(path): slots[path] = FileAccess.get_file_as_bytes(path)
	return slots
