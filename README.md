# HackerQuest · Night Line

Train Nine went under the bay twelve years ago. Tonight the ticket machine in the Plaza is printing again.

A single-player, offline, portrait RPG in Godot. Trace signals, take jobs, read your rivals’ next moves and decide which voices to bring home. The terminal, jobs and network names belong to the fiction. Gameplay never needs a real account or a connection to a target.

[Open the visual comparison](docs/night-line/compare.html) · [Read the design review](docs/night-line/assessment.md) · [Design brief](docs/night-line/design.md) · [Artwork and voices](docs/night-line/art.md)

## Play

* **TestFlight** — Version 1.0.0 (2) is the Night Line candidate for the existing Internal iPhone Testing group. The [delivery procedure](docs/IOS_TESTFLIGHT.md) explains how to verify its status.
* **Mac playtest** — Open the newest `HackerQuest Night Line.app` in the local `build/night-line/mac.*` output. This ad hoc signed build uses its own profile in `~/Library/Application Support/HackerQuest-Night-Line-Preview`. Preview builds share that folder. There is no App Store or TestFlight install step.
* **From source** — Open `project.godot` with Godot 4.7.2 and run the main scene. The project still declares 4.6 compatibility. The tested editor and export templates were 4.7.2. Running from the project uses the ordinary HackerQuest profile. Editor integration add-ons are excluded from the automated checks and Mac playtest.
* **Keep an existing game** — Continue the last operator or choose **New game / Switch operator** and pick an empty slot. The original `user://save.json` is slot one. Slots two and three use `operator_2.json` and `operator_3.json`. Starting over in an occupied slot needs confirmation. Replacement happens on **Enter the Plaza** after a successful write.

## The first ride

Choose **Settings** for captions information, sound levels, reduced motion and a longer escape timer. Then **Answer the call**. Start at the lit triangle and tap or drag along wires through every diamond to the train. Undo and hints are free. The first call is practice.

After you choose an operator, use **Answer relay** beside the train. Listen to Pix and pick a route. Check the payout, Heat and consequence before sending. Each of the six station decisions is permanent for that operator.

The gold button above the street leads to the current objective. **Map → Local map** previews the walk before you set off. Tap the street to move, use the stick, or choose another destination. **Quests** keeps your case history, job tracker and unlocked side stories. At home, the desk and bed show the effect of spending resources or ending a shift.

**Patch** offers a first shift. Read the customer’s note, check the fee and connect cables, balance a dial or restore a recording. The pawn shop lets you compare the effect of each item on your current build. Try on an outfit and rotate the preview before you buy it.

Reopen the fifth station to unlock **One Credit**. Tap the cabinets or choose the game in Quests. Clear six rounds with one health bar, pick an upgrade after each win and earn the Star Bomber. You can save a run or race your own best tape on the same deck. Your campaign resources stay untouched.

| Control | Touch or mouse | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Move | Stick or tap the street | WASD or arrows | Left stick |
| Interact | Context button | E or Space | A |
| Browse menus | Tap a control | Tab, Shift-Tab or arrows | D-pad or shoulders |
| Confirm or return | Tap a choice or Back | Enter or Escape | A or B |
| Trace a route | Tap points or drag | Arrows, Backspace to undo | D-pad, shoulders for tools |

## Verify or build

Set `GODOT_BIN` to an executable, for example `/Applications/Godot.app/Contents/MacOS/Godot` on macOS. Run these commands from the repository root.

```sh
export GODOT_BIN="/path/to/godot"
tools/check_night_line.sh
tools/check_night_line.sh --preview
tools/check_night_line.sh --profile
tools/build_night_line_preview.sh
```

* The default suite imports a temporary copy and uses a unique throwaway save directory. It drives five complete campaign paths and tests combat, route finding, economy, character saves, legacy data, failed writes and UI behavior.
* `--preview` includes the default suite and opens rendered game windows on a graphical host. It checks layouts, input, in-game feedback, a full pointer-driven campaign and captures PNGs.
* `--profile` is a separate seven-location run with actual frame intervals. Compare `streets.json` and the images on the same renderer. Missing GPU timings are recorded as null.
* The Mac build script requires a matching Godot macOS export template. It exports the working tree into a new directory, includes the font license, checks the signature and both CPU architectures, launches the executable, runs both ending extremes against the exported pack and verifies the zip.

Evidence stays in `build/night-line/`. Do not launch an individual save-writing test against a player profile. The release tooling is separate from preview builds.

## Project guide

| Area | Start here |
| --- | --- |
| Story, payouts and consequences | [Line](scripts/nightline/line.gd), [Circuit](scripts/nightline/circuit.gd), [Transmission](scripts/nightline/transmission.gd) |
| City, movement and direction | [Main scene](scripts/iso/main_3d.gd), [Journey](scripts/nightline/journey.gd), [Footpath](scripts/nightline/footpath.gd) |
| Rivals and progression | [Combat session](scripts/combat/combat_session.gd), [Showdown](scripts/nightline/showdown.gd), [Work](scripts/work_system.gd) |
| Passenger scenes and restoration | [Carriage](scripts/nightline/carriage.gd), [Lost property](scripts/nightline/lost_property.gd), [Construction](scripts/nightline/construction.gd) |
| Persistence | [GameState](scripts/game_state.gd), [Save validation](scripts/save_schema.gd) |
| UI and audio | [Navigation](scripts/ui/navigation.gd), [UI theme](scripts/ui/ui_theme.gd), [Print](scripts/nightline/print.gd), [Audio](scripts/audio.gd) |
