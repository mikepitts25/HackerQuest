extends RefCounted
## Each local hand has one friend who knows a third way through it.
## Never advance the fight RNG or deal again when the operator calls in.
## Who, proposal, friend's line, neighbour's answer and one shared reward.
const Scenes := preload("res://scripts/nightline/shore/incidents.gd").SCENES
const CALLS := {
	"plaza":[
		["rafi","Cast a rescue loop","A running suitcase is just a seal with corners. Make the loop twice as wide as you think.","Caught it! It’s dragging us towards a man in a red coat. Oh, that’s his lead.",{"xp":5,"cash":3}],
		["alma","Turn the canopy inside out","I used to sew little notes under the ribs of the girls’ umbrellas. Best place for a secret.","‘Same table, same time.’ Well. I still own that tie. Will you watch the cart?",{"cash":9}],
		["moss","Give the gloves a garden","Put a little soil in each fingertip. Cut a hole in the thumb. You’ve got a very sociable planter.","Every hand on my windowsill is waving at the trains. Even the one with the rude finger.",{"xp":6}],
		["kiko","Run the old station reel","Look behind the dancing policeman. That couple on the bench have a very familiar hat.","They’ve asked me to turn the projector round. They’d like to see it up on the ceiling, lying down.",{"xp":4,"cash":4}]],
	"market":[
		["vera","Print a health notice","We’ll give the prawn a little pair of spectacles and put the surgery hours under his claws.","He’s made it his official seal. He stamps it on your hand if you get through a visit without biting.",{"mastery":1,"cash":4}],
		["sena","Send up colour swatches","Tie the samples to my kite tail. When one disappears against the sky, give a shout.","Third from the end! How much for the string? I’d like to keep the whole afternoon.",{"xp":7}],
		["moss","Dust the bite with pollen","A moth leaves scales. A snail leaves a trail. A small child usually leaves the rest of the pear.","Tiny little tooth marks. And a first tooth! I owe somebody a coin.",{"cash":8}],
		["rook","Give each ear a sound check","I’ll play a click in one side at a time. Ask him to raise a finger when he hears it.","He raised the left one both times. Then he raised the right and asked me to paint his good side.",{"xp":4,"cash":5}]],
	"underpass":[
		["min","Make a shadow patient","I’ll do the ears. You put a bandage on the paw that goes up on the wall.","Biscuit’s brought the whole waiting room through to see his brave friend.",{"xp":5,"cash":3}],
		["rook","Make the bat a monitor","Hang your spare earpiece next to its head. I’ll send the sound of the roof in the rain.","There are six bats on my hat now. Do you take requests?",{"cash":10}],
		["kiko","Set up an outdoor screen","Turn your monitor to the window. I’ve got a little lens that’ll put it on the wall opposite.","They’ve formed two neat rows on the wire. One row just fell off celebrating a goal.",{"xp":8}],
		["alma","Make a flag for the seal","We fly a blue flag for training runs. I can make her one with a pocket for fish.","She’s gone straight to work. Everyone with a blue ticket is getting a sardine.",{"cash":5,"xp":4}]],
	"corp_row":[
		["sena","Send a kite to his window","I’ll clip a pencil to the bridle. Have him put his answer on the tail.","It says ‘HELP’ in four-foot letters. Shortest interview of my career.",{"cash":11}],
		["paz","Check the courier boards","We all carry a spare sock over the charging plug. Stops the harbour eating the contacts.","Courier seventeen just called. Someone’s proposed to the front of her board.",{"xp":8}],
		["alma","Catch the words on cloth","Drag this sail across the puddle before the wind gets up. Lift it by the corners.","Tomorrow’s front page is hanging from the courthouse. The judges are leaning out to read it.",{"xp":5,"cash":6}],
		["bea","Check the old court clock","The judge gave us a clock when she retired. She signed the back. Hold the ladder.","Pip was right the first time! I’m getting that engraved on something.",{"mastery":1,"xp":4}]],
	"darknet":[
		["rook","Run him through the mixer","I’ve got a spare channel. If he can steam milk in four, we can put him on before me.","He does a lovely little hiss on the offbeat. Half the queue is dancing.",{"cash":12}],
		["rafi","Listen with a rescue probe","Put the flat side on the warm part. Turn the volume right down before you tell me what it is.","Seven little engines, all purring. And one big one who’s just eaten my lunch.",{"xp":9}],
		["min","Recreate the snack","My dad used to salt popcorn with dried plum skin. Give him one kernel and let him talk.","He remembered the last line before he swallowed. I know where that reel lives.",{"item":"instant_noodles"}],
		["vera","Bind it as a visitor book","Leave a blank page between each drawing. Put a pen on a bit of string by the door.","First entry says ‘Best ears in town.’ I recognise the writing. My wife comes in on Thursdays.",{"xp":4,"cash":7}]],
	"drowned_quarter":[
		["rook","Mix the gulls out","Tap each buoy with your oar in turn. I want to hear what they sound like under water.","Third from the left has an audience of crabs. They’re sitting on the strings.",{"cash":10,"xp":3}],
		["moss","Ask after the seedlings","Signal the shed with your mirror. Two flashes for shade, one for sun. A gardener will know.","He says the tomatoes need full sun. The tug’s changing course.",{"xp":9}],
		["paz","Put it on the delivery loop","There’s a number moulded into the handle. I’ve got a copy of every order that came through it.","A parade of couriers with insulated bags just came over the hill. They want to know if I take ice.",{"cash":12}],
		["bea","Give the lights a rhythm","I’ll lend you my second hand. Let each boat go as the sweep points at its bow.","I’ve never seen a fleet do a Mexican wave before. My turn in seven seconds!",{"mastery":1,"xp":5}]],
	"home":[
		["min","Warm the envelope","Hold the paper over the toaster. Anyone who’s ever written an order in butter will know what to look for.","‘Two loaves, well done.’ There’s a little drawing of a bird asking for the end piece.",{"item":"instant_noodles"}],
		["kiko","Project the watermark","Light behind the envelope, wall in front. Don’t let Stamp get between the two.","It’s a giant pigeon! There’s a serial number under its wing. Stamp’s showing me his.",{"xp":7}],
		["bea","Wind up the letterbox","Thread them on this little chain and turn the handle. Leave a space wherever you want a rest.","A waltz! The whole box is taking three little steps down the passage.",{"cash":7,"xp":2}],
		["rafi","Try a sample flask","We bring things up in these all the time. This bit screws down. That bit you leave alone.","I’ve saved half a snowflake. Under the magnifier it looks like a map of the station.",{"xp":6}]],
	"corp_datacenter":[
		["paz","Follow the checkout route","Show me the last three deliveries. I’ll draw you the shortest way back on this bit of tape.","The arrow points to my own hand. I have decided to keep the tape.",{"xp":8}],
		["min","Put on a supper reading","Give each of them a fork. I’ll do the voice of the bowl.","There are now forty requests for a table by the window. I am very good at reservations.",{"cash":9,"xp":3}],
		["sena","Hang a paper lantern","I can make a new moon out of a library card. Leave a slot in the top for arrivals.","Current population on shelf six, twelve. I have opened a second moon.",{"xp":9}],
		["bea","Turn back the minute hand","That’s the watch I wound for a woman who couldn’t bear to finish her book. Try one minute earlier.","The borrower is back on the last page. She has requested that we do this again tomorrow.",{"cash":10}]],
	"low_tide":[
		["paz","Show them the courier signal","I use two fingers up for ‘meet me on the roof’. I’ll stand by the stairs so they can spot me.","Two fingers back from the balcony. Somebody’s brought flowers. I shall require a full report.",{"xp":5,"cash":3}],
		["kiko","Put his hands on the big screen","Point the little camera at the rail. I’ll put a pair of white gloves on standby.","He just took a bow with his thumb. We have a headliner.",{"xp":6}],
		["vera","Make a gold rosette","I’ve got some foil left from a very expensive book. What do you want on your new coat of arms?","A shrimp holding a microphone. Darling, you’ve captured the family perfectly.",{"cash":8}],
		["sena","Send the plane back up","Give the nose a little lift. I can get it to circle the booth if the fans stay on.","Three loops and a perfect landing in my drink. I see someone’s added limes to the list.",{"cash":4,"xp":4}]],
	"kite_pier":[
		["rafi","Flash a diving signal","Make a circle with the lamp. It means ‘Are you all right?’ See if they know it.","Five little circles. That’s the first time I’ve ever had the sky answer a question.",{"xp":7}],
		["moss","Issue a library card","He can borrow the moon for a night. Put the due date on the back of this leaf.","He’s asked to renew it until it’s full. I believe we can manage that.",{"cash":6,"xp":3}],
		["vera","Print the colour chart","I’ve got a printer’s proof in my bag. Hold it up beside the star. Now take your glasses off.","I see. Will you please put that proof somewhere my students will never find it?",{"xp":7}],
		["alma","Test it with a sail","Watch the dark patches on my cloth. One spot on each corner, then we go inside.","Four spots. One minute fifty-eight seconds. I shall be selling a very expensive machine.",{"cash":9}]],
}


static func card(zone: String, day: int, deck: int) -> int:
	if not Scenes.has(zone) or day<=0: return -1
	var cycle := floori((day-1)/4.)
	var pos := (day-1)%4
	var order := _shuffle(zone,cycle,deck)
	if pos<2 and cycle>0 and order[0]==_shuffle(zone,cycle-1,deck)[3]:
		pos = 1-pos
	return order[pos]


static func _shuffle(zone: String, cycle: int, deck: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("shore/%s/%d/%d" % [zone,cycle,deck])
	var bag := [0,1,2,3]
	var result := []
	while not bag.is_empty(): result.append(bag.pop_at(rng.randi_range(0,bag.size()-1)))
	return result
