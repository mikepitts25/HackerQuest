extends RefCounted
## Return Mail. The original six tickets are never rewritten. Each stop
## has a keeper, an independent witness and a machine you can actually use.
const STOPS := ["plaza","market","underpass","corp_row","darknet","drowned_quarter"]
const CASES := STOPS+["home","corp_datacenter"]
const ZONES := CASES+["kite_pier","low_tide"]
const KEEPERS := ["bea","min","rafi","vera","kiko","alma","stamp","moss","noor"]
const GUESTS := ["gus","asha","tilda","pip","leon","nell","ida","hex","clove"]
# One visiting friend for each local witness. This also fixes the order of
# the prints in the album. A friend never visits their own work address.
const VISITORS := ["kiko","paz","moss","alma","vera","rafi","rook","sena","min","bea"]
const JOBS := {
	"bea":"Station clockmaker", "gus":"Left luggage",
	"min":"Shadow puppeteer", "asha":"Glass painter",
	"rafi":"Rescue diver", "tilda":"Tunnel vet",
	"vera":"Municipal bookbinder", "pip":"Courthouse reporter",
	"kiko":"Projectionist", "leon":"Retired doorman",
	"alma":"Sailmaker · Pix’s mum", "nell":"Harbour pilot",
	"stamp":"Sorting pigeon", "ida":"Platform postmaster",
	"moss":"Archive gardener", "hex":"Night custodian",
	"noor":"Rooftop astronomer", "clove":"Master of ceremonies",
}
const VENUES := ["Clock loop","Sun theatre","Listening glass","Paper flock","Night booth","Sail loft","Night post","Memory garden"]
const TITLES := ["Room for One","Sun in Steam","The Other Train","Paper Wings","Four Seconds","Window Seat","No Fixed Address","The Borrowers"]
const WORK := ["Load the trams","Stage the play","Find the echo","Check the ledger","Sync the screens","Pilot the launch","Sort the post","Wake the lilies"]
const INK := ["ffb84c","ff7558","65e1ff","d3a8ff","ff81ba","ffcd68","fd9082","67f5c2","ffce80","ff78c7"]
const FEE := [16,24,38,60,78,100,120,72]


static func host(zone: String) -> String:
	return KEEPERS[CASES.find(zone)]


static func narrator(zone: String) -> String:
	return "ida" if zone=="home" else host(zone)


static func visitor(zone: String) -> String:
	return VISITORS[ZONES.find(zone)]


static func hometown(who: String) -> String:
	return CASES[KEEPERS.find(who)] if who in KEEPERS.slice(0,8) else ""


static func guest(zone: String) -> String:
	if zone=="kite_pier": return "noor"
	return GUESTS[8 if zone=="low_tide" else CASES.find(zone)]


static func stop(zone: String) -> String:
	return "corp_row" if zone=="corp_datacenter" else zone


static func name_of(zone: String) -> String:
	return "Axiom Datacenter" if zone=="corp_datacenter" else GameData.district_name(zone)


static func title(zone: String) -> String:
	return TITLES[CASES.find(zone)]


static func venue(zone: String) -> String:
	return VENUES[CASES.find(zone)]


static func ink(zone: String) -> Color:
	return Color(INK[ZONES.find(zone)])


static func fee(zone: String) -> int:
	return FEE[CASES.find(zone)]


# The inside of 4B is private. Ida works through the pigeon’s video link.
static func route(zone: String, who: String, here: String, title_text := "") -> Dictionary:
	if zone=="corp_datacenter" and here!=zone:
		return {"zone":"corp_row","key":"passage_corp_datacenter","title":"Enter Axiom Datacenter","detail":"Corp Row  /  Walk through the Axiom doors"}
	var key := "post_"+("stamp" if who=="ida" else who)
	return {"zone":zone,"key":key,"title":title_text if title_text!="" else "Meet "+who.capitalize(),
		"detail":name_of(zone)+"  /  "+(venue(zone) if zone=="home" or who in KEEPERS.slice(0,8) else str(JOBS[who]))}
