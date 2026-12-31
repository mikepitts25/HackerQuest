extends RefCounted
## A living witness can talk about an empty seat. They can't play a sold
## recording or tell the player what the passenger would have said.
const Film := preload("res://scripts/nightline/shore/film.gd")
# Six seats in carriage order. Left is a voice. Right is a fare.
const VOICES := {
	"bea":[
		["That’s the voice that told me to duck. I was under the little seat.","I know what the paper says. There were ten of us. I was there."],
		["I used to get a tin like that for winding the kitchen clock.","I’ll take Min something warm. He shouldn’t close up alone."],
		["There are two ticks in my clock. One for each track. Now I know why.","The second hand on my watch just stopped. I’ll have a look underneath."],
		["I kept his dad’s place in the repair queue. Right up front.","The receipt’s got a time but no date. They could keep charging forever."],
		["For four seconds the clock over the café door ran backwards.","Ren fixed that clock with a spoon once. I’ll leave the time as it is."],
		["I can set the clock by that sunrise. Just this once.","Pix, I can stop every clock on the platform. Take as long as you like."]],
	"rook":[
		["Listen to the space after ‘bags’. Enough time to lift a kid.","I’ll take the noise off the line. You don’t have to fill it."],
		["I used to play the kitchen. He kept time with the ladle.","I can hear a spoon rolling round and round in the till."],
		["That low note under her voice comes back on a second rail.","I could feel the knocking through the soles of my shoes. It’s gone."],
		["He turned his mic round. He wanted somebody else to hear his dad.","I’ll keep a copy of the charge. They can explain it on air."],
		["Four seconds. That’s exactly two bars on the first deck.","I’ve turned the monitors off. You can blink now."],
		["Pix, I can put her on the big speakers. Only if you ask.","I cancelled the last set. I’ll come and sit with you."]],
	"paz":[
		["She called out every stair. My brother did that for me once.","I can still carry somebody up those steps. Who’s last?"],
		["I delivered that brand of tin. Always came back with drawings on it.","Keep the tip. I’ll make sure the cooks get home."],
		["The lower rail runs under my old route. I could show Rafi.","I’ll take the long way home. See if the dog followed us."],
		["I brought a pair of glasses up to the office. They made me sign twice.","I’ve got a satchel full of bills just like this. All the same return address."],
		["He held that door for me once. I was going too fast to say thanks.","Keep moving. I’ll watch the screen behind us."],
		["I’ll get the message to her mum. You stay with Pix.","I’m pulling over. I can make the next delivery wait."]],
	"sena":[
		["Mara used to count kites that way. One hand on each string.","There’s still a dry way up to the roof. I’ll mark it."],
		["I’ve got enough yellow paper. Let’s put her sun up over the stalls.","The light by the fish tank went out. I can hang a lantern there."],
		["You can feel a train coming if you hold the line just so. I felt two.","The wind’s changed down there. I’ll send a light through first."],
		["I know a place on the roof where his dad can read without paying.","Give me that receipt. The wind will take it right up to their windows."],
		["I’ve seen that wave on the roof screens. All of them at once.","No one’s looking up. That’s when we move."],
		["We used to have a word for that light. My mother called it apricot.","I’ll run a string from the pier to the steps. Pix can follow it home."]],
	"min":[
		["She came round with a bag of dry socks. I thought that was her job.","I can make a shadow of a train, but I can’t do the conductor’s voice."],
		["Dad. You can hear him smiling. He always did that on the punchline.","That’s my dad’s till. I know what it sounds like when it closes."],
		["We set out two suppers for the night shift. The second always came back cold.","I can smell wet dog all the way up here. Tilda will know what to do."],
		["We used to print the menu twice as big for his dad.","A bill for a memory. I’d have to put a price on every bowl."],
		["Ren let me bring a whole pot in for the night show. Front row.","Give me a minute to get the shutters down. I don’t like that reflection."],
		["Ask Mum if she wants supper on the pier. I know the window she means.","Two bowls. One spoon. I’ll leave them by the steps for Pix."]],
	"rafi":[
		["Third step. That’s where I tied off my first rescue line.","I know what a wet coat weighs. Nobody should have to climb in one."],
		["He passed tins through the ambulance window all night.","I’ll ask Tilda to check the kitchen when she does her rounds."],
		["I’ve got my sister on the other line. She’s laughing and crying.","I’m going back down there. There’s still something under that rail."],
		["I picked a lens out of the silt. I’ll ask if it was his.","I write names on my air tanks. I hate working off a number."],
		["When he lifts his arm you can see people moving behind him.","I can get in under the café. I don’t much like that door."],
		["The sun hits the wreck for a minute every morning. Right on that seat.","Pix, I can go down and bring up something of hers. You can decide later."]],
	"vera":[
		["They fined her for letting people through. I’ve still got the appeal.","Keep that ticket dry. It’s the last record we have of her shift."],
		["A child’s drawing on a tin. I wish we’d entered that into evidence.","Write down the time the burner went out. I’ll find the meter reading."],
		["There’s a second line under the binding on the old transit maps.","Inez signed the ambulance log. They’ll have a copy at the clinic."],
		["I know that voice. He used to bring me the pages they threw away.","One bill closed. His father’s is still on my desk."],
		["The signature on his pay slip changed that night. Nobody would tell me why.","I’d like to know who authorised R10T to pay for that."],
		["I’ll write that down exactly as she said it. One copy. For her mum.","I’ll take care of the forms. You take care of Pix."]],
	"kiko":[
		["There’s a shot of her holding the gate with her foot. Now it has sound.","We’ve got footage of the steps. I can put a name under her picture."],
		["I used to take my reels to Jun to get the dents out of the tins.","I’ll keep a light on at the booth. Min can come over when he closes."],
		["Run it against the window camera. Two lights cross in opposite directions.","That dog’s in the corner of the frame. I’ll follow him."],
		["He asked me to put bigger titles on the screen. Said it was for a friend.","Someone’s scratched a name off the credits. I can see the join."],
		["That’s Ren. All these years I’ve had the picture without the sound.","I’ll leave the last frame on the screen. The café can wait."],
		["Two sisters in the front row, fighting over an armrest. I remember them.","I’ve turned off the projector. Come and sit in the dark a while."]],
	"alma":[
		["I made that woman a coat with six pockets. Always full of mittens.","She brought two of my neighbours home. They still set a place for her."],
		["Jun showed the girls how to draw with a finger on a cold window.","I’ll bring Min his dad’s apron. I finished the pocket years ago."],
		["I saw the other lights from my loft. I thought it was a reflection.","I’ll send down some dry blankets. There’s a stack by the door."],
		["His dad taught me to mend a hinge. Steady hands, even in a swell.","The cloth for their curtains is paid for. I’ll take that charge off the book."],
		["I used to send Ren a flag when the girls were on their way home.","He’s still in the little photograph behind the counter."],
		["Tell her I heard. And tell Pix she gets the window on the way back.","I know. We can stay on the steps until we’re ready."]],
	"moss":[
		["She’s in the register under M for Mara. I’ll mark her page.","They left her name in pencil. I’ll go over it in ink."],
		["You can draw a sun on the glass in the garden too. Try it.","There’s a recipe in the stacks with his handwriting all down the side."],
		["I put my hand on the shelf. You could feel the wheels turn.","The glass stopped rattling. It’s so quiet I can hear the lamps."],
		["His dad’s still on the same book. I save the page for him.","I’ve left his library card in the drawer. It still works."],
		["I’m going to file that under people. Whatever the system says.","I’ll check the old catalogue. They forget to take the cards out."],
		["There’s a lamp in the garden that colour. I’d like her mum to have it.","I can leave the garden open for Pix. She won’t have to talk."]],
}


static func present(state: Node) -> String:
	var id := Film.active(state)
	if id=="": id = state.tide.get("partner","")
	return id if id in VOICES and Film.can_join(state,id) else ""


static func words(who: String, seat: int, kept: bool) -> String:
	if who not in VOICES or seat<0 or seat>=6: return ""
	return VOICES[who][seat][0 if kept else 1]
