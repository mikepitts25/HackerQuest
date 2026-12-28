extends "res://tests/route_driver.gd"
## Render against flat black so a missing shader, invisible mesh or reduced
## motion that still animates is observable independently of street movement.

func sample_surface() -> Image:
	await wait_n()
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()


func scenario() -> void:
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	root.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sky: Control = load("res://scripts/nightline/weather.gd").new()
	bg.add_child(sky)
	root.size = Vector2i(540,960)
	await wait_n()
	ok(sky._field.visible and sky._field.mesh.get_surface_count()==1,"A single weather surface")
	ok(sky._field.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==512,"128 indexed quads")
	var render := DisplayServer.get_name()!="headless"
	var dry: Image
	if render:
		var drops := await sample_surface()
		var second := await sample_surface()
		var count := 0
		for i in range(0,drops.get_width(),2):
			for j in range(0,drops.get_height(),2):
				if drops.get_pixel(i,j).b>.01:
					count+=1
		print("RAIN ",count," lit samples")
		ok(count>120 and count<5000 and drops.get_data()!=second.get_data(),"Rain is visible, sparse and moving")
	gs.reduced_motion = true
	gs.stats_changed.emit()
	ok(not sky._field.visible,"Reduced motion suppresses rain")
	if render:
		dry = await sample_surface()
		ok(dry.get_data()==(await sample_surface()).get_data(),"No residual motion")
	sky.strength = 0.
	sky.sunrise(true)
	ok(sky._sun.visible and not sky._field.visible,"Still sunrise")
	if render:
		var quiet := await sample_surface()
		ok(dry.get_data()!=quiet.get_data() and quiet.get_data()==(await sample_surface()).get_data(),"Daybreak remains visible and still")
	gs.reduced_motion = false
	gs.stats_changed.emit()
	ok(sky._field.visible and sky._air.get_shader_parameter("morning"),"Motes replace raindrops")
	sky.sunrise(false)
	ok(not sky._field.visible and not sky._sun.visible,"No outdoor layer inside")
	sky.strength = .53
	ok(sky._field.visible and is_equal_approx(sky._air.get_shader_parameter("strength"),.53),"Return to the rainy street")
	if failures==0:print("WEATHER PASSED")
