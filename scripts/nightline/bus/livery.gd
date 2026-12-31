extends RefCounted
## A small enamel souvenir for each decision. Batched into the rooftop
## rail on the street and also seen up close in the passenger compartment.
const Kit := preload("res://scripts/nightline/scenery.gd")
const GOLD := "ffb42b"
const RED := "fa4e42"
const TEAL := "41fbe2"
const SILVER := "e7fcff"
const CREAM := "ffe9ac"
const DARK := "171728"
const BLUE := "267ed4"
const ROSE := "ff4188"
const BRASS := "c46a2a"
var _kit: Kit
var _center: Vector3
var _scale: float


func _init(batch: Kit, p: Vector3, factor: float) -> void:
	_kit = batch
	_center = p
	_scale = factor


func _bar(x: float, y: float, w: float, h: float, ink: String, rot := .0, depth := .0) -> void:
	_kit.box(_center+Vector3(x,y,depth)*_scale,Vector3(w,h,.09)*_scale,ink,Vector3(0,0,rot),ink!=DARK)


func _oval(x: float, y: float, w: float, h: float, ink: String, rot := .0, depth := .0) -> void:
	_kit.pod(_center+Vector3(x,y,depth)*_scale,Vector3(w,h,.14)*_scale,ink,Vector3(0,0,rot),ink!=DARK)


func bell(x: float, y: float, s: float, enamel: String) -> void:
	_oval(x,y-.23*s,.155*s,.166*s,CREAM,.0,.013)
	_bar(x,y+.24*s,.115*s,.157*s,GOLD)
	_oval(x,y,.397*s,.531*s,enamel,.0,.056)
	_bar(x,y-.155*s,.491*s,.1*s,enamel,.0,.137)
	_bar(x-.097*s,y+.047*s,.054*s,.135*s,CREAM,-.298,.122)


func dial(x: float, y: float, s: float) -> void:
	_oval(x,y,s,s,GOLD)
	_oval(x,y,s*.81,s*.81,DARK,.0,.06)
	_bar(x,y+.127*s,.078*s,.334*s,SILVER,.0,.142)
	_bar(x+.099*s,y-.055*s,.28*s,.079*s,CREAM,-.47,.146)
	_oval(x,y,s*.143,s*.143,RED,.0,.19)


func souvenir(who: String, pick: int) -> void:
	match who:
		"bea":
			if pick==0:
				_bar(0,.214,.79,.121,GOLD)
				for s in [-1,1]: _bar(.271*s,.0,.104,.495,CREAM)
				_bar(0,-.254,.898,.126,GOLD)
				_oval(.0,.0,.221,.214,ROSE)
			else:
				for s in [-1,0,1]:
					_bar(s*.221,.105,.104,.254,RED,.411)
					_bar(s*.221+.012,-.122,.097,.241,GOLD,-.563)
				_bar(.0,-.281,.824,.086,CREAM)
		"sena":
			if pick==0:
				for i in 12:
					_bar((i%4-1.5)*.181,(i/4-1)*.178,.179,.172,SILVER if (i+i/4)%2==0 else RED)
			else:
				for i in 4:
					_oval((i-1.5)*.188,.086,.221,.313,ROSE if i%2 else CREAM)
				_bar(0,.226,.734,.088,CREAM)
				_bar(0,-.043,.064,.466,GOLD)
				_oval(-.087,-.227,.202,.122,GOLD)
		"paz":
			for i in 4:
				if pick==0: _bar((i-1.5)*.189,.0,.118,.537,GOLD,-.37)
				else:
					for s in [-1,1]: _oval((i-1.5)*.186,.114*s,.213,.143,SILVER,.459)
		"rook":
			if pick==0:
				for s in [-1,1]:
					_oval(s*.219,0,.423,.423,TEAL)
					_oval(s*.219,0,.202,.202,DARK,.0,.088)
				_bar(0,.271,.785,.089,ROSE)
			else:
				for i in 7: _bar((i-3)*.125,0,.079,.153+.543*absf(sin(i*1.381)),ROSE)
		"min":
			if pick==0:
				for i in 3: _oval(-.187-.071*i,-.058*i,.173,.345,BLUE,-.556)
				for i in 3: _bar(.126,.031,.083,.583,GOLD,i*PI/3.)
			else:
				for s in [-1,1]:
					for i in 3: _bar(s*.221,0,.073,.408,GOLD if s<0 else SILVER,i*PI/3.)
		"rafi":
			if pick==0:
				_bar(0,0,.716,.53,RED)
				_bar(0,0,.777,.117,SILVER,-.537,.06)
			else:
				for i in 3: _oval((i-1)*.224,-.016 if i!=1 else .098,.417,.381,SILVER)
				for i in 2: _bar((i-.5)*.201,-.243,.062,.131,TEAL,-.46)
		"vera":
			if pick==0: dial(.0,.0,.704)
			else:
				for i in 3:
					var height := .058 if i%2 else -.027
					_oval((i-1)*.226,height+.075,.174,.307,RED,-.417)
					_oval((i-1)*.226-.083,height-.162,.131,.126,ROSE)
		"kiko":
			if pick==0:
				for i in 8:
					var a := PI*i/8.
					_bar(.32*cos(a*2),.27*sin(a*2),.081,.265,GOLD if i%2 else RED,2.*a+PI*.5)
				_oval(0,0,.156,.155,CREAM)
			else:
				for i in 2:
					_bar((i-.5)*.365,0,.326,.537,TEAL)
					_bar((i-.5)*.365,0,.204,.378,DARK,.0,.073)
		"alma":
			if pick==0:
				for s in [-1,1]: bell(s*.207,0,.79,BLUE)
			else: bell(.0,.0,1.226,GOLD)
		"moss":
			if pick==0:
				_bar(0,-.071,.088,.469,GOLD)
				_bar(0,-.269,.399,.083,CREAM)
				_oval(0,.136,.662,.293,TEAL,.0,.058)
				_bar(0,.062,.619,.099,TEAL,.0,.128)
			else:
				for i in 5:
					var a := TAU*i/5.
					_oval(.218*sin(a),.204*cos(a),.207,.336,SILVER,-a)
				_oval(0,0,.261,.232,GOLD,.0,.091)
