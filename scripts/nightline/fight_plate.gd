extends Control
## Portraits are static printed panels. Projected effects are separate geometry,
## timed in seconds, and never delay the next decision.
const Print := preload("res://scripts/nightline/print.gd")
const FOCUS := {"byte_bully":.257,"trunk":.297,"r10t":.31,"riot":.31,"r10t_final":.31,
	"ice_barron":.31,"ghost_admin":.32,"tunnel_warden":.31,"tracker_unit":.32,
	"street_hacker":.32,"packet_jackal":.39,"contract_sentry":.46,"contract_ice":.36}
var _art: AtlasTexture
var _key := ""
var _age := 2.0
var _move := ""
var _amount := 0
var _shield := false


func pose(key: String, ice: bool) -> void:
	if _key != key:
		_art = Print.face(key)
		_key = key
		_age = 2.0
	_shield = ice
	queue_redraw()


func clear_impact() -> void:
	_age = 2.
	set_process(false)
	queue_redraw()


func impact(move: String, amount: int) -> void:
	if GameState.reduced_motion: return
	_age = 0.0
	_amount = amount
	_move = move
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if _age > .48:
		set_process(false)


func _draw() -> void:
	if not _art or size.y <= 1 or size.x <= 1: return
	var box := _art.region
	var ratio := size.x/size.y
	if ratio >= 1.0:
		var h := box.size.x/ratio
		var focus: float = FOCUS.get(_key,.37)
		box.position.y += clampf(box.size.y*focus-h*.49,0.0,box.size.y-h)
		box.size.y = h
	else:
		var w := box.size.y*ratio
		box.position.x += .5*(box.size.x-w)
		box.size.x = w
	draw_texture_rect_region(_art.atlas,Rect2(Vector2.ZERO,size),box)
	if _shield:
		for i in 12:
			var start := Vector2(size.x*.112*i,size.y)
			draw_line(start,start+Vector2(-size.x*.35,-size.y), Color(UITheme.MINT,.18),6,true)
		draw_rect(Rect2(Vector2.ZERO,size),UITheme.MINT,false,6)
		draw_rect(Rect2(0,size.y-52,166,52),UITheme.MINT)
		draw_string(UITheme.HEAD,Vector2(12,size.y-17),"SHIELD  UP",HORIZONTAL_ALIGNMENT_LEFT,155,27,UITheme.INK)
	if _age >= .48 or GameState.reduced_motion: return
	var t := _age/.48
	var mid := size*.5
	var catch := _move == "catch"
	var surge := _move == "surge"
	var ink := UITheme.MINT if catch else UITheme.GOLD if surge else UITheme.CORAL
	var fade := 1.0-pow(t,1.3)
	if catch:
		for layer in 3:
			draw_arc(Vector2(mid.x,size.y*1.14),(.2+layer*.09+.56*t)*size.y,-PI+.28,-.28,48,Color(ink,fade),5.0,true)
	else:
		for i in (3 if surge else 1):
			var a := Vector2(size.x*(.08+i*.18),size.y)
			var b := Vector2(size.x*(.76+i*.17),0)
			var from := a.lerp(b,clampf(t*2.35-.57,0,1))
			var to := a.lerp(b,clampf(t*3.1,0,1))
			draw_line(from,to,Color(ink,fade),19*fade,true)
			draw_line(from,to,Color(UITheme.PAPER,fade),6*fade,true)
	for j in 17:
		var d := Vector2.from_angle(j*2.4)
		var p := mid + d*(size.y*(.19+.106*(j%4)))*(1-pow(1-t,3.0))
		p.y += 92*t*t
		draw_line(p,p+d*20*fade,Color(ink,fade),4.3,true)
	var text := "CATCH" if catch else "−%d" % _amount
	var center := mid + Vector2(0,23-85*t)
	draw_string_outline(UITheme.DISPLAY,center-Vector2(106,0),text,HORIZONTAL_ALIGNMENT_CENTER,212,74,14,Color(UITheme.INK,fade))
	draw_string(UITheme.DISPLAY,center-Vector2(106,0),text,HORIZONTAL_ALIGNMENT_CENTER,212,74,Color(ink,fade))
