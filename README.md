# HackerQuest · Night Line

Train Nine went under the bay twelve years ago. Tonight the ticket machine in the Plaza is printing again.

A single-player, offline, portrait RPG in Godot. Repair damaged files, rebuild calls, read your rivals’ next moves and decide which voices to bring home. The terminal, jobs and network names belong to the fiction. Gameplay never needs a real account or a connection to a target.

[![Night Line title, character creator and Plaza](docs/night-line/neon/preview.jpg)](docs/night-line/neon/README.md)

[Compare 12 screens before and after the redesign](docs/night-line/neon/index.html) · [Interface guide and checks](docs/night-line/neon/README.md)

[See the hacking puzzles in game](docs/night-line/patches/README.md) · [Earlier visual comparison](docs/night-line/compare.html) · [Read the design review](docs/night-line/assessment.md) · [Design brief](docs/night-line/design.md) · [Artwork and voices](docs/night-line/art.md)

[Low Tide and Kite Pier](docs/night-line/low-tide/README.md) add two stops, original music, a new crew and two linked stories. Look for the club on the west side of the Plaza, near Paz’s charging rack.

[Return Mail](docs/night-line/return-mail/README.md) follows the people left on shore. Answer the Plaza relay and open **Quests → Return Mail → Letters → Room for One**. Both ticket choices start a story. Check **Tonight** for a new encounter at each stop after you sleep.

[Night Bus](docs/night-line/night-bus/README.md) follows sixteen regulars between eight public stops. Visit them at work, settle an argument and ride along to hear what happened. Your crew can punch guest passes, answer calls in **Tonight**, cover a turn in street fights and testify about Train Nine.

## Play

* **TestFlight** — [Version 1.0.0 (8)](docs/qa/testflight-1.0.0-8/README.md) is available to Internal iPhone Testing. Update in place and choose **Continue** to resume your operator. In **Quests → Night bus**, meet Oona and Luz in the Plaza on First run.
* **From source** — Open `project.godot` with Godot 4.7.2 and run the main scene. The project still declares 4.6 compatibility. The tested editor and export templates were 4.7.2. Running from the project uses the ordinary HackerQuest profile. Editor integration add-ons are excluded from the automated checks and Mac playtest.
* **Keep an existing game** — Continue the last operator or choose **New game / Switch operator** and pick an empty slot. The original `user://save.json` is slot one. Slots two and three use `operator_2.json` and `operator_3.json`. Starting over in an occupied slot needs confirmation. Replacement happens when you choose **Go home** and the new save succeeds.

## The first ride

Choose **Settings** to adjust audio, reduced motion and escape times. Choose **New game**, create an operator, then select **Go home**. Your last battery has just died on [Platform 4B](docs/night-line/neon/arrival.jpg), the abandoned station where you live.

Tap the repairs bench or **Read the power log**. Compare the [last technician’s tests](docs/night-line/neon/power.jpg), then edit the four digits to power your lamp and radio. Each 1 runs a device. The night supply can run two. **Write signal** changes what lights up. **Hint** gives you a clue. Resetting a tripped breaker keeps your edit. Take your time and retry for free.

When the radio answers, choose one live switch to blink for a single beat. **Menu → Save and return to title** lets you come back mid-call.

Take the stairs and choose **Answer relay** in the Plaza. The ticket printer has a recording trapped in a damaged file. **Save Mara** targets her name. **Sell voice** targets FARE. Tap WRITE commands to fill in the buffer. A dot leaves the old character alone. Hold a command to preview its effect on the buffer and Heat. Slide off it to cancel. Later stations add bit flips, swaps and shifts.

**Run patch** tests your work for free. A failed test shows the first wrong slot. **Undo** removes one command, and tapping a queued command rewinds to just before it. **Hint** works toward your selected target. A successful test opens a review where you can still edit the file. Only the final confirmation saves a voice for 2 permanent HP or sells it for extra cash. Each station decision is permanent for that operator.

## Hacking around the city

* **Signal desk** offers twelve files. Choose **Hack file**, then pick low Heat or full pay. A command marked **!** adds Heat. Extra slots from compatible equipment or a local connection can make room for a quieter solution. The price, reputation and Heat preview change as you edit. Desk files refresh after sleep.
* **Packet recovery** jobs ask you to rebuild a call in sequence. Check the channel and number, skip echoes and watch for channel changes and counters wrapping at 100. You pay the quoted energy and CPU when you start. Retries and resuming are free.
* **City Works** offers six optional repairs. Choose **Debug memory**, hold a bit to see what it changes, and turn every 1 into a 0. **Test boot** checks the repair. Your discount stays saved while you gather cash. You can also hire a crew.

## Your operator

Start with a handle and background on [Profile](docs/night-line/neon/creator.jpg). The background gives a perk. Gender is an optional label on your operator card. You can mix any styles.

* **Hair** lets you try [12 cuts](docs/night-line/neon/hair.jpg) in 12 colors. Your hat comes off automatically in this tab and goes back on when you leave it.
* **Features** changes your eyes, brows, lashes, facial hair and glasses. **[Makeup](docs/night-line/neon/makeup.jpg)** adds eye shadow, blush, lipstick, freckles and face markings. Drag the preview to turn, or use the arrows.
* **Style** changes your build, outfit, hat and headphones. **Shuffle** tries a new combination of hair, facial details and headphones. **Undo** takes back one change or an entire shuffle.

Already playing? Open **More → Edit look** to change your appearance for free. You can wear clothes and hats you own. **Save changes** keeps your existing story, handle, background and perks. **Cancel** discards your edits.

## On the street

The gold button above the street leads to the current objective. **Map → Local map** previews the walk before you set off. Tap the street to move, use the stick, or choose another destination. **Quests** keeps your case history, job tracker and unlocked side stories. At home, the desk and bed show the effect of spending resources or ending a shift.

Choose **Map → Off the line → Low Tide** and talk to Rook at the DJ booth. Try **Dance** on the glass floor, or take the lift to the rooftop garden. **Quests → The B-side** keeps your recordings, tonight’s visitors and a **Crew** page where you can bring a partner with you.

Look for the two globe lamps beside Nia’s radio shop in the Plaza. Walk up to the stairs and choose **Down to Platform 4B**. The orange **Repairs** bench lets you clear the platform for free. Visit Nia and Bao for parts that bring the first repair down to $200. The teal **Furnish** cabinet is where you can buy comforts for your stop. [See the station, meet the neighbors and play the jukebox](docs/night-line/undercity/index.html) or [check the repair costs](docs/night-line/undercity/README.md).

**Quests → Find work** lists paid jobs by district, difficulty and fee. Take the two Community dispatch jobs in the Plaza to earn the $100 used laptop at Patch. You can question witnesses, fill orders, repair equipment and piece together recordings at home. Keep three jobs open, track deliveries in **Bag** and check **Quests → Receipts** for customer replies. [See the jobs in action](docs/night-line/jobs/README.md).

The pawn shop lets you compare the effect of each item on your current build. Try on an outfit and rotate the preview before you buy it.

Reopen the fifth station to unlock **One Credit**. Tap the cabinets or choose the game in Quests. Clear six rounds with one health bar, pick an upgrade after each win and earn the Star Bomber. You can save a run or race your own best tape on the same deck. Your campaign resources stay untouched.

| Control | Touch or mouse | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Move | Stick or tap the street | WASD or arrows | Left stick |
| Interact | Context button | E or Space | A |
| Browse menus | Tap a control | Tab, Shift-Tab or arrows | D-pad or shoulders |
| Confirm or return | Tap a choice or Back | Enter or Escape | A or B |
| Edit a patch | Tap a command | Arrows, Enter, Backspace to undo | D-pad, A, shoulders to move between controls |

## Verify or build

For an iPhone build, follow the [internal TestFlight procedure](docs/IOS_TESTFLIGHT.md). No Mac playtest app is required.

Set `GODOT_BIN` to an executable, for example `/Applications/Godot.app/Contents/MacOS/Godot` on macOS. Run these commands from the repository root.

```sh
export GODOT_BIN="/path/to/godot"
tools/check_night_line.sh
tools/check_night_line.sh --preview
tools/check_night_line.sh --profile
```

* The default suite imports a temporary copy and uses a unique throwaway save directory. It drives five complete campaign paths and tests combat, route finding, economy, character saves, legacy data, failed writes and UI behavior.
* `--local-work` runs the focused job checks, including every route and alternative ending, independently solved orders and city interactions. Add `--preview` on a graphical host for screenshots.
* `--preview` includes the default suite and opens rendered game windows on a graphical host. It checks layouts, input, in-game feedback, a full pointer-driven campaign and captures PNGs.
* `--profile` is a separate ten-location run with actual frame intervals. Compare `streets.json` and the images on the same renderer. Missing GPU timings are recorded as null.
* For an optional Mac playtest, `tools/build_night_line_preview.sh` requires a matching Godot macOS export template. It exports into a new directory, checks the signature and both CPU architectures, runs both campaign endings, the club, The B-side and Second Helpings against the exported pack and verifies the ZIP.
* On a Mac, `python3 tools/check_tide_upgrade.py path/to/game.pck` resumes three disposable operators each from builds 5, 6 and 7, then reopens their saves. The [fixtures](tests/fixtures/upgrade/) came from the corresponding signed resource packs. To repeat the entire chain from a retained IPA, add `--ipa path/to/HackerQuest.ipa --from-build 7` or select build 5 or 6. See the [Return Mail checks](docs/night-line/return-mail/README.md#checks).

Evidence stays in `build/night-line/`. Do not launch an individual save-writing test against a player profile. The release tooling is separate from preview builds.

## Project guide

| Area | Start here |
| --- | --- |
| Opening and standby power | [Platform 4B](docs/night-line/first-power/README.md), [Opening](scripts/nightline/first_power.gd), [Signal rules](scripts/nightline/power_signal.gd) |
| Story, payouts and consequences | [Line](scripts/nightline/line.gd), [Files](scripts/nightline/patch_files.gd), [Patch rules](scripts/nightline/patch_program.gd), [Transmission](scripts/nightline/transmission.gd) |
| Local work | [Jobs and contacts](scripts/nightline/job_routes.gd), [Packing and tape editing](scripts/nightline/job_tasks.gd), [City visits](scripts/iso/job_visits.gd), [Job screens](scripts/ui/work_ui.gd) |
| Field instruments and memory repairs | [Packets](scripts/nightline/workbench.gd), [Station RAM](scripts/nightline/memory_bank.gd) |
| Operator creation and editing | [Creator](scripts/ui/char_creation.gd), [Appearance](scripts/nightline/appearance.gd), [Player model](scripts/nightline/operator.gd) |
| City, movement and direction | [Main scene](scripts/iso/main_3d.gd), [Journey](scripts/nightline/journey.gd), [Footpath](scripts/nightline/footpath.gd) |
| Low Tide and Kite Pier | [The B-side](scripts/nightline/tide/story.gd), [Crew](scripts/nightline/tide/company.gd), [Encounters](scripts/nightline/tide/meetings.gd), [Second Helpings](scripts/nightline/tide/kitchen.gd) |
| Night Bus | [Clock and travel](scripts/nightline/bus/service.gd), [Rider meetings](scripts/nightline/bus/exchanges.gd), [Guest passes](scripts/nightline/bus/seats.gd), [Borrowed Weather](scripts/nightline/bus/shelter.gd), [Crew calls](scripts/nightline/shore/crew_calls.gd) |
| Rivals and progression | [Combat session](scripts/combat/combat_session.gd), [Showdown](scripts/nightline/showdown.gd), [Work](scripts/work_system.gd) |
| Passenger scenes and restoration | [Carriage](scripts/nightline/carriage.gd), [Lost property](scripts/nightline/lost_property.gd), [Construction](scripts/nightline/construction.gd) |
| Persistence | [GameState](scripts/game_state.gd), [Save validation](scripts/save_schema.gd) |
| UI and audio | [Navigation](scripts/ui/navigation.gd), [UI theme](scripts/ui/ui_theme.gd), [Print](scripts/nightline/print.gd), [Audio](scripts/audio.gd) |
