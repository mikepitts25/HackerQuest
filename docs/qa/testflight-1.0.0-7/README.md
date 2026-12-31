# HackerQuest · Return Mail · TestFlight 1.0.0 (7)

[Build 7 in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/7aa9e9b8-977e-4551-9362-0ec33d6f28ec) · [What to Test](../../submission/testflight-1.0.0-7.txt) · [Play guide](../../night-line/return-mail/README.md)

Update HackerQuest in TestFlight and choose **Continue** to pick up your operator. After answering the Plaza relay, open **Quests → Return Mail → Letters → Room for One**. Go to Bea’s clock and follow the ticket to Gus. Listen for the change in music as you travel and check the clock again after sending your reply.

Visit **Tonight** before and after sleeping. Invite a friend in **Crew** and try the photo album. Check a job in progress before and after updating. Use an empty slot to try a fresh start.

## Internal delivery

[App Store Connect](apple-status.json) at 19:20 UTC on 31 December 2026 confirmed a valid, unexpired build available to Internal iPhone Testing. [Validation](apple-validation.json) and the [upload receipt](upload-receipt.json) describe the same signed IPA. App Store Connect reported one complete IPA with the expected byte count and file checksum. The English tester notes matched the source commit.

| Item | Confirmed value |
| --- | --- |
| App | HackerQuest · `6830754925` · `com.colibricodellc.hackerquest` |
| Build and delivery ID | `7aa9e9b8-977e-4551-9362-0ec33d6f28ec` |
| Processing | `COMPLETE` · `VALID` · 0 errors and 0 warnings |
| Audience | `INTERNAL_ONLY` · `IN_BETA_TESTING` · Internal iPhone Testing |
| Membership | 3 testers including all 3 eligible team accounts |
| App-level states | 1 installed, 2 invited. Apple reports these across builds. They do not prove installation of build 7. |

Xcode reserved the delivery ID at export. The uploader logged a missing local resume file before exiting successfully. Apple processed the matching delivery without a second upload. This delivery did not change team roles or submit the app for public review.

## Signed release

The [source manifest](source-manifest.json) covers 806 files from [`226eced`](https://github.com/mikepitts25/HackerQuest/commit/226ecedb62a4c2920852777bdd04f786f6875964). The export removed development services and the editor plugin. Godot 4.7.2 generated the Xcode project. Xcode 27.3 built the portrait arm64 release for iPhone and iPad with an iOS 15.0 minimum.

The [artifact checks](artifact-checks.json) verified the archive and IPA signatures, distribution profile, certificate, entitlements, executable and matching crash symbols. The packaged game data was identical in the export, archive and IPA. Xcode warned about a pragma in the generated Godot dummy header. It skipped App Intents metadata because the game has no dependency on that framework.

| Artifact | Location or digest |
| --- | --- |
| IPA · 118,850,049 bytes | `build/ios/testflight-1.0.0-7/HackerQuest.ipa` |
| Archive and crash symbols | `build/ios/archives/HackerQuest-1.0.0-7.xcarchive` |
| IPA SHA-256 | `ce468e02d7153686ddaa5430d5dd4f7594b2156f1c8ba6f9aff58889a48f5bdc` |
| Game pack SHA-256 | `697a632901fec087cb1e8d205835f1a9e857e38279de390f376fa74df66c4315` |

## Verification

The [test record](verification.json) covers the three release suites and replays of the exact game data extracted from the signed IPA. The tests used isolated macOS profiles.

- **Source release checks** ran in sequence. Both focused previews passed. The job checks exercised 40 outcomes, 1,056 orders and 217 reloads. The full Night Line run passed 92 stages and 101,156 counted assertions with 840 screenshots. It covered all eight Return Mail stories, five campaign paths and 63,000 duel simulations.
- **Signed game data** passed the title launch and 12,430 headless checks across styling, campaign endings, the arcade, district travel, The B-side, Second Helpings, Return Mail, companion meetings and real-time audio capture with the dummy driver. The mobile renderer on macOS ran 13,345 additional checks. 172 of 212 compact, tall and tablet layout images matched the source PNGs byte for byte. The other 40 pairs showed changes in animation timing and surface textures. Text and controls stayed in place. The test record includes an observation and pixel measurements for each pair.
- **Upgrades from builds 5 and 6** passed 678 checks on saved fixtures. A separate run recreated the three synthetic operators using each earlier signed pack. Those runs passed 345 and 373 checks respectively, including resuming a paid job, editing a save and reopening the slots. The [fixture runner](../../../tools/check_tide_upgrade.py) works without retaining older binaries.

The first run flagged Jin’s encounter when loading a build 6 save. Replaying all three slots with both signed packs showed that Godot’s JSON reader loads a nested numeric value as `1.0`. The test had compared the entire object with an integer literal. The [updated verifier](https://github.com/mikepitts25/HackerQuest/commit/c482f2b1a634d6ade1902b51f25cabb34e439200) checks both saved values, the per-operator seed and the game’s same-day encounter rule. All the upgrade results above use that verifier. It lives outside the export. The signed data and saved fixtures stayed unchanged.

The checks used Mac hardware. Installation, touch controls, VoiceOver, speaker balance, thermal behavior and frame pacing on iPhones and iPads still need device playtesting.

## Local retention

The Mac retains the signed archive and IPA for build 7, plus [compressed crash symbols](symbols.json) for builds 1 through 6. Paths in earlier receipts describe those releases at delivery. The older local binaries have been removed.

Disk usage in the ignored build directories fell from 5.07 GiB to 1.10 GiB, including the new release and media. The cleanup also removed 0.93 GiB of build 6 staging files from Trash. Original recordings, authoring files, player saves and Apple’s release history remain intact.

## Verify the retained files

Run this from the repository root on a Mac with Xcode and the retained release files.

```sh
python3 -B tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-7 \
  build/ios/archives/HackerQuest-1.0.0-7.xcarchive \
  build/ios/testflight-1.0.0-7 1.0.0 7
```
