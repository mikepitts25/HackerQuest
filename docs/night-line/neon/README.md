# Night Line interface

[Open the before-and-after gallery](index.html) to compare twelve stops in the same playthrough. Choose **Side by side** or **Drag to compare**. In the second view you can focus the divider and use the arrow keys. The **Before** and **After** links open full-size captures. All images and fonts are local.

![Title, operator creator and the Plaza](preview.jpg)

## What to try

* **Turn your operator.** The colored lights on the dial follow your drag. Zoom in and choose a hair color. A check mark and the shade name identify the selection. **More → Edit look** updates the portrait on your operator card when you save.
* **Light up Platform 4B.** The trace above the log shows the live circuit. The line under the four switches previews your edit. Write the signal and [watch the room and the live trace change together](first-signal.jpg).
* **Find a relay.** Gold marks the current objective. The cyan action changes as you approach something you can use. **Map** shows your stop and the next travel requirement. **Local map** previews the walk. **Quests** keeps a ticket with one punch per voice or fare.
* **Read the next hit.** In a duel, check the incoming move and the opponent’s following move above your own health bar. Watch [the three charge segments fill](charge.jpg) as you Strike and Catch.
* **Turn down motion.** Open **Settings → Reduce motion**. The title reflection, panel sweeps and the operator’s idle animation stop. You can still turn the model yourself.

![Burner phone, cooling repair, tape job and pawn shop on a compact phone](side-streets.jpg)

## Source and captures

The [title painting and icon sheet](../art.md#night-signal) share a palette with the [theme](../../../scripts/ui/ui_theme.gd). [Panel drawing](../../../scripts/ui/rail_plate.gd) runs on the control itself. The [icon and signal helpers](../../../scripts/ui/signal_art.gd) keep the art separate from input and the game state.

The gallery compares revision `07a4ccf` with the redesign at 720 × 1280. Each image comes from a running Godot scene at the same step of a scripted route. Rain, ambient movement and animation frames can differ. The four images above come from the project’s compact 360 × 640 checks.

## Verification

Run [the project checks](../../../README.md#verify-or-build) with `--preview` on a graphical host. The scripts use isolated saves. This pass used Godot 4.7.2 with the Mobile renderer on macOS and Metal.

All 72 stages passed, including 32 rendered stages. The test scripts reported 75,379 checks in total, counting repeat coverage in headless and rendered runs. There were zero failures, no engine warnings and 575 PNG captures. Five headless campaigns covered voice, fare and mixed decisions. A rendered campaign reached the last carriage, returned to the city and reloaded the completed journey.

After batching the panel and joystick artwork, the smoke and control tests passed again. A focused repeat of 17 rendered test groups finished with 19,256 checks, 367 screenshots and no failures or engine warnings. This included a complete campaign and reload. The screenshots in this guide and the gallery show the optimized interface.

* [Portrait layouts](../../../tests/portrait_test.gd) request 360 × 640, 393 × 852 and 600 × 800 windows. The Mac rendered the tall window at 392 × 852. [Compare the three Plaza captures](portrait.jpg). [Readability](../../../tests/readability_test.gd) adds simulated top and bottom insets of 118 and 74 logical units, long handles, large counters, longer French sample strings and a captured button press.
* [Control checks](../../../tests/modern_ui_test.gd) cover the icon sheet, labeled navigation, releasing a dragged joystick when a dialog opens and a 4.5 to 1 contrast floor for the tested button styles in normal, hover, pressed and disabled states. [Navigation](../../../tests/navigation_test.gd) drives focus, submit, cancel, modal return and the two signal traces using keyboard and controller events.
* [Operator slots](../../../tests/operators_test.gd) and [appearance editing](../../../tests/operator_style_test.gd) cover a returning player, reduced motion, cancellation, a failed write and a successful retry.
* The [local Mac playtest](../../../tools/build_night_line_preview.sh) uses the separate `HackerQuest-Night-Line-Preview` profile. The universal app passed local signature, native boot and ZIP checks. The [exported pack checks](../../../tools/check_night_line_pack.sh) reported 4,309 passing checks across appearance, both extreme campaigns with reloads, and arcade play.

The game is portrait-only. These checks cover simulated input and layouts. Physical iPhone and iPad touch, VoiceOver, a paired controller, full translation review and on-device frame timing still need device sessions.

## Street rendering cost

The [street profile](../../../tests/street_profile.gd) ran at the same seven positions on an Apple M2 Max using Metal and the Mobile renderer. Each 720 × 1280 view had 90 warm-up frames and 180 measured frames in a hidden window. The [raw measurements](measurements.json) include both runs.

| Location | Original draw calls | Revised draw calls | Original p95 interval | Revised p95 interval |
| --- | ---: | ---: | ---: | ---: |
| Platform 4B | 116 | 99 | 13.90 ms | 13.28 ms |
| Plaza | 249 | 232 | 13.42 ms | 13.06 ms |
| Market | 204 | 187 | 13.85 ms | 13.62 ms |
| Underpass | 296 | 274 | 13.55 ms | 14.04 ms |
| Corp Row | 214 | 197 | 14.26 ms | 14.29 ms |
| Darknet Café | 228 | 211 | 13.76 ms | 14.21 ms |
| Drowned Quarter | 163 | 146 | 13.69 ms | 13.51 ms |

Each ticket draws its fill and trim in one batch. The joystick draws its base and moving knob from the same texture. Across the seven location medians, draw calls fell from 214 to 197, viewport render CPU time changed from 0.288 to 0.243 ms and reported video memory changed from 221.2 to 221.4 MiB.

The p95 column shows the interval within which 95% of the sampled frames arrived. The Mac had other work running and load varied considerably. Individual timings moved in both directions. The engine returned no GPU durations, and phone performance remains unmeasured.
