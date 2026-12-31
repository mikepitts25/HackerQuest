extends RefCounted
## The speakers alternate on the pavement and in the transcript. Each
## answer has a line here and a separate memory for each onward journey.
## At the next stop a passenger can tell you what happened out of sight.
const SCENES := {
	"oona_luz":{
		"prop":"arrow",
		"again":[
			["You found my moon, then.","I saw it coming off the night bus.","I can make it bigger.","Leave room for the stars."],
			["Which child’s got three feet?","You painted the middle one twice.","Shall I scrub it off?","No. They hop there."]],
		"title":"The long way in",
		"talk":["You put the clinic arrow back!","People follow it right up my stairs.","What’s up there?","Me. In the bath. With a thermometer."],
		"offers":[
			["Point it at the blue door","A blue arrow right to your night desk. Feet off the tiles until it dries, nurse.","I painted a little moon by the handle. Easier to spot from a stretcher.","First patient through the blue door was Oona. She’d stuck her thumb in the hinge."],
			["Paint a pair of footprints","Left, right, left … Luz, can I borrow your shoes for a minute?","Size six. I’ll have to go back and do a little set for the children.","You should see people tiptoe to get their feet exactly in my prints."]],
	},
	"kit_han":{
		"prop":"hat",
		"again":[
			["You missed your cue, Judge.","I was hearing a case.","Here?","A bass case. Very good acoustics."],
			["The hat’s full. What did you say?","I read them the charges.","You told them about the fine?","I let them pay by instalments."]],
		"title":"The usual sentence",
		"talk":["Judge Han. You fined me ten.","I remember. Excessive volume.","You’re in the front row.","My hearing’s gone a bit since then."],
		"offers":[
			["Play his entrance music","Order in the court! One, two, three, four …","He got up on my amp and conducted the last eight bars with a cocktail stick.","I know when the chorus comes in. It’s when the floor starts bouncing."],
			["Give Han the hat","Collect ten for me and we’ll call it square.","He got the whole front row to pay. I’m taking him on tour.","I’ve missed the wig. The hat’s a close second."]],
	},
	"basil_zia":{
		"prop":"cone",
		"again":[
			["You ate the paper too?","It was dark.","That’s my recipe on the back.","You want me to do another lap?"],
			["You’ve bent the little spoon.","It makes a great axle key.","That’s the third one.","Add it to my pit bill."]],
		"title":"Fast food",
		"talk":["Stop moving for half a second.","You promised a hot breakfast.","It was hot three laps ago!","Can you do a handoff on the bend?"],
		"offers":[
			["Fold the pie into a cone","A cone. Of course. Mind the gravy on the inside lane.","I thought my first hundred sales would take a month. There’s a skating club.","I ate the evidence in a personal best."],
			["Try a pit stop","Tea, pie, left skate tightened. Off you go!","I timed us. Eighteen seconds, including the argument about mustard.","Basil torques a wheel nut just right for a man who uses salad tongs."]],
	},
	"del_walt":{
		"prop":"saucer",
		"again":[
			["Null left me a tip.","How much?","A dead mouse.","Better than what I get."],
			["He’s keeping the flap open.","He’s waiting for a friend.","There’s a second cat?","Del, there’s a queue."]],
		"title":"Something in the lift",
		"talk":["The lift keeps calling itself.","Show me the button.","Why’s there jam on it?","I think your passenger has whiskers."],
		"offers":[
			["Offer Null a saucer","Ground floor. Dairy products. Cats with business in the dairy department.","I put a saucer in the lift. Now she holds the doors for me.","There’s a tiny wet nose print on the inside of my visor."],
			["Fit a cat flap","Two minutes with your torch, Walt. I’ll keep her tail clear.","She used the flap once. I think she liked pressing the button.","My first job for a client who paid in string."]],
	},
	"yuzu_fern":{
		"prop":"ribbon",
		"again":[
			["The skirt’s been in for repairs.","Rough dance?","Straw everywhere.","Her first time out in years."],
			["Did someone move in?","Three sparrows and a moth.","In one pocket?","I’m here to order trousers."]],
		"title":"Cuttings",
		"talk":["You want the blue offcuts?","And the little scraps of green.","You said you grow real flowers.","I’ve got a very lonely scarecrow."],
		"offers":[
			["Make her a dance skirt","I’ll cut the hem on the bias. She’ll turn when the pumps kick in.","I’m making a second skirt. Someone on a night boat wants the same one.","She turns at every gust. The sparrows have started dancing too."],
			["Sew a pocket for a friend","A snug little pouch, just the size of a wren.","Got a rush job for three tiny quilts. Eggs!","If you hear a chirp in my messages, that’s the new tenant."]],
	},
	"nils_dot":{
		"prop":"sock",
		"again":[
			["A sock came back overdue.","Who had it?","The judge.","Let’s see him talk his way out."],
			["I’ve got a casting problem.","What’s the part?","Right hand of the king.","I’ll turn one inside out."]],
		"title":"Unclaimed",
		"talk":["Seventeen left socks. Again.","You ever find a right one?","Found a note.","‘Back in a minute.’ My handwriting."],
		"offers":[
			["Open a sock library","One per person. Bring it back clean or I’ll know.","Our first overdue notice went to the man who owns the building.","Knitted a little return slot. Took me all the way across town."],
			["Make them into puppets","Show starts when the spin cycle ends. Dot’s playing all the parts.","One had a hole just where a mouth ought to be. Natural performer.","Halfway through my big song the machine ate the villain. Tremendous applause."]],
	},
	"saff_dex":{
		"prop":"cup",
		"again":[
			["Another two cups of rain.","How long was I playing?","Two hours.","New record."],
			["It’s stopped raining in here.","Tightened the pipe.","Now there’s fog on the screen.","That one’s in the game."]],
		"title":"Indoor weather",
		"talk":["It’s raining in the racing game.","You can turn that off.","It’s raining on my actual shoes.","Ah. Different problem."],
		"offers":[
			["Catch it in a cup","Hold still. I’ve never sampled a cloud with a high score before.","Tasted like cola. I’m retracting the thunder warning.","Found a cup balanced on top of the cabinet. Saff gets first go when it dries."],
			["Look behind the screen","There’s a tiny sprinkler. It thinks the sunset’s a fire.","I’ve put the little sprinkler in charge of my window box.","Turned the sunset down a shade. Still beautiful, if you ask me."]],
	},
	"remy_punch":{
		"prop":"paper",
		"again":[
			["You’re in the paper again.","I WAS HERE ALL NIGHT.","That’s the story.","PLEASE SAVE ONE FOR MY MOTHER."],
			["Can I take the string off now?","DELIVERY REQUIRES A SIGNATURE.","You can sign for them.","I HAVE A VERY SMALL STAMP."]],
		"title":"Late edition",
		"talk":["What’s the fare for a bundle?","Fifty papers. Fifty passengers.","They can’t even read.","NEITHER CAN SEAT SIX."],
		"offers":[
			["Give Punch a free copy","One paper for the inspector. Forty-nine for seat six.","Sold out. I think seat six has a subscriber number now.","CORRECTION. PAGE FOUR. THE BUS WAS EARLY."],
			["Wrap them up as a parcel","One parcel. One ticket. Let’s see you count through twine.","I came back for the string. Punch had tied it into a bow.","PARCEL DELIVERED. FIRST TIME I HAVE HAD TO BURP ONE."]],
	},


# Supper
	"remy_dot":{
		"prop":"scarf",
		"again":[
			["I missed yesterday’s edition.","Here. I kept you a copy.","Is this page three?","That’s the left sleeve."],
			["The editor cut off your pattern.","Where?","Right at the fringe.","That’s what it’s for."]],
		"title":"Small print",
		"talk":["We’ve got space for your pattern.","How many columns?","Two. Beside the tide times.","Enough for a very thin scarf."],
		"offers":[
			["Print it over seven nights","A serial. ‘Last night on Cast Off, a stitch was dropped.’","Dot made me promise to run the ending before the cold front comes in.","I’m saving the pompom for the Sunday supplement."],
			["Use the margin","Right round the edge! We could put the fringe under the weather.","I had to buy a paper. My editor wouldn’t let me cut up the proof.","Saw a lady on the bus reading upside down. She was on the last corner."]],
	},
	"oona_dex":{
		"prop":"helmet",
		"again":[
			["Either of those eyes blink yet?","Only in the rear-view mirror.","That’s the gold leaf.","Tell that to the driver behind."],
			["You’re keeping the sign, then?","I like the space they give me.","Want one for the front?","Can it say ‘Still learning’?"]],
		"title":"Blind spot",
		"talk":["Helmet’s done. What goes on the back?","Something scary.","How about your mother’s eyes?","I’d like to be able to take it off."],
		"offers":[
			["Paint a pair of tiger eyes","Green with a little gold in each. Wait till the light hits them.","Dex keeps turning round to see if the eyes are following him.","Had to put the helmet in a cupboard. It saw me get up for a snack."],
			["Write ‘Student driver’","That’ll do it. Nice big letters.","All the traffic stopped. Haven’t done that since the union days.","Most peaceful ride I’ve had all year. I might get a matching jacket."]],
	},
	"kit_punch":{
		"prop":"horn",
		"again":[
			["Was it too loud?","I MISSED TWO STOPS.","Too soft, then?","WOULD YOU MIND PLAYING IT AGAIN?"],
			["The horn’s got a view of the sea.","IT ASKED FOR THE AISLE.","It spoke to you?","A SINGLE NOTE OF COMPLAINT."]],
		"title":"Carry-on",
		"talk":["Why’s my horn got a luggage tag?","FLIGHT RISK.","It’s a trumpet.","I HAVE SEEN WHAT YOU DO WITH IT."],
		"offers":[
			["Play Punch a lullaby","Easy does it. Your eyelights are getting heavy.","That last long note? Both of us. Punch snores in perfect tune.","DREAM REPORT. I WAS A VERY LARGE TUBA."],
			["Give the horn a window seat","Buckle up, sweetheart. No blowing until we’ve cleared the pier.","The horn made a friend. Little girl with a trombone case.","NEW REGULATION. EMPTY ALL SPIT VALVES BEFORE BOARDING."]],
	},
	"basil_luz":{
		"prop":"box",
		"again":[
			["Twelve small pies. Twelve nurses.","We’re thirteen tonight.","Who joined you?","I counted the baker."],
			["I got a letter back.","From bed twelve?","She sent her recipe.","She’s been after your job."]],
		"title":"Visiting hours",
		"talk":["Order for bed twelve.","Twelve went home on Monday.","Then who’s ordering the pies?","She left her tab to the nurses."],
		"offers":[
			["Bake a dozen tiny pies","One each. I’ll put a star on the one with the extra chilli.","Luz walked past with a tin full of thank-you notes. Same time tomorrow.","I picked the star. I’ve been hiccupping for two stops."],
			["Send her a thank you","Give me that tin lid. I’m putting everybody’s name in pastry.","You can still read the names. She’s eating round the edge.","I got a picture back. She’s framed the lid."]],
	},
	"del_han":{
		"prop":"clock",
		"again":[
			["I had you down to a single pawn.","And a very fine pawn it was.","Where did the queen come from?","That very fine pawn."],
			["Your tea’s been ready for hours.","I keep adding hot water.","How’s the game?","Still deciding who goes first."]],
		"title":"Clock trouble",
		"talk":["Your clock works fine.","It runs fast when I’m winning.","How can you tell?","I can’t. It’s been eleven years."],
		"offers":[
			["Give him a practice game","Right. You have the white pieces. Explain what the horses do again?","I thought he was letting me win until he asked for a rematch.","Eleven years and forty minutes."],
			["Set a tea timer","Buzzer on the kettle. If you both run out of time, you both get tea.","Found a use for the alarm off the old lift. You can hear tea three floors up.","First tournament I can remember where everyone stayed afterwards."]],
	},
	"yuzu_zia":{
		"prop":"sail",
		"again":[
			["How far did you glide?","Two streets. All the way to Kit.","What broke your fall?","I owe him a trumpet."],
			["It’s a lovely pair of sails.","I can skate into the wind now.","You’re nearly a boat.","Charge me the ferry fare."]],
		"title":"Wind test",
		"talk":["You’ve worn through another knee.","I take that corner very low.","I made this patch out of a sail.","Does it still work?"],
		"offers":[
			["Try the updraft","Grab the handrail. Both hands, Zia!","I’m adding a little cord so she can reef it coming round the bend.","I saw the top of the courthouse lions. One’s got a nest in his ear."],
			["Make both knees match","Two patches. At least now you’ll go in a straight line.","Put little flags on the knees. She can tell which way the wind’s blowing.","They flap when I hit thirty. Works better than my speedometer."]],
	},
	"nils_walt":{
		"prop":"ball",
		"again":[
			["Your ball’s in the wash again.","I found a shortcut.","Through my dryers?","Worth a thousand points."],
			["Why’s your trophy got a dent?","I took it to the club.","You played for it?","I played with it."]],
		"title":"Pinball wizard",
		"talk":["This was in the lint trap.","That’s my lucky ball.","How do you lose a pinball?","Very, very good game."],
		"offers":[
			["Put it back in play","Here you go. I’ve patched the hole in the ceiling too.","The high score just rolled over to zero. Walt wants a witness.","Last time I saw that many zeroes I was looking at the price of a boat."],
			["Keep it as a trophy","I’ll polish it for you. Free, if you keep it out of my machines.","I made a cushion out of a lost glove so the ball won’t roll off the shelf.","My girl said I’d finally won a silver medal. She’s put a ribbon on it."]],
	},
	"saff_fern":{
		"prop":"pot",
		"again":[
			["They’re predicting different things.","Which side’s open?","The one facing the ferry.","It rains on the way home, then."],
			["I owe you a week of forecasts.","The flowers beat you every night.","Then what do you need me for?","You tell me when to wear a coat."]],
		"title":"A question of salt",
		"talk":["These petals know when it’ll rain.","They close before the first drop.","How much for your best forecaster?","You have to take its sister."],
		"offers":[
			["Give both a window box","One for rain and one for the wind. I’ll put them on payroll.","I’ve had to issue a pollen advisory for my own windowsill.","I get a little leaf in an envelope every payday."],
			["Trade them for the forecast","All right, Fern. What do you want to know about tomorrow?","He asked if it would be dry for twenty minutes. I said I’d see what I could do.","Saff drew a tiny gap in the clouds on my chart. Just enough for a wedding."]],
	},


# Last orders
	"saff_zia":{
		"prop":"flag",
		"again":[
			["The storm beat you by a second.","I stopped to let someone cross.","Who?","A man with a very big umbrella."],
			["Our anchor’s running late.","Give him time.","He’s a cloud.","Then give him wind."]],
		"title":"Cloud racing",
		"talk":["See that shadow by the clock?","The one that just passed me?","That’s the edge of the storm.","I want a rematch."],
		"offers":[
			["Mark a finish line","Start at the dry tile. First to the yellow stripe gets the umbrella.","Had to check the replay drop by drop. Her toe beat the rain.","I won by a shoelace and I’ve never been so wet."],
			["Race as a relay","I’ll take the last hundred metres. Pass me the umbrella at the clock.","Weather report for the Plaza. Warm, wet and out of breath.","Saff’s fast. Almost lost her handing over the brolly."]],
	},
	"remy_walt":{
		"prop":"hammer",
		"again":[
			["I put you on the gig page.","Which night?","Until the railing’s done.","I’m down to the last rivet."],
			["I hear they want another encore.","I’ve nothing left to fix.","There’s a loose step at the pier.","Tell them I’m on at midnight."]],
		"title":"Local talent",
		"talk":["Name of the band?","I’m just fixing the railing.","They’re dancing to your hammer.","I thought they wanted me to stop."],
		"offers":[
			["Call it Rivet Section","That’s going above the fold. Can I get a shot of the drummer?","I got the picture. Walt held up both hammers like a prize fighter.","I’m playing a footbridge on Friday. You’re on the list."],
			["Ask for an encore","He’s doing it. Somebody get me a napkin. I need to write this down.","You can see the grease on the margins of my review.","I put a little swing in the last few bolts. Nice and tight."]],
	},
	"oona_fern":{
		"prop":"flower",
		"again":[
			["Your sign’s attracting moths.","They’re good customers.","What do they buy?","The wool off my back."],
			["I heard it open from the pier.","The hinge sings at dawn.","I can oil that.","It wakes me up for work."]],
		"title":"Open late",
		"talk":["How many letters on your sign?","None. Will you paint a flower?","What kind?","One that opens when we do."],
		"offers":[
			["Paint a moonflower","Give me a minute with the glow paint. Try it in the shade.","The petals come out when all the lights go off. My kind of garden.","A moth came in at opening time. My first customer bought nothing."],
			["Hinge the petals","That little spring in your clippers will do. Give the cord a pull.","Every time Fern pulls the cord I feel like clapping.","I pull it just to hear that little wooden clack."]],
	},
	"kit_dot":{
		"prop":"needles",
		"again":[
			["Your needles just sped up.","I’m turning the heel.","Warn me before the toe.","You’ll want a deep breath."],
			["My horn’s gone all soft.","Good. The baby’s asleep.","What baby?","The one in the next district."]],
		"title":"Dropped a beat",
		"talk":["Can you knit any quieter?","Can you play any slower?","What are you making?","A muffler. For your trumpet."],
		"offers":[
			["Let Dot set the pace","One knit, one purl. Hey. That’s actually pretty good.","Sold two copies of the song. Dot’s share is a ball of wool.","Tapped my needles on the case at the end. He bowed."],
			["Try the muffler","Go on then. Wrap it round the bell. Can you hear this?","I can practise in the kitchen now. The dog slept right through rehearsal.","Nobody ever asked me to knit a rest before."]],
	},
	"basil_dex":{
		"prop":"lid",
		"again":[
			["The crust keeps turning left.","Did you balance the hubcap?","With what?","Put the heavy fruit on the right."],
			["I’ve got your lid back.","There’s a pie under there.","That’s for fixing my oven.","I only turned it on."]],
		"title":"Rolling stock",
		"talk":["Is that my pie tin?","It fits over the chain perfectly.","And where do I bake your dinner?","Hadn’t thought that far ahead."],
		"offers":[
			["Borrow the hubcap","Soap. Very hot water. Then we’ll talk about seasoning.","Perfect crimp round the edge. Dex has got another wheel, hasn’t he?","My dinner had spokes. Eight very even slices."],
			["Offer a spare lid","Take this and I want that tin back without a single dent.","Took me a minute to realise I’d given him the lid with the whistle.","Every time I pull out of the pit the whole workshop puts the kettle on."]],
	},
	"del_punch":{
		"prop":"bell",
		"again":[
			["One ring means we’re going up.","TWO FOR DOWN.","And three?","I LIKE THE SOUND."],
			["How many floors did you count?","TWENTY-THREE.","The sign says twenty-two.","ONE FOR THE PEOPLE ON THE ROOF."]],
		"title":"Going up",
		"talk":["You can’t charge by the floor.","VERTICAL BUS. SAME RULES.","Fine. Tell me the next stop.","HATS AND SOFT FURNISHINGS."],
		"offers":[
			["Give the lift a bell","Two rings up. One down. Three if someone forgets their hat.","Someone forgot a hat. Punch rode all the way down to deliver it.","FIRST VERTICAL JOURNEY. BEAUTIFUL VIEW OF A WALL."],
			["Press every button","Right. You have to announce them all. Even the half floors.","We got to linens before Punch started making them up.","NEXT STOP. CLOUDS. CHANGE HERE FOR THE MOON."]],
	},
	"yuzu_luz":{
		"prop":"cape",
		"again":[
			["How’s the new uniform?","I can carry six apples.","Any room for a stethoscope?","One moment. I’m eating."],
			["You kept the sequins.","Only on the cuffs.","That much sparkle enough?","On the ward we call it sunrise."]],
		"title":"Leading role",
		"talk":["How did these scrubs get sequins?","I lent them to the theatre.","That explains the cape.","Can you keep the pockets?"],
		"offers":[
			["Cut the cape into pockets","Seven pockets. The deep one’s for whatever keeps squeaking.","Luz brought me a warm bun from pocket six.","I found a rubber duck in pocket seven. Still got a speaking part."],
			["Leave a little sparkle","One star under the cuff. Show it when you take a pulse.","I took the rest of the stars to the children’s ward. They made a sky.","My patient was counting stars instead of seconds. Steadiest pulse all night."]],
	},
	"nils_han":{
		"prop":"pennant",
		"again":[
			["You’ve got the whole line now.","I’m throwing the small ones back.","That one’s a pillowcase.","It put up quite a fight."],
			["I found your other cufflink.","Where was it?","On a fish.","I wondered who had the better suit."]],
		"title":"On the line",
		"talk":["That’s one of my flags!","Quite a fighter.","What did you use for bait?","A remarkably expensive cufflink."],
		"offers":[
			["Untangle the flag","I’ll get the knot. You hang on to the fish.","Lost a corner of the flag. I’m telling everyone it survived a shark.","One sock, two flags, no fish. The sock put up a fight."],
			["Cast for the other half","Try just under the steps. I’ve been missing a whole string of flags.","The bunting’s back up. You can see it from the train.","The cufflink came back with a little oyster attached. A fair trade."]],
	},


# Home run
	"nils_punch":{
		"prop":"token",
		"again":[
			["How did the wash go?","I AM SMALLER.","That’s the hot cycle.","MY TROUSERS STILL FIT."],
			["That jar’s half empty.","I PAID FOR A DRYER.","And the other half?","THAT’S FOR THE NEXT PERSON."]],
		"title":"Coins only",
		"talk":["My dryers don’t take bus tokens.","PLEASE CHECK THE LEFT POCKET.","Whose left pocket?","YOURS. REFUND FROM LAST WINTER."],
		"offers":[
			["Buy Punch a wash","Let’s just do the cap. I don’t want to lose you in the spin.","There’s a perfect dent in the cap where that little light goes.","CAP SHRANK. ANTENNA NOW RECEIVES TWO EXTRA STATIONS."],
			["Start a change jar","That’s the first spin paid for. Come on in if you’re soaked.","I’m going to have to get a bigger jar.","NEW STOP. WARM SOCKS. PLEASE MIND THE STEP."]],
	},
	"saff_luz":{
		"prop":"bottle",
		"again":[
			["The dancers want another break.","How’s the temperature?","Back down to twenty.","Let them sit a song out."],
			["It’s lovely and cool now.","What’s that sound?","Gulls by the vents.","One’s just asked for a plaster."]],
		"title":"Temperature check",
		"talk":["I’ve got a reading of forty.","Give me your forehead.","It’s the temperature by the booth.","Still. Give me your forehead."],
		"offers":[
			["Organise a water break","I’ll tell Rook to put on a slow one. You get the cups.","Two people asked me if I could make it snow for the next track.","First time I’ve handed out drinks and been asked for my autograph."],
			["Open the sea vents","Everybody hold on to something. There’s a breeze off the bay.","Just put out my first indoor shipping forecast.","A whole row of people closed their eyes when they smelled the sea."]],
	},
	"remy_han":{
		"prop":"chess",
		"again":[
			["Someone mailed in the first move.","Only one?","The rest sent their resignations.","I do have a reputation."],
			["The readers took your queen.","All of them?","It went to a vote.","Print my concession on page one."]],
		"title":"Endgame",
		"talk":["I’ve got half a column for chess.","I resign.","You’ve barely set out the pieces.","I’d rather make the front page."],
		"offers":[
			["Print the empty board","‘Local judge clears the court.’ I can get a picture of that.","First puzzle nobody’s written in to correct.","My opponents keep turning up with an eraser."],
			["Let the readers play","Write in your moves. Han will take on the whole pier.","I got forty postcards. Half of them just say ‘Horse’.","Tell the one who moved the lighthouse that I accept."]],
	},
	"oona_zia":{
		"prop":"wheel",
		"again":[
			["You left a loop by the pears.","I sneezed.","People think it’s a logo.","Ask for a cut of the pear money."],
			["You missed a shutter.","Basil opened early.","Is that my brush in his window?","He’s glazing the pies."]],
		"title":"A moving target",
		"talk":["I need a nice straight line.","You’ve seen me skate, right?","Through the fruit aisle.","You’ve seen me stop, right?"],
		"offers":[
			["Ink the left wheel","Easy does it. Keep your eyes on the pears.","I painted a little arrow where the skid ends. Best route to the apples.","The plums broke my fall. I’ve paid for every one."],
			["Race the shutters","All the way to the end and back before the last shop closes. Ready?","One line out, one back. The whole Market’s got a race track now.","There’s an old man with a broom who gives me a run for my money."]],
	},
	"kit_walt":{
		"prop":"bubble",
		"again":[
			["I found the leak.","Show me the bubbles.","They’re coming out of my nose.","I only weld brass, son."],
			["It played the tune right back.","That tunnel’s got a good ear.","I didn’t play the harmony.","You didn’t?"]],
		"title":"Sound check",
		"talk":["I’ve got a leak on the low notes.","I fix boats, lad.","It’s just brass and a bit of spit.","All right. Blow."],
		"offers":[
			["Watch for bubbles","There! Right where the bell joins the pipe. Who needs a dry dock?","I can play the whole bottom octave again. Apologies to the neighbours.","New entry in the harbour log. Smallest vessel ever repaired."],
			["Ask the tunnel to answer","Hear it? The echo’s whistling back through the crack.","We left it open. It’s nice playing a duet with yourself.","I walked the tunnel twice to hear the kid play."]],
	},
	"basil_fern":{
		"prop":"cake",
		"again":[
			["I nearly signed the wrong line.","Which one?","The one beside your name.","That would’ve been a story."],
			["Somebody caught the bouquet.","Who was it?","Null.","Did he leave us any?"]],
		"title":"A quiet wedding",
		"talk":["Six pies and a little cake.","Six flowers and a little bouquet.","Do you know who’s getting married?","I think we’re the witnesses."],
		"offers":[
			["Practise your signatures","I’ve only ever signed a pie. Can you do a B in icing?","They kept my corner of the cake. Nice to have something with my name on it.","A judge, two brides and a baker with a piping bag. My favourite wedding yet."],
			["Make a pastry bouquet","Leave me three flowers for the top. I’ll do the leaves in shortcrust.","They threw the bouquet. I’ve never seen a room move so fast.","I caught a rose with a little pastry leaf still attached."]],
	},
	"del_dot":{
		"prop":"spool",
		"again":[
			["Red for up. Blue for down.","Green for the little lamp.","What’s the purple one?","I had wool left over."],
			["They’ve all passed the test.","Even the lad who tied a bow?","Why, what’s wrong with a bow?","Nothing. I taught him that."]],
		"title":"Night school",
		"talk":["These two wires are exactly alike.","Let me show you something.","Dot, is that a knitting needle?","Pick a colour. You’ll thank me."],
		"offers":[
			["Knit a sleeve for each","Ribs for up, little knots for down. I can tell them apart in the dark.","I tried it with the lights off. Got all the way to the roof.","Del’s signed up for cables. I told her she’d be a natural."],
			["Make a practice board","We’ll teach the class to fix a lift. A very small lift.","First lesson was a success. The lift carried a thimble up four floors.","The class wants to build a whole tower out of bobbins."]],
	},
	"yuzu_dex":{
		"prop":"strip",
		"again":[
			["How’s the strip holding up?","It’s bright enough to read by.","What are you reading?","The ferry timetable."],
			["I can see you from the market.","I can see my back in the rain.","Good as a rear light?","A little like a second moon."]],
		"title":"Rear lights",
		"talk":["Put this strip down your back.","Will I glow in the dark?","For three hours after sunset.","And if I stay out all night?"],
		"offers":[
			["Recharge it by the ferry","Stand by the lamp. Give the captain a wave when you’re done.","He’s bright enough to read by. The captain wants a whole roll.","A boat followed me all the way to the bend."],
			["Stitch on a second strip","I’ll sew one to the inside. Turn your coat round at midnight.","The first reversible riding jacket with two completely different backs.","The inside’s got a little moon on it. I’m wearing it that way all day."]],
	},
}
