extends RefCounted
## Bind the existing interactable, including its tap surfaces and approach path.
const Contacts := preload("res://scripts/nightline/job_contacts.gd")
const CityInteraction := preload("res://scripts/iso/interactable_3d.gd")
const Wardrobe := preload("res://scripts/nightline/wardrobe.gd")
const Models := preload("res://scripts/nightline/models.gd")
const Props := preload("res://scripts/iso/job_props.gd")


static func identify(area: Area3D) -> String:
	var host := area.get_parent()
	if host.has_meta("supplier"): return Contacts.Neighbors.NEIGHBORS[host.get_meta("supplier")].id
	if host.get_meta("waypoint","") == "desk": return "desk"
	return host.get_meta("resident_id",host.get_meta("case_guard",""))


static func _guard(city: Node3D, id: String) -> Area3D:
	var spec: Dictionary = Contacts.GUARDS[id]
	var body: Node3D = city._prop(city.CITIZEN_SCENE,spec.at,35.)
	body.name = "CaseGuard"
	body.set_meta("case_guard",id)
	Wardrobe.dress(body,"tracker_unit")
	var head := body.get_node("Body/Head") as Node3D
	Models.block(head,Vector3(0,0,.225),Vector3(.51,.17,.092),"102238",.038)
	Models.block(head,Vector3(0,0,.28),Vector3(.392,.035,.032),spec.ink,.01,0,1.3)
	Props.hold(body,spec.case,false)
	return city._interact(body,"Inspect case",Vector3(.83,1.6,.76),Callable())


static func _badge(area: Area3D, id: String) -> void:
	var tag := Label3D.new()
	tag.name = "WorkTag"
	tag.add_to_group("job_marker")
	tag.text = "◆  JOB" if area.get_parent().has_meta("resident_id") else "◆  "+Contacts.title(id)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font = UITheme.STRONG
	tag.font_size = 46
	tag.pixel_size = .0067
	tag.outline_size = 15
	tag.outline_modulate = Color("091722")
	tag.modulate = UITheme.GOLD
	tag.position.y = 2.44 if area.get_parent().has_meta("resident_id") else (1.51 if id=="desk" else 1.99)
	area.add_child(tag)


static func bind_jobs(city: Node3D, jobs: Array, state: Node) -> void:
	var people := {}
	var delivered := Props.delivered(state.work_receipts,state.day)
	# Both city shells use this group. Narrow it before reading 3D metadata.
	for point: Node in city.get_tree().get_nodes_in_group("interactable"):
		if not point is CityInteraction: continue
		if not city.is_ancestor_of(point) or point.get_parent().is_queued_for_deletion(): continue
		var person := identify(point)
		if person.is_empty(): continue
		people[person] = point
		point.clear_work()
		if (delivered.has(person) or point.delivered_parcel) and person!="desk" and not Contacts.GUARDS.has(person):
			point.delivered_parcel = Props.hold(point.get_parent(),delivered.get(person,""),
				person in ["pix","fin"],point.delivered_parcel)
	for job: Dictionary in jobs:
		var id: String = job.get("target","")
		if id == "": continue
		if not people.has(id) and Contacts.GUARDS.has(id):
			people[id] = _guard(city,id)
		if not people.has(id):
			push_error("Missing job contact %s in %s" % [id,job.district])
			continue
		var area: Area3D = people[id]
		if area.job_ids.is_empty():
			_badge(area,id)
			area.work_action = city.main.hud.work_ui.visit.bind(area)
		if job.uid == state.tracked_job: area.job_ids.push_front(job.uid)
		else: area.job_ids.append(job.uid)
		if area.job_ids.front() == job.uid: area.prompt_text = job.prompt
	# Keep a guard's reach volume and the walk directed at it alive while
	# tracking changes, then retire it on victory or abandonment.
	for id: String in Contacts.GUARDS:
		if people.has(id) and people[id].job_ids.is_empty():
			people[id].get_parent().queue_free()
