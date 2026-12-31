extends RefCounted
## Everything spoken ashore comes from people and objects that survived.
## No one can buy back a voice or undo a ticket by finishing a letter.
const Mail := preload("res://scripts/nightline/shore/mail.gd")
const Book := Mail.Book

# An opening for each fate, a question, two pieces of testimony, a discovery
# and two lasting uses for the repaired landmark. Each envelope has a short
# line small enough to read alongside the original passenger's last words.
const CASES := {
	"plaza":{
		"before":"Mind the little train. It flies off on the bend whenever the big hand hits nine. That warm ticket at the jellyfish might tell me why.",
		"open":[
			"I heard Mara counting on your radio. Ten people. The roll in this clock says nine. The city owes someone a ride.",
			"You got paid for nine tickets. I know because my clock prints the receipts. How come there are ten wet coats in the luggage room?"],
		"ask":"Why does a clock sell tickets?",
		"answer":"Mara made it out of an old turnstile. I was eight. When I stood on a box to wind it, I could see clear across the bay.",
		"job":"Help me put the last ten riders back on the little trams. Gus kept their luggage tags.",
		"witness":"She sent two little trams uphill before Nine pulled out. Ten people up on the ridge, all safe. Four groups. Nobody let go of anybody.",
		"leads":[
			["Read the luggage tags","Five blue tags, five red. See the tiny holes? She used her earring when the punch jammed. Load five up top."],
			["Check the tram weights","Four up top, six below on the return trip. See that dip in the pen line? Somebody moved down to be with her little girl."]],
		"find":"There. A tiny brass seat folds out of the wall. It takes the weight of a child without tripping the gate. That extra coat? Mine.",
		"decision":"The foldaway still works. Enough power to do one thing every night. Where do you want it?",
		"endings":[
			["Leave a free seat","A yellow car circles the clock with its door open.","Mara, I can reach the handle now. I’ve left the little seat down for the next kid. Love, Bea.","The seat’s still down. Sometimes there’s a schoolbag on it all the way up the hill.","Bea left a seat for the next kid."],
			["Run a late tram","The night crew gets a blue tram after the shutters close.","Mara, the cleaners used to walk uphill after their shift. I took them home tonight. You’d have liked the singing. Bea.","They’ve asked me to slow it down a bit on the way home. Nobody’s finished the last verse yet.","The night shift rides home singing."]],
	},
	"market":{
		"before":"Hare’s lost the last page of his play. Dad used to tell me how it ended, back when he worked the noodle counter. Try the lantern relay.",
		"open":[
			"My dad mentioned a sun on the glass. For twelve years I’ve been drawing it over the stage. Tonight somebody in the audience said I’d got it upside down.",
			"The burner at Dad’s old stall went cold when the till paid you. A little sun came up in the grease. Someone in the front row started crying."],
		"ask":"Do you still set out his bowl?",
		"answer":"Every night. A cat gets there first. Sometimes I catch myself thinking, at least somebody likes my cooking.",
		"job":"The woman was Asha. Find out what she saw through that window and help me finish Dad’s little play.",
		"witness":"I drew that sun. I was seven, outside on the platform. Jun held the tin up to the window so I could draw in the steam. We did a whole play like that.",
		"leads":[
			["Ask about the tin","He sent his supper up to the sky. A rabbit jumped over it. I made the cat bow with two fingers and he clapped with his elbows."],
			["Ask about the cat","She woke Hare by sitting on him. They shared a bowl and watched the sun come up under the water. Hands full, Jun clapped with his elbows."]],
		"find":"That’s why he kept his elbows clean. I thought it was some rule of the kitchen. Asha wants to sit in the front row for the next one.",
		"decision":"I’ve got one good sheet of rice paper. Where do we hang it?",
		"endings":[
			["Make a kitchen screen","A little amber theatre puts on supper shows for the cooks.","Dad, Asha drew a sun on the kitchen window. I’ve got broth all over my hands. I clap like you now. Min.","We do a matinee at three in the morning. That’s when the last cook gets to sit down.","Min claps with his elbows now."],
			["Project over the market","A red sun and a white hare rise above the whole street.","Dad, a hundred people did the ears tonight. Even the woman who sells knives. I saved you the good seat. Min.","The woman who sells knives lent us her scissors. Hare has whiskers now.","A hundred hands made rabbit ears."]],
	},
	"underpass":{
		"before":"Hear a dog? Put your hand on the glass. If the bark comes back through your fingers, something’s moving down there. Try the tunnel relay.",
		"open":[
			"Inez heard another train. My sister spent the whole flood in an ambulance up on the ridge. Swears she rode a train too. Help me check her story?",
			"The glass went quiet when you took the fare. Look at that little dog. He can still feel something coming up the rail."],
		"ask":"Is this safe?",
		"answer":"You get the dry side of the window. I get a warm suit, my own air and the privilege of finding out which end of a crab is the front.",
		"job":"Tilda’s dog found a second rail. Get a reading from her, then take the listening probe for a swim.",
		"witness":"Biscuit likes to put his nose to the glass. The other day he came back with an ambulance tag in his teeth. It says INEZ on the back.",
		"leads":[
			["Follow Biscuit’s bark","He barks twice when the sound comes from a wheel. I marked the last pair on both gauges. Follow them to the axle."],
			["Follow the tag’s bell","I threaded that tag on a little bell. Here’s its echo at the two receivers. Take the probe to where the ranges agree."]],
		"question":"A red stretcher trolley comes into view. Where did the ambulance run?",
		"find":"On the old cable track, right behind the glass. My sister was waving at Inez the whole way up.",
		"decision":"I can get that trolley running tonight. Where do we stop it?",
		"endings":[
			["Stop at the clinic","A red carriage runs between the clinic and the waterline.","Inez, she remembers your hand on the glass. She was waving back. She works at the clinic now. Rafi.","First trip to the clinic was a man with a crab on his thumb. We have agreed to forget his name.","The clinic has a red trolley."],
			["Stop at the kennels","A gold rescue car carries stray animals up the cable.","Inez, Biscuit rode up front today. There were eleven of them in the back. One very indignant heron. Rafi.","Biscuit has decided every trip needs an inspector. He’s asleep on the ticket punch.","Biscuit rides up front."]],
	},
	"corp_row":{
		"before":"I used to bind the big books at Axiom. Now they have two books for every person. The relay here will give you an idea why.",
		"open":[
			"Sol’s dad came in to buy a paper once. Had to take his glasses off to count the change. Now Axiom’s charging him for the privilege of remembering how.",
			"Sol’s account closed the minute you sold that ticket. His father’s is still running. In fact they’ve raised the price."],
		"ask":"Why fold the bills into birds?",
		"answer":"It started as a way to get a document out of a window. Pip catches them in her umbrella. Her record’s thirty-one.",
		"job":"Two people in the book are still paying after their passes expired. Pip has the last clean copy.",
		"witness":"I got chewed out for printing the first list. Twice. Once by Axiom, once by a widow who found out how her husband died over breakfast.",
		"leads":[
			["Ask for the pass book","I kept the dates and gave everybody bird names. Even me. Find the charges that come after the last day of a pass."],
			["Ask for the appeals","These four let me read their appeals in court. Use the dates on the blue slips. Two bills fall outside the service period."]],
		"find":"Two fees charged to the same pair of spectacles. One for reading. One for remembering what he read. Sol was appealing both when the train went down.",
		"decision":"We can get these records off my press before the next collection. Who sees them first?",
		"endings":[
			["File sealed appeals","Violet cranes carry individual claims to the families.","Sol, I put each bill in its own envelope. Your dad wrote back on his. In very large letters. Vera.","People keep bringing me envelopes. Some of them have pressed flowers inside.","Vera sealed the families’ claims."],
			["Print the fee schedule","White cranes scatter copies of the prices with all names removed.","Sol, they had to explain the price of a thought in open court. Nobody in the gallery breathed. Vera.","Pip’s paper sold out before midnight. The evening edition fits on one wing.","The gallery heard the prices."]],
	},
	"darknet":{
		"before":"All these screens and I can’t get past four seconds. The café relay’s got the other camera. Wake it up for me?",
		"open":[
			"Ren saw R10T wave him through after the implant came out. Watch the reflection in the gate. There’s somebody else under his arm.",
			"Your money came from R10T. Ren’s chair went empty. Now watch the little shadow under the gate. It keeps coming back."],
		"ask":"You run the pictures here?",
		"answer":"I used to show monster films at midnight. People would buy a second coffee so they could stay until it was light enough to walk home.",
		"job":"Leon worked the door with Ren. Ask him what went through. I need to know which frame to hold.",
		"witness":"I was outside, he was inside. His card got us both through. Then he went back and held it against the reader for something a foot off the ground.",
		"leads":[
			["Watch the floor camera","Two ears under his hand. The film’s slipped sideways in the projector. Slide all three strips back to see who he let in."],
			["Check the time clock","Last entry in his hand was 02:13. After that, tiny ink stamps. Try the film from the clock. It looks like a jigsaw."]],
		"find":"Null. R10T was waving on the screen. Ren was down on his knees, propping the gate open for a cat. Look at her little staff badge.",
		"decision":"The projection loop has space for one more frame. How do we end the night shift?",
		"endings":[
			["Give Null top billing","Mint cat faces light up the café’s monitors.","Ren, the relief guard got her picture on the big screen. She turned her back and washed a foot. Kiko.","Leon says we have to pay her. Do you think she’d accept a saucer of fish?","Null got top billing."],
			["Let Ren clock out","A gold open door replaces the loop on the tower.","Ren, we left the gate open. Leon came in and sat for a whole picture. He saved you the aisle seat. Kiko.","We’ve kept your four seconds. On the reel, I mean. Tonight we’re showing a monster with six elbows.","Leon saved Ren an aisle seat."]],
	},
	"drowned_quarter":{
		"before":"My girls used to sit right here and watch the launches. Pix has gone down to the last relay. She wants a minute with her sister.",
		"open":[
			"Pix came running over. She couldn’t get the words out, so she played me Lio’s message. Then we both sat down. A window seat. Of course.",
			"Pix sat here for an hour with her headphones in her lap. She told me about the fare. I’m going to need a minute. You can stay."],
		"ask":"Did they always fight over the window?",
		"answer":"Lio used to let Pix think she’d won. On the way home she’d sit on the other side. The view switches when the train turns at the bay.",
		"job":"I made them a sail out of their old curtains. Nell knows the course they used to race. Will you take it out?",
		"witness":"I taught the girls to sail. First rule was both lights have to come on before you head for the flag. Second was no pulling hair.",
		"leads":[
			["Sail Lio’s channel","She’d go round by the rocks. Long way, but she could see the trains from there. I marked both buoys on your chart."],
			["Sail Pix’s channel","Straight out through the shallows. She’d get there early and pretend she’d been waiting hours. Here’s the narrow course."]],
		"find":"See those pinholes? When they were little they poked out the shape of the sun so they could have a sunrise in their room. I told them I was furious.",
		"decision":"Pix wants to keep the light on for a while. Where should we put the sail?",
		"endings":[
			["Send out the lights","The gold fleet crosses the window under a moving sun.","Lio, I put the curtains up on the boats. Every window along the water caught a bit of morning. Mum.","The neighbours waved their sheets at us. For a minute the whole bay was under sail.","Mum sent the lights across the bay."],
			["Hang it at the pier","Twin boats shelter under a fixed light like a bedroom window.","Lio, we’re sitting under your sun. Your sister’s got her feet on my lap. I can’t feel my legs. Mum.","Pix brought two cushions and a terrible book. She’s reading all the voices out loud to me.","Mum kept the window lit."]],
	},
	"home":{
		"before":"Stamp taps the glass of a little letterbox. The bird has room under its wings for a reply from each of the six stations.",
		"open":[
			"Six letters for the people on Nine. There’s a seventh in the bag. No stamp, no address. Someone’s written “To whoever picked up.”",
			"Six letters for six empty seats. One more at the bottom of the bag. I’d nearly given up finding someone willing to read it."],
		"ask":"Who’s on the other end?",
		"answer":"Ida, night post. I’m talking through a very impatient pigeon. He won’t let me open the last envelope until we clear his round.",
		"job":"Call me through the box. We’ll sort them together. I know every hand on these letters.",
		"witness":"I used to take the bag off Nine. That night someone threw it up to me. I held on so hard the strap left a mark. You can still see it.",
		"leads":[
			["Sort by postmark","Some of these were stamped after midnight. Let’s start with the window seat. Pick the boat for Lio."],
			["Sort by the handwriting","Start with Jun. I’d know his little rabbit anywhere. He used to draw one next to the daily special."]],
		"find":"It’s a postcard in Pix’s handwriting. “You stayed on the line. I know what it cost. Come up when you can. I’ve made too much tea.”",
		"decision":"We keep copies of the letters here. Where do I take the originals?",
		"endings":[
			["Carry them on the ferry","An amber train circles Stamp’s postbox on every run.","Pix, leave the kettle on. I’ve got a very talkative bird here who wants to know if there’ll be biscuits.","The ferry captain won’t sail without the bag. Stamp’s developed quite a swagger.","The ferry carries the letters."],
			["Return them by hand","A little red flag stays up for visitors to Platform 4B.","Pix, tell everyone I’m bringing the letters round. If you hold the door I can manage the stairs.","It’s nice to get the walk. I count the windows each time. There’s always another light.","Ida takes the stairs again."]],
	},
	"corp_datacenter":{
		"before":"Quiet in here, isn’t it? Every time the fan stops I can hear a page turn. The passenger ledger at the Corp Row relay might tell us who’s reading.",
		"open":[
			"Sol heard his dad ask for his glasses. These flowers record the last place someone stopped reading. His opened this morning.",
			"Sol’s address went dark. The lending desk is still here. Someone with the same surname has renewed a book every month for twelve years."],
		"ask":"Why keep a garden in here?",
		"answer":"Nothing grows in this light. I made the lilies out of old reader lamps. You’d be surprised what people save their place in.",
		"job":"Hex keeps the catalogue. Ask the little green box to lend you a card. Then we’ll see what the man was reading.",
		"witness":"Welcome, borrower. Current fine, zero. Reason, I forgave it. Please don’t report me.",
		"leads":[
			["Borrow his library card","He put a pressed flower between the last two pages. It stained three others. Try the switches in the lamp bed."],
			["Borrow his reading lamp","The bulb has been warm for twelve years. I am very good at my job. Turn on the other lamps and see."]],
		"find":"A beginner’s guide to fixing glasses. There’s a note pencilled next to the diagram. “Sol, if the screw goes again, there’s a spare in the sugar.”",
		"decision":"We could make a little reading room here. What should we put on the shelf first?",
		"endings":[
			["Lend out the lamps","Emerald flowers open for readers throughout the archive.","Sol, I checked. The screw is still there. I’ve put the lamp by the window for anyone who needs the light. Moss.","Hex has gone into lending. I caught him renewing the same book for a moth.","A lamp waits in the window."],
			["Open a repair bench","A copper flower holds a new pair of wire frames.","Sol, we fixed the hinge. Two more pairs came in before lunch. One of them on a piece of string. Moss.","There’s a queue for the workbench. I’ve put the sugar somewhere safe.","The hinge is fixed."]],
	},
}


static func introduction(state: Node, zone: String) -> String:
	if not Mail.open_case(state,zone): return CASES[zone].before
	return CASES[zone].open[0 if Mail.kept(state,zone) else 1]


static func result(record: Dictionary, zone: String) -> Array:
	var index := Mail.ending(record,zone)
	return CASES[zone].endings[index] if index>=0 else []


static func follow_up(state: Node, zone: String) -> String:
	var data: Dictionary = state.shore
	match zone:
		"plaza":
			if state.night_bells.has("plaza"): return "I heard you found the little brass bell. I still owe that cat a window."
		"market":
			if Mail.ending(data,"darknet")==0: return "Kiko sent over a picture of her new star. Null’s going in the next show."
		"underpass":
			if state.tide.get("route","")=="pumps": return "Otis says you got his pump running again. I can see the track from here now."
		"corp_row":
			if Mail.ending(data,"corp_datacenter")>=0: return "Moss sent a jar of sugar over. There’s a screwdriver tied to it."
		"darknet":
			if state.night_bells.has("darknet"): return "We found an ink pad in the lost property. There’s a cat hair in it."
		"drowned_quarter":
			if state.daybreak: return "The light came through the window for real this morning. Pix wouldn’t let me close the curtains."
		"corp_datacenter":
			if Mail.ending(data,"corp_row")>=0: return "A paper bird got in through the air vent. I’ve put it in the poetry section."
		"home":
			if Mail.ending(data,"corp_datacenter")>=0: return "A letter from a machine! Hex has applied for a pen pal. Stamp’s already replied."
	return ""
