extends Node3D
## Distance along the walk is a function of the route clock. Leaving a
## district and coming straight back never teleports a worker to the kerb.
const Street := preload("res://scripts/nightline/tide/street.gd")
const Tailor := preload("res://scripts/nightline/bus/tailor.gd")
const R := preload("res://scripts/nightline/bus/roster.gd")

var who := ""
var working := false
var approach := Vector3.ZERO
var desk := Vector3.ZERO
var area: Area3D
var bend := Vector3.ZERO
var route := PackedVector3Array()
var length := .0
var prop: Node3D
var _root: Node3D
var _body: Node3D
var _head: Node3D
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _side := 0
var _dir := 0.
var _dur := 0.
var _index := 0
var _last := -20.
var _stride := .0


func mount(parent: Node3D, id: String, slot: int, road: PackedVector3Array) -> void:
	name = id.capitalize()
	who = id
	set_meta("waypoint","shift_"+who)
	_index = R.RIDERS.find(id)
	_side = slot
	_dir = -1. if slot==0 else 1.
	parent.add_child(self)
	route = road
	for i in range(1,route.size()): length += route[i].distance_to(route[i-1])
	bend = route[0]
	desk = route[-1]
	_dur = clampf(length/(1.59+.197*(_index%4)),2.,8.42)
	_root = Street.resident(self,id,Vector3.ZERO,0.,false)
	_root.scale = Vector3.ONE*(1.135+.036*(_index%3))
	_body = _root.get_node("Body")
	_head = _body.get_node("Head")
	for limb in ["L","R"]:
		_legs.append(_root.get_node("Leg"+limb))
		_arms.append(_body.get_node("Arm"+limb))
	prop = Node3D.new()
	prop.name = "Tools"
	_body.add_child(prop)
	Tailor.tool(prop,who)
	var district := parent.get_parent()
	area = district._interact(self,"Talk to "+name,Vector3(.677,1.52,.671),parent.talk.bind(self))
	area.add_to_group("passer_by")
	area.set_meta("bus_rider",who)
	area.tap_surfaces(self,[AABB(Vector3(-.388,.025,-.356),Vector3(.776,1.563,.712))])


func _point(dist: float) -> Vector3:
	var d := maxf(dist,0.)
	for i in range(1,route.size()):
		var span := route[i-1].distance_to(route[i])
		if d<=span: return route[i-1].move_toward(route[i],d)
		d -= span
	return desk


func _work(t: float, lift: float) -> void:
	var pulse := sin(t*(2.6+.247*(_index%6)))
	var roll := cos(t*2.35)
	var hand := Vector3(.195,.161,.428)
	var angle := Vector3(0.,-.154,0.)
	# Make the tools do recognisably different things at the job site.
	match who:
		"oona":
			hand += Vector3(.16*pulse,.144*roll,.027)
			angle.z = -.37*pulse
		"kit":
			hand = Vector3(.036,.296,.473)
			angle.x = -.21+.123*roll
		"basil","han","luz","remy","nils":
			hand = Vector3(.017,.119+.023*pulse,.457)
			angle.x = .18*roll
			_head.rotation.x += .193*lift
		"del","punch":
			hand = Vector3(.107,.141,.428+.084*pulse)
			angle.x = -.3+.212*roll
		"saff","fern":
			hand.y += .144+.116*roll
			angle.y = t*2. if who=="saff" else .407*pulse
		"yuzu","dot","dex","walt":
			hand.y += .086*pulse
			angle.z = roll*.56
			angle.x = .384+.118*pulse
		"zia":
			hand.y += .35*maxf(0.,roll)
			angle.z = TAU*smoothstep(-1.,1.,pulse)
	prop.position = Vector3(.021,.009,-.31).lerp(hand,lift)
	prop.rotation = angle
	prop.visible = lift>.001


func _limb(part: Node3D, joint: Vector3, height: float, angles: Vector3) -> void:
	part.rotation = angles
	part.position = joint-part.basis.y*height


func pose(t: float, active: int, still: bool) -> void:
	var enter := 3.62+1.566*_side
	var leave := 63.18+1.68*(1-_side)
	var in_car := t<enter or t>leave+1.481
	visible = not in_car
	if in_car:
		if working: area.remove_meta("approach")
		working = false
		position = Vector3(0,.334,-.445)
		_last = -20.
		return
	var start := 8.18+1.134*_side+(_index%3)*.51
	var end := 34.21-.56*_side
	var travel := clampf(minf(t-start,end-t)/_dur,0.,1.)
	var lift := smoothstep(start+_dur,start+_dur+.52,t)*(1.-smoothstep(end-_dur-.562,end-_dur,t))
	var on_shift := lift>.86
	if working!=on_shift:
		working = on_shift
		if working and approach!=Vector3.ZERO: area.set_meta("approach",approach)
		elif area.has_meta("approach"): area.remove_meta("approach")
	var boarding := clampf(minf(t-enter,leave+1.48-t)/1.44,.0,1.)
	var goal := _point(length*travel)
	var from := Vector3(0,.267,-.379)
	var heading := Vector3(-_dir*.812,0,.732)
	var moving := false
	if boarding<1.:
		var step := from.lerp(bend,boarding)
		step.y = from.y*(1.-smoothstep(.0,.45,boarding))
		goal = step
		heading = (bend-from)*(1 if t<15. else -1)
		moving = true
	elif travel>0. and travel<1.:
		var d := length*travel
		heading = (_point(d+.248)-_point(d-.248))*(1 if t<start+_dur else -1)
		moving = true
	elif travel>=1.:
		heading = Vector3(.45*_dir*sin(t*.732),0,1.)
	var shift := t-_last
	if absf(shift)>.17 or shift<.0 or still:
		_root.rotation.y = atan2(heading.x,heading.z)
		_stride = 0.
	else:
		_root.rotation.y = lerp_angle(_root.rotation.y,atan2(heading.x,heading.z),1.-exp(-shift*14.))
		_stride = fmod(_stride+position.distance_to(goal)*5.41,TAU)
	position = goal
	_last = t
	var swing := sin(_stride) if moving else .0
	var talking := 1. if active==_side else .0
	var tap := sin(t*5.77+_index)
	var lean := .0 if still else (sin(t*3.47+_index)*.013+absf(swing)*.028)
	_body.position = Vector3(.0,.48+lean,.0)
	_body.rotation.z = (.042*lift*tap-.026*swing)
	_head.rotation = Vector3(talking*.082*tap,.0 if moving else -_dir*(.342-.34*lift),.061*talking)
	var pass_ticket := smoothstep(44.,45.1,t)*(1.-smoothstep(47.06,48.2,t))
	for hand in 2:
		var h := -1. if hand==0 else 1.
		var pitch := h*.637*swing
		_limb(_legs[hand],Vector3(h*.12,.253,.0),.123,Vector3(pitch,0,0))
		var stretch := lift*(1.373+tap*.163) if hand==1 else lift*.953
		if not moving and hand==1-_side: stretch += maxf(pass_ticket*1.382,talking*(.706+.247*tap))
		_limb(_arms[hand],Vector3(.32*h,.193,.0),.173,Vector3(-pitch*.91-stretch,-.382*h*lift,.048*h))
	_work(t,lift)


# Follow the visitor with the head, keeping the tool in hand. A friend
# answering draws the rider's attention across to the other side.
func acknowledge(point: Vector3, reply: bool, elapsed: float) -> void:
	var turn := _root.to_local(point)
	var glance := clampf(atan2(turn.x,turn.z),-1.08,1.08)
	_head.rotation.y = lerpf(_head.rotation.y,glance,smoothstep(.0,.37,elapsed))
	_head.rotation.z = .063*sin(elapsed*3.)
	_head.rotation.x += .093*sin(elapsed*4.74)
	if reply: return
	var wave := smoothstep(.0,.4,elapsed)*(1.-smoothstep(1.09,1.61,elapsed))
	if wave>.0:
		_limb(_arms[0],Vector3(-.32,.193,.0),.173,Vector3(lerpf(-.953,-2.61,wave),.382,-.45*wave+.231*wave*sin(elapsed*12.)))
