extends RefCounted
## Browsing here never moves the player, changes the radio or takes a
## picture. A meeting opens only at its matching physical counter.
const Print := preload("res://scripts/nightline/print.gd")
const Paper := preload("res://scripts/nightline/shore/paper.gd")
const Film := preload("res://scripts/nightline/shore/film.gd")
const Book := Film.Book
const Pictures := preload("res://scripts/nightline/shore/clothesline.gd")
const CREAM := Color("ffeaca")
const OXIDE := Color("863327")
var page: Control
var _return: Callable
var _where := ""


func _init(parent: Control) -> void:
	page = parent


static func progress() -> String:
	return "Photo album    /    %d of 10"%Film.count(GameState.shore)


func open_album(back: Callable, at := "") -> void:
	_return = back
	_contents(at)


func _contents(at := "") -> void:
	page.turn("album","PLATFORM 4B",_return)
	page.sheet()
	var n := Film.count(GameState.shore)
	var who := Film.active(GameState)
	var bar := Print.row(page.body,18)
	var icon := Print.image(bar,Pictures.art(10),Vector2(182,122))
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var titles := Print.column(bar,5)
	Print.label(titles,"Photo album",44,UITheme.PAPER,UITheme.DISPLAY,true)
	Print.label(titles,"%d of 10   /   From Pix’s camera"%n,23,UITheme.GOLD,UITheme.HEAD,true)
	var first: Button
	if n==10:
		first = Paper.button(page.body,"A last picture from Pix","PixPhoto",_last,true)
	else:
		Print.label(page.body,"Bring a friend to meet a neighbour. Choose a moment to keep. Fill the album for one more picture from Pix.",25,UITheme.TEXT,UITheme.BODY,true)
	var order := Book.ZONES.duplicate()
	for zone in [page.here,Film.destination(who)]:
		if zone in order and Film.choice(GameState.shore,zone)<0:
			order.erase(zone)
			order.push_front(zone)
	for zone: String in order:
		var visitor := Book.visitor(zone)
		var known := Film.can_join(GameState,visitor)
		var found := Film.choice(GameState.shore,zone)!=-1
		var tint := Book.ink(zone) if known else UITheme.MUTED
		var here := who==visitor and not found
		var parent := Print.box(page.body,UITheme.GLASS if known else UITheme.WELL,14,tint if here else Color.TRANSPARENT)
		var row := Print.row(parent,14)
		var i := Book.ZONES.find(zone)
		var pic := Print.image(row,Pictures.art(i) if found else Print.face(visitor),Vector2(127,87) if found else Vector2(90,90))
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not known: pic.modulate = Color("a6a6b8")
		var col := Print.column(row,1)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		Print.label(col,"%02d   /   %s"%[i+1,Book.name_of(zone)],22,tint,UITheme.STRONG,true)
		var pair := visitor.capitalize()+" & "+Book.guest(zone).capitalize()
		Print.label(col,pair,27,UITheme.PAPER,UITheme.STRONG,true)
		var label: String = Film.PICTURES[zone].title if found else ("Bring "+visitor.capitalize() if known else "Meet "+visitor.capitalize()+" first")
		Print.label(col,label,22,UITheme.MUTED,UITheme.BODY,true)
		var btn := Paper.button(row,"View" if found else ("Go" if here else "Plan" if known else "Info"),"Photo_"+zone,_address.bind(zone))
		btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.custom_minimum_size.x = 115
		btn.accessibility_name = btn.text+"   /   "+pair
		if here: Print.paint(btn,UITheme.GOLD)
		if zone==at or (not first and at==""): first = btn
	Navigation.push(page,first if first else page.back)


func _address(zone: String) -> void:
	if Film.choice(GameState.shore,zone)>=0: _photo(zone)
	else: _plan(zone)


func _plan(zone: String) -> void:
	_where = zone
	page.turn("plan","PHOTO ALBUM",_contents.bind(zone))
	page.sheet()
	var visitor := Book.visitor(zone)
	var guest := Book.guest(zone)
	var place := Book.name_of(zone)
	var radio := visitor in Film.Story.CREW
	Paper.portrait(page.body,zone,visitor)
	var first: Button
	if not Film.can_join(GameState,visitor):
		var title: String = "the B-side" if radio else Book.title(Book.hometown(visitor))
		var note := "Recruit "+visitor.capitalize()+" in "+title+" to visit "+guest.capitalize()+" in "+place+"."
		Print.label(page.body,note,28,UITheme.TEXT,UITheme.BODY,true)
		if radio:
			Print.label(page.body,"Meet Rook at Low Tide. Follow the case in Quests → The B-side.",25,UITheme.GOLD,UITheme.STRONG,true)
			first = Paper.button(page.body,"Visit Low Tide","VisitClub",page.go.bind({"zone":"low_tide","key":"tide_rook","title":"Meet Rook","detail":"Low Tide  /  DJ booth"}))
		else:
			first = Paper.button(page.body,"See "+title,"SeeCase",page.show_letter.bind(Book.hometown(visitor)),true)
	else:
		Paper.speak(page.body,Film.PICTURES[zone].hint,place.to_upper()+"   /   "+guest.to_upper())
		if Film.active(GameState)!=visitor:
			var prompt := "Walk with "+visitor.capitalize()+" instead of your current companion."
			if Film.active(GameState)=="": prompt = "Take "+visitor.capitalize()+" along for the walk."
			if radio: prompt += " This also puts "+visitor.capitalize()+" on the radio."
			elif GameState.tide.get("partner","")!="": prompt += " Your radio partner stays on air."
			Print.label(page.body,prompt,24,UITheme.MINT,UITheme.BODY,true)
			first = Paper.button(page.body,("Call and bring " if radio else "Bring ")+visitor.capitalize(),"BringFriend",_join.bind(zone),true)
		elif not GameState.district_unlocked(Book.stop(zone)):
			Print.label(page.body,"Reach %d REP to enter %s. Your friend will wait."%[GameData.STATUS_RANKS[GameData.DISTRICTS[Book.stop(zone)].status_req].rep,place],26,UITheme.GOLD,UITheme.STRONG,true)
		elif page.can_take_photo(zone):
			first = Paper.button(page.body,"Introduce them","VisitPair",meeting.bind(_plan.bind(zone)),true)
		else:
			var route := Book.route(zone,guest,page.here)
			var gate := Film.Story.gate(GameState,page.here,route.zone)
			var goal := "Go to "+guest.capitalize()
			if zone=="home": goal = "Call Ida at Night Post"
			if route.key=="passage_corp_datacenter": goal = "Go to the Axiom doors"
			if gate!="": goal = "Review challenge"
			Print.label(page.body,route.detail if gate=="" else gate,24,UITheme.MINT,UITheme.STRONG,true)
			first = Paper.button(page.body,goal,"VisitPair",page.go.bind(route),true)
	Navigation.push(page,first if first else page.back)


func _join(zone: String) -> void:
	if page._page!="plan" or zone!=_where or not Film.bring(GameState,Book.visitor(zone)):
		page.fail()
		return
	Audio.sfx("link")
	_plan(zone)


func offer(back: Callable) -> void:
	var zone: String = page.here
	if not page.can_take_photo(zone): return
	var visitor := Book.visitor(zone).capitalize()
	var guest := Book.guest(zone).capitalize()
	var title := "Photo   /   "+visitor+" & "+guest
	var btn := Paper.button(page.body,title,"MeetPair",meeting.bind(back))
	Print.paint(btn,UITheme.MINT)


func meeting(back: Callable) -> void:
	var zone: String = page.here
	if not page.can_take_photo(zone): return
	page.turn("meeting","BEHIND THE CAMERA",back)
	page.sheet()
	var cast: Dictionary = Film.PICTURES[zone]
	Print.label(page.body,cast.title,42,UITheme.PAPER,UITheme.DISPLAY,true)
	_line(Book.visitor(zone),cast.first)
	_line(Book.guest(zone),cast.second)
	Print.label(page.body,"Choose a moment to keep in your album.",23,UITheme.GOLD,UITheme.STRONG,true)
	for j in 2:
		Paper.button(page.body,cast.answers[j][0],"Moment%d"%j,_take.bind(zone,j))
	Navigation.push(page,page.body.get_node("Moment0"))


func _line(person: String, words: String) -> void:
	var row := Print.row(page.body,17)
	Print.image(row,Print.face(person),Vector2(110,110)).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var col := Print.column(row,4)
	Print.label(col,person.to_upper(),23,UITheme.MINT,UITheme.HEAD,true)
	Print.label(col,"“"+words+"”",28,UITheme.TEXT,UITheme.BODY,true)


func _take(zone: String, index: int) -> void:
	if page._page!="meeting" or not page.can_take_photo(zone): return
	if not Film.take(GameState,page.here,zone,Book.guest(zone),Book.visitor(zone),index):
		page.fail()
		return
	Audio.sfx("shutter",.0)
	_return = page._person
	_photo(zone,true)


func _print(index: int, title: String, caption: String, develop: bool) -> void:
	var card := Print.column(Print.box(page.body,CREAM,15),10)
	var rect := Print.image(card,Pictures.art(index),Vector2(0,200),TextureRect.STRETCH_SCALE)
	rect.name = "Exposure"
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.resized.connect(func() -> void:
		if rect.size.x>1: rect.custom_minimum_size.y = roundf(rect.size.x/rect.texture.get_size().aspect()))
	Print.label(card,title,38,UITheme.INK,UITheme.DISPLAY,true)
	Print.label(card,caption,23,OXIDE,UITheme.HEAD,true)
	if develop and not GameState.reduced_motion:
		rect.modulate = Color(.38,.21,.23,1)
		rect.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).tween_property(rect,"modulate",Color.WHITE,.46)


func _photo(zone: String, fresh := false) -> void:
	var take := Film.choice(GameState.shore,zone)
	if take==-1: return
	var i := Book.ZONES.find(zone)
	var cast: Dictionary = Film.PICTURES[zone]
	var answer: Array = cast.answers[take]
	page.turn("photo","PRINT %02d   /   %s"%[i+1,Book.name_of(zone).to_upper()],page._person if fresh else _contents.bind(zone))
	page.sheet()
	var who := Book.visitor(zone)
	var guest := Book.guest(zone)
	_print(i,cast.title,who.to_upper()+"  +  "+guest.to_upper(),fresh)
	Print.label(page.body,"YOU   /   "+str(answer[0]),23,UITheme.GOLD,UITheme.STRONG,true)
	_line(guest,answer[1])
	_line(who,answer[2])
	var first: Button
	if fresh and Film.count(GameState.shore)==10: first = Paper.button(page.body,"A last picture from Pix","PixPhoto",_last,true)
	Paper.button(page.body,"Back to the visit" if fresh else "All pictures","ClosePrint",page._person if fresh else _contents.bind(zone))
	if fresh: Paper.button(page.body,progress(),"BrowsePhotos",_contents.bind(zone))
	else:
		for j in range(1,10):
			var other: String = Book.ZONES[(i+j)%10]
			if Film.choice(GameState.shore,other)!=-1:
				Paper.button(page.body,"Next print","NextPrint",_photo.bind(other))
				break
	Navigation.push(page,first if first else page.back)


func _last() -> void:
	if Film.count(GameState.shore)!=10: return
	page.turn("last_photo","FROM PIX",_contents)
	page.sheet()
	_print(11,"One more for the road","PIX   /   THE NIGHT LINE",true)
	Paper.speak(page.body,Film.signoff(GameState))
	Paper.button(page.body,"Back to the album","ClosePrint",_contents,true)
	Navigation.push(page,page.back)
