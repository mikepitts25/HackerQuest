extends "res://tests/route_driver.gd"
## The local camera frames exactly the chosen seat after each broadcast.
## Verify all twelve branches through the puzzle, including a stationary
## version with the car light, passenger and ticket already at rest.
const Line := preload("res://scripts/nightline/line.gd")


func scenario() -> void:
	var script: GDScript = load("res://scripts/nightline/transmission.gd")
	for choice in ["V","$"]:
		gs.new_game()
		gs.line_started = true
		gs.reputation = 124
		gs.status_seen = gs.status_index()
		gs.defeated_crew_bosses.assign(GameData.RIOT_CREW_BY_DISTRICT.values())
		for i in 6:
			gs.reduced_motion = i%2==1
			gs.heat = 0
			var ticket := Line.ticket(gs,i)
			var panel: Control = script.new()
			root.add_child(panel)
			panel.open(ticket)
			await wait_n()
			await solve(panel,choice)
			if not ok(panel._sent and gs.line_history.get(Line.ORDER[i])==choice,"Committed seat %d"%i):return
			var window := panel.find_child("WindowSeat",true,false) as TextureRect
			if not ok(window!=null and window.texture!=null,"Boarding view %d"%i):return
			var occupied: bool = choice=="V"
			ok(window.actors.size()==int(occupied) and window.actors.has(i)==occupied,"Only the selected rider is visible")
			ok(is_instance_valid(window._ticket)!=occupied,"Only a fare leaves a paper ticket")
			ok(window.is_processing()!=gs.reduced_motion,"Motion setting is respected")
			ok(not window._opening and window.mouse_filter==Control.MOUSE_FILTER_IGNORE,"This is a view, not a way to open the doors")
			ok(audio.on_air==(Line.TAPES[i] if occupied else ""),"Spoken line agrees with the car")
			ok(audio.radio_time(Line.TAPES[(i+1)%6])<0.,"A different rider cannot speak over this seat")
			var early: Transform3D = window._camera.transform
			await wait_n(60)
			if gs.reduced_motion:
				ok(early==window._camera.transform and window._time==0.,"Still when requested")
			else:
				ok(early!=window._camera.transform,"Small approach as the connection settles")
			var bounds := Rect2(Vector2.ZERO,window.size)
			if occupied:
				var person: Node3D = window.actors[i]
				for point in [person.head.global_position,person._held.global_position]:
					ok(bounds.grow(-6.).has_point(window.project(point)),"Visible face and memento %d"%i)
			else:
				ok(bounds.grow(-6.).has_point(window.project(window._ticket.position)),"Visible fare %d"%i)
				ok(is_equal_approx(window._ticket.position.y,.501),"Ticket has settled on the bench")
			await snap(("rider" if occupied else "fare")+str(i))
			if occupied:
				var actor: Node3D = window.actors[i]
				if gs.reduced_motion:
					ok(actor._lip.scale==Vector3.ONE,"No lip animation in the still view")
				var peak := 0.
				for frame in 160:
					actor._articulate(frame/25.)
					peak = maxf(peak,actor._lip.scale.y)
				ok(peak>3. and peak<3.7,"Recorded speech opens the mouth within bounds %d"%i)
				actor._articulate(99.)
				ok(actor._lip.scale==Vector3.ONE,"Neutral at the end of each recording")
				audio.stop_radio()
				actor.pose(1.,1.,true)
				ok(audio.radio_time(Line.TAPES[i])<0. and actor._lip.scale==Vector3.ONE,"Muted passengers stay quiet")
				audio.radio(Line.TAPES[i])
				ok(audio.radio_time(Line.TAPES[i])>=0.,"Replay restarts the real clock")
			if not await press("Continue",panel):return
			await wait_n(4)
			ok(not is_instance_valid(window) and not gs.is_ui_locked() and audio.on_air=="","Leaving closes camera and radio")
			if failures:return
	if failures==0:print("TRAIN WINDOWS PASSED")
