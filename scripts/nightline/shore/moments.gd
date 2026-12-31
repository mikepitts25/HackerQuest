extends RefCounted
## Each print is a snapshot of the meeting. The two options decide what
## gets written on the back. The visitor arrives with the player and
## speaks first. The local answers, then writes the note with the visitor.
const PICTURES := {
	"plaza":{
		"title":"Hand luggage",
		"hint":"Gus found a red case on the last train. He says it purrs in B flat.",
		"first":"I know that case. Ren used to carry the spare reels in it. Why’s there a sausage through the handle?",
		"second":"That’s how you get it open. Morning, officer. Your relief’s here.",
		"answers":[
			["Salute the guard","She opened one eye. That’s as close to a salute as you’ll get.","Gus kept the case. Null kept the keys."],
			["Show her Ren’s photo","Look, love. See that scratch on his collar? That’s your work.","I wish film could hold a purr. I’d have run this one all night."]],
	},
	"market":{
		"title":"Good visibility",
		"hint":"I promised Teo he’d be able to pick me out from the ferry. Asha paints glass, doesn’t she?",
		"first":"He counts orange jackets until one of us waves. Yesterday he waved at a traffic cone.",
		"second":"Hold your helmet still. Jun used to draw a circle round my sun with his thumb. Like this. What colour can he see from the water?",
		"answers":[
			["Gold, like the ferry lamps","Then we’ll put a little ferry lamp on your head.","Halfway across the bay Teo lifted the lid of a pot. The whole ferry flashed back."],
			["Give the sun a wink","Done. He’ll know who it is now, even when you’re facing the wrong way.","Teo winked back. I know because he called to ask if I’d seen him."]],
	},
	"underpass":{
		"title":"A light sleeper",
		"hint":"Tilda asked if I could make a night light that knows when to turn itself off.",
		"first":"This lamp closes when it stops hearing a page turn. Would breathing work?",
		"second":"Try it on Biscuit. Since the flood he leaves one eye open. He thinks he’s on watch.",
		"answers":[
			["Set it to his heartbeat","Watch the petals. He’s dreaming. Those short beats mean stairs.","At three in the morning I came back to check. The lamp was shut tight."],
			["Offer to stand guard","He’ll want to check your credentials first. Give him your hand.","One damp paw in my palm. First time I’ve ever been sworn into anything."]],
	},
	"corp_row":{
		"title":"The evening edition",
		"hint":"I need Pip’s camera. The paper’s running a piece about the bay and I’d like my daughters in it.",
		"first":"They want a picture of the flood. Not one person has asked me what the bay looks like now.",
		"second":"I get half the front page. Hold that sail up to the windows. You get to write the headline.",
		"answers":[
			["Two sisters make a sun","I’m going to set that in the biggest type we’ve got.","Pix came running over in her slippers. She wanted a copy to take to her sister."],
			["A room with a view","I can leave the names off. Anyone who’s slept under that roof will recognise it.","We hung a copy in the kitchen. Light comes through the holes in the newsprint too."]],
	},
	"darknet":{
		"title":"Double feature",
		"hint":"Leon asked for something he could show before the picture. Something that’d get people to look up.",
		"first":"One bird for each ticket stub. Point the projector at that wall and I’ll let go.",
		"second":"In twelve years on this door I never saw a full house get this quiet. What do I put on the programme?",
		"answers":[
			["The Flight of the Night Shift","The cleaners are standing up. I think they’re taking a bow.","We stayed for the second showing. Half the audience brought their own birds."],
			["Leave a blank line","I’ve got a pencil behind my ear. We’ll let the back row decide.","The winner was Two Tickets to the Ceiling. It’s still on the marquee."]],
	},
	"drowned_quarter":{
		"title":"Still afloat",
		"hint":"I keep seeing the same orange ring turn up in dive photos. I bet Nell knows where it’s come from.",
		"first":"There it goes again. A dozen knots in the line, all tied the way my sister does them.",
		"second":"She and I used to pass it between boats. Every time someone grabbed hold, we tied a knot. She left room at the end.",
		"answers":[
			["Tie one for Inez","Make it a bowline. She could do that one behind her back.","I counted thirteen knots on the way in. On the way out there were fourteen."],
			["Put the ring back to work","Ferry leaves in a minute. We’ll give it the best spot on the rail.","I didn’t take it home. I took the long way back so I could see it again."]],
	},
	"home":{
		"title":"Special delivery",
		"hint":"I’ve got a record addressed to Night Post. Can you get Ida on that little screen at home?",
		"first":"I found this under the booth. No name, just a drawing of a bird in a hat. Does that mean anything to you?",
		"second":"Oh, you found it. I used to play it to keep Stamp awake on the last round. He knows both sides.",
		"answers":[
			["Play the fast side","Mind the wings. He thinks there’s a drum solo coming up.","We had to put the cups away. He did the solo on the saucers."],
			["Try the slow one","See how he tucks his beak in? He used to do that on my shoulder.","I played it twice. Second time round I could hear Ida humming through the box."]],
	},
	"corp_datacenter":{
		"title":"How to fly",
		"hint":"I’ve been getting requests for a kite that’ll fly indoors. They’re all signed Hex.",
		"first":"Twelve floors down. One little vent. Help me out here, Hex. What’s the kite for?",
		"second":"I am looking up the word ‘soar’. I have the definition and very little idea what it means.",
		"answers":[
			["Let Hex hold the line","I can feel the ceiling pulling. Please don’t turn the fan off.","Hex has added a footnote. Soar is a thing you can do with both feet on the floor."],
			["Bookmark the page with a wing","I have felt the page turn itself. Is it always like this up there?","Tomorrow I’m bringing a longer string. We’re aiming for the stairs."]],
	},
	"kite_pier":{
		"title":"A seat on the moon",
		"hint":"Noor says my rabbit’s been getting out at night. Can we take the lift up to her telescope?",
		"first":"It’s only paper and a pair of sticks. And it’s been in my pocket all the way up here.",
		"second":"Have a look at the dark patch. Two ears, one foot. Your father used to come up after work to see him.",
		"answers":[
			["Look through the glass","Move a little to the left. There. See where he’s put the bowl?","Dad drew that rabbit a hundred times. I always thought he made up the missing foot."],
			["Hold up the mask","Oh, look at that. Exactly the right size for him.","We waited until the moon had gone round the corner. Neither of us wanted to leave first."]],
	},
	"low_tide":{
		"title":"Last orders",
		"hint":"Clove promised me ten seconds at the mic. I’ve brought the smallest bell in the station.",
		"first":"It’s the bell off Mara’s punch. I’ve never heard it without a train going by.",
		"second":"Everybody down front, give me ten seconds. Just ten. You tell me when.",
		"answers":[
			["Ring it in the quiet","Oh. I know that sound. That used to mean our mum was home.","For ten seconds there wasn’t a foot on the floor. Then the whole room came running."],
			["Count in the dancers","One, two, three, four. You’ve given us a new downbeat, Bea.","I went up to wind the clock and the floor was still moving under my shoes."]],
	},
}
