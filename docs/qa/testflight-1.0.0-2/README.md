# HackerQuest · Night Line · TestFlight 1.0.0 (2)

[Open the build in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/57fbacc1-350c-4f0c-919d-637572572f82) · [What to Test](../../submission/testflight-1.0.0-2.txt) · [Design review](../../night-line/assessment.md) · [Compare the game](../../night-line/compare.html)

Apple reported **VALID** and **IN_BETA_TESTING** on December 28, 2026 at 07:37 UTC. Follow-up checks at 07:47 UTC and 08:42 UTC confirmed the same build, group, two invitation states and tester notes. The upload receipt and the Apple build both have ID `57fbacc1-350c-4f0c-919d-637572572f82`. The app is HackerQuest, Apple ID `6830754925`, bundle `com.colibricodellc.hackerquest`.

## Distribution

| Item | Confirmed result |
| --- | --- |
| Audience | Internal only. Apple reported external testing as inapplicable. |
| Group | Internal iPhone Testing, exact build assigned, automatic notifications enabled |
| Members | Two internal accounts, both in the Invited state at readback. Installation and play have yet to be confirmed. |
| Notes | The English What to Test text read back exactly as submitted. |
| Delivery | Validated and uploaded once. The uploader reported a resume-file warning. Its successful receipt was independently matched to the processed build. |
| Release | No public submission or external review. No invitations or user roles were changed. |

Read the [Apple status](apple-status.json), [validation](apple-validation.json) and [upload receipt](upload-receipt.json). These are point-in-time records. The group’s current membership and Apple processing state can change.

## What shipped

The binary came from local main commit `6c7c9454ee53ddac639dfdc3f374430a63c0c6c4`. Its [source manifest](source-manifest.json) covers 439 files. The snapshot removes the editor plugin and development autoloads. The player profile and bundle identifier are unchanged. Godot 4.7.2 exported for the iOS 27.3 SDK with a deployment target of iOS 15, portrait, iPhone and iPad.

The [artifact checks](artifact-checks.json) record the matching embedded distribution certificate and profile, strict signatures, entitlements, executable and crash-symbol UUID, file sizes and digests. The game pack in the archive and IPA matched the staged pack byte for byte.

| File | Local path |
| --- | --- |
| Signed IPA | `build/ios/testflight-1.0.0-2/HackerQuest.ipa` |
| Xcode archive with symbols | `build/ios/archives/HackerQuest-1.0.0-2.xcarchive` |
| Local Mac playtest, separate preview profile | `build/night-line/HackerQuest Night Line.app` |

Recheck the retained files from the repository root on macOS with the signing tools installed.

```sh
python3 tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-2 \
  build/ios/archives/HackerQuest-1.0.0-2.xcarchive \
  build/ios/testflight-1.0.0-2 1.0.0 2
```

This replays the source manifest from Git, checks the local archive, IPA and distribution profile, and matches the stored validation, upload, internal group and English tester notes. The notes were sent without the text file’s final newline. The profile expiry check uses today’s date. The other Apple details reflect the saved readback. The command works offline.

## Testing

[Verification results](verification.json) record 58 passing stages and 37,444 counted assertions across 50 of those stages. The other eight use completion markers. The suite captured 326 images for inspection. The comparison page retains selected evidence and passed 304 checks across four browser sizes.

Five automated campaign routes covered four backgrounds, opposite ticket choices and mixed decisions. The rendered voice route completed eight fights and a reload. The arcade test used three entrances, banked a run across a reload, retried a failed prize save and verified that a later loss preserved the high score.

| Exported pack tested in the Godot desktop runtime | Voice route | Fare route | One Credit |
| --- | ---: | ---: | ---: |
| Exact iOS pack extracted from the signed IPA | 531 | 559 | 2,621 |
| Universal Mac preview | 529 | 529 | 2,621 |

Counts are successful checks. Both packs also booted at the title. The iOS pack’s fare run lost once to the Trunk, recovered and finished. The Mac preview passed signature, architecture, native startup and zip integrity checks. Only the runnable Mac app was kept.

### iPhone simulator

The first attempt to launch the final pack stalled in CoreSimulator. I stopped that run, removed its temporary device and retried on an isolated iPhone 13 mini running iOS 18.4. The iOS export template’s simulator library only contained x86_64 code, so I linked a Release simulator executable for that architecture. I used the game pack extracted from the signed IPA and compared it byte for byte with the installed copy. The signed iPhone executable remains arm64.

The retry reached the title, connected all five links in the opening call and showed Pix’s reply. XCUITest selected the Coder and entered the Plaza. The on-screen Day 1 balance of $15 matched the simulator’s save. A previous preview had also reached the first station, saved Mara and accepted Patch’s shift.

On the [first fare screen](first-fare.jpg), the new route offered $107 at the cost of the recording and 15 Heat. Before Send the operator still had $15, zero Heat and an empty travel history. After Send the carriage showed a ticket above Mara’s empty seat. The save recorded the Plaza fare, $122, 15 Heat and a single Script Deck. The save revision went from 2 to 3 with no pending write.

Xcode timed out during several attempts to check the UI hierarchy and send taps. When its control service stopped responding, I restarted the isolated test device with the same operator and separated the tap driver from screenshot collection. The final XCUITest passed with zero failures. I inspected the captures and compared the simulator’s saved values across the following steps.

| Action | Observed result |
| --- | --- |
| Restart the simulator and press Continue | The title showed Day 1, one stop and zero voices. The Plaza still showed $122 and 15 Heat. The save kept the fare and one Script Deck. |
| Follow the laptop objective | The operator walked to Patch. The prompt changed to Open at the counter. |
| Buy the used laptop | The $100 price left $22. CPU rose from 2 to 8, the operator reached level 2, and the save held one laptop. |
| Open Loadout and equip the deck | Attack rose from 0 to 3 and technical pay rose from 0 to 10%. The rig slot in the save changed to the Script Deck. |
| Close and relaunch the app after the test | Continue showed the same level 2 operator, Day 1, one stop and zero saved voices. All checked save fields matched the equipped state. |

The first street took several minutes to appear on this heavily loaded Mac. The simulator used the [software renderer path](../../../scripts/nightline/software_view.gd), with a 232-pixel-wide street surface. Physical testing still needs to cover cold launch, the first street, frame pacing, sustained heat, real touch, VoiceOver and audio output. See the [playtest questions](../../night-line/assessment.md#before-a-public-release).

## Build notes

The production import and export were clean. Xcode warned about a generated header pragma and skipped App Intents metadata because the game has no App Intents dependency. The old regression harness also emitted editor-plugin socket warnings during import. After delivery I switched both older test commands to the release suite’s disposable profile and disabled the editor integration in those temporary copies. Both preview commands passed without warnings, produced 20 captures and left no test profiles behind. All 33 headless stages passed again. These tooling changes do not affect the shipped app.

A concurrent importer crashed during a separate Mac preview export. A serial import succeeded. The accelerated Mac shutdown test could end before the mixer released two streams. Running the boot check in real time fixed the warning. The accelerated campaign drivers already drain the mixer before exit.

## Disk cleanup

The [allocation report](cleanup.json) records 89,972 removed files totaling 7.53 GB in allocated blocks. This includes temporary files created during development and verification. The later simulator retry and its temporary outputs are excluded from that count. APFS can share blocks between copies, and other work was active on the Mac. The total describes the removed files, so the change in free space can differ.

The project’s remaining build directory occupies about 385 MiB. It holds the listed build 2 files, export metadata, the Mac playtest, and [build 1](../testflight-1.0.0-1/README.md) crash symbols. I checked the older symbols against the executable before discarding the earlier archive. I verified the retained IPA and archive against the upload receipt and committed source after removing the temporary Xcode project.

The cleanup covered obsolete builds, raw images and recordings, duplicate generated artwork, disposable QA profiles and rebuildable caches. I also deleted both temporary simulators and the retry’s Xcode projects, logs, test results and raw captures. I kept game assets, player saves, the 19 comparison pairs, source history and release evidence, including one iPhone screenshot of the fare decision.

I removed the inactive project-local server’s compiled output and dependencies. Its source and lockfile remain in `server/`, where `npm ci && npm run build` restores them if needed. The configured development server lives separately and was left in place.
