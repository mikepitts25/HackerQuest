extends RefCounted
## Home, work, a favour and the last call. A rider has exactly one stop
## on every circuit. Their bag and job travel with them.
const STOPS := ["plaza","low_tide","kite_pier","market","underpass","corp_row","darknet","drowned_quarter"]
const BEAT := 72.
const MEET := 36.
const RUNS := ["First run","Supper","Last orders","Home run"]
const RIDERS := ["oona","kit","basil","del","yuzu","nils","saff","remy","luz","han","zia","walt","fern","dot","dex","punch"]
const SHEET := "res://assets/nightline/bus/riders.png"
const JOBS := {
	"oona":"Sign painter", "kit":"Street trumpeter", "basil":"Pie seller", "del":"Lift technician",
	"yuzu":"Costume tailor", "nils":"Laundry manager", "saff":"Weather spotter", "remy":"Paper boy",
	"luz":"Night nurse", "han":"Retired judge", "zia":"Speed skater", "walt":"Ferry welder",
	"fern":"Florist", "dot":"Knitting captain", "dex":"Bike mechanic", "punch":"Ticket inspector",
}
# Each column is a timed departure. The two sides of the route split up at
# the exchange. No two people ever have the same itinerary.
const DUTY := {
	"oona":["Paint the clinic arrows","Letter the club door","Sketch the wind garden","Price the fruit signs"],
	"kit":["Warm up for Rook","Teach the gulls a scale","Pass the hat","Play for the welders"],
	"basil":["Catch the breakfast boat","Bake the supper batch","Feed the pit crew","Take orders at the court"],
	"del":["Test the freight lift","Fix the call button","Inspect the glass cars","Play one last round"],
	"yuzu":["Measure the work coats","Fit a racing suit","Hand in the costumes","Test the reflective trim"],
	"nils":["Collect the table linen","Find the lost buttons","Wash the ferry flags","Open the early dryers"],
	"saff":["Charge the rain gauge","Measure the surge","Map the dry patches","Check the club forecast"],
	"remy":["Count the empty berths","Sell the evening paper","Interview the band","File the chess results"],
	"luz":["Find the clinic entrance","Collect the ward supper","Get the scrubs patched","Catch the last dance"],
	"han":["Hold court on the dance floor","Try the chess clock","Fish from the steps","Play a match in the wind"],
	"zia":["Race the kite shadows","Test the new suit","Time the loop","Race the shutters"],
	"walt":["Buy a new torch","Play a round of pinball","Hear the night band","Seal the last seam"],
	"fern":["Pick up the fabric scraps","Gather salt flowers","Water the roof pots","Deliver the buttonholes"],
	"dot":["Collect the odd socks","Send in a pattern","Knit to a brass solo","Set up the night school"],
	"dex":["Tinker with the cabinets","Pick up a painted helmet","Test the pit bike","Try the new night strips"],
	"punch":["Check the ferry stubs","Count kites as luggage","Inspect the lift fares","Punch the last transfer"],
}


static func run_now(data: Dictionary) -> int:
	return floori(float(data.get("clock",MEET))/BEAT)


static func place(who: String, run: int) -> String:
	var i := RIDERS.find(who)
	if i<0: return ""
	return STOPS[(i+(run%4)*(1 if i<8 else 3))%8]


static func pair(zone: String, run: int) -> Array:
	var i := STOPS.find(zone)
	if i<0: return []
	return [RIDERS[posmod(i-run,8)],RIDERS[8+posmod(i-3*run,8)]]


static func key(zone: String, run: int) -> String:
	return "_".join(pair(zone,run))


static func route(who: String, run: int) -> Dictionary:
	if who not in RIDERS or run<0 or run>=4: return {}
	var zone := place(who,run)
	var people := pair(zone,run)
	return {"zone":zone,"run":run,"duty":DUTY[who][run],"who":who,
		"other":people[1] if people[0]==who else people[0],"next":place(who,run+1)}
