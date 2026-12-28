extends SceneTree
## Rasterize the original vector wordmark at a constant 264-point width
## for the two iOS launch storyboard scales. Run with godot --headless
## --script res://tools/render_launch_marks.gd from the project root.
func _initialize() -> void:
	var wordmark := FileAccess.get_file_as_string("res://assets/nightline/wordmark.svg")
	for density in [2,3]:
		var image := Image.new()
		if image.load_svg_from_string(wordmark, .2*density) != OK:
			quit(1)
			return
		if image.save_png("res://assets/nightline/launch%d.png" % density) != OK:
			quit(1)
			return
	quit(0)
