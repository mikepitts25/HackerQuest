# HackerQuest · Night Bus · TestFlight 1.0.0 (8)

[Build 8 in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/b231a1e7-962a-4f80-b6f0-3055b3c5d5e3) · [What to Test](../../submission/testflight-1.0.0-8.txt) · [Player guide](../../night-line/night-bus/README.md)

Update HackerQuest in TestFlight and choose **Continue**. In **Quests → Night bus → Stops**, find **First run** and meet Oona and Luz in the Plaza. Help them choose a clinic sign. Ride with Oona to Low Tide to hear what happened. Meet them again on the next circuit.

Use **Riders** for work visits and **Crew** for the ten guest passes. Try **The quiet half** with Bea at Low Tide. Call a friend in **Tonight** and let a partner take a turn in a random street fight. After the Underpass relay, ask a friend to help with **Borrowed Weather**.

## Delivery

Apple reported a valid, unexpired, internal-only build in beta testing at 01:19 UTC on 01 January 2027. [Internal iPhone Testing](apple-status.json) had the build and all 3 eligible accounts. The group had 3 testers, with app-level states of 1 installed, 2 invited. These states do not establish which version anyone installed.

[Validation](apple-validation.json) and [upload](upload-receipt.json) completed successfully. Apple’s completed IPA matched the local byte count and checksum. The delivery had 0 processing errors and 0 warnings. Apple returned the exact tester notes. Xcode reserved the delivery ID at export. The uploader logged a missing local resume file before exiting successfully. Apple processed the matching delivery without a second upload.

## Signed package

* [Source commit 700b2fe](https://github.com/mikepitts25/HackerQuest/commit/700b2fe7f226d400525aed4127bb47d52eed4f2b) on main. The [manifest](source-manifest.json) covers all 898 staged files. Development autoloads, editor plugins, test drivers and source artwork masters are excluded.
* [Artifact verification](artifact-checks.json) covers the bundle, version, distribution signature and profile, privacy manifest, symbol UUID and game pack. Minimum iOS version 15.0. Xcode warned about a pragma in the generated Godot dummy header. It skipped App Intents metadata because the game has no dependency on that framework.
* The IPA contains 134,525,021 bytes. SHA-256 `731f187e6102390df6ed440b3e119cf372e092e9cf34570b3df0f67d956dbbb2`.
* The exported game data, archived copy and copy extracted from the IPA share SHA-256 `49803ebc597e0df4053f5dfdde0f44a01a3e482fcc048c8c1b2df62207560b02`.

## Checks

The [test record](verification.json) keeps the following results separate. Counts overlap where the same scenarios run on different artifacts.

* All three preview suites passed at [051f476](https://github.com/mikepitts25/HackerQuest/commit/051f4764d326960f22e67e54c58d7bcbf8385b4f). The sole change after those runs was the audio credit on the Game tab. The final source and signed pack both passed the portrait and navigation tests, with identical credit screenshots at all three sizes. The job checks exercised 40 outcomes, 1,056 orders and 217 reloads. Night Line passed 106 stages and 120,056 counted assertions, including 18,584 across 14 Night Bus stages. It captured 961 images.
* Replaying the packaged game data passed the title launch, 25,435 headless checks and 28,909 rendered checks. The review paired 334 source and packaged views, including compact, tall and tablet layouts. Of those, 266 were byte-identical. I checked the other 68 side by side for changes in rendering, layout and combat. The test record details the inspected differences.
* The [input checks](../../../tests/bus_input_test.gd) exercised directional focus, cancel and return, disabled travel, audio interruption and street control locks. The [view checks](../../../tests/bus_views_test.gd) covered simulated cutouts, scroll bounds, the puzzle, mistakes and the completed case. The [ride check](../../../tests/bus_play_test.gd) followed Oona across four legs and switched to reduced motion for part of the trip.
* The upgrade tests used three synthetic operators per signed build from 5 through 7. The saved fixtures passed 1,052 checks. A second run recreated three slots with the verified build 7 IPA and passed 382 checks across creation, upgrade and reopening. The exercises cover keeping old letters, starting a guest pass with Paz and preventing duplicate payouts for completed jobs.
* An additional 503 checks covered a full circuit at each of eight stops, running at 30 frames per simulated second. The test recorded 32 shift changes, 64 work visits and all 128 lines in the opening conversations. It paused to read at each stop and reopened the save at the end.
* On both the source and packaged versions, the in-game mixer played the 160-beat record through its loop and 14 interviews over eight district mixes. Two other witnesses, Luz and Basil, give written statements. The checks cover voice levels over music, rain ducking, the return of the score and muting the game. The smallest measured voice-to-music RMS ratio for those interviews in the signed pack was 2.5.
* The [street profile](street-profile.json) compares builds 7 and 8 at 18 camera marks. Across eight matched views beside the doors, build 8 added a median 61 draw calls, 15,359 primitives and 10.7 MiB of reported video memory per view. At the ten original street marks the paired medians were 4 more calls, 2,379 more primitives and 0.1 MiB more memory. The median change in frame interval was +51 µs near the bus and +60 µs at the street marks. The comparison used one uncapped run per build and location at 720 × 1280 on an M2 Max with the mobile Metal renderer. Godot did not report GPU time. Check sustained performance and temperature on an iPhone, particularly at the Market and Underpass.
* The preview used 2,286 gameplay frames rendered from the packaged data, including cinematic angles and a separate mix of the new record and two witness recordings.

These were macOS runs using disposable profiles and the mobile renderer. Night Bus uses English text. We did not test translated strings. Native installation, frame pacing, heat, device audio, VoiceOver and physical controls still need device playtesting.

## Local retention

The latest signed IPA and archive are retained with [verified debug symbols](symbols.json) for builds 1 through 7. After verifying build 8 and matching every archived symbol file, I removed the old build 7 export and archive. Retaining its symbol ZIP saved a net 283 MiB compared with storing the full release. I also removed 3.73 GiB of temporary files, including 82 disposable profiles, render frames and test copies, measured by file size before deletion. This excludes the private export workspace. The asset scan found no identical files or orphaned import sidecars. It retained dynamically loaded voices, developer reference scenes, art and recording masters, as well as operator saves.

Verify the retained files on the release Mac from the repository root.

```sh
python3 -B tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-8 \
  build/ios/archives/HackerQuest-1.0.0-8.xcarchive \
  build/ios/testflight-1.0.0-8 1.0.0 8
```
