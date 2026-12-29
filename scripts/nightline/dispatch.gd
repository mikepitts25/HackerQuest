extends RefCounted
## Original customer messages for jobs already accepted on older builds.
## New jobs save their own request, dialogue, cargo and final reply.
const MAIL := {
	"plaza_board_0":["Meet me at the bench. My phone’s on its last bar.","Got him. My brother’s coming to get me."],
	"plaza_board_1":["We ran out of pins for the missing posters.","There’s room for every face again."],
	"plaza_coffee_0":["Two stops. Four cups. Nobody takes sugar.","You just saved the graveyard shift."],
	"plaza_coffee_1":["The little screen’s frozen on twelve bowls of soup.","Too late. Lunch is on us."],
	"plaza_repair_0":["Dad calls from the ferry every night. Can you get the line back?","He called. I could even hear the gulls."],
	"plaza_repair_1":["The shelter needs a line families can share.","There are six people in line to call home."],
	"market_pawn_0":["File the owners’ tapes before I clear the drives.","Owners have the originals. I can resell these."],
	"market_pawn_1":["It’s a birthday present. Please hide it in the rice sack.","He hasn’t found it yet. Perfect."],
	"market_salvage_0":["Those parts go together. Please bring both crates.","We can get the crane moving again."],
	"market_salvage_1":["The yard scanner thinks everything is made of tin.","It picked out a gold tooth. It works."],
	"market_vex_0":["If it starts to tick, keep it level. It’s a clock.","Right on time."],
	"market_vex_1":["Find the tapes from the night the clock stopped.","Nine minutes missing from every clock."],
	"underpass_ozark_0":["I need cable for the new lights under the stairs.","No more steps in the dark."],
	"underpass_ozark_1":["The pump controller cut out again. Mind the heat.","Hear that? The water’s going down."],
	"underpass_courier_0":["The nurse is out of supplies. Get the box to the tents.","Thanks. She’s making rounds already."],
	"underpass_courier_1":["The manifest got split between three couriers.","That last name is on a ferry ticket, too."],
	"underpass_utility_0":["We lost the warning horn by the floodgate.","A long blast means get upstairs."],
	"underpass_utility_1":["Pull the shift logs. We need to know who stayed behind.","The conductor signed out twice."],
	"corp_board_0":["Half the morning shift is stuck outside the doors.","All clear. I can hear the lift again."],
	"corp_board_1":["The audit kit has two cases. Both go upstairs.","That’s all the paperwork I can face tonight."],
	"corp_contact_0":["Even the people who watch the lifts need a break.","The guard asked me for your coffee order."],
	"corp_contact_1":["The lobby phones keep calling an empty floor.","You found a switchboard behind a wall."],
	"corp_service_0":["Recover the overnight service records.","Every entry ends at the same platform."],
	"corp_service_1":["A guard is sitting on a case of payroll tapes.","Everyone on the pier gets paid tonight."],
	"darknet_counter_0":["They’re holding a booth for the replacement deck.","The player in the back just waved."],
	"darknet_counter_1":["We can smell hot copper in the corner booth.","Time to put the fire blanket away."],
	"darknet_rig_0":["Only half the room can hear the house channel.","All eight lights came on at once."],
	"darknet_rig_1":["File the machine reports by seat number.","There’s a ninth seat in the records."],
	"darknet_broker_0":["Get this token to the counter before the exchange.","Both sides have their money."],
	"darknet_broker_1":["The guard has a case with my sister’s recordings.","I’d forgotten what her laugh sounded like."],
	"drowned_fathom_0":["I need two dry cells for the lamps on the pier.","We can see the end of the pier again."],
	"drowned_fathom_1":["The buoy stopped blinking after we hauled it out.","It’s still marking a train under the bay."],
	"drowned_relay_0":["Carry the call across the flooded relay.","There’s a clear line out to sea."],
	"drowned_relay_1":["The archive labels survived the flood. Try the tapes.","One is just the sound of rain on a roof."],
	"drowned_drop_0":["Don’t open the recorder. Get it to the dry room.","The seal held. We’ll play it at dawn."],
	"drowned_drop_1":["The guard is between us and the last spare copy.","Now we have a copy above the waterline."],
}

const TRADE := {"errand":"Courier","combat":"Guarded case","contract":"Recovery","decrypt":"Archive","signal":"Packet recovery","repair":"Repair","pack":"Supply order","splice":"Tape editor","talk":"Collection","choice":"Choose a route","check":"Conversation","handoff":"Delivery"}
const ART := {"errand":1,"combat":5,"contract":4,"decrypt":4,"signal":2,"repair":3}


static func message(id: String, reply := false) -> String:
	if not MAIL.has(id): return ""
	return MAIL[id][1 if reply else 0]
