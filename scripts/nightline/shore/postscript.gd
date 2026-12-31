extends RefCounted
## When both the bell and its reply are home, the neighbourhood puts on
## a tiny show at the empty postbox. Sol's second story lives in the core.
## The two editions follow the posted choice. Each has three manual cues.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Book := Mail.Book
const TITLES := {
	"plaza":"The Last Climb","market":"Hare Soup","underpass":"Top Dog",
	"corp_row":"Carbon Paper","darknet":"The Sixth Elbow",
	"drowned_quarter":"The Long Way","corp_datacenter":"The Last Page",
}
const CUES := {
	"plaza":[
		[["Ring the bell","A little girl came to the clock this morning. All she had for the fare was a milk tooth."],
		["Fold down the seat","I told her the yellow car was free. She got off again. Said she’d come back when she could afford it."],
		["Again","Then she fetched her brother. He’s got a gap in exactly the same place. They paid for a return."]],
		[["Start the tram","The last tram up used to sound like a drawer full of cutlery."],
		["Open a window","Now people lean out of the flats with spoons. Listen. The night cleaners have taken the tune up a key."],
		["Again","Bea’s trying to get her clock to sing along. So far it knows the part that goes bong."]]],
	"market":[
		[["Lift the lid","You can tell when Min’s putting on the supper show. All the vegetables come out of the kitchen cut into stars."],
		["Raise the ears","There’s a rabbit in the steam. He’s asking for carrots. Nobody’s got the heart to tell him."],
		["Again","I painted a little garden on the lid. Let him have a look before the soup gets cold."]],
		[["Raise the lantern","That white patch on the tower looks like a moon. Hang on. Min’s getting the stick under it."],
		["Make the ears","All the lights in the market just went out. Now look up. There are rabbits on every floor."],
		["Again","That tall one’s mine. I lost the end of one ear to a ceiling fan."]]],
	"underpass":[
		[["Lower the car","The clinic asked us to make sure the red car was quiet. Biscuit accepted that as a personal challenge."],
		["Signal the driver","Hear that tiny clink? He picks up the bell in his mouth so it won’t wake the babies."],
		["Again","Someone made him a felt cover. He’s asleep with his chin on it."]],
		[["Call the lift","First trip up from the kennels. Eleven passengers and a heron. The conductor has four legs."],
		["Check the tickets","The heron wants to get off. Biscuit wants his front seat. Neither of them knows how to work the door."],
		["Again","There. They got it. They’re coming straight back down for another go."]]],
	"corp_row":[
		[["Ink the keys","I used to set type at a paper that paid by the line. The way Axiom writes a bill, I’d own the building."],
		["Fold the appeal","See the purple bird? There’s one name under its wing. I’m going to close my eyes while it lands."],
		["Again","Somebody caught it. She’s gone inside and put the kettle on. That’s as much as I’m printing."]],
		[["Set the prices","Front page. The price of a thought, in type big enough for a man waiting on a new pair of glasses."],
		["Run the press","One copy per bench in the public gallery. The usher’s trying to catch them with his cap."],
		["Again","I kept the first sheet. It’s got the shape of Vera’s thumb where she held it up to dry."]]],
	"darknet":[
		[["Roll the picture","Null’s first starring role. She’s meant to save the city from a thing with six elbows."],
		["Cue the monster","There goes the entire budget. She’s walked off with its left sleeve."],
		["Again","We’ve had to change the title. Five Elbows and a Cat. Sold out for the week."]],
		[["Dim the aisle","I leave one seat down for Ren and an empty bucket of corn under it. Nobody knows why."],
		["Open the door","Here she comes. I used to hear that bucket going all the way up the aisle when the credits rolled."],
		["Again","There are fourteen empty buckets under the seats tonight. I think she’s brought friends."]]],
	"drowned_quarter":[
		[["Cast off","I told Alma the little fleet should be back in ten minutes. That was an hour ago."],
		["Sweep the bay","See all the extra lights? Every boat we passed came out to join us. Even the old dredger came."],
		["Again","We’re taking the long way home. I want to see the look on her face when we come round the bend."]],
		[["Light the window","I’m supposed to bring the boats in when the last light goes out. That one at the end of the pier has been on for hours."],
		["Swing the light","There’s Alma. There’s Pix. I can see the exact moment they got to the funny bit in the book."],
		["Again","My shift’s over. Move your feet, you two. I’m coming up."]]],
	"corp_datacenter":[
		[["Open the book","Moss told me we are a library now. I was delighted. I have been waiting twelve years for someone to return this book."],
		["Turn the page","There is a moth between pages forty-two and forty-three. It appears to be reading."],
		["Again","I have extended the loan. The fine would have been substantial."]],
		[["Open the book","The book calls for one small screw. The bowl labelled SUGAR contains four hundred and sixteen."],
		["Fit the hinge","Ah. Someone was putting one back each time they borrowed the book."],
		["Again","You may keep these frames. I have taken the liberty of putting a spare in your pocket."]]],
}


static func ready(state: Node, zone: String) -> bool:
	return TITLES.has(zone) and Mail.ending(state.shore,zone)>=0 \
		and (zone=="corp_datacenter" or state.night_bells.has(zone))


static func route(zone: String, here: String) -> Dictionary:
	if zone=="corp_datacenter" and here!=zone: return Book.route(zone,"moss",here)
	return {"zone":zone,"key":"postscript","title":TITLES[zone],
		"detail":Book.name_of(zone)+"  /  "+("Axiom core" if zone=="corp_datacenter" else "Null’s old postbox")}
