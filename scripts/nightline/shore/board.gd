extends Control
## The mechanical part of each address. These are views of Hands' draft,
## never an answer key. Ordinary, focusable controls below run the machines.
const Hands := preload("res://scripts/nightline/shore/hands.gd")
const Book := preload("res://scripts/nightline/shore/addresses.gd")
const Print := preload("res://scripts/nightline/print.gd")
const INK := UITheme.INK
const SKY := UITheme.MINT
const GOLD := UITheme.GOLD
const PAPER := UITheme.PAPER
const MUTED := UITheme.MUTED
const STEEL := UITheme.KEY
const PINK := UITheme.CORAL
const SIZE := Vector2(612,300)
var zone: String
var lead: int
var a: Array
var ink: Color
var stamps: Array[AtlasTexture] = []


func set_up(address: String, variation: int) -> void:
	name = "Machine"
	zone = address
	lead = variation
	ink = Book.ink(address)
	mouse_filter = MOUSE_FILTER_IGNORE
	size_flags_horizontal = SIZE_EXPAND_FILL
	if zone=="home":
		for i in 6: stamps.append(Print.stamp(i))
	custom_minimum_size.y = 308
	resized.connect(_size_changed)


func _size_changed() -> void:
	if size.x>0: custom_minimum_size.y = ceilf(size.x/SIZE.aspect())
	queue_redraw()


func show_draft(draft: Array) -> void:
	a = draft
	accessibility_description = explain()
	queue_redraw()


func explain() -> String:
	var words := PackedStringArray()
	match zone:
		"underpass":
			words.append("Probe A %d, B %d." % [Hands.range_to(0,a[0]),Hands.range_to(4,a[0])])
		"drowned_quarter":
			words.append("Boat in row %d, column %d." % [a[0]/5+1,a[0]%5+1])
		"corp_row":
			for i in 4:
				var entry := Hands.bill(i,lead)
				words.append("%s ended %d, charged %d." % [Hands.NAMES[i],entry[0],entry[1]])
		"home":
			for i in 6: words.append("%s, %s." % [Hands.RECIPIENTS[i],Hands.TOKENS[i]])
		"market":
			for i in a: words.append(Hands.controls(zone)[i])
	return " ".join(words)


func _draw() -> void:
	if zone=="": return
	draw_set_transform(Vector2.ZERO,0.,size/SIZE)
	_rect(0,0,612,300,INK)
	# Die cuts in the four corners of the instrument panel.
	for x in [6,606]:
		for y in [6,294]:
			var p := Vector2(x,y)
			draw_line(p,p+Vector2(24 if x==6 else -24,0),ink,3)
			draw_line(p,p+Vector2(0,16 if y==6 else -16),ink,3)
	match zone:
		"plaza": _trams()
		"market": _stage()
		"underpass": _echo()
		"corp_row": _ledger()
		"darknet": _monitor()
		"drowned_quarter": _channel()
		"home": _sorting()
		"corp_datacenter": _garden()


func _rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)


func _caption(word: String, x: float, y: float, width: float, color := PAPER, point := 25) -> void:
	draw_string(UITheme.STRONG,Vector2(x,y),word,HORIZONTAL_ALIGNMENT_CENTER,width,point,color)


func _triangle(u: Vector2, v: Vector2, w: Vector2, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([u,v,w]),color)


func _trams() -> void:
	var seats := Hands.seats(a)
	var cap: int = Hands.CAPACITY[lead]
	for i in 2:
		var y := 16+139*i
		var shade := GOLD if i==0 else SKY
		var count := seats if i==0 else 10-seats
		var aim := cap if i==0 else 10-cap
		_rect(23,y+102,566,7,STEEL)
		for j in 17: _rect(38+33*j,y+109,14,5,UITheme.LINE)
		for j in [145,276,406,513]:
			draw_circle(Vector2(j,y+93),12,MUTED)
			draw_circle(Vector2(j,y+93),6,INK)
		_rect(83,y+10,466,83,shade)
		_rect(70,y+31,492,56,shade)
		_rect(109,y+3,394,7,shade.darkened(.44))
		_rect(78,y+37,40,41,INK)
		_rect(522,y+37,32,41,INK)
		_rect(123,y+18,394,68,INK)
		_rect(77,y+82,475,6,shade.darkened(.5))
		_caption("UP" if i==0 else "LOW",14,y+64,54,shade,23)
		var groups := []
		for g in 4:
			if a.has(g)==(i==0): groups.append(g)
		var off := 132
		for g in groups:
			var width: int = 21+g*16
			_rect(off,y+28,width,48,STEEL)
			for j in g+1:
				var x: int = off+11+j*16
				draw_circle(Vector2(x,y+43),6,shade)
				_rect(x-6,y+52,12,16,shade)
			off += width+11
		_caption("%d / %d" % [count,aim],395,y+63,115,PINK if count>aim else shade,33)


func _stage() -> void:
	_rect(23,37,566,225,Color("421534"))
	for i in 39:
		_rect(28+14.4*i,43,9,10,GOLD)
		_rect(28+14.4*i,246,9,10,GOLD)
	for i in 4:
		var x := 33+138*i
		var active := i<a.size()
		_rect(x,60,130,179,Color("ffb446") if active else Color("1d1935"))
		_rect(x+3,63,124,173,Color("ffdc84") if active else Color("101127"))
		if active:
			_slide(Vector2(x+65,136),a[i])
			_caption(Hands.controls(zone)[a[i]],x,216,130,INK,27)
		else:
			_caption(str(i+1),x,166,130,GOLD if i==a.size() else MUTED,36)


func _slide(p: Vector2, which: int) -> void:
	match which:
		0:
			draw_circle(p,30,Color("e8442d"))
			for j in 12:
				var axis := Vector2.RIGHT.rotated(j*TAU/12.)
				draw_line(p+axis*35,p+axis*48,Color("e8442d"),5)
		1:
			draw_circle(p,41,INK)
			draw_rect(Rect2(p-Vector2(43,42),Vector2(86,42)),Color("ffdc84"))
			draw_line(p-Vector2(47,0),p+Vector2(47,0),INK,6)
			for j in range(-1,2):
				var u := p+Vector2(j*21,-10)
				draw_polyline(PackedVector2Array([u,u+Vector2(5,-9),u+Vector2(-1,-18),u+Vector2(4,-27)]),INK,4)
		2,3:
			draw_circle(p+Vector2(0,7),34,INK)
			for s in [-1,1]:
				var u := p+Vector2(s*18,-6)
				if which==2:
					draw_line(u,u+Vector2(s*5,-43),INK,17)
					draw_circle(u+Vector2(s*5,-43),8,INK)
				else:
					_triangle(u+Vector2(s*19,7),u+Vector2(s*13,-33),u-Vector2(s*16,3),INK)
					for j in [0,11]: draw_line(u+Vector2(0,20+j),u+Vector2(s*29,13+j*2),INK,3)
				draw_circle(p+Vector2(s*14,5),4,GOLD)
			_triangle(p+Vector2(-5,15),p+Vector2(5,15),p+Vector2(0,19),PINK)


func _echo() -> void:
	for i in 15:
		var p := Vector2(109+98*(i%5),52+75*(i/5))
		var d := Hands.range_to(i,a[0])
		draw_rect(Rect2(p-Vector2(46,34),Vector2(92,68)),STEEL.lerp(Color("12687f"),maxf(0.,1.-d*.35)))
		if i in [0,4]: _caption("A" if i==0 else "B",p.x-44,p.y+9,88,GOLD,30)
		else: draw_circle(p,4,MUTED)
		if d==0:
			draw_arc(p,28,0,TAU,32,SKY,4,true)
			for j in [-1,1]: draw_line(p+Vector2(j*22,0),p+Vector2(j*39,0),SKY,4)
	_caption("A    %d" % Hands.range_to(0,a[0]),62,275,218,SKY,29)
	_caption("B    %d" % Hands.range_to(4,a[0]),332,275,218,SKY,29)
	_rect(304,247,4,30,UITheme.LINE)


func _ledger() -> void:
	var headers := ["PASS","END DAY","BILLED","FLAG"]
	for col in 4: _caption(headers[col],27+140*col,43,140,ink,23)
	for i in 4:
		var row := Hands.bill(i,lead)
		var y := 57+56*i
		_rect(28,y,556,51,Color("3c3056") if i in a else (STEEL if i%2 else UITheme.WELL))
		_caption(Hands.NAMES[i],27,y+34,140)
		_caption("%02d" % row[0],167,y+34,140)
		_caption("%02d" % row[1],307,y+34,140)
		_caption("YES" if i in a else "—",447,y+34,140,GOLD if i in a else MUTED)
		if i in a: _rect(28,y,6,51,ink)


const CAT := [
	".#...........#.",
	".###.......###.",
	".####.....####.",
	".#############.",
	"###############",
	"###############",
	"###..#####..###",
	"###..#####..###",
	"###############",
	"##.####.####.##",
	".##.##.#.##.##.",
	"..####...####..",
	"....#######....",
	".....#####.....",
	"......###......",
]


func _monitor() -> void:
	var y := 30
	for x in [151,461]:
		_triangle(Vector2(x-8,10),Vector2(x+8,10),Vector2(x,24),GOLD)
		_triangle(Vector2(x-8,290),Vector2(x+8,290),Vector2(x,276),GOLD)
	for i in 3:
		_rect(18,y,576,77,Color("251631"))
		for j in 9: _rect(18,y+j*9,576,3,Color("331d43"))
		var dx: int = ((a[i]+2)%5-2)*42
		for x in [151,461]:
			_rect(x+dx-3,y,6,77,SKY if dx==0 else GOLD)
		for j in 5:
			var pixels: String = CAT[5*i+j]
			for k in 15:
				if pixels[k]=="#": _rect(186+dx+k*16,y+1+j*15,16,14,ink)
		y += 82


func _channel() -> void:
	for i in 20:
		var p := Vector2(114+96*(i%5),47+68*(i/5))
		var water := Color("103a55") if i%2 else Color("0d3046")
		draw_rect(Rect2(p-Vector2(46,32),Vector2(92,64)),water)
		var index: int = Hands.BUOYS[lead].find(i)
		if i in Hands.REEFS[lead]:
			for j in range(-1,2):
				var rock := p+Vector2(j*17,15)
				_triangle(rock-Vector2(16,0),rock+Vector2(1,-39+absi(j)*13),rock+Vector2(16,0),PINK if j else PAPER)
		elif index>=0:
			var lit: bool = a[1] & (1<<index) != 0
			draw_arc(p,25,0,TAU,30,GOLD if lit else PAPER,4,true)
			if lit:
				for j in 8:
					var v := Vector2.RIGHT.rotated(TAU*j/8.)
					draw_line(p+v*28,p+v*32,GOLD,4)
			if i!=a[0]: _caption("ON" if lit else str(index+1),p.x-26,p.y+8,52,GOLD if lit else PAPER,21)
		elif i==19:
			draw_line(p-Vector2(12,21),p-Vector2(12,-22),PAPER,4)
			_triangle(p-Vector2(10,21),p+Vector2(21,-10),p-Vector2(10,-1),GOLD)
		else:
			for j in [-1,1]: draw_line(p+Vector2(-11,j*5),p+Vector2(11,j*5),UITheme.LINE,3)
		if i==a[0]:
			_triangle(p-Vector2(0,17),p+Vector2(0,4),p+Vector2(15,4),SKY)
			_triangle(p-Vector2(4,13),p+Vector2(-4,4),p+Vector2(-13,4),PAPER)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-19,7),p+Vector2(19,7),p+Vector2(11,15),p+Vector2(-11,15)]),SKY)


func _sorting() -> void:
	for i in 6:
		var x := 38+188*(i%3)
		var y := 10+140*(i/3)
		var sent := i in a
		draw_texture_rect(stamps[i],Rect2(x+28,y,104,104),false,Color("61656e") if sent else Color.WHITE)
		_caption(Hands.RECIPIENTS[i],x,y+130,160,SKY if sent else PAPER)
		if sent:
			draw_arc(Vector2(x+80,y+54),40,0,TAU,40,SKY,4,true)
			draw_polyline(PackedVector2Array([Vector2(x+54,y+57),Vector2(x+72,y+71),Vector2(x+104,y+37)]),SKY,7,true)


func _garden() -> void:
	for i in 5:
		var p := Vector2(84+111*i,169)
		var lit: bool = a[i]==1
		var tint := ink if lit else MUTED
		draw_line(p,p+Vector2(0,39),tint,5)
		draw_line(p+Vector2(0,31),p+Vector2(22,16),tint,4)
		draw_circle(p-Vector2(0,46),17,GOLD if lit else STEEL)
		for j in range(-2,3):
			var dir := Vector2.UP.rotated(j*(.5 if lit else .11))
			var v := dir.orthogonal()*10
			draw_colored_polygon(PackedVector2Array([p,p+dir*27+v,p+dir*56,p+dir*27-v]),tint.darkened(.13*absi(j)))
		if lit:
			for j in range(-2,3):
				var dir := Vector2.UP.rotated(j*.48)
				draw_line(p+dir*68,p+dir*85,GOLD,4)
		_rect(p.x-43,211,86,6,tint)
		_caption(str(i+1),p.x-46,248,92,tint,28)
		_caption("OPEN" if lit else "CLOSED",p.x-49,276,98,tint,20)
