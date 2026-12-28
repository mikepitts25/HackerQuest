# HackerQuest · Night Line

Train Nine went under the bay twelve years ago. Tonight the ticket machine in the Plaza is printing again.

A single-player, offline, portrait RPG in Godot. Trace signals, take jobs, read your rivals’ next moves and decide which voices to bring home. The terminal, jobs and network names belong to the fiction. Gameplay never needs a real account or a connection to a target.

[Open the visual comparison](docs/night-line/compare.html) · [Read the design review](docs/night-line/assessment.md) · [Design brief](docs/night-line/design.md) · [Artwork and voices](docs/night-line/art.md)

## Play

* **TestFlight** — [Version 1.0.0 (3)](docs/qa/testflight-1.0.0-3/README.md) is available to Internal iPhone Testing. Update in place to keep your saves.
* **From source** — Open `project.godot` with Godot 4.7.2 and run the main scene. The project still declares 4.6 compatibility. The tested editor and export templates were 4.7.2. Running from the project uses the ordinary HackerQuest profile. Editor integration add-ons are excluded from the automated checks and Mac playtest.
* **Keep an existing game** — Continue the last operator or choose **New game / Switch operator** and pick an empty slot. The original `user://save.json` is slot one. Slots two and three use `operator_2.json` and `operator_3.json`. Starting over in an occupied slot needs confirmation. Replacement happens on **Enter the Plaza** after a successful write.

## The first ride

Choose **Settings** for captions information, sound levels, reduced motion and a longer escape timer. Then **Answer the call**. Pix needs a working radio link to find out who’s calling from Train Nine. On the [first call](docs/night-line/screens/first-call.png), follow the wires from Pix’s triangle through the diamond relay to the train. Tap the points or drag along the wires, then choose **Open the line**. This call is untimed. You can undo, ask for a hint or start again for free.

After creating your operator, use **Answer relay** beside the train in the Plaza. Go up to the pink wave to save a passenger’s voice or down to the gold dollar sign to sell it. Both routes need the diamond. Check the payout and Heat before sending. You can change routes until you send. Each of the six station decisions is then permanent for that operator.

## Your operator

Start with a handle and background on [Profile](docs/night-line/screens/operator-profile.png). The background gives a perk. Gender is an optional label on your operator card. You can mix any styles.

* **Hair** lets you try [12 cuts](docs/night-line/screens/operator-cuts.png) in 12 colors. Your hat comes off automatically in this tab and goes back on when you leave it.
* **Features** changes your eyes, brows, lashes, facial hair and glasses. **[Makeup](docs/night-line/screens/operator-makeup.png)** adds eye shadow, blush, lipstick, freckles and face markings. Drag the preview to turn, or use the arrows.
* **Style** changes your build, outfit, hat and headphones. **Shuffle** tries a new combination of hair, facial details and headphones. **Undo** takes back one change or an entire shuffle.

Already playing? Open **More → Edit look** to change your appearance for free. You can wear clothes and hats you own. **Save changes** keeps your existing story, handle, background and perks. **Cancel** discards your edits.

## On the street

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

For an iPhone build, follow the [internal TestFlight procedure](docs/IOS_TESTFLIGHT.md). No Mac playtest app is required.

Set `GODOT_BIN` to an executable, for example `/Applications/Godot.app/Contents/MacOS/Godot` on macOS. Run these commands from the repository root.

```sh
export GODOT_BIN="/path/to/godot"
tools/check_night_line.sh
tools/check_night_line.sh --preview
tools/check_night_line.sh --profile
```

* The default suite imports a temporary copy and uses a unique throwaway save directory. It drives five complete campaign paths and tests combat, route finding, economy, character saves, legacy data, failed writes and UI behavior.
* `--preview` includes the default suite and opens rendered game windows on a graphical host. It checks layouts, input, in-game feedback, a full pointer-driven campaign and captures PNGs.
* `--profile` is a separate seven-location run with actual frame intervals. Compare `streets.json` and the images on the same renderer. Missing GPU timings are recorded as null.
* For an optional Mac playtest, `tools/build_night_line_preview.sh` requires a matching Godot macOS export template. It exports into a new directory, checks the signature and both CPU architectures, runs both endings against the exported pack and verifies the ZIP.

Evidence stays in `build/night-line/`. Do not launch an individual save-writing test against a player profile. The release tooling is separate from preview builds.

## Project guide

| Area | Start here |
| --- | --- |
| Story, payouts and consequences | [Line](scripts/nightline/line.gd), [Circuit](scripts/nightline/circuit.gd), [Transmission](scripts/nightline/transmission.gd) |
| Operator creation and editing | [Creator](scripts/ui/char_creation.gd), [Appearance](scripts/nightline/appearance.gd), [Player model](scripts/nightline/operator.gd) |
| City, movement and direction | [Main scene](scripts/iso/main_3d.gd), [Journey](scripts/nightline/journey.gd), [Footpath](scripts/nightline/footpath.gd) |
| Rivals and progression | [Combat session](scripts/combat/combat_session.gd), [Showdown](scripts/nightline/showdown.gd), [Work](scripts/work_system.gd) |
| Passenger scenes and restoration | [Carriage](scripts/nightline/carriage.gd), [Lost property](scripts/nightline/lost_property.gd), [Construction](scripts/nightline/construction.gd) |
| Persistence | [GameState](scripts/game_state.gd), [Save validation](scripts/save_schema.gd) |
| UI and audio | [Navigation](scripts/ui/navigation.gd), [UI theme](scripts/ui/ui_theme.gd), [Print](scripts/nightline/print.gd), [Audio](scripts/audio.gd) |
