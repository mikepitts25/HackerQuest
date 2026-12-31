# Return Mail

Train Nine went down twelve years ago. Bea has been keeping the station clock wound ever since. Her luggage count disagrees with the ticket machine by one wet coat.

[![The eight counters, from Bea’s clock to Moss’s reading lamps](streets.jpg)](streets.jpg)

## Start with Bea

Choose **Continue** to keep an existing operator. From a new game, restore power on Platform 4B, finish Pix’s call and answer the Plaza relay. Either outcome opens Bea’s story. In **Quests → Return Mail → Letters**, choose **Room for One**. You can also walk straight to the clock in the Plaza.

1. Ask Bea why the clock sells tickets. Agree to help.
2. Follow the address to Gus. Choose which part of the trip to reconstruct. Gus also has a different encounter each night. You can do both.
3. At the clock, seat the ten riders without splitting up a group. You can leave a puzzle half finished. **Reset** only clears the current puzzle.
4. Listen to the discovery or read the caption. Preview both replies, then confirm one. Revisit the clock and see what the district did with your choice.

The voice or fare on a ticket stays final. The people on shore remember what you did. A sent letter also leaves a line on the original passenger’s seat in the ending.

[![The journal, the shadow theatre, a rescue search and a film splice](stories.jpg)](stories.jpg)

## Where to go next

| Address | People | Local story | What you do | Record |
| --- | --- | --- | --- | --- |
| Plaza | Bea and Gus | Room for One | Balance the hill trams | Turnstiles |
| Market | Min and Asha | Sun in Steam | Rebuild Jun’s shadow play | Red Envelopes |
| Underpass | Rafi and Tilda | The Other Train | Locate the other carriage by sound and distance | Undertow |
| Corp Row | Vera and Pip | Paper Wings | Check Sol’s bills against the service dates | Carbon Copy |
| Darknet Cafe | Kiko and Leon | Four Seconds | Align the strips of Ren’s film | Phosphor |
| Drowned Quarter | Alma and Nell | Window Seat | Pilot the launch for Pix’s family | Float Lights |
| Platform 4B | Stamp and Ida | No Fixed Address | Sort the six letters at home | Postmark |
| Axiom Datacenter | Moss and Hex | The Borrowers | Relight the reading lamps | Cold Storage |
| Low Tide | Clove and the club crew | [The B-side](../low-tide/README.md#the-b-side) | Work the mixer and meet the master of ceremonies | Afterimage |
| Kite Pier | Noor and the rooftop crew | [The B-side](../low-tide/README.md#the-b-side) | Raise the kite and meet the astronomer | Skywire |

The first six cases open when you answer the matching relay. Axiom’s case also opens from Sol’s ticket. Travel through the physical datacenter doors on Corp Row. The home letter opens once you have **sent** the six passenger replies. Ida calls through Stamp at the night post.

**Track on HUD** keeps your place between districts. A paid job keeps priority until it’s finished. The journal always lets you visit an address directly, subject to the usual district and boss gates. Replay the machines for practice after sending a letter. The fee and XP are paid once.

## Tonight and Crew

* **Tonight** lists one encounter per location. The object at each counter is the one you’ll hear about. Each district shuffles its own four stories, with no immediate repeat between decks. You can leave, reload or sleep. Only a new day changes the selection. Check the cost and reward on each response. One response is always free.
* **Crew** lets you invite Bea, Min, Rafi, Vera, Kiko, Alma or Moss after their letter. They meet you away from their home address. Each has a conversation for every map. An active walking friend can help on an encounter once per day. Switching friends won’t refill that benefit.
* **Photo album** suggests a visitor for each stop. Bring the two people together and choose a moment to keep. The pictures go up over Stamp’s postbox at home. Find all ten for a last picture from Pix. Check the invitation when it would change your radio partner.

[![Three meetings on the same operator’s journey](portraits.jpg)](portraits.jpg)

## The old postboxes

Find a brass bell on Null’s trail and send the matching letter, in either order. The empty mailbox becomes a wind-up stage. Choose **Read** on a sent letter for directions. At Axiom, read the last page at the mainframe after helping Moss. The seven little performances each have two editions. Advance at your own pace, or leave and play them again for free.

[![Seven music boxes and the night post on Platform 4B](promenade.jpg)](promenade.jpg)

The city keeps its night shift, moving through dusk and blue hour. The existing Daybreak option remains available. The stage shows follow the record. Reduce motion holds a still pose and changes it when you advance. The older records remain on the jukebox.

[Art sheets, original production briefs and recording notes](sources.md)

## Checks

Use the project’s [isolated test commands](../../../README.md). Never point a save-writing test at a player profile.

| Check | Coverage |
| --- | --- |
| `shore_rules_test` and `shore_solver` | Independent puzzle solutions, alternate leads, persistence, failed writes, reward amounts and daily boundaries |
| `shore_play_test` and `shore_input_test` | The Plaza relay handoff, the eight routes, mid-case reloads, real controls and input focus |
| `shore_street_test` and `shore_windows_test` | Street picking, all the evening miniatures, playable discoveries, the photo rack and still poses |
| `shore_views_test` and `shore_stage_test` | Three portrait aspect ratios, extra insets, longer text, mute, camera rotation, music and encore controls |
| `shore_album_test` and `shore_postscript_test` | Meetings, picture choices, both bell orders, all seven performances and return to the street |
| `shore_mix_test` | Real-time loop boundaries at all ten locations, spoken captions, gain recovery and mute |
| `tools/check_tide_upgrade.py` | Reopen three synthetic slots each from the archived build 5 and 6 packs, then make progress and reopen again |

The automated checks use a Mac and isolated profiles. They do not measure handheld frame pacing, speaker balance, phone interruptions or thermal behavior.

## Matched street views

Build 6 → Return Mail. Both runs used the same Godot 4.7.2 mobile renderer on an M2 Max, the same saved conditions, street seed, camera positions and 720 × 1280 viewport. The build 6 comparison ran the earlier committed game files with the ten-view driver. Measurements cover 180 frames after 90 warm-up frames per view. The camera positions match exactly. Values are medians except the p95 frame interval. GPU timing was unavailable.

| Location | Draw calls | Primitives | Viewport CPU, ms | Frame p95, ms | Video memory, MiB |
| --- | ---: | ---: | ---: | ---: | ---: |
| Platform 4B | 100 → 115 | 63,800 → 70,655 | 0.40 → 0.17 | 13.97 → 13.68 | 197.9 → 197.9 |
| Plaza | 232 → 244 | 121,184 → 129,028 | 0.35 → 0.43 | 13.89 → 13.97 | 229.3 → 229.4 |
| Market | 204 → 204 | 78,942 → 78,942 | 0.36 → 0.42 | 14.00 → 18.54 | 235.2 → 235.4 |
| Underpass | 292 → 315 | 134,382 → 165,072 | 0.33 → 0.44 | 14.40 → 13.51 | 235.8 → 235.9 |
| Corp Row | 203 → 235 | 111,424 → 118,394 | 0.35 → 0.34 | 14.85 → 17.39 | 236.3 → 236.6 |
| Darknet Cafe | 223 → 251 | 97,906 → 117,790 | 0.27 → 0.36 | 14.20 → 14.07 | 238.1 → 238.4 |
| Drowned Quarter | 146 → 198 | 60,714 → 82,238 | 0.43 → 0.27 | 14.71 → 14.12 | 239.3 → 239.2 |
| Axiom Datacenter | 106 → 147 | 25,276 → 66,454 | 0.45 → 0.60 | 14.32 → 13.44 | 240.4 → 241.3 |
| Low Tide | 220 → 245 | 92,506 → 102,700 | 0.57 → 0.78 | 14.32 → 12.76 | 239.4 → 239.3 |
| Kite Pier | 159 → 179 | 161,908 → 168,510 | 0.41 → 0.30 | 14.96 → 14.70 | 239.4 → 240.3 |

Additional people, moving props and lit cabinets cost geometry and submissions. In a first pass the five new illustration sheets occupied about 32 MiB even before a player opened the journal. Loading a sheet while its cards or photos are visible kept the extra memory below 1 MiB in all ten street samples. Opening a full album or hanging pictures at home can still load those textures. The interval includes background workload and presentation. For example, the Market sample keeps the same draw and primitive counts but has a longer frame interval. These are individual locations, with the player standing still. The figures cannot predict device or combat performance.
