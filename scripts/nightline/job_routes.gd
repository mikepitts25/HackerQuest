extends RefCounted
## Each ticket has an explicit, stable ID. A saved job owns its script and
## cargo, so future edits to the board never renegotiate a job in progress.
const Contacts := preload("res://scripts/nightline/job_contacts.gd")
const EASY := "Easy"
const MEDIUM := "Medium"
const HARD := "Hard"


static func _ticket(title: String, kind: String, grade: String, request: String, reply: String, cargo: String, stages: Array) -> Dictionary:
	return {"name":title,"kind":kind,"difficulty":grade,"request":request,"reply":reply,"cargo":cargo,"stages":stages}


static func _step(who: String, kind: String, objective: String, line: String, action: String, output := "") -> Dictionary:
	return {"target":who,"district":Contacts.zone(who),"kind":kind,"objective":objective,
		"line":line,"action":action,"output":output,"energy":1,"cpu":0}


static func _meet(who: String, objective: String, line: String, action: String, output: String) -> Dictionary:
	return _step(who,"talk",objective,line,action,output)


static func _give(who: String, item: String, line: String, reply := "") -> Dictionary:
	var step := _step(who,"handoff","Bring the %s to %s" % [item,Contacts.title(who)],line,"Give "+item)
	# Don't strand the player with a finished order and no energy to give it.
	step.energy = 0
	if reply: step.reply = reply
	return step


# A dispatch note and a resident's own words identify the correct action.
# Rejections are free and explain what doesn't fit. Reorder the choices on
# the actual shift, then save them with the agreed terms.
static func _check(who: String, goal: String, line: String, right: String, other: String, last: String, clue: String, output := "") -> Dictionary:
	var stage := _step(who,"check",goal,line,right,output)
	stage.options = [right,other,last]
	stage.correction = clue
	return stage


# Both options are valid. They change the recipient, their response and the
# extra reward at handoff. The fee on the ticket is guaranteed on either path.
static func _fork(who: String, goal: String, line: String, output: String, private_copy: String, public_copy: String, alternate: Dictionary) -> Dictionary:
	var stage := _step(who,"choice",goal,line,private_copy,output)
	stage.options = [private_copy,public_copy]
	stage.alternate = alternate
	return stage


static func _bench(who: String, kind: String, goal: String, line: String, action: String, output := "") -> Dictionary:
	var stage := _step(who,kind,goal,line,action,output)
	stage.energy = 2
	return stage


static func _pack(who: String, goal: String, line: String, spec: Array, output := "") -> Dictionary:
	var stage := _step(who,"pack",goal,line,"Sort order",output)
	if output: stage.energy = 2
	stage.spec = spec
	return stage


# The caption on each cut follows the clip. Stray phrases belong to the
# other channel. A finished recording travels with the player to the client.
static func _splice(goal: String, line: String, sounds: Array, output: String, script_lines: Array, noise: Array) -> Dictionary:
	var stage := _bench("desk","splice",goal,line,"Edit clips",output)
	stage.spec = sounds
	stage.captions = script_lines+noise
	stage.result = "“"+" ".join(script_lines)+"”"
	return stage


static func _fight(guard: String, goal: String, line: String, output: String) -> Dictionary:
	var stage := _step(guard,"combat",goal,line,"Challenge",output)
	stage.energy = 2
	return stage


# Draft only this shift's script. New evidence is attached to the person
# who knows it. Save the finished dialogue with the job, including replies
# the player has already obtained, even if they sleep between interviews.
static func for_shift(id: String, template: Dictionary, day: int) -> Dictionary:
	var ticket := template.duplicate(true)
	var stages: Array = ticket.stages
	var first: Dictionary = stages[0]
	var pick := (day-1)%3
	match id:
		"plaza_board_0":
			first.line = [
				first.line,
				"The socket’s a narrow slot. This one takes a flat cable, like a bookmark.",
				"This old round socket is empty. The pin belongs on the cable this time."][pick]
			first.action = first.options[pick]
			first.correction = [first.correction,"A round plug won’t go in a slot.","Pick the round plug with a solid centre."][pick]
		"plaza_board_1":
			if pick==1:
				ticket.request = "Pix put up the missing posters. Nobody on the ferry can see them after dark. Tess needs a new border."
				first.line = "The searchlight sweeps right over them. What could we put around each face to flash the light back at the boat?"
				first.options[1] = "Add a foil border"
				first.correction = "Look for a shiny surface that reflects the beam."
				first.output = "Reflective posters"
				ticket.reply = "The ferry just dipped its lights twice. They see us."
			elif pick==2:
				ticket.request = "The printer’s broken and only one of Pix’s missing posters survived. Ask Tess how to make copies."
				first.line = "I’ll copy the faces by hand, then ink the outlines on fresh card. What can I draw on and see through?"
				first.correction = "Tess needs paper thin enough to see the picture underneath."
				first.output = "Hand-drawn posters"
				ticket.reply = "One for every window on the square. I think I see my teacher’s old classroom."
			first.action = first.options[pick]
		"market_pawn_1":
			first.line = "He’s right behind the counter. He checks the %s after school. What did you bring me?" % [
				["freezer and the flour bin","rice sacks and the flour bin","rice sacks and the freezer"][pick]]
			first.action = first.options[pick]
		"market_salvage_1":
			var sample: String = ["ring","watch","coin"][pick]
			first.line = [first.line,
				"The ring’s brass. The coin’s just painted. This watch has a solid gold case, if you need a sample.",
				"Both pieces of jewellery are gold plate. The coin was struck from solid gold. Which one do you want?"][pick]
			first.action = first.options[pick]
			first.output = "Vex’s "+sample
			stages[1].line = "This %s is reading as tin. Get the sensor back in range. I’ll take the sample back to Vex." % sample
		"market_vex_0":
			if pick==1:
				first.line = "The dial’s under the lid and the glass is loose. Put it down like a dinner plate, face up."
				first.correction = "Keep the glass level so it rests on the dial."
			elif pick==2:
				first.line = "Vex painted the arrow toward the feet by mistake. Keep the clock on its feet."
				first.options[2] = "Pass it over arrow down"
				first.correction = "The feet belong on the floor. Point the arrow at them."
			first.action = first.options[pick]
		"underpass_courier_0":
			ticket.request = ticket.request.replace("crescent",["crescent","sunrise","star"][pick])
			first.action = first.options[pick]
		"underpass_courier_1":
			var book: Dictionary = stages[1]
			var color: String = ["green","blue","yellow"][pick]
			var mark: String = ["rabbit","wren","beetle"][floori((day-1)/3.)%3]
			first.line = "Thirty bowls out. Twenty-nine names. Bao put two bowls on one ticket, the one with a %s punched in it." % mark
			var rider := (day+1)%3
			var ticket_number: int = [14,18,23][rider]
			var child: String = ["Sol","Jun","Leni"][rider]
			first.output = "%s ticket #%d" % [mark.capitalize(),ticket_number]
			book.action = book.options[pick]
			stages[2].result = "Family fares    /    Adult + child\n14   Rosa + Sol     •     18   Ada + Jun     •     23   Inez + Leni"
			stages[3].line = "Ticket %d. The adult is on the roll. Which child do I add to the list?" % ticket_number
			stages[3].action = stages[3].options[rider]
			ticket.reply = "%s. Now I remember. A brown coat with two little shoes sticking out." % child
			book.questions = [
				_question("What does this punch mean?","A %s pays for two people. A grown-up and a child count as a single family fare." % mark),
				_question("How do you file meals?", "Staff go in the %s book, families in %s. The other book is freight." % [["blue","yellow","green"][pick],color])]
		"underpass_utility_0":
			var warning_call: String = ["one long blast","two short blasts","a long and a short"][pick]
			first.line = "Today’s flood call is %s. Every shift has its own test pattern. Get the horn working and pass that on to Pix." % warning_call
			stages[1].action = stages[1].options[pick]
		"corp_contact_0":
			if pick:
				ticket.request = "Cipher’s got two coffees and a guard with a special order. Check in at the tower."
				first.line = "Moon is decaf. Sun is a double. "+("They just asked her to work through the night. She wants the strongest one." if pick==1 else "She asked for half the usual caffeine. I have a clean cup for mixing.")
				first.options[2] = "Mix equal parts of each"
				first.correction = "Sun has all the caffeine." if pick==1 else "A little decaf can cut the strength of the double in half."
			first.action = first.options[pick]
		"corp_service_1":
			var stamps := ["anchor","wheel","gull"]
			var berth := floori((day-1)/3.)%3
			var marks := []
			for i in 3: marks.append("%d carries the %s" % [i+1,stamps[posmod(i+pick-berth,3)]])
			first.action = first.options[pick]
			first.questions = [
				_question("Which berth worked the pier?", "I signed them in at berth %d myself. The other two crews were on the ferries." % (berth+1)),
				_question("Can I see the stamp book?", "Here’s today’s page. Berth "+", ".join(marks)+".")]
			stages[1].line = "The %s seal matches your claim. Beat the sentry to release the case, then get it to Fin." % stamps[pick]
		"darknet_counter_0":
			if pick:
				ticket.request = "Oracle’s holding a seat for a player who needs a custom setup. Bring the spare deck."
				first.line = "She steers with her left and fires with her right. The stick and trigger can trade places." if pick==1 else "Her right wrist’s in a cast. Her left hand can work both controls if you move them close together."
				first.correction = "Put the stick under her left palm." if pick==1 else "Both controls have to be within reach of her good hand."
			first.action = first.options[pick]
		"darknet_rig_1":
			var seat: Dictionary = stages[2]
			stages[1].result = "Seat nine sent "+["a fare and a stop request.","an aisle check and a ticket count.","a departure time and a brake test."][pick]
			seat.action = seat.options[pick]
			seat.questions = [
				_question("What did the riders send?", "A passenger could pay a fare and ask for a stop. The conductor walked the aisle counting tickets."),
				_question("Who could open the console?", "Only the driver. They’d test the brakes and enter the departure time before the train moved.")]
			ticket.reply = ["I can see the stop lighting up. Someone’s still asking to get off.","The count is still going up. Who’s boarding down there?","The departure board just flipped over. That train’s due in a minute."][pick]
	return ticket


static func _question(prompt: String, reply: String) -> Dictionary:
	return {"prompt":prompt,"reply":reply,"asked":false}


static func all() -> Dictionary:
	return {
		# PLAZA. Five jobs are playable before the first laptop.
		"plaza_board_0": _ticket("One bar left","errand",EASY,
			"Nia’s brother is on the last ferry. Get a charger to her shop before the phone dies.",
			"Got him. My brother’s coming to get me.","Charger kit",[
			_check("nia","Bring Nia a charger","It’s an old phone. See the round socket? There’s a pin right in the middle.",
				"Fit the hollow round plug","Try the flat plug","Fit the solid round plug","The pin needs a hole to slide into.")]),
		"plaza_board_1": _ticket("Faces in the rain","errand",EASY,
			"Yesterday’s missing posters washed off the wall. Tess has a better idea.",
			"The rain’s back. Every face is still there.","",[
			_check("tess","Ask Tess about the posters","Pix wants them outside all winter. They have to let the streetlights through from behind.",
				"Seal them in clear film","Wrap them in foil","Use tracing paper","The cover needs to let light through and keep water out.","Sealed posters"),
			_give("pix","posters","Wait. That’s my old piano teacher. Hold the top edge while I pin this one.")]),
		"plaza_coffee_0": _ticket("Four cups, no sleep","errand",MEDIUM,
			"Pix has two flasks for the night crew. Split the order and take Marlowe his share.",
			"First time in weeks the coffee’s beaten the sunrise.","Four coffees",[
			_pack("pix","Split the coffee with Pix","Mine’s gone cold already. Fill my two travel mugs from the flasks. Marlowe gets the rest.",
				["dark roast","decaf","oz"],"Marlowe’s coffee"),
			_give("marlowe","coffee","I’ll take those. There’s a guy on the roof who’s been up since yesterday.")]),
		"plaza_coffee_1": _ticket("Twelve phantom orders","repair",EASY,
			"Tess ordered one soup for her class. The café tablet keeps sending the order again.",
			"They already made all twelve. Lunch is on us.","",[
			_bench("tess","repair","Fix Tess’s order tablet","The case is hot enough to warm the soup. Can you get the little fan moving?","Fix tablet")]),
		"plaza_repair_0": _ticket("The ferry call","signal",EASY,
			"Nia’s dad calls from the ferry every night. Tonight his words are coming through out of order.",
			"He called. I could even hear the gulls.","",[
			_bench("nia","signal","Meet Nia at the radio shop","Dad’s trying to tell me which pier. Put the live pieces of his call back in order on my radio.","Tune radio")]),
		"plaza_repair_1": _ticket("A room for the night","contract",HARD,
			"Six beds just opened. Pix has a torn recording of the shelter directions. Decide who gets the first copy.",
			"All six are in. I put the kettle on.","",[
			_fork("pix","Talk to Pix about the shelter","A driver will pay to take six people straight there. Or we could put the directions on Nia’s radio for everyone.",
				"Shelter fragments","Send Tess with the van","Give Nia the broadcast",
				_give("nia","directions","I’ll read the turns out loud twice. Some folks don’t have a pencil.","I can see the first umbrellas coming up the hill.")),
			_splice("Edit directions on your laptop","Cut the shelter message out of the street noise.",["Bell","Rain","Bus","Steps","Taxi","Wind"],"Shelter directions",
				["Cross the footbridge.", "Turn left at the red awning.", "Knock twice at the bakery."],
				["Turn right at the station.", "Take the last train.", "Keep the line clear."]),
			_give("tess","directions","Van’s out front. Play it from the turn after the bridge.")]),

		# MARKET. The same parts change hands for very different reasons.
		"market_pawn_0": _ticket("Before the wipe","decrypt",EASY,
			"Sparks won’t resell a drive until its owner has a copy. Help him sort the returns.",
			"Owners have the originals. I can put these back on the shelf.","Returned drives",[
			_bench("sparks","decrypt","Sort the drives with Sparks","Last time I got these mixed up I gave someone a stranger’s wedding. Match each tape to the return slip.","File copies")]),
		"market_pawn_1": _ticket("A very quiet birthday","errand",EASY,
			"Bao’s kid knows every parcel that comes through the kitchen. Hide the new handheld in a grocery delivery.",
			"It’s under the counter. He still thinks he’s getting socks.","Wrapped handheld",[
			_check("bao","Find Bao at the bun stall","He’s right behind the counter. He checks the freezer and the flour bin after school. What did you bring me?",
				"A sack of rice","Frozen peas","A bag of flour","Pick a delivery that won’t go where he checks.")]),
		"market_salvage_0": _ticket("Counterweight","errand",MEDIUM,
			"Bao weighs metal on a dumpling scale. Pick a matched load for Sparks’s broken crane.",
			"Perfect balance. Watch the hook stay still when I let go.","",[
			_pack("bao","Weigh crane parts with Bao","A little brass, a little iron. I promised Sparks I’d get the weight right to the last ounce.",
				["brass","iron","oz"],"Matched weights"),
			_give("sparks","weights","Stand clear of the hook. I’ll try it with an empty basket first.")]),
		"market_salvage_1": _ticket("Fool’s gold","repair",MEDIUM,
			"The yard scanner calls everything tin. Vex can get you a clean test piece.",
			"It picked out a gold tooth. I suppose I ought to give that back.","",[
			_check("vex","Ask Vex for a test piece","Use something we know is solid gold. The coin’s plated and the watch is brass. I had the ring tested myself.",
				"Borrow the ring","Take the watch","Take the coin","Plating fools the scanner. You need solid gold.","Vex’s ring"),
			_bench("sparks","repair","Calibrate Sparks’s scanner","A gold ring reading as tin? The sensor’s drifting. Get it back in range. I’ll get the ring back to Vex.","Calibrate")]),
		"market_vex_0": _ticket("Keep it level","errand",EASY,
			"Deliver a ticking parcel to Marlowe in the Plaza. Mind the little painted arrow.",
			"Still ticking. My mother’s kitchen sounded exactly like that.","Clock box",[
			_check("marlowe","Take the clock to Marlowe","Vex packed it with the pendulum loose. Arrow points at the ceiling when it’s standing right.",
				"Pass it over arrow up","Lay the box flat","Flip it upside down","Keep the pendulum hanging straight down.")]),
		"market_vex_1": _ticket("Nine missing minutes","contract",HARD,
			"Every clock on the pier lost nine minutes. Sparks has the only tape that kept running.",
			"That bell rang nine times while every clock stood still.","",[
			_fork("sparks","Question Sparks about the blackout","Vex offered money for the only copy. Pix could put it on the public record instead. Your call.",
				"Clock tape","Sell the copy to Vex","Put Pix on the record",
				_give("pix","clock tape","They told us nobody was working that night. Let’s hear the shift bell.","Three families just rang in. They recognized the bell.")),
			_splice("Rebuild the tape on your laptop","Match the sounds the factory clock picked up during the blackout.",["Chime","Gear","Horn","Lock","Rain","Boots"],"Clock master",
				["The clock just stopped.", "They’ve locked the gates.", "We’re still inside."],
				["Night shift is clear.", "Shut off the bell.", "All hands accounted for."]),
			_give("vex","clock tape","Leave the hiss in. That’s how I know it’s the original recording.")]),

		# UNDERPASS. The camp shares one pump, one horn and a lot of history.
		"underpass_ozark_0": _ticket("Light the stairs","errand",EASY,
			"Ozark wants the Market crew to make up two lengths of cable for the stair lights.",
			"First time I’ve walked down there without counting the steps.","Cable order",[
			_pack("sparks","Fill Ozark’s order with Sparks","Two coils go on the reel. One for the lamps, one for the return. I’ll send them on the parts truck.",
				["lamp coil","return coil","m"])]),
		"underpass_ozark_1": _ticket("The pump that coughs","repair",MEDIUM,
			"Water’s at the lip of the platform. Fix the pump controller on your laptop and get it to Bram.",
			"There’s my lost spanner. Haven’t seen the floor in months.","Pump controller",[
			_bench("desk","repair","Test the pump on your laptop","The pump stalls when the fan kicks in. Use the controller’s temperature readings to get it running again.","Run tests","Working controller"),
			_give("bram","controller","I’ve been turning this wheel by hand for two hours. Mind holding it while I plug that in?")]),
		"underpass_courier_0": _ticket("Night rounds","errand",EASY,
			"Bram is cycling supplies out to the tents. The nurse needs the sealed pack marked with a crescent.",
			"She’s already making rounds. I’ll bring the bike back in the morning.","Clinic satchel",[
			_check("bram","Hand Bram the clinic pack","The three parcels got mixed up. Which one goes in the basket for the night nurse?",
				"The crescent seal","The sunrise seal","The star seal","Check the dispatch note for the nurse’s mark.")]),
		"underpass_courier_1": _ticket("One name short","contract",HARD,
			"The last evacuation list lost a passenger. Trace a meal ticket through two witnesses and the archive.",
			"I remember her now. Brown coat, two little shoes sticking out.","",[
			_meet("bram","Ask Bram who left the camp","Thirty bowls out. Twenty-nine names. Bao put two bowls on one ticket, the one with a rabbit punched in it.",
				"Take the punched ticket","Rabbit ticket"),
			_check("bao","Find the ticket’s owner with Bao","I can lend you one ledger. Which one’s going to have the missing name?",
				"Copy the green book","Copy the blue book","Copy the yellow book","Look up the punch, then match the fare to a book.","Family ledger"),
			_bench("desk","decrypt","Match names on your laptop","File the ledger tapes against the evacuation slips. Look for two passengers sharing a single fare.","Match slips","Family fare list"),
			_check("bram","Return the list to Bram","Which child do I add to the list?",
				"Add Sol","Add Jun","Add Leni","Match the ticket number, then read the second name in that pair.")]),
		"underpass_utility_0": _ticket("The flood horn","signal",MEDIUM,
			"Bram’s horn keeps cutting out. Restore the warning and teach the lookout the right call.",
			"Even the folks beyond the bridge heard us that time.","",[
			_bench("bram","signal","Fix the horn with Bram","Fix the horn and pass today’s flood call on to Pix.","Test horn","Horn test"),
			_check("pix","Brief Pix on the flood call","I’ve got people on both sides of the bridge. If the water comes up, which call do I send?",
				"One long blast","Two short blasts","A long and a short","Check the pattern Bram gave you on this shift.")]),
		"underpass_utility_1": _ticket("Double shift","decrypt",HARD,
			"The same conductor signed out twice. Ozark saved both calls on one damaged spool.",
			"That’s her. We’re still keeping her place on the rota.","",[
			_bench("ozark","decrypt","Pull Ozark’s night logs","Look up both shifts. See how the pen goes through the paper in the same place? That’s her handwriting.","Pull logs","Two shift logs"),
			_splice("Compare the calls on your laptop","Join the clips from the older log. The second call cuts across it halfway through.",["Gate","Horn","Rain","Pump","Bell","Wind"],"Matched calls",
				["Mind the gap.", "Twelve years to the minute,", "and I’m still on this train."],
				["I’m off tonight.", "Have a good weekend.", "Duty starts at six."]),
			_give("ozark","calls","I thought I’d know her voice. It’s been so long.")]),

		# CORP ROW. Work for the tower, its staff or the people it left outside.
		"corp_board_0": _ticket("Locked out","repair",MEDIUM,
			"The morning shift is standing in the rain. Fix the badge reader at home and get it to Cipher.",
			"Thirty-eight people through. Thirty-nine if you count the dog.","Badge reader",[
			_bench("desk","repair","Run laptop tests on the reader","The door thinks every badge is blank. Isolate the components outside the safe range.","Run tests","Repaired reader"),
			_give("cipher","reader","I’ll take it through the side entrance. We can get them in before the first bell.")]),
		"corp_board_1": _ticket("Two sets of books","errand",HARD,
			"The tower’s fuel audit is short by a crate. Get the signed weights and choose who sees the proof.",
			"The official balance just changed. Watch them try to explain that crate.","Audit case",[
			_pack("bao","Weigh audit samples at Bao’s","I weigh every shipment before it leaves the Market. Take a pair that matches their receipt.",
				["fuel tin","coolant","kg"],"Signed weights"),
			_fork("sparks","Compare the weights with Sparks","They booked the same crate twice. The office pays for discretion. The night crew wants the page on the wall.",
				"Duplicate receipt","Let Marlowe settle it","Have Tess post it",
				_give("tess","receipt","Leave the two signatures showing. I’ll pin them beside our pay slips.","They’re putting the missing fuel money back in our envelopes.")),
			_give("marlowe","receipt","Leave the original with me. I can make their books balance before sunrise.")]),
		"corp_contact_0": _ticket("The quiet floor","errand",EASY,
			"Cipher ordered two coffees. One is for the guard who’s going home to sleep.",
			"She’s tucked the spare sugar in her pocket for her kid.","Coffee carrier",[
			_check("cipher","Bring coffee to Cipher","One lid has a moon, the other a sun. The guard’s off in ten minutes. Which one is hers?",
				"Hand her the decaf moon","Give her the double sun","Split both into one cup","She’s finishing her shift. Keep the caffeine out.")]),
		"corp_contact_1": _ticket("Floor zero","signal",HARD,
			"The lobby phones ring on a floor that doesn’t exist. Follow the call from Fin’s fish tank.",
			"Floor zero was a station. The lift still has a button behind the panel.","",[
			_bench("fin","signal","Listen at Fin’s koi tank","Every time the phones ring, the koi turn west. Pick up the call through my tank microphone.","Listen in","Tank recording"),
			_splice("Cut the call on your laptop","Remove the pump noise and find where the lift stops.",["Pump","Lift","Koi","Bell","Doors","Water"],"Lift recording",
				["Going down.", "Passing the basement.", "Platform level.", "Change here for Train Nine."],
				["Going up.", "Executive offices.", "Ground floor."]),
			_give("cipher","recording","You can hear a platform announcement just before the doors close. Play that bit again.")]),
		"corp_service_0": _ticket("Names in the margins","decrypt",MEDIUM,
			"Find the missing night cleaners in Cipher’s backup. They’re still owed a week of wages.",
			"All seven names. I’ll stand here until the clerk signs every slip.","",[
			_meet("cipher","Meet Cipher about the payroll","They filed the night shift under maintenance. These seven names are in the margin. Here’s the backup.",
				"Take the payroll drive","Payroll drive"),
			_bench("desk","decrypt","Restore payroll on your laptop","Use the maintenance index to put the missing wage slips back in order.","Restore","Wage slips"),
			_give("fin","slips","Two of these people feed my fish when I’m away. I know where to find them.")]),
		"corp_service_1": _ticket("Payday at the pier","combat",HARD,
			"A sentry seized the pier crew’s payroll. Get the claim from Cipher, beat the guard and deliver the case.",
			"The whole pier just got paid. That cheer was for you.","",[
			_check("cipher","Ask Cipher about the seizure","Three claims, one per berth. The sentry will only release the case with a matching stamp.",
				"Take the anchor claim","Take the wheel claim","Take the gull claim","Match the pier crew’s berth to the stamp book.","Pier claim"),
			_fight("contract_sentry","Challenge the payroll sentry","The seal matches your claim. Beat the sentry to release it, then get it to Fin.","Payroll case"),
			_give("fin","payroll case","Feel the weight of that. Fifty little envelopes and half the pier waiting outside.")]),

		# DARKNET CAFÉ. A booth can hold a secret as well as a player.
		"darknet_counter_0": _ticket("Left-handed ace","errand",EASY,
			"Oracle’s holding a seat for a player who needs the controls reversed. Bring the spare deck.",
			"First round back and she’s beaten the house record.","Spare deck",[
			_check("oracle","Set up the deck with Oracle","She steers with her right hand and fires with her left. The stick and trigger can trade places.",
				"Stick right, trigger left","Stick left, trigger right","Put both on the left","The steering hand needs the stick.")]),
		"darknet_counter_1": _ticket("Hot seat","repair",MEDIUM,
			"The booth beside Oracle smells like burnt copper. Get it running before the tournament.",
			"We can put the fire blanket away. The next match is yours.","",[
			_bench("oracle","repair","Cool the booth by Oracle","The fans went silent in the middle of a match. Get every dial back into the safe band.","Cool booth")]),
		"darknet_rig_0": _ticket("Half the room","signal",MEDIUM,
			"Tempo’s live commentary only reaches the left side of the café. Get both banks talking.",
			"Everyone laughed at the same time. We’re back in sync.","",[
			_bench("tempo","signal","Test Tempo’s house feed","I’ll call the replay on both channels. Follow the live frames, then take the result to Oracle.","Tune feed","Stereo test"),
			_give("oracle","stereo test","I’m going to turn the sound up on the right. Tell me if it echoes.")]),
		"darknet_rig_1": _ticket("The ninth seat","decrypt",HARD,
			"Eight booths, nine players. Find who’s listening from the spare seat.",
			"The ninth player’s last move was a stop request for the train.","",[
			_bench("tempo","decrypt","Read the seat log with Tempo","Pull each seat’s tape. Every player should have one. I want to know why I’ve got a ninth set of headphones.","Read tapes","Seat logs"),
			_bench("desk","signal","Trace seat nine on your laptop","Separate the live moves from the echoes in the ninth headset.","Trace seat","Seat nine replay"),
			_check("oracle","Identify the ninth seat for Oracle","That’s an old train terminal in the ninth booth. Who sent the messages you found?",
				"A passenger","A conductor","A driver","Match the recorded actions to the person who could perform them.")]),
		"darknet_broker_0": _ticket("Split the pot","errand",MEDIUM,
			"The finalists tied. Match the winner’s tokens to the prize slip and deliver the second share.",
			"First time I’ve seen two champions take the same bow.","Prize purse",[
			_pack("oracle","Divide the purse with Oracle","Two sponsors. One token from each makes a fair share. Tempo’s holding the other winner’s seat.",
				["moon token","sun token","cr"],"Second share"),
			_give("tempo","second share","She said she’d put it toward her first deck. I’ll throw in a set of headphones.")]),
		"darknet_broker_1": _ticket("Before she laughs","combat",HARD,
			"Tempo’s sister recorded a message in a private booth. Defeat the archive guard and rescue her last take.",
			"That little breath before she laughs. I’d forgotten all about it.","Booth receipt",[
			_fight("contract_ice","Face the archive guard","The case number matches Tempo’s receipt. The recording inside is in pieces.","Booth fragments"),
			_splice("Edit Tempo’s tape on your laptop","Reassemble the last take. Use the background sounds to find the joins.",["Breath","Hiss","Laugh","Chair","Click","Hush"],"Last take",
				["Tempo, stop fussing.", "I’ll be home by nine.", "Save my seat.", "[A breath, then laughter.]"],
				["Booth four is free.", "Time’s up.", "Insert a coin."]),
			_give("tempo","last take","Would you mind staying for a minute? I don’t want to hear this alone.")]),

		# DROWNED QUARTER. All contacts stay on the dry catwalk.
		"drowned_fathom_0": _ticket("Light for the return","errand",EASY,
			"Sula needs two dry cells for the lamps. Match the voltage on her diving slate.",
			"Two little lights. Enough to bring the boat home.","Dry cells",[
			_pack("sula","Fit dry cells with Sula","The two lamps share a single line. One takes a long cell, the other a short one.",
				["long cell","short cell","V"])]),
		"drowned_fathom_1": _ticket("A buoy under the bay","repair",HARD,
			"The salvage buoy has a pulse. Repair it at home, then help Sula read the position it sends back.",
			"The buoy’s marking a train. How long has that light been blinking under us?","Salted buoy",[
			_bench("desk","repair","Test the buoy on your laptop","Bring the cold parts back online and remove the overheated ones. Keep its saved coordinates.","Test buoy","Repaired buoy"),
			_bench("sula","signal","Read the buoy with Sula","I’ll lower it back into the water. As soon as you see the live numbers, start writing them down.","Read buoy")]),
		"drowned_relay_0": _ticket("Beyond the breakwater","signal",MEDIUM,
			"Sula hears a boat on the far side of the wall. Carry its distress call across the flooded relay.",
			"Got a reply. All hands are aboard and the boat’s turning for home.","",[
			_bench("sula","signal","Catch the call with Sula","The counter rolls over at a hundred out here. Follow the channel marks. The captain will hear us.","Catch call")]),
		"drowned_relay_1": _ticket("Rain on a tin roof","decrypt",MEDIUM,
			"Find a recording of Sula’s old house in the flooded archive. Only the backs of the labels survived.",
			"That’s my kitchen. Do you hear the rain clattering on the roof?","Waterproof tapes",[
			_bench("sula","decrypt","Recover Sula’s house tapes","I’ve forgotten the colour of the door. I could still pick out that roof in a crowd. Try the drawer from this side.","Read tapes")]),
		"drowned_drop_0": _ticket("Who owns the black box?","errand",MEDIUM,
			"Get the last recorder above water. Fathom needs you to pick a custodian for the original.",
			"Seal’s intact. The crew’s families get the first listen.","",[
			_fork("fathom","Find Fathom on the walkway","Vex can pay for a dry vault. Tempo has an empty booth and a waiting list of families. Who keeps the only copy?",
				"Sealed recorder","Rent Vex’s vault","Open Tempo’s booth",
				_give("tempo","recorder","I’ve put chairs out. We can play it one family at a time.","They heard the captain reading their names. Nobody left until the end.")),
			_give("vex","recorder","My vault’s three floors above the tide. Check the seal with me before I sign.")]),
		"drowned_drop_1": _ticket("The last dry copy","combat",HARD,
			"Sula knows where the backup sank. Get past the guardian, restore the dry copy and put it in Fathom’s hands.",
			"The next time the water comes up, we’ll still know who was on that train.","",[
			_meet("sula","Get the dive log from Sula","I reached the case but the guardian took my light. Here’s the dive log. The label reads LAST SERVICE.",
				"Take Sula’s dive log","Dive log"),
			_fight("contract_guardian","Confront the recovery guardian","The archive is still sealed. Defeat the guardian before moving the last backup.","Flooded backup"),
			_bench("desk","decrypt","Restore the backup on your laptop","Recover the passenger index from the last service. Read the rack from the dry side.","Recover","Dry backup"),
			_give("fathom","backup","Give it here. I sewed a pocket high inside my coat, just for this.")]),
	}
