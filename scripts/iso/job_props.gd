extends RefCounted
## Physical deliveries use the same prop on the way out and in the customer's
## hand. Only the current shift's newest delivery is visible per customer.
const M := preload("res://scripts/nightline/models.gd")
const INK := "142136"
const PAPER := "fff0c8"
const GOLD := "ffbf42"
const MINT := "7bffdd"


static func parcel(ticket: String) -> String:
	match ticket:
		"plaza_board_0","underpass_ozark_1","corp_board_0","darknet_counter_0": return "device"
		"plaza_board_1": return "posters"
		"plaza_coffee_0","corp_contact_0": return "coffee"
		"underpass_courier_1","corp_board_1","corp_service_0": return "papers"
		"plaza_repair_1","market_vex_1","underpass_utility_1","corp_contact_1","darknet_rig_0","darknet_broker_1","drowned_drop_0","drowned_drop_1": return "tape"
		"corp_service_1": return "payroll"
		"market_pawn_1","market_vex_0","market_salvage_0","underpass_courier_0","darknet_broker_0": return "bag"
	return ""


static func carried(jobs: Array, tracked: String) -> String:
	var type := ""
	for job: Dictionary in jobs:
		if job.get("cargo","")=="": continue
		if type!="" and job.uid!=tracked: continue
		type = parcel(job.template) if job.step==job.steps_total else ""
		if type=="": type = "bag"
		if job.uid==tracked: break
	return type


static func delivered(receipts: Array, day: int) -> Dictionary:
	var held := {}
	for note: Dictionary in receipts:
		if note.day!=day or held.has(note.recipient): continue
		var type := parcel(note.get("template",""))
		if type: held[note.recipient] = type
	return held


# Wardrobe bakes citizen hands into the sleeves and hides the original meshes.
# Use the animated arm with the hand's local position, never a hidden parent.
static func hold(rig: Node3D, type: String, left: bool, old: Node3D = null) -> Node3D:
	if old:
		if type=="":
			old.hide()
			return old
		if old.get_meta("parcel")==type:
			old.show()
			return old
		old.free()
	if type=="": return null
	var side := "L" if left else "R"
	var arm := rig.find_child("Arm"+side,true,false) as Node3D
	var wrist := Vector3(0,-.23,0)
	if arm:
		wrist = arm.get_node("Hand"+side).position
	else:
		arm = rig.get_node("Cloak/Sleeve"+side)
	var item := Node3D.new()
	item.name = "WorkParcel"
	item.set_meta("parcel",type)
	arm.add_child(item)
	item.position = wrist+Vector3(-.12 if left else .12,0,.088)
	match type:
		"coffee":
			M.block(item,Vector3(0,-.101,0),Vector3(.269,.074,.474),"c37032",.02)
			for i in 2:
				var p := Vector3(0,0,.114 if i==0 else -.114)
				M.block(item,p,Vector3(.18,.218,.18),"f56542" if i==0 else "168c87",.063)
				M.block(item,p+Vector3.UP*.13,Vector3(.206,.061,.206),PAPER,.028)
				M.block(item,p+Vector3.UP*.171,Vector3(.156,.026,.162),INK,.012)
		"posters","papers":
			item.position += Vector3(0,.072,.062)
			item.rotation.x = -.3
			M.block(item,Vector3.ZERO,Vector3(.384,.436,.079),PAPER,.015)
			for z in [-.044,.044]:
				M.block(item,Vector3(0,.163,z),Vector3(.316,.049,.015),"e14937",.005)
				M.block(item,Vector3(0,-.155,z),Vector3(.317,.039,.015),INK,.005)
				if type=="posters":
					M.block(item,Vector3(0,.06,z),Vector3(.132,.129,.015),INK,.006)
					M.block(item,Vector3(0,-.061,z),Vector3(.209,.09,.015),INK,.006)
				else:
					for j in 3: M.block(item,Vector3(0,.072-j*.067,z),Vector3(.25,.024,.015),"4b526a",.005)
		"device":
			M.block(item,Vector3.ZERO,Vector3(.265,.325,.107),INK,.032)
			M.block(item,Vector3(0,.036,.059),Vector3(.198,.175,.026),MINT,.008)
			M.block(item,Vector3(0,-.098,.059),Vector3(.077,.037,.026),GOLD,.008)
		"tape":
			item.position.y += .035
			item.rotation.x = -.31
			M.block(item,Vector3.ZERO,Vector3(.403,.267,.119),INK,.024)
			for z in [-.062,.062]:
				M.block(item,Vector3(0,.027,z),Vector3(.343,.153,.015),GOLD,.006)
				M.block(item,Vector3(0,-.093,z),Vector3(.221,.032,.015),MINT,.006)
				for x in [-.1,.1]:
					M.block(item,Vector3(x,.027,z*1.17),Vector3(.084,.084,.018),INK,.007,.785)
		"payroll","archive","backup":
			var ink: String = {"payroll":"ff8268","archive":"8cd7ff","backup":"76ffcd"}[type]
			M.block(item,Vector3.ZERO,Vector3(.31,.336,.524),"26384d",.048)
			M.block(item,Vector3(0,.044,0),Vector3(.328,.053,.54),ink,.018,0,.87)
			for z in [-.208,.208]:
				M.block(item,Vector3(0,.099,z),Vector3(.332,.11,.051),GOLD,.014)
			M.block(item,Vector3(0,.172,0),Vector3(.091,.027,.221),INK,.009)
		_:
			M.block(item,Vector3(0,-.04,0),Vector3(.266,.253,.46),"e29024",.052)
			M.block(item,Vector3(0,.049,0),Vector3(.277,.124,.476),"ffd25b",.04)
			M.block(item,Vector3(0,-.013,0),Vector3(.284,.055,.48),"6d302c",.012)
			for x in [-.145,.145]:
				M.block(item,Vector3(x,-.025,0),Vector3(.022,.114,.154),INK,.009)
				M.block(item,Vector3(x*1.1,-.014,0),Vector3(.014,.064,.094),MINT,.005)
	M.combine(item,"work/"+type)
	return item
