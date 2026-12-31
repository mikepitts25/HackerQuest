extends RefCounted
## Short conversations between stops. Pick a partner and ask about the
## place you're standing in. These are memories, never paid clues.
const ROOK := {
	"home":["Thin walls","I could record an album from your pillow. Fridge on the left. Trains underneath. Somebody upstairs learning the same three chords I did.",
		"Did you learn a fourth?","I bought a sampler."],
	"plaza":["Open air","When I was sixteen I lugged a speaker out here and did a whole set for one man. He had his back to me the entire time.",
		"Did he like it?","He was signing the words for three kids on the steps. Turned round at the end and asked me to do it all again."],
	"market":["Between songs","Dove buys the bits of tape nobody wants. Fifty birthday parties in a drawer. Nobody ever gets to blow out the candles.",
		"What does she do with them?","She sent me a loop of fifty people taking a breath. I play it just before the bass comes in."],
	"underpass":["The delay","Clap once under the short arch. The echo goes out to the water and comes back late. Drives drummers crazy.",
		"How late?","Late enough for me to have tried it twice before I got an answer. Now we’ve got a rhythm section."],
	"corp_row":["Night shift","See that one office with the pink light? They’ve got a home-made disco ball in the copier room. I played their end-of-year party.",
		"Good crowd?","The cleaners tipped me. The board of directors asked for a receipt."],
	"darknet":["Table nine","This is where I heard my first track on someone else’s headphones. Leaned in way too close to be sure.",
		"Did they recognise you?","No. They offered me the other ear."],
	"drowned_quarter":["Room tone","There’s an old recording of this pier before the water came up. I keep it on my desk for when I can’t sleep.",
		"What’s on it?","Someone’s enormous dog, refusing at considerable length to get on a boat."],
	"low_tide":["House lights","I always leave a little light over the left speaker. My sister’s deaf on one side. That’s her spot. She can feel the whole room from there.",
		"What if somebody takes it?","She asks them to dance."],
	"kite_pier":["Requests","I can see the whole queue from up here. They send requests up on the backs of receipts. Last night I got one that just said PLEASE.",
		"What did you play?","I called my sister. She came down and took over. I think it was her handwriting."],
	"corp_datacenter":["On the one","All those fans run a hair apart. If you hold still you can feel a slow beat building up behind your teeth.",
		"Can we use it?","Already on the first track. Half speed. Sounds like a ship going by."],
}
const PAZ := {
	"home":["No shoes","You have a real front door. Last place I rented had a curtain and a little light that went red when somebody was changing.",
		"Did the light work?","Oh yeah. It was the only thing on the whole floor that did."],
	"plaza":["Road test","When Teo was little he used to sit on the back of my board and make engine noises. Loud enough to get us a ticket.",
		"For speeding?","For disturbing the peace. We were parked."],
	"market":["Double fare","Once I got paid to deliver a love letter across this aisle. Three metres. Then I got paid to bring the answer back.",
		"How long did that go on?","Six months. At the wedding I walked between them with the rings."],
	"underpass":["High water","I used to take this tunnel with my eyes shut. Count the bumps. Lean on nine. Duck on twelve.",
		"Used to?","They fixed number eight. I bought a better helmet."],
	"corp_row":["No lift","My record is sixty flights with a cake. In the box, on the board, icing still perfect. Nobody home.",
		"Please tell me you ate it.","Window crew came by on their platform. Turns out a credit card cuts pretty good slices."],
	"darknet":["The regular","I used to bring a hot dinner to a kid here every Tuesday. Same table. Same soup. One night there was a tie on the back of his chair.",
		"Job interview?","First shift. He made me a coffee. Drew a tiny board in the foam."],
	"drowned_quarter":["Galley rules","Teo keeps the small spoons under lock and key. Says one goes missing every time I come aboard.",
		"Does it?","You need one?"],
	"low_tide":["Scuffed up","Those black marks under the arch are mine. Rook gave me the keys before the first show. I had a whole floor to myself for an hour.",
		"How did it feel?","Like getting away with something. Can we go again?"],
	"kite_pier":["The long way","There he is. White hat, back of the ferry. If I go the long way home, I can keep him in sight till the bend.",
		"Does he know?","He switched shifts so he could be out on deck when I finish."],
	"corp_datacenter":["Special care","Brought a box of live crickets here once. All the way from the Market, in a shoebox with tiny holes.",
		"Crickets?","For a lizard. One got away. Now the night guard swears one of the cabinets is haunted."],
}
const SENA := {
	"home":["Offcuts","Save the silver paper from those batteries. Rub it flat with the back of your nail and you’ve got scales for a fish.",
		"How many do we need?","For a sardine? A dozen. For the one I have in mind, keep buying batteries."],
	"plaza":["Crosswind","When the trains came through here you could hold a kite steady without taking a single step. I’d stand here on my lunch break.",
		"How long was lunch?","Two trains. Three if someone held the doors."],
	"market":["On balance","The woman who sells fruit saves me the thin wood from the crates. Smells of oranges for weeks after you cut it.",
		"What do you give her?","The first good kite of the season. She hangs it up to scare off the birds. The birds hang on to it."],
	"underpass":["Wind map","Paz showed me a trick with a piece of thread. Tie it to your wrist. If the wind changes, you feel it before you see it.",
		"Did you show her anything?","A knot you can undo with your teeth. Handy when you’ve got both hands full of somebody else’s lunch."],
	"corp_row":["Up close","There’s a garden on the forty-third floor. You can’t see it from the pavement but it’s full of white roses.",
		"Been up there?","Once. To apologise for a very large paper squid."],
	"darknet":["Paper boats","The sugar comes in lovely stiff paper here. Fold along the seam, turn the corners in, and there you are.",
		"That’ll float?","Until the tea gets cold. Long enough to reach the other side of the cup."],
	"drowned_quarter":["A handrail","For a year after the flood there was a string tied from here to the steps. You held it to find your way in the dark.",
		"One of yours?","The first ten metres. People kept adding to it. When we took it down, the far end was in somebody’s kitchen."],
	"low_tide":["The bell","My father reckoned you could get almost anything airborne with the right tail. I think he’d have had a fair go at that jellyfish.",
		"How much string?","All of it."],
	"kite_pier":["Ground crew","There’s an empty spool in the garden for anyone who wants to help. Most people ask to hold it for a minute.",
		"And then?","Then I go home and make tea and come back and they’re still there. Here. Your turn."],
	"corp_datacenter":["A long walk","That cabinet is breathing out warm air at just the right speed. We could dry a whole sail here by morning.",
		"You brought a sail?","Folded up in my pocket. Would you mind taking the other end?"],
}
const LOCAL := {"rook":ROOK,"paz":PAZ,"sena":SENA}

# In person at the three stages of Second Helpings.
const REPLIES := {
	"teo":{
		"paz":"He’d tap the lid three times when it was cool enough. I always opened it on two.",
		"rook":"Give it a tap. Hear that little ring? I’ve spent a fortune on bells that don’t sound half as good.",
		"sena":"That dent in the lid is just the size of a thumb. Someone held on tight for a long time.",
	},
	"kettle":{
		"paz":"I love sweetcorn. He still thinks I was doing him a favour.",
		"rook":"That whistle! I’ve got a box of old station sounds. I owe you twelve years of royalties.",
		"sena":"Look at the handle. Someone’s spliced it back on with kite string. Lovely work.",
	},
	"aya":{
		"paz":"I used to leave a little drawing in the tin. You kept them? All of them?",
		"rook":"Four people on a window lift, sharing lunch. I’d like to put a song on for you lot. Any requests?",
		"sena":"I’ve seen that lift from my roof. Next time you see a yellow kite dip twice, that’s me saying thanks.",
	},
}
