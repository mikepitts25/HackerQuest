extends RefCounted
## Each visit has an optional question before the operator acts. The reply
## after a successful write is also available later in the case notes.
const Story := preload("res://scripts/nightline/tide/story.gd")
const VISITS := {
	"opening":["rook","The empty room",
		"Hear that? Right where the kick drops out. Four knocks. I took that sample at five in the morning. Me, one microphone and an empty room.",
		"How do you know it’s a door?",
		"I grew up in the flat over this station. That lift used to shake a spoon right out of my bowl. They tore it out after the flood."],
	"mix":["rook","A sound under the set",
		"I’ve split the recording four ways. Find me the two channels that carry the knock. I’ll keep the crowd busy.",
		"What if the crowd hears it?",
		"They already do. Kid down front’s been tapping it on the rail all night."],
	"courier":["paz","The last delivery",
		"That scrape after the fourth knock? My board. My brother was stuck below me. I ran up to call the lift from the roof. He thought I’d left him.",
		"Did he make it?",
		"Yeah. I put him on the ferry myself. He waves from the galley now. Every night I take the long way home just in case he does."],
	"tape":["dove","Four loose cuts",
		"Paz wants the lift log? I kept the reel. Took the sound of the rain off it for a song, lent somebody the bell … you see my problem.",
		"Why keep the scraps?",
		"My old man’s the one taking the stairs two at a time. I’d know that limp in a stadium."],
	"pumps":["otis","Water memory",
		"That lift ran on water pressure. These tanks kept a trace of every trip. Get them level and the paper drum will turn again.",
		"Did you work the night it happened?",
		"I worked the next morning. Whole street of wet shoes outside the door. People came back to help in their socks."],
	"garden":["sena","Yellow paper",
		"That’s mine. The red string too. I held the call button down with a bit of my kite when Paz and I ran to fetch a stretcher.",
		"Why a ray?",
		"Dad used to say the harbour was upside down. All the interesting fish were up here. After his eyes went, he could still make out the yellow."],
	"kite":["sena","The return channel",
		"The lift radio was wired into the old ferry aerial. Your end of the call came down the rails. His went out over the bay.",
		"Can we still hear it?",
		"The flood recorder’s still running. You line up the three channels. I’ll hold the string."],
	"coda":["rook","Last track",
		"Paz called her brother. He asked if I could make him sound a little taller. They’re happy either way. Do we put it in the set or cut them a private copy?",
		"What would you play?",
		"My first instinct was to turn it up. Then I thought about having just one record in the world that nobody could hear except me and my sister."],
}
const GREET := {
	"rook":"When the last train pulls out, give the room a minute. You can hear the sea breathing through the vents.",
	"paz":"Keep your knees loose. If you have to choose between hitting a bin and hitting a noodle stall, the bin’s a lot less expensive.",
	"sena":"Put your hand here on the line. Feel the little tugs? That’s the breeze bending round the east tower.",
	"array":"The three dishes are turned out to sea. A paper ray pulls at its tether above the garden.",
	"dove":"There’s a track hidden at the end of this one. My dad boiling a kettle. I’d take it over the single.",
	"otis":"The new pumps hum in B flat. Old ones were an F. Makes a difference when you spend ten hours in here.",
}
const OUT := {
	"mix":["rook","That’s the knock. And behind it … wheels on a rail. Only courier who’d bring a board down here was Paz. Try the charging rack in the Plaza."],
	"tape":["dove","There. Right after the glass breaks. Lift called from the roof. See the yellow scrap inside the logbook? Ask Sena what that’s made of."],
	"pumps":["otis","Look at that long line. Someone held the button down on the roof. Jammed it with yellow paper. Sena will know the stuff. Try Kite Pier."],
	"garden":["sena","I kept the aerial up for the ferry crews. That’s the silver rig at the edge of the garden. Give me a hand?"],
	"kite":["paz","That’s him knocking back. Listen. ‘Paz, if you’ve gone for soup, tell me it’s still hot.’ Oh, I’ve forgotten how squeaky he was."],
	"broadcast":["paz","I saw him out on the deck tonight. You could hear the whole roof tapping back at him. He was conducting with a ladle."],
	"private":["paz","He came off the ferry with a tin of soup and two spoons. We listened on my old headphones. One ear each."],
}
# Keyed by the moment the line is heard. The notebook only lists a recording
# after its visit, and draws the same transcript as the live interaction.
const TAKES := {
	"opening":["rook_intro",1,VISITS.opening[2]],
	"mix":["rook_mix",2,OUT.mix[1]],
	"courier":["paz_board",3,VISITS.courier[2]],
	"garden":["sena_string",5,VISITS.garden[2]],
	"ray":["sena_ray",5,VISITS.garden[4]],
	"kite":["paz_reply",6,OUT.kite[1]],
}


static func visit(data: Dictionary) -> String:
	return ["opening","mix","courier",data.get("route",""),"garden","kite","coda"][Story.step(data)]


static func line(id: String, history: Dictionary) -> Array:
	var words: Array = VISITS[id].duplicate()
	if id=="opening" and history.get("plaza")=="V":
		words[4] += " Funny. When Mara came over the relay I thought I’d hear it again."
	elif id=="opening" and history.get("plaza")=="$":
		words[4] += " Kept a ticket from back then. It’s gone blank."
	return words


static func greet(who: String, data: Dictionary) -> String:
	if data.get("ending","")=="broadcast":
		if who=="rook": return "Every time I pull the fader down, the room finishes the song for me."
		if who=="sena": return "Look for the pink lights on the roof. Four knocks. You can see them from the ferry."
	elif data.get("ending","")=="private":
		if who=="rook": return "See the little ray up there? Sena made it out of the sleeve we had left over."
		if who=="paz": return "It lives in the galley now. He says soup tastes better with the record on."
	return GREET.get(who,"")
