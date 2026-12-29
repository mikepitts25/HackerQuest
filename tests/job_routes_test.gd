extends "res://tests/route_driver.gd"
## Play every signed route to settlement. The two new boards are also solved
## from their visible constraints, independently of the stored clue sequence.
const Work := preload("res://scripts/work_system.gd")
const Catalog := preload("res://scripts/work_catalog.gd")
const Tasks := preload("res://scripts/nightline/job_tasks.gd")
const Schema := preload("res://scripts/save_schema.gd")
var boards := 0
var routes := 0
var interviews := 0
var checkpoints := 0


func _solutions(p: Dictionary) -> Array:
	var paths := []
	if p.kind=="pack":
		for a in p.labels.size():
			for b in range(a+1,p.labels.size()):
				if p.types[a]!=p.types[b] and p.values[a]+p.values[b]==p.goal:
					paths.append([a,b])
	else:
		_link(p,p.ends.front(),p.goal,[],paths)
	return paths


func _link(p: Dictionary, seam: String, seconds: int, path: Array, paths: Array) -> void:
	if path.size()==p.edges.size()-3:
		if seam==p.ends.back() and seconds==0: paths.append(path)
		return
	for i in p.edges.size():
		if i not in path and p.edges[i][0]==seam and p.values[i]<=seconds:
			_link(p,p.edges[i][1],seconds-int(p.values[i]),path+[i],paths)


func _boards() -> void:
	for id: String in Catalog.templates():
		var t: Dictionary = Catalog.templates()[id]
		var tier: int = Catalog.sources()[t.source].tier
		for i in t.stages.size():
			var stage: Dictionary = t.stages[i]
			if stage.kind not in Tasks.TYPES: continue
			for day in range(1,97):
				var roll: int = hash("work:%s:%d" % [id,day])+i+1
				var p := Tasks.make(stage,roll,tier)
				var solutions := _solutions(p)
				if not ok(solutions.size()==1,id+" has one solution on day "+str(day)): return
				var seq: Array = solutions[0]
				var clue: Array = p.answer.duplicate()
				if p.kind=="pack": clue.sort()
				ok(clue==seq and p.labels.size()==p.values.size(),id+" clues agree with the order")
				p.tray = seq
				ok(Tasks.check(p)=="",id+" accepts the independently solved board")
				if p.kind=="splice":
					var lines: Array[String] = []
					for pick in seq: lines.append(p.captions[pick])
					ok(stage.result=="“"+" ".join(lines)+"”","Exactly the restored message goes to the client")
				if p.kind=="pack":
					p.tray.reverse()
					ok(Tasks.check(p)=="","A valid pair works either way around")
				boards+=1


func _operator(day := 1) -> void:
	gs.new_game()
	gs.reputation = 120
	gs.status_seen = gs.status_index()
	gs.level = 10
	gs.has_computer = true
	gs.upgrades.append("used_laptop")
	gs.max_cpu = 12
	gs.cpu = 12
	gs.day = day
	gs.owned_gear.append("imp_neural")
	gs.gear = {"implant":"imp_neural"}


func _reload(uid: String) -> bool:
	var before := Work.find(gs,uid)
	var money: int = gs.cash
	var energy: int = gs.energy
	var cpu: int = gs.cpu
	checkpoints+=1
	if not ok(gs.load_game(),"Load "+uid+" step "+str(before.get("step","settled"))): return false
	var now := Work.find(gs,uid)
	# JSON decodes numbers as floats. Compare every saved value in that
	# representation, then exercise the actual loaded indices below.
	var match_values: bool = JSON.parse_string(JSON.stringify(now))==JSON.parse_string(JSON.stringify(before))
	return ok(match_values and money==gs.cash and energy==gs.energy and cpu==gs.cpu,"Job, draft and wallet survive reload "+uid)


func _tray(uid: String, step: int) -> void:
	var p: Dictionary = Work.find(gs,uid).puzzle
	var solution: Array = _solutions(p).front()
	var rev := 0
	ok(not Work.verify(gs,uid,step,rev),"No payment on an empty order")
	ok(not Work.submit(gs,uid,step,p.answer[0]),"An instrument tap cannot complete a tray")
	var wrong: int = 0
	while wrong in solution: wrong+=1
	for pick in [wrong]+solution.slice(1):
		ok(Work.edit(gs,uid,step,rev,pick),"Pick for incorrect order")
		ok(not Work.edit(gs,uid,step,rev,pick),"Stale pick ignored")
		rev+=1
	if not _reload(uid): return
	ok(not Work.verify(gs,uid,step,rev),"Mismatch stays editable")
	rev+=1
	p = Work.find(gs,uid).puzzle
	ok(p.attempts==1 and p.feedback!="" and p.tray.size()==p.answer.size(),"Explain without losing the draft")
	ok(Work.hint(gs,uid).begins_with("Clue") and Work.hint(gs,uid)=="","One clue, no double spend")
	rev+=1
	var saved: Dictionary = gs._read_save()
	if ok(not saved.is_empty(),"Draft parses"):
		var draft: Dictionary = saved.active_jobs[0].puzzle
		draft.goal+=1
		ok(not Schema.valid(saved),"Reject unsolvable order with a damaged total")
		draft.goal-=1
		var initial: int = draft.answer[1]
		draft.answer[1]=draft.answer[0]
		ok(not Schema.valid(saved),"Clues cannot require using a piece twice")
		draft.answer[1]=initial
		ok(Schema.valid(saved),"Real draft is still valid")
		draft.tray[1]=draft.tray[0]
		ok(not Schema.valid(saved),"Reject repeated piece")
	for i in solution.size():
		ok(Work.edit(gs,uid,step,rev,-1),"Undo")
		rev+=1
	for pick in solution:
		ok(Work.edit(gs,uid,step,rev,pick),"Choose correct piece")
		rev+=1
		if not _reload(uid): return
	ok(Work.verify(gs,uid,step,rev),"Approve completed order")
	ok(not Work.verify(gs,uid,step,rev),"No duplicate settlement")


func _talk(job: Dictionary, stage: Dictionary, route: int) -> void:
	var uid: String = job.uid
	var step := int(job.step)
	var energy: int = gs.energy
	ok(not Work.start(gs,uid,step),"No generic bypass")
	var answer := route if stage.kind=="choice" else 0
	if stage.kind=="check":
		answer = stage.options.find(stage.action)
		if stage.has("questions"):
			interviews+=1
			ok(not Work.respond(gs,uid,step,answer),"Question the witness before filing a claim")
			for q in [1,0]:
				ok(Work.ask(gs,uid,step,q) and not Work.ask(gs,uid,step,q),"Each question records once")
				if not _reload(uid): return
				ok(Work.find(gs,uid).stages[step-1].questions[q].asked,"Keep testimony")
			var saved: Dictionary = gs._read_save()
			saved.active_jobs[0].stages[step-1].questions[0].reply=null
			ok(not Schema.valid(saved),"Damaged witness data cannot be played")
		ok(not Work.respond(gs,uid,step,(answer+1)%3) and energy==gs.energy,"Free correction")
	ok(Work.respond(gs,uid,step,answer),"Valid response")
	ok(not Work.respond(gs,uid,step,answer),"Ignore stale response")


func _play(offer: Dictionary, route: int) -> void:
	var uid: String = offer.uid
	if not ok(offer.locked=="" and Work.accept(gs,uid),"Accept "+uid): return
	ok(not Work.accept(gs,uid) and gs.tracked_job==uid,"No duplicate offer")
	ok(not gs.complete_job(uid) and not gs.complete_job(offer.template),"No completion via old board APIs")
	var money: int = gs.cash
	var rep: int = gs.reputation
	var expected_cash: int = offer.cash
	var expected_rep: int = offer.rep
	var final_target: String = offer.stages.back().target
	for i in offer.stages.size():
		if not _reload(uid): return
		var job := Work.find(gs,uid)
		var stage: Dictionary = job.stages[i]
		var step: int = i+1
		ok(job.step==step and job.target==stage.target and not job.has("pos"),"Real contact at "+uid)
		ok(gs.cash==money and gs.reputation==rep and gs.heat==0 and gs.work_receipts.is_empty(),"No reward before final action")
		if stage.kind=="choice":
			if route==1:
				final_target = stage.alternate.target
				expected_rep+=1
			else:
				expected_cash+=Work.route_tip(job)
		if step==offer.stages.size():
			ok(job.target==final_target and job.cash==expected_cash and job.rep==expected_rep,"Agreed recipient and bonus")
		var energy: int = gs.energy
		var cpu: int = gs.cpu
		if stage.kind in Work.CONVERSATION:
			_talk(job,stage,route)
		else:
			if not ok(Work.start(gs,uid,step) and Work.start(gs,uid,step),"Start and resume "+uid): return
			if not _reload(uid): return
			var p: Dictionary = Work.find(gs,uid).puzzle
			if stage.kind in Tasks.TYPES:
				ok(p.rule==stage.brief,"The work matches its brief")
				_tray(uid,step)
			elif stage.kind=="combat":
				gs.work_battle = uid
				Work.finish_combat(gs,job.enemy,"win")
				ok(gs.cash==money,"A guard releases the item only")
			else:
				var saved: Dictionary = gs._read_save()
				saved.active_jobs[0].puzzle.kind = "decrypt" if stage.kind=="repair" else "repair"
				ok(not Schema.valid(saved),"A routed job must keep the agreed instrument")
				for n in p.answer.size():
					ok(Work.submit(gs,uid,step,p.answer[n],n),"Complete instrument "+uid)
		ok(gs.energy==energy-stage.energy and gs.cpu==cpu-stage.cpu,"Single charge for stage "+str(step)+" of "+uid)
		if step<offer.stages.size():
			var next := Work.find(gs,uid)
			if not ok(next.step==step+1 and next.cargo==stage.output and not next.started,"Cargo changes hands "+uid): return
			if next.cargo!="":
				var saved: Dictionary = gs._read_save()
				if ok(not saved.is_empty(),"Cargo parses"):
					saved.active_jobs[0].cargo="Counterfeit"
					ok(not Schema.valid(saved),"Reject substituted delivery")
	if not _reload(uid): return
	ok(Work.find(gs,uid).is_empty() and gs.cash==money+expected_cash and gs.reputation==rep+expected_rep and gs.heat==offer.heat,"Final payout for "+uid)
	if not ok(gs.work_receipts.size()==1,"Exactly one receipt"): return
	var note: Dictionary = gs.work_receipts.front()
	ok(note.pay==expected_cash and note.job==offer.name and note.recipient==final_target and note.reply!="","Right client and pay on disk")
	ok(gs.energy==10-offer.energy_total and gs.cpu==12-offer.cpu_total,"Quoted total matches")
	ok(not Work.accept(gs,uid) and not Work.respond(gs,uid,1,0),"Honor taken ticket")
	routes+=1


func _exhausted_delivery() -> void:
	_operator()
	gs.energy=1
	var offer: Dictionary = Work.offers(gs,"plaza_board")[1]
	var first: Dictionary = offer.stages[0]
	ok(Work.accept(gs,offer.uid) and Work.respond(gs,offer.uid,1,first.options.find(first.action)),"Use last energy on posters")
	var task := preload("res://scripts/nightline/journey.gd").plan(gs,"plaza")
	ok(gs.energy==0 and task.key==offer.uid and Work.respond(gs,offer.uid,2,0),"Route to Pix and deliver even at zero energy")
	gs.sleep()
	ok(gs.load_game() and gs.work_receipts.size()==1,"Read yesterday’s reply after rest")
	gs.sleep()
	ok(gs.load_game() and gs.work_receipts.is_empty(),"Old receipts retire after two shifts")


func _rotations() -> void:
	for key: String in Catalog.templates():
		var t: Dictionary = Catalog.templates()[key]
		var by_step := {}
		for i in t.stages.size():
			if t.stages[i].kind=="check": by_step[i] = {}
		if by_step.is_empty(): continue
		for day in range(1,10):
			gs.day=day
			var offer: Dictionary = Work.offers(gs,t.source)[int(key.right(1))]
			for i in by_step:
				var stage: Dictionary = offer.stages[i]
				ok(stage.options.count(stage.action)==1,"One valid reply for "+key)
				by_step[i][stage.action]=true
			ok(offer==Work.offers(gs,t.source)[int(key.right(1))],"Same shift gives the same testimony")
		for picks: Dictionary in by_step.values():
			ok(picks.size()==3,"Three different correct responses across shifts for "+key)


func _overnight() -> void:
	_operator()
	var ticket: Dictionary = Work.offers(gs,"corp_service")[1]
	ok(Work.accept(gs,ticket.uid) and Work.ask(gs,ticket.uid,1,1),"Keep a witness overnight")
	var evidence: Dictionary = gs._read_save().active_jobs[0]
	gs.sleep()
	if not _reload(ticket.uid): return
	var tomorrow: Dictionary = Work.offers(gs,"corp_service")[1]
	ok(evidence==gs._read_save().active_jobs[0] and evidence.stages[0].action!=tomorrow.stages[0].action,"Old testimony survives new evidence")
	ok(tomorrow.locked=="Already active","Pending job locks its replacement")
	Work.abandon(gs,ticket.uid)
	ok(not Work.accept(gs,ticket.uid) and Work.accept(gs,tomorrow.uid),"Only today's version may be taken")
	ok(Work.abandon(gs,tomorrow.uid) and not Work.accept(gs,tomorrow.uid),"Abandonment cannot reroll today's clues")


func scenario() -> void:
	_boards()
	_rotations()
	_exhausted_delivery()
	_overnight()
	var grades := {}
	for id: String in Catalog.templates():
		var t: Dictionary = Catalog.templates()[id]
		var both: bool = t.stages.any(func(s): return s.kind=="choice")
		grades[t.difficulty]=int(grades.get(t.difficulty,0))+1
		for route in (2 if both else 1):
			_operator(1+route)
			var offer: Dictionary = Work.offers(gs,t.source)[int(id.right(1))]
			if not ok(offer.template==id,"Stable dispatch ID"):return
			_play(offer,route)
			if failures: return
	ok(grades.size()==3 and routes==40 and interviews==3,"Every difficulty, ending and witness")
	if not failures: print("JOB ROUTES PASSED • ",routes," outcomes, ",boards," orders, ",checkpoints," reloads, ",grades)
