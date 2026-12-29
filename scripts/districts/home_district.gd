extends "res://scripts/district.gd"
## Legacy 2D layout of Platform 4B.


func _build() -> void:
	area_size = Vector2(820, 680)

	_floor(Vector2.ZERO, area_size, Color("12202b"))
	_floor(Vector2(80, 80), Vector2(660, 440), Color("233f4d") if GameState.platform_stage()>0 else Color("39322a"))
	_border()

	# The stairwell opens between x 360 and 460.
	_wall(80, 64, 660, 16)
	_wall(64, 80, 16, 440)
	_wall(740, 80, 16, 440)
	_wall(80, 520, 280, 16)
	_wall(460, 520, 296, 16)

	_sign("PLATFORM 4B", Vector2(110, 36), 22)
	for x in [80,460]:
		_floor(Vector2(x,503),Vector2(280,9),Color("f7ad43"))
	for i in 7:
		_floor(Vector2(361,524+i*11),Vector2(98,6),Color("778995"))

	_interactable("Sleep", Vector2(180, 200), Vector2(84, 130), Color("3b5dc9"), "Bed",
			func() -> void: main.do_sleep())
	_interactable("Use desk", Vector2(560, 170), Vector2(90, 64), Color("6b7280"), "Desk",
			func() -> void: main.use_desk())
	_interactable("Restore Platform 4B", Vector2(660, 455), Vector2(90, 50), Color("9b502e"), "REPAIRS",
			func() -> void: main.open_apartments())
	_interactable("Furnish Platform 4B", Vector2(178, 455), Vector2(90, 50), Color("226477"), "FURNISH",
			func() -> void: main.hud.show_furnish())

	_exit("Plaza", Vector2(410, 600), Vector2(90, 40), "plaza", "from_home")

	_mark("start", Vector2(300, 300))
	_mark("from_plaza", Vector2(410, 560))  # arriving back from the plaza
