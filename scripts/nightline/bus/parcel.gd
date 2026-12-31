extends Node3D
## Props change hands beside the coach. Each one is small enough to be
## stowed by a rider. Colour and silhouette carry the detail at street scale.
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
const GREEN := "196b6f"
const UNIT := .51
var item := ""
var _kit: Kit


func _bar(x: float, y: float, w: float, h: float, ink: String, rot := .0, z := .0, d := .15) -> void:
	_kit.box(Vector3(x,y,z)*UNIT,Vector3(w,h,d)*UNIT,ink,Vector3(0,0,rot),ink!=DARK and ink!=BRASS)


func _oval(x: float, y: float, w: float, h: float, ink: String, rot := .0, z := .0, d := .25) -> void:
	_kit.pod(Vector3(x,y,z)*UNIT,Vector3(w,h,d)*UNIT,ink,Vector3(0,0,rot),ink!=DARK and ink!=BRASS)


func _daisy(x: float, y: float, r: float, ink: String) -> void:
	for i in 6:
		var a := i*PI/3.
		_oval(x+r*cos(a),y+r*sin(a),r*1.95,r,ink,a,.066,.148)
	_oval(x,y,r*1.64,r*1.64,GOLD,.0,.173,.129)


func _page(by: float) -> void:
	_bar(0,by,.88,.67,SILVER,.0,.0,.094)
	_bar(0,.222+by,.738,.106,RED,.0,.06,.02)
	for s in [-1,1]:
		for i in 3: _bar(.19*s,.052+by-.117*i,.293,.051,DARK,.0,.077,.02)


func make(id: String) -> void:
	name = "Transfer"
	item = id
	_kit = Kit.new(self)
	match item:
		"arrow":
			_bar(.0,-.196,.094,.712,BRASS)
			_bar(-.115,.098,.733,.36,BLUE)
			_bar(-.078,.098,.576,.103,CREAM,.0,.082,.026)
			for s in [-1,1]:
				_bar(.245,.099+.136*s,.516,.183,TEAL,-s*.736)
		"hat":
			_oval(.0,-.157,1.14,.161,BRASS,.0,.0,.76)
			_oval(.0,-.118,1.08,.154,GOLD,.0,.0,.73)
			_oval(.0,.072,.756,.666,GOLD,.0,.0,.61)
			_oval(.0,-.012,.819,.215,RED,.0,.0,.686)
			_bar(.241,.173,.087,.539,SILVER,-.451,.226,.083)
		"cone":
			for i in 5: _oval(-.024*i,-.41+.131*i,.136+i*.111,.244,CREAM,-.22,.0,.097+.091*i)
			_oval(-.102,.213,.685,.324,BRASS,-.15,.0,.572)
			_oval(-.108,.283,.628,.265,GOLD,-.15,.0,.554)
			_oval(-.238,.336,.203,.239,ROSE,.0,.144)
		"saucer":
			_oval(.0,-.113,.923,.421,BLUE,.0,.0,.83)
			_oval(.0,.016,1.069,.191,TEAL,.0,.0,.961)
			_oval(.0,.087,.831,.147,SILVER,.0,.0,.796)
			for i in 3: _oval(.18*(i-1),.213+.096*cos(i*4.),.089,.135,CREAM)
		"ribbon":
			for s in [-1,1]:
				_bar(.133*s,-.211,.218,.61,TEAL,.586*s)
				_oval(.214*s,.134,.57,.324,BLUE,.402*s,.0,.126)
				_oval(.259*s,.172,.31,.123,TEAL,.402*s,.066,.06)
			_oval(.0,.07,.29,.238,GOLD,.0,.111)
		"sock":
			_bar(.09,.058,.393,.697,ROSE,-.078)
			_oval(-.084,-.226,.716,.327,ROSE)
			_oval(-.342,-.242,.265,.321,SILVER)
			_bar(.104,.338,.492,.201,SILVER,-.078,.0,.18)
			for i in 2: _bar(.094,.108-i*.142,.393,.049,CREAM,-.078,.094,.061)
		"cup":
			_bar(0,-.045,.56,.61,BLUE,.0,.0,.458)
			_bar(.0,.271,.665,.144,SILVER,.0,.0,.542)
			_bar(.0,.341,.536,.027,TEAL,.0,.0,.445)
			for i in 3: _bar(-.135,-.18+i*.149,.245 if i==0 else .169,.048,TEAL,.0,.236,.043)
			for i in 3: _oval(.23*(i-1),.572+.129*cos(i*4.),.093,.204,TEAL)
		"paper":
			_page(.0)
			_bar(-.181,-.078,.296,.345,BLUE,.0,.096,.025)
			_oval(-.182,-.034,.215,.232,TEAL,.0,.118,.053)
		"scarf":
			for s in [-1,1]:
				_bar(s*.148,-.103,.22,.756,TEAL,.158*s)
				for i in 3: _bar(s*.174,-.299+i*.198,.23,.069,SILVER,.158*s,.088,.048)
			_oval(.0,.239,.822,.384,BLUE,-.162,.0,.371)
			_oval(.0,.344,.759,.175,TEAL,-.162,.0,.323)
		"helmet":
			_oval(.0,.019,.917,.838,GOLD,.0,.0,.794)
			_oval(.004,.003,.98,.428,DARK,-.065,.149,.714)
			_bar(-.087,.093,.535,.061,TEAL,-.064,.486,.044)
			_bar(.0,-.271,.714,.181,RED,.0,.084,.625)
		"horn":
			_bar(-.089,.0,.854,.131,GOLD,.0,.0,.224)
			_bar(-.122,-.182,.537,.073,BRASS)
			for i in 3: _bar(-.281+i*.154,.0,.079,.55,CREAM,.0,.108)
			for i in 4: _oval(.206+i*.077,.0,.214,.291+i*.131,GOLD,.0,.0,.298+.097*i)
			_oval(.521,.0,.066,.547,BRASS,.0,.0,.462)
		"box":
			_bar(.0,-.054,.824,.504,ROSE,.0,.0,.714)
			_bar(.0,.18,.928,.194,RED,.0,.0,.777)
			_bar(.0,.0,.118,.64,CREAM,.0,.0,.812)
			for s in [-1,1]: _oval(s*.15,.327,.439,.163,GOLD,.386*s)
		"clock":
			_bar(.0,.0,.966,.501,RED,.0,.0,.364)
			for s in [-1,1]:
				_bar(.23*s,.289,.218,.116,GOLD,.0,.0,.227)
				_oval(.228*s,.0,.417,.419,SILVER,.0,.197,.078)
				_bar(.208*s,.046,.045,.211,DARK,-.462,.273,.041)
				_bar(.18*s,.0,.158,.044,DARK,.0,.278,.043)
		"sail":
			_bar(-.121,.064,.035,.972,CREAM,-.15)
			for i in 6:
				_bar(.082-.029*i,-.216+i*.118,.629-i*.089,.144,RED if i%2 else SILVER,-.191)
			_oval(.0,-.329,1.021,.18,BLUE,-.09,.0,.382)
		"ball":
			_oval(.0,.0,.723,.723,"6788b1",.0,.0,.723)
			_oval(.0,-.041,.742,.529,TEAL,.401,.0,.729)
			_oval(-.085,.11,.603,.463,BLUE,.401,.0,.679)
			_oval(-.153,.124,.218,.14,SILVER,.688,.315,.046)
		"pot":
			_bar(.0,-.226,.552,.398,BRASS,.0,.0,.499)
			_bar(.0,-.078,.669,.129,RED,.0,.0,.563)
			for s in [-1,1]:
				_bar(.137*s,.096,.072,.396,GREEN,.548*s)
				_daisy(.217*s,.241+s*.066,.118,SILVER if s==1 else ROSE)
		"flag":
			_bar(-.384,.0,.061,1.076,GOLD)
			for i in 12:
				_bar(-.276+(i%4)*.194,.367-floori(i/4.)*.194,.195,.195,SILVER if (i%2+floori(i/4.))%2 else DARK,.0,.028,.064)
		"hammer":
			_bar(.0,-.116,.137,.849,BRASS)
			_bar(.0,-.382,.186,.323,RED)
			_bar(.0,.236,.633,.267,"688aa1")
			for s in [-1,1]:
				_bar(.294*s,.236,.166,.381,SILVER,.0,.0,.271)
		"flower":
			_bar(.0,-.132,.073,.683,TEAL,-.155)
			_oval(-.165,-.238,.38,.157,GREEN,-.556)
			_daisy(.019,.136,.214,SILVER)
		"needles":
			for s in [-1,1]:
				_bar(s*.058,.062,.067,1.013,CREAM,.7*s)
				_oval(-s*.266,.445,.151,.137,TEAL)
			_oval(.0,-.146,.754,.658,ROSE,.0,.084,.661)
			for i in 3: _oval(-.122+i*.116,-.148+i*.069,.57,.036,RED,-.838,.384,.078)
		"lid":
			_oval(.0,-.028,.989,.724,SILVER,.0,.0,.295)
			_oval(.0,-.028,.809,.599,BLUE,.0,.123,.27)
			for i in 6:
				_bar(.222*cos(i*PI/3.),.176*sin(i*PI/3.),.358,.062,TEAL,i*PI/3.,.242,.077)
			_oval(.0,-.037,.223,.201,RED,.0,.28)
		"bell":
			_oval(.0,.419,.171,.196,GOLD)
			_oval(.0,.0,.717,.79,BRASS,.0,.0,.716)
			_oval(.0,.017,.693,.773,GOLD,.0,.029,.716)
			_oval(.0,-.183,.913,.241,GOLD,.0,.0,.852)
			_oval(.0,-.278,.907,.204,DARK,.0,.0,.784)
			_oval(-.04,-.342,.282,.247,SILVER,.0,.093)
			_oval(-.166,.164,.083,.194,CREAM,-.366,.318,.053)
		"cape":
			for i in 7: _bar(.0,-.316+.103*i,.897-.053*i,.136,ROSE,.0,.0,.098)
			for s in [-1,1]:
				_oval(.147*s,.262,.44,.202,CREAM,.372*s,.088)
				_bar(.21*s,-.146,.236,.231,RED,.0,.11,.08)
			_oval(.0,.196,.146,.146,GOLD,.0,.164)
		"pennant":
			_bar(-.336,.0,.066,.98,BRASS)
			for i in 6: _bar(i*.143-.235,.159-.019*i,.147,.634-.084*i,TEAL if i<2 or i>3 else BLUE,.0,.0,.063)
			_oval(-.191,.191,.141,.161,SILVER,.0,.087,.038)
		"token":
			_oval(.0,.0,.865,.865,BRASS,.0,.0,.151)
			_oval(.0,.0,.824,.824,GOLD,.0,.028,.147)
			_oval(.0,.0,.642,.642,BRASS,.0,.133,.067)
			_bar(-.091,.118,.181,.207,CREAM,-.593,.182,.056)
			_bar(.0,.002,.147,.501,GOLD,.0,.178,.06)
		"bottle":
			_oval(.0,-.067,.472,.781,TEAL,.0,.0,.47)
			_bar(.0,.301,.224,.28,TEAL,.0,.0,.206)
			_bar(.0,.423,.271,.123,RED,.0,.0,.251)
			_bar(.0,-.103,.496,.238,SILVER,.0,.0,.458)
			_oval(.0,-.097,.142,.156,BLUE,.0,.241,.046)
		"chess":
			_oval(.0,-.289,.623,.218,DARK,.0,.0,.591)
			_oval(.0,-.083,.32,.592,CREAM,.0,.0,.326)
			_oval(.0,.116,.488,.128,BRASS,.0,.0,.461)
			_bar(.0,.284,.227,.382,GOLD)
			_bar(.0,.329,.409,.132,GOLD,.0,.0,.158)
		"wheel":
			_oval(.0,.0,.876,.876,DARK,.0,.0,.282)
			for i in 8:
				var a := i*PI*.25
				_bar(cos(a)*.247,sin(a)*.247,.359,.072,ROSE,a,.113,.034)
			_oval(.0,.0,.341,.341,TEAL,.0,.149,.106)
			_oval(.0,.0,.161,.161,BLUE,.0,.214,.083)
		"bubble":
			for a: Vector3 in [Vector3(-.14,-.111,.674),Vector3(.228,.169,.424),Vector3(-.119,.384,.266)]:
				_oval(a.x,a.y,a.z,a.z,TEAL,.0,.0,a.z*.919)
				_oval(a.x+.048,a.y,a.z*.751,a.z*.78,BLUE,.0,.078,a.z*.812)
				_oval(a.x-.208*a.z,a.y+.189*a.z,.304*a.z,.147*a.z,SILVER,.8,a.z*.426,.048)
		"cake":
			for i in 2:
				var s := .941-.352*i
				_bar(.0,.285*i-.155,s,.266,CREAM,.0,.0,s*.799)
				_bar(.0,.285*i-.216,s+.026,.072,ROSE,.0,.0,s*.829)
			_daisy(.0,.291,.094,RED)
		"spool":
			_bar(.0,.0,.616,.64,BRASS,.0,.0,.542)
			for i in 6: _oval(.0,i*.091-.23,.676,.139,RED if i<3 else BLUE,.0,.0,.646)
			for s in [-1,1]: _oval(.0,.312*s,.792,.174,GOLD,.0,.0,.779)
		"strip":
			_bar(.0,.0,1.057,.394,DARK)
			for i in 5: _bar((i-2)*.182,.0,.125,.318,ROSE if i==0 else TEAL,-.321,.083,.051)
	_kit.finish(true)
	_kit = null


func pass_across(t: float) -> void:
	visible = t>=39. and t<=54.
	if not visible: return
	var lift := smoothstep(39.,39.66,t)*(1.-smoothstep(53.35,54.,t))
	var u := smoothstep(44.51,47.,t)
	var arc := sin(u*PI)
	var rise := .226
	var turn := .0
	var tilt := lerpf(-.15,.172,u)
	if item in ["ball","wheel","token","lid","spool"]:
		turn = TAU*u
		rise = .464
	elif item in ["scarf","pennant","flag","ribbon","cape","sail","flower","strip"]:
		tilt += sin(t*4.18)*.235
		rise = .369
	elif item in ["cup","cake","box","pot","saucer","bottle","cone"]:
		tilt = sin(t*3.)*.04
		rise = .174
	elif item=="bubble":
		rise = .518
		tilt = sin(t*2.39)*.258
	var pinch := 1.-lift
	position = Vector3(lerpf(-.394,.398,u)+pinch*(u-.5)*.406,.939+arc*rise-.43*pinch,.504-.18*pinch)
	rotation = Vector3(-.28,.371*sin(u*TAU),tilt+turn)
	scale = Vector3.ONE*(.319+.681*lift)
