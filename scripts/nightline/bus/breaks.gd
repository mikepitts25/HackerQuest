extends RefCounted
## A short visit on the shop floor. The job, the remark and the friend
## change on every run. Order is friend, working rider, friend’s reply.
const LINES := {
	"oona":[
		["vera","Does this blue say ‘clinic’?","It’s the blue in birth records."],
		["bea","Door keeps moving as I paint.","I’ll take the spring out."],
		["moss","Can a garden read a sign?","Turn it round for the roots."],
		["alma","How do you draw a cheap pear?","A good pear with a bruise."]],
	"kit":[
		["bea","Two clicks before I come in?","Use my watch. It swings."],
		["rook","A gull just took the high part.","Sign her before the ferry does."],
		["paz","Hat’s heavier than the horn.","I’ll run it to the bank."],
		["alma","How loud do welders like it?","Over the sound of the torches."]],
	"basil":[
		["alma","First boat’s a little late.","I lent them a different sail."],
		["moss","Taste that. What am I missing?","Thyme. There’s some in my bag."],
		["paz","Six pies, two laps to deliver.","Cut me a slice on the turn."],
		["kiko","They ordered a pie for evidence.","Get a picture before they eat."]],
	"del":[
		["sena","This lift could use a tailwind.","Hold it. There’s a gust coming."],
		["min","The button’s gone down the slot.","I can fish it out with a string."],
		["bea","Feel that pause at the top?","Half a tick. I’d leave it in."],
		["rook","Last round on the house.","Only if I get the red stick."]],
	"yuzu":[
		["vera","Which side do you keep pens on?","Both. They travel."],
		["paz","How far back do your elbows go?","Depends who’s chasing me."],
		["min","The costumes look a bit flat.","Perfect. It’s a shadow play."],
		["kiko","Will this show up on camera?","It lights up the whole screen."]],
	"nils":[
		["rook","This tablecloth smells of smoke.","We had a very good night."],
		["sena","Button rolled under the counter.","I’ll blow it out with my kite."],
		["rafi","These flags are full of sand.","I found them under a boat."],
		["moss","Dryers are warm. Any takers?","I’ve got wet seed packets."]],
	"saff":[
		["moss","Does your garden count the rain?","Every leaf’s a little gauge."],
		["rafi","How high did the water get?","See that fish in the clock?"],
		["vera","Found one dry step in the Plaza.","Room for a box of books?"],
		["kiko","Heavy fog inside the club.","That’ll be the projector."]],
	"remy":[
		["paz","Three empty berths tonight.","Four. I just carried out a bag."],
		["kiko","Evening paper! Last copy!","I want the listings page."],
		["min","Anyone seen the drummer?","Follow the shadows on the wall."],
		["vera","Mate in three. Is that news?","With this judge? Front page."]],
	"luz":[
		["rafi","I can’t see the clinic from here.","I know my way from the tunnel."],
		["alma","Twelve suppers and two straws.","I’ve stitched you a carry bag."],
		["vera","I keep catching on that pocket.","Let me bind the edge."],
		["bea","Shift’s over in twenty minutes.","I know a clock that runs fast."]],
	"han":[
		["min","Do you swear to tell the truth?","On a dance floor? Never."],
		["bea","Can somebody stop this clock?","The other player, usually."],
		["sena","My line’s gone due west.","Try asking the wind nicely."],
		["vera","Shall we play for the last word?","I brought a whole book."]],
	"zia":[
		["rook","I can beat that kite downhill.","Ready when the bass drops."],
		["alma","Feel that seam in the bend?","I’ve got a softer thread."],
		["rafi","How long was I underwater?","Four seconds. That was a puddle."],
		["sena","Bet I can beat the last shutter.","I’ll give you a push."]],
	"walt":[
		["kiko","How bright do you need it?","Bright enough to fake dawn."],
		["bea","Ball keeps sticking on nine.","That’s my favourite number."],
		["sena","Think they can hear my hammer?","The whole pier’s keeping time."],
		["rook","Last seam. Hold your breath.","I can hold a note. Will that do?"]],
	"fern":[
		["min","Can you use these blue scraps?","They’ll make a fine ocean."],
		["moss","Look. A flower that drinks brine.","We’ll put her in the archive."],
		["paz","Twenty pots. One watering can.","Want to borrow my wheels?"],
		["alma","Buttonholes ready for the court.","I’ll pin them on the witnesses."]],
	"dot":[
		["rafi","Six damp socks, all the same foot.","I know a diver with six boots."],
		["min","Can you draw a cable stitch?","I can make it cast a shadow."],
		["rook","Can you hear this pattern?","Two plain, one bass drum."],
		["moss","My students need a quiet corner.","I’ve got a room under the vines."]],
	"dex":[
		["vera","There’s a book in this cabinet.","I’m here to mend its spine."],
		["sena","How’s my new helmet look?","Like a very fast sunset."],
		["kiko","I’ve only got one lap of film.","Run it backwards on the turn."],
		["paz","Can you see me from the water?","I can see you from the moon."]],
	"punch":[
		["moss","THESE TICKETS HAVE ROOTS.","Don’t pull. Give them a week."],
		["paz","ONE KITE. HOW MANY PASSENGERS?","It’s carrying my lunch."],
		["rafi","DO YOU PAY TO GO UNDERGROUND?","I usually get paid."],
		["kiko","I HAVE NEVER SEEN MY OWN BACK.","Stand still. I’ll get the camera."]],
}
