# HackerQuest · Design review

**Decision — keep the city and rebuild the game around Train Nine.** The most interesting thing in the original was a machine under the bay that had started to sound human. The least interesting thing was what I had to do to get there.

The decisive question for this redesign was whether the player would still care about a choice seven fights later. My test case was the conductor. In the Plaza I can hear Mara’s last announcement or sell her recording to afford a laptop. When I finally step inside the train I can point to the seat that decision changed.

[Compare 16 scenes](compare.html) · [Read the original design brief](design.md) · [Inspect the measurements](measurements.json) · [See the artwork and voice sources](art.md)

<table>
<tr><th>At the original home spawn</th><th>The same place in Night Line</th><th>First playable call</th></tr>
<tr><td><img width="245" src="screens/home-old.png" alt="The original dark apartment and floating prompts"></td><td><img width="245" src="screens/home.png" alt="Windows, warm interior lights and a bed in the new apartment"></td><td><img width="245" src="screens/open.png" alt="Pix calls while a short circuit waits for the player"></td></tr>
</table>

## What was worth saving

I ran the game at `6f7a02e` and the revised game in separate profiles. The existing city had usable spatial relationships, recognizable recurring characters, actual costs, a persistent operator, an animated rig and enough of a working economy for different approaches. Starting over would have thrown away that investment and made old saves a much bigger problem. The original fiction about R10T and the Trunk had room for a mystery that a player could solve by doing something.

The weak point was the sequence of demands. Pick from text descriptions of clothes. Read about rent. Find employment. Buy access to a computer. Learn a second interface. Many actions paid out by a roll or through a list. A person could play correctly for quite a while without encountering the most interesting idea. The hero was small, the surrounding blocks had similar silhouettes and the first boss’s black combat log made it hard to separate a bad decision from bad luck.

I would keep this a finite, offline adventure for players who enjoy short logic puzzles and tactical RPGs. A command line is a welcome extra for some players. A new player should be able to finish the story with one thumb and no technical vocabulary.

## Design decisions

| Area | Finding and change | What I would watch in a playtest |
| --- | --- | --- |
| First minute | A debt notice gave me a problem but nobody to care about. Pix now calls before setup. A single untimed board teaches the line, then a second voice gives the mystery a personal stake. | Do players try the first wire on their own? Can they explain why Pix cares? |
| Identity | The original picker hid the result of a choice. A turntable shows the actual rig, headphones, bag, skin, outfit and hat. Four backgrounds disclose their starting advantages. | Do people recognize the operator when the camera pulls back? |
| Core skill | Instead of waiting on every roll, plan a continuous route through diamonds, hazards, one-way links and paired gates. Undo or switch which outcome a hint pursues. Rewards and danger are visible before Send. | Make sure a hint reveals a move without taking over the rest of the board. |
| Agency | The same station permits two incompatible outcomes. A voice gives permanent health and a person to hear again. A fare adds money and Heat and leaves an empty seat. A decision matters in the journal, dialogue, final encounter and ending. | Does someone who sells a voice understand the loss before committing? |
| Place and movement | Generic dark streets and a bridge that covered the player made errands tiring. The Plaza train, market tree, pump station, registry, monitor wall and flooded pier orient the player. A projected district map previews the actual walk. | Check whether people can leave the route, explore, and get back without opening three menus. |
| Pacing | The foreground goal follows the live task. The first broadcast puts a starter deck in the bag. In the common voice opening, one small repair job covers the shortfall for a laptop. The optional career survives. | Time the first purchase and first rival. Count unnecessary trips between the desk, shop and bed. |
| Combat | A move has a forecast, a visible result and a next threat. Timing Catch and holding a charged Surge are decisions. Opponents alter the value of those moves. | Listen for an explanation of the next two turns. A player copying the advice forever is a weak result. |
| Stakes and failure | A tutorial defeat used to send the player away with little help. Byte Bully now permits an immediate rematch, keeps cash and data safe and explains a specific missed move. Consumables stay spent. Later fights show their actual stakes. | After a loss, can the player name a change to their plan? |
| Optional work | Eighteen sources offer fieldwork. The offer shows the terms, and the journal can track the task. The desk exposes a skill route and an optional roll. Food, gear and upgrades show what changes. | Check if job steps feel like work worth choosing after a laptop is affordable. |
| Workbench | A job begins with a request from a neighbor. Match cables to their endpoints, balance gauges or restore a recording. Every one of the 36 jobs has an opening and a reply. Returning operators can finish jobs accepted under the previous rules. | Can a player tell what each control will do before spending effort? |
| Shopping | The shop shows the change to this operator’s stats. A turntable lets the player try on clothes. A purchase and equipping the result are distinct actions. | Check whether a new buyer can equip a first upgrade without buying twice. |
| Risk | High Heat creates a timed chase. Travel keeps residual Heat or a player can review a fight. Reading the risk, resolving a duel and reading a hot delivery are protected from the timer. | Confirm that the player understands the safe exit and the possible loss before the wager. |
| Discovery | The direct route intentionally omits hidden bells. Listening gives distance and bearing as well as a sound. Null’s letters respond to each station choice. The cat and conductor’s cap are attainable through exploration. | Watch for a player who finds a second bell without being told to look. |
| Narrative rhythm | At the café, match paired recollections to physical keepsakes. The corresponding chairs empty. The late game asks who is paying to keep the voices alive. The final car lets the player linger and listen before opening the doors. | Does the reveal change how someone interprets an earlier fare? |
| Return play | The three local operators permit different backgrounds and moral choices. After the story, six physical construction projects, six switchboards, the bell trail and an optional daylight city give a reason to return. | Are players curious about the places they helped? Is the wiring enjoyable even when they can afford a crew? |
| Art | Ink-blue streets, brass ticket punches, wet light, the yellow coat, red train and jellyfish recur from the poster to the pier. The 3D people echo the painted portraits. The 3D assets were built and dressed in Godot to keep the existing rig and camera. | Check small faces, busy paths, dark water and legibility in daylight on a phone. |
| Sound | The game keeps its existing music. Eleven spoken takes, captions, rain, a ticket machine, links, catches and reward sounds separate overlapping events. Music dips under speech. A voice animates only its speaker. | Listen on a small speaker as well as headphones. Confirm that quiet speech survives the music returning and that repeated sounds do not tire the ear. |
| Controls and access | Settings are reachable before the first call. Motion reduction, an extended escape timer, separate audio levels, captions, board hints and keyboard or gamepad focus paths support different ways to play. | Test one-handed reach, actual assistive technology and a physical controller. Current content is English. |
| Business model | The story gives meaning to scarce money. Selling credits or rerolls would undermine the central choice. Keep the game playable offline and avoid real-time recharge, streak pressure, paid power and pop-up adverts. | No store, audience research or price test was part of this pass. |

## Why the first fare matters

<table>
<tr><th>Take the fare</th><th>Keep the voice</th><th>See the next threat</th></tr>
<tr><td><img width="245" src="screens/choice-old.png" alt="A single printed ticket rests on a vacant bench"></td><td><img width="245" src="screens/choice.png" alt="Mara is holding her ticket punch in the carriage"></td><td><img width="245" src="screens/duel.png" alt="Byte Bully and the next two moves above the player's controls"></td></tr>
</table>

A new operator has $15. The first station pays $42 either way. Keeping Mara leaves $57 and adds two maximum HP. Selling her voice adds $65, taking the balance to $122, enough to buy the $100 laptop immediately. The fare also adds 15 base Heat before modifiers. The paired close-ups above use the same high-reputation test fixture so the displayed Heat can be higher. The choice is irreversible per operator. Walking away from a board before sending is safe.

Across the six stations, selling every ticket adds $7,025 in direct bonuses. Keeping all six adds 12 maximum HP. The last boss reads two tickets with each Surge. A voice restores up to two HP and a fare adds three damage. Six independent decisions produce 64 possible seating plans. The story has three broad conclusions with an additional distinction for Lio in the mixed ending. There are no claims of 64 separate endings.

The economy has two pressure points. Reputation jumps after the fourth stop, and Oracle’s last job can inject a great deal of cash quickly. Restoration gives the cash a purpose. Wiring all six stations yourself costs $29,100 in parts. Hiring a crew for all six costs $47,780. Solved boards stay solved while you earn the money. The first repair adds HP, then later projects change energy, cooling, CPU, combat charge and the look of the shoreline. The reward for restoring everything is a conductor’s coat.

**Remaining balance risk.** An informed Face can finish in one game day. Several efficient runs end with enough money to pay for most of the restoration work, even after buying gear. That is a short campaign with optional depth. I would test the dramatic spacing and usefulness of the late economy before adding more rank thresholds, forced sleeps or higher prices. An in-game day says nothing about minutes of human play.

## Balance and fairness

In the original build, repeating the basic attack against Byte Bully won **0 of 1,000** seeded fights with 3 attack, 3 defense, 34 HP and 5% critical chance. The same approach with another two attack also won zero. That demonstrates that the apparent simplest strategy was a trap. It doesn’t establish that the original boss was unbeatable. The design failure was how little the screen did to teach a better strategy.

The new system shows a move before it lands. Strike gains one charge. Catch reduces most incoming damage and gains charge, with a cooldown that rules out repeating it. A full Surge cancels a reply. The boss can create a special opportunity, such as hijacking a Lock, stealing an enemy repair, or setting up an enhanced Strike. At the pier a player can fight Deep Marrow separately to remove him from R10T’s gauntlet.

The [duel tests](../../tests/duel_test.gd) run 21 combinations of opponents and equipment with three policies and 1,000 seeds per policy. These are wins per 1,000 simulations. All use the same underlying combat rules as play.

| Opponent | Attack / defense / HP | Only Strike | Strike and spend charge | Read the intent |
| --- | --- | ---: | ---: | ---: |
| Byte Bully, first fare | 3 / 0 / 24 | 0 | 321 | 996 |
| Byte Bully, first voice | 3 / 0 / 26 | 0 | 321 | 997 |
| Byte Bully, original comparison gear | 3 / 3 / 34 | 33 | 999 | 1,000 |
| Packet Jackal | 6 / 3 / 30 | 0 | 620 | 965 |
| ICE Barron, light armor | 12 / 3 / 39 | 0 | 0 | 620 |
| R10T rematch, light armor | 19 / 7 / 52 | 0 | 0 | 376 |
| R10T rematch, prepared | 19 / 13 / 83 | 0 | 152 | 964 |
| Trunk, all fares | 21 / 13 / 73 | 0 | 122 | 932 |
| Trunk, alternating | 21 / 13 / 79 | 0 | 221 | 962 |
| Trunk, all voices | 21 / 13 / 85 | 0 | 349 | 980 |

The middle policy wins with Strike when possible and spends a full charge immediately. The last policy also recognizes defensive opportunities, critical hits and lethal replies. It can read the simulation’s exposed values perfectly. Humans won’t. The gap says that the tools matter and that a missed lesson is expensive. Watch for beginners who keep Striking after two losses. If that happens, make the first Catch easier to understand before changing enemy HP.

## A reason to come back to the arcade

The fifth station had cabinets, a combat perk and no game. **One Credit** lets players take on six opponents with the same borrowed rig. Health carries across rounds. Overdrive and Plating pay off in later fights. A Spare Cell is worth up to 16 HP now and a second charge in the next round. The Star Bomber is an appearance reward. A loss spends no campaign resources.

The cabinet saves the deck and the actual moves. If you return to chase your best score, the same deck replays and each cleared round shows where you stood last time. Clearing a round earns 1,000 points. A loss also counts the fraction of the last opponent’s health removed. Victory adds five points per HP left and ten per move saved below 60.

In [250 seeded decks per policy](../../tests/arcade_test.gd), Strike alone and Strike with an immediate Surge both cleared zero. Reading attacks and repeatedly choosing the same upgrade cleared 141 with Overdrive, 111 with Plating and 184 with Spare Cell. Switching upgrades based on health and round cleared 248. This is a comparison of scripted players. A blind playtest should establish whether real players learn when to use Catch and find a second build they enjoy.

## How I checked the game

| Check | Observation | Boundary |
| --- | --- | --- |
| Campaign | Pointer input from the title through creation, six decisions, progression, the café, ten duels on the full voice route, the last carriage and a save reload. Coder took both extremes. Runner and Face took opposite mixed routes. Scrapper collected fares. | Automated play uses informed routing, gear and tactics. These runs don’t predict time to finish, human win rate or enjoyment. |
| Puzzle coverage | One introduction, six story stations and 12 desk boards in eight orientations give 103 tested layouts. Both choices on all applicable layouts give 205 playable routes. Eight desk jobs have a cooler detour with extra links. | Rotations are variations of a job. They are not 96 independent puzzle designs. |
| Movement | 54 public interaction targets and 57 job stages were approached using the real movement system. A separate walking-map pass checked previews and actual arrival in all seven areas. A passing worker was forced to overlap the counter. | Crowds and pathfinding can interact in other configurations. |
| Jobs and shop | 2,304 seeded instrument puzzles, six blocked writes, item comparisons against a staged profile and wardrobe previews. The arcade test used the receipt, Quests and the physical cabinet. It interrupted one win at the prize counter, retried once and checked the next loss after reload. | Seed coverage establishes legal solutions. It cannot say which instructions a first-time player understands. |
| Interface | Compact, tall and tablet portrait windows, long names, expanded sample copy, keyboard and synthetic gamepad navigation, nested modal focus, pressed and disabled states, hints, error feedback, muted audio and reduced motion. | The supported game orientation is portrait. Landscape testing concerns the offline comparison page. No full translation, hardware gamepad or certified screen-reader audit. |
| Consequences | Twelve separate passenger or ticket shots, mixed and empty final cars, original voice playback, alternate sign-offs, bells, station payments, rested benefits and a chase won, lost or left. | A short recording and screenshots show presentation. They cannot establish personal impact or fatigue over a whole play session. |
| Persistence | An original save fixture, a partially complete paid job, three distinct slots, changed files, bad data, stale confirmations, repeated rewards and forced save failures. Reward staging was checked before and after retry. | Only covered paths have those guarantees. Avoid claiming total protection against hardware failure, OS eviction or arbitrary corruption. |

### Rendering cost

I used the mobile renderer on an Apple M2 Max with Metal at 720 × 1280 in Godot 4.7.2. Each scene warmed up for 90 frames and then ran for 180 frames. The table shows medians for one pass of the original and the measured revision. Both use the same requested world positions, the build’s own gameplay camera and active street characters. The Corp Row collider moves the avatar about 19 cm between versions. Live crowds make repeated runs differ. [The raw measurements](measurements.json) include actual positions and 95th percentiles.

| View | Original calls | Revised calls | Original primitives | Revised primitives | Revised median frame interval |
| --- | ---: | ---: | ---: | ---: | ---: |
| Home | 150 | 128 | 8,258 | 45,276 | 8.34 ms |
| Plaza | 148 | 174 | 9,320 | 81,642 | 8.34 ms |
| Market | 213 | 199 | 10,538 | 47,400 | 8.34 ms |
| Underpass | 176 | 215 | 13,680 | 71,286 | 8.37 ms |
| Corp Row | 174 | 181 | 8,668 | 72,166 | 8.34 ms |
| Darknet Café | 184 | 241 | 8,920 | 72,066 | 8.33 ms |
| Drowned Quarter | 115 | 140 | 6,716 | 53,214 | 8.32 ms |

The art adds geometry. The highest median video-memory reading along this route rose from 170.4 to 191.2 MiB. The roughly 8.3 ms presentation intervals are near the desktop display cadence. The engine reported zero for GPU time on this setup. I recorded it as unavailable. These results cannot forecast iPhone frame rate, sustained thermals or battery cost.

I separately held the café camera and crowd still while isolating the cost of the operator, ticket machine, monitors and booths. Combining rigid parts cut that frame from 243 to 197 draw calls without changing its 55,846 primitives. The new booth states took the result to 169 calls and 59,890 primitives. Animated joints, facial details, interactive lights and the status of each booth remain independent. That frozen comparison is deliberately separate from the live-crowd row above. Rain is now a single shader-driven mesh. The earlier redesign drew thousands of rain objects.

The profiler is available through `tools/check_night_line.sh --profile`. The [implementation](../../tests/street_profile.gd) records counters, actual frame intervals and pictures together. Relevant engine references include [frame counters](https://docs.godotengine.org/en/4.7/classes/class_performance.html), [MultiMesh](https://docs.godotengine.org/en/4.7/classes/class_multimesh.html) and [Camera3D](https://docs.godotengine.org/en/4.7/classes/class_camera3d.html).

## Before a public release

**The next design gate is a blind playtest.** I would recruit eight first-time players, half familiar with puzzle RPGs and half unfamiliar. Split the sessions across compact and large phones. Let the player choose an operator, leave the sound at a comfortable level and play without an explanation. With consent, record time to first move, first send, purchase, first rematch and any intervention. Use a separate save per player. Never record private screen content or personal account data.

1. Can at least seven of eight connect the first train without help? Ask them to describe what the two ticket paths do before pressing Send. Treat an accidental permanent choice as a blocking defect.
2. Do at least six find a way to acquire and equip the first rig on their own? Count dead ends, unnecessary menus and unintentional purchases. Check the fare path and the one-job route separately.
3. By the second try, can six explain what Catch and Surge will do and why the next hit matters? Note which instruction was missed. Record how often one routine solves a rival without thought.
4. After the first rival, give them a chance to stop. Ask what they expect to find on the next train and why they would continue. For players who return, check whether they remember a passenger’s name, a place and their reason for keeping or selling a voice.
5. On a later save, let them find the café, resolve one lost item and enter the last car. Ask what changed because of their actions. Observe the first station they choose to restore, if any.

Those numbers are proposed decision thresholds. No human results have been collected. The biggest remaining risks are small text on an actual device, repetition across the middle of the route, the value of late cash and how much the HUD tells a player who would enjoy discovering a solution.

**Device and product gate.** Exercise iOS on physical hardware with a notch and home indicator, the smallest supported phone and an iPad. Check interruptions, thermal stability, memory pressure, audio routing, touch accuracy and assistive-technology behavior in the longest scenes. Test a real controller and use VoiceOver with someone who relies on it. Audit rights and credits for inherited assets, music and generated media before distribution. The local playtest is separate from authentication, production signing, TestFlight, store review and public release.
