extends Node3D
## A pair of CRTs is listening for each return. Static furniture, the
## occupied chair and the punched ticket are three independent groups.
## Full / Searched are the two existing states of Interactable3D.set_dim.
const Kit := preload("res://scripts/nightline/scenery.gd")
const BLUE := "193349"
const INK := "111c32"
const AMBER := "ffc055"
const IVORY := "ffebbc"
const VINYL := "ac453b"
const COATS := ["b45241","2a7487","855680","348284"]
const HAIR := ["38344a","3d2031","352543","422528"]


func assemble(glow: Color, occupied: bool, lit: bool, tag: String) -> void:
	var color := glow.to_html(false)
	var furniture := Kit.new(self)
	# Walnut work surface, brass trim, privacy wing and a steel chair.
	for x in [-.47,.47]:
		furniture.box(Vector3(x,.35,-.056),Vector3(.14,.68,.59),BLUE)
		furniture.box(Vector3(x,.06,-.056),Vector3(.22,.11,.676),INK)
	furniture.box(Vector3(0,.68,-.06),Vector3(1.23,.143,.746),"94523c")
	furniture.box(Vector3(0,.73,.318),Vector3(1.24,.037,.021),AMBER)
	furniture.box(Vector3(-.592,.85,-.06),Vector3(.083,.78,.822),BLUE)
	furniture.box(Vector3(-.592,1.228,-.06),Vector3(.093,.037,.838),AMBER)
	furniture.box(Vector3(0,.098,.524),Vector3(.54,.066,.542),INK)
	furniture.box(Vector3(0,.268,.524),Vector3(.117,.354,.117),"536177")
	furniture.box(Vector3(0,.465,.52),Vector3(.492,.104,.499),VINYL)
	furniture.box(Vector3(0,.722,.746),Vector3(.506,.467,.093),VINYL,Vector3(.107,0,0))
	furniture.box(Vector3(0,.86,.814),Vector3(.333,.038,.036),AMBER)
	# The old monitors have a deep back and a cream surround.
	furniture.box(Vector3(0,.798,-.204),Vector3(.515,.122,.351),INK)
	furniture.box(Vector3(0,1.155,-.335),Vector3(.689,.507,.322),BLUE)
	furniture.box(Vector3(0,1.155,-.198),Vector3(.882,.621,.18),"f1ba7a")
	furniture.box(Vector3(0,1.172,-.101),Vector3(.786,.51,.025),INK)
	furniture.box(Vector3(0,.782,.165),Vector3(.526,.047,.175),INK)
	for i in 3:
		furniture.box(Vector3(0,.812,.102+i*.058),Vector3(.446,.023,.024),"a5c1bb")
	furniture.finish()
	var full := Node3D.new()
	full.name = "Full"
	add_child(full)
	var signal_light := Kit.new(full)
	signal_light.box(Vector3(0,1.17,-.083),Vector3(.742,.468,.011),"153b54")
	for i in 7:
		var level: float = [.08,.17,.285,.123,.36,.19,.085][i]
		signal_light.box(Vector3((i-3)*.09,1.17,-.07),Vector3(.044,level,.014),color,Vector3.ZERO,true)
	# Thin strip at the rear makes an active booth visible from either aisle.
	signal_light.box(Vector3(0,1.47,-.227),Vector3(.819,.037,.178),color,Vector3.ZERO,true)
	if occupied:_patron(signal_light,(absi(int(tag)) if tag.is_valid_int() else int(position.x))%4,color)
	signal_light.finish()
	if lit:
		signal_light.lamp(Vector3(0,1.12,.28),color,2.4,.78)
	if not tag.is_empty():
		var marker := furniture.banner(tag, Vector3(-.588,1.45,-.055),.29,IVORY)
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.outline_size = 14
	if not tag.is_valid_int():return
	var returned := Node3D.new()
	returned.name = "Searched"
	add_child(returned)
	var quiet := Kit.new(returned)
	quiet.line(Vector3(-.192,1.167,-.055),Vector3(-.05,1.042,-.055),.061,AMBER,true)
	quiet.line(Vector3(-.05,1.042,-.055),Vector3(.191,1.325,-.055),.061,AMBER,true)
	quiet.box(Vector3(0,.527,.525),Vector3(.269,.02,.169),IVORY,Vector3(0,.23,0),true)
	quiet.box(Vector3(.066,.54,.508),Vector3(.025,.01,.17),VINYL,Vector3(0,.23,0))
	quiet.finish()
	returned.hide()


func _patron(k: Kit, variant: int, color: String) -> void:
	var coat: String = COATS[variant]
	var hair: String = HAIR[variant]
	k.box(Vector3(0,.871,.47),Vector3(.426,.651,.356),coat,Vector3(-.18,0,0))
	k.box(Vector3(0,1.103,.433),Vector3(.476,.154,.426),INK)
	k.box(Vector3(0,1.351,.367),Vector3(.398,.373,.387),"c88658")
	k.box(Vector3(0,1.42,.448),Vector3(.435,.308,.304),hair)
	k.box(Vector3(0,1.553,.35),Vector3(.446,.121,.437),hair)
	k.box(Vector3(0,1.592,.345),Vector3(.172,.092,.441),BLUE)
	for side in [-1,1]:
		k.box(Vector3(.237*side,1.375,.362),Vector3(.109,.192,.197),INK)
		k.box(Vector3(.296*side,1.375,.362),Vector3(.018,.122,.107),color,Vector3.ZERO,true)
		k.box(Vector3(.221*side,.924,.276),Vector3(.123,.153,.389),coat,Vector3(-.36,0,0))
		k.box(Vector3(.194*side,.842,.142),Vector3(.113,.079,.114),"c88658")
		k.box(Vector3(.114*side,.619,.354),Vector3(.183,.174,.37),INK)
