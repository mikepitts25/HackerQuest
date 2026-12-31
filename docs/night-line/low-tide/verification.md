# Low Tide playtest record

31 December 2026 · Godot 4.7.2 · Mac desktop · Metal mobile renderer

These checks use disposable projects and operators. The [play guide](README.md) explains how to reach each place and play both stories.

## City and story

The main regression run used `tools/check_night_line.sh --preview`. It completed 81 stages including the clean import. The logs contain 83,473 counted assertions, 658 PNG captures, zero failed checks and zero engine diagnostics. The run covered the existing campaigns, 75 stages of local work, 63,000 duel simulations and routing to 100 destinations across nine neighborhoods.

Later changes included the board motor, the desk handover, character spacing and dialogue, the audio clock, lighter plant meshes and the club ensemble. Focused runs covered those changes. The counts below overlap the regression run.

| Check | Result | What it exercises |
| --- | ---: | --- |
| Side story rules | 890 | Both leads, endings, visitor schedules, perk changes, the extra desk slot and draft recovery, bad inputs, write failures, stoves and all nine repeat orders |
| Rendered street and stage | 360 | Entrances, companion placement, boards, moves, guest changes, input locks, restoration, reduced motion, weather and Daybreak |
| Rendered B-side | 603 | Touch input, keyboard and controller events, both routes, puzzle drafts after reload, replayable dialogue, muted play, retry and reward |
| Rendered Second Helpings | 326 | Walk to all three characters, bring Paz, choose either counter first, share one order per shift, reload and return |
| Rendered responsive layouts | 2,359 | Compact 360 × 640, tall 393 × 852 with simulated top and bottom insets, tablet 600 × 800, expanded copy, action bounds and a live resize |
| Rendered desk | 5,657 | Station and desk programs, draft restoration and slot limits across equipment changes |
| Real-time mixer | 30 | Four synchronized channels, two switches while playing, three passes across the lamps and an advancing dance clock |

The dance check projects the moving head, arm and leg bounds into the clear space between the stage controls. It samples eight points per beat for every move with the house pair and with both guests, including the house pair’s 32-beat turn. The travel check also visits with only Paz recruited. The mixer check captured 528,384 sample frames on the Music bus at 44.1 kHz using the dummy driver. The measured patterns were `11111111`, `10111101` and `10101001`. That last pattern matches the visual clue.

## Rendering

![Overhead crowd before and after the costume pass, then the dance close-up before and after reframing](club-comparison.jpg)

These are matched views of the new locations during development. Each pair uses the same camera, operator position and visiting NPCs. Counts are Godot medians over 180 samples after 90 warm-up frames at 720 × 1280 on an M2 Max. The rooftop comparison uses a fixed pose. The two club views also agree with the still captures shown above.

| View | Draw calls before → after | Primitives before → after |
| --- | ---: | ---: |
| Kite Pier with Orla | 158 → 158 | 361,332 → 161,652 |
| Low Tide with Jin | 298 → 220 | 115,482 → 92,506 |
| Solo dance view | 135 → 107 | 81,632 → 62,892 |

The garden uses two shared 20-triangle shapes for small flowers and leaves. The crowd shares five batches of boots, costume parts and lights. Entering the dance view gives the two visible backing dancers their own marks, and each recruited guest can take a place. Leaving puts everyone back. The desktop renderer returned no GPU timing sample. These measurements describe geometry and draw calls only.

## Local exports and upgrade

The iOS preset produced a 72,322,092-byte game data pack from a clean staging directory with 668 source entries. The staging step followed the production exclusions and removed the editor services, using the current working tree. This is unsigned game data. No store version, signing configuration, build number or TestFlight group changed.

The isolated replay in `tools/check_night_line_pack.sh` opened and closed the title, tested operator styling, ran both campaign extremes, visited the arcade and completed both new cases. The iOS game data passed 5,502 checks across the seven counted runs plus the title smoke check. These replays used the Mac Godot runtime.

The [upgrade check](../../../tools/check_tide_upgrade.py) verifies the retained build 5 IPA and the game data inside it against the earlier [delivery record](../../qa/testflight-1.0.0-5/artifact-checks.json). The old game then creates three operators inside a fresh temporary home. The new game checks the previous fields on disk and resumes each operator. A third process opens the updated files again. The test passed 17 creation, 291 resume and 26 cold-reopen checks.

- Fog kept the first item packed in Four cups, no sleep and handed the order over once.
- Wick kept an implant clue and the first completed step in Before the wipe. Both jobs retained their original costs and paid once.
- Anchor kept a completed line, Daybreak, a board and a desk draft. A new mixer edit survived a restart without crossing into either of the other slots.

To repeat with a local copy of the retained IPA, set `GODOT_BIN` to the Godot 4.7.2 executable and run `python3 tools/check_tide_upgrade.py path/to/HackerQuest.pck` on macOS. The optional `--ipa` argument selects a different path for that same archived build.

### Final playtest builds

The [verification record](checks.json) includes file sizes, SHA-256 digests, build settings and results from each export. A final check matched the staged input hashes against all 668 current release sources. Each row below starts with a separate set of test operators. The two campaign runs can take different numbers of steps. Counts overlap across builds.

| Local artifact | Packaged checks | Build 5 upgrade | Rendered checks on Mac |
| --- | ---: | ---: | ---: |
| Standalone iOS game data | 5,502 | 334 | 3,250 |
| Game data taken from the iOS Release app | 5,527 | 334 | 3,250 |
| Universal Mac preview | 5,529 | 334 | Native title launch |

Xcode built the arm64 Release app for iPhone and iPad with signing disabled. It kept the existing 1.0.0 (5) identity and iOS 15 minimum. Xcode warned about `#pragma once` in the generated Godot `dummy.h` and skipped App Intents metadata because the app has no dependency on that framework. This build cannot be installed on a device as it stands.

The two iOS packs have distinct hashes. Of the 719 files inside, 668 matched byte for byte. The other 51 were scenes whose only differences were values in Godot’s generated `node_ids` arrays. Both packs ran 891 rendered rules checks and 2,359 layout checks each with the Mac runtime. With a fixed visitor schedule, all 39 layout screenshots per pack matched the source PNGs byte for byte. The two desk screenshots also matched each other.

The Mac preview uses its own `HackerQuest-Night-Line-Preview` profile. The local ad hoc signature, Apple silicon and Intel slices, native headless startup and ZIP integrity checks passed. This is a local playtest build without notarization.

### Gameplay reel

The 54-second portrait reel uses the standalone iOS game data rendered on the Mac at 720 × 1280. Its 1,620 frames cut between an early operator and a later save with a crew. The mix combines the two game records, Rook’s performance, the mixer channels, rain and the board motor. Optional English captions are included in the MP4 and in a separate SRT. The reel shows the game with an edited soundtrack. The real-time mixer check above measures the live game audio separately.

## Device checks before release

- Play on a physical notched iPhone and an iPad. Check thumb reach, text, contrast, safe areas, swipes and controller navigation. The game ships in portrait.
- Listen on speakers and headphones. Check voice clarity over the kick, record loops, board motor, interruption and resume, system mute and the three in-game volume sliders.
- Check frame pacing, memory pressure, battery use and thermal behavior over repeated district changes and a long dance session on the oldest supported phone.
- Repeat an actual app update and a cold launch. Confirm all three slots and work in progress. Complete device accessibility and playability review.
