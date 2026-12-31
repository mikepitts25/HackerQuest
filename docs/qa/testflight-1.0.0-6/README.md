# HackerQuest · Low Tide · TestFlight 1.0.0 (6)

[Build 6 in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/abc4d118-928d-4778-af2a-8075e7fb652e) · [What to Test](../../submission/testflight-1.0.0-6.txt) · [Play guide](../../night-line/low-tide/README.md)

Update HackerQuest in TestFlight and choose **Continue** to pick up your operator. In the Plaza, open **Map → Off the line → Low Tide** or walk west to the club beside Paz’s charging rack. Talk to Rook to start The B-side, step onto the dance floor to try both records or ride the lift to Kite Pier.

Use **Quests → The B-side → Crew** to bring a friend along. The next story, Second Helpings, starts on the Skylark once you’ve finished The B-side and unlocked the Drowned Quarter. Check a work order in progress before and after the update. To try the opening again, choose an empty operator slot.

## Internal delivery

[Apple’s readback](apple-status.json) at 15:45 UTC on 31 December 2026 confirmed a valid, unexpired build available to Internal iPhone Testing. [Validation](apple-validation.json) and the [upload receipt](upload-receipt.json) describe the same signed IPA. App Store Connect reported one complete IPA with the expected byte count and file checksum. The English tester notes matched the source commit.

| Item | Confirmed value |
| --- | --- |
| App | HackerQuest · `6830754925` · `com.colibricodellc.hackerquest` |
| Build and delivery ID | `abc4d118-928d-4778-af2a-8075e7fb652e` |
| Processing | `COMPLETE` · `VALID` · 0 errors and 0 warnings |
| Audience | `INTERNAL_ONLY` · `IN_BETA_TESTING` · Internal iPhone Testing |
| Membership | 3 testers including all 3 eligible team accounts |
| App-level states | 1 installed, 2 invited. Apple reports these across builds. They do not prove installation of build 6. |

Xcode reserved the delivery ID at export. The uploader logged a missing local resume file before exiting successfully. Apple processed the matching delivery without a second upload. This delivery did not change team roles or submit the app for public review.

## Signed release

The [source manifest](source-manifest.json) covers 668 files from [`c1cb070`](https://github.com/mikepitts25/HackerQuest/commit/c1cb070c0b50318e0d90872f22481c4aa988df52). The export removed development services and the editor plugin. Godot 4.7.2 generated the Xcode project. Xcode 27.3 built the portrait arm64 release for iPhone and iPad with an iOS 15.0 minimum.

The [artifact checks](artifact-checks.json) verified the archive and IPA signatures, distribution profile, certificate, entitlements, executable and matching crash symbols. The packaged game data was identical in the export, archive and IPA. Xcode warned about a pragma in the generated Godot dummy header. It skipped App Intents metadata because the game has no dependency on that framework.

| Artifact | Location or digest |
| --- | --- |
| IPA · 97,780,933 bytes | `build/ios/testflight-1.0.0-6/HackerQuest.ipa` |
| Archive and crash symbols | `build/ios/archives/HackerQuest-1.0.0-6.xcarchive` |
| IPA SHA-256 | `6d0094ec0a15b3ff7d0a6e76ba4fc430288bc0ac2efa624cf940d418a04b70f8` |
| Game pack SHA-256 | `2055b23bfa49cc948d9b172186e46a3233256c78f8d60ef2006c1317b22ae52e` |

## Verification

The [test record](verification.json) separates the three release suites and the replays of the exact game data extracted from the signed IPA. The tests used isolated macOS profiles.

- **Source release checks** ran in sequence. Both focused previews passed. The job checks exercised 40 outcomes, 1,056 orders and 217 reloads. The full Night Line run passed 82 stages and 84,064 counted assertions with 665 screenshots. It covered both new cases, 100 walking destinations, five campaign paths and 63,000 duel simulations.
- **Signed game data** passed the title launch and 5,515 headless checks across styling, campaign endings, the arcade, district travel, The B-side and Second Helpings. The Mac renderer ran 3,250 additional checks. 39 of 39 compact, tall and tablet layout images matched the source PNGs byte for byte with the same visitor schedule.
- **Build 5 to 6** passed 334 checks in three separate launches. Three operators created by the archived build 5 game data retained their state. The coffee delivery and paid investigation could resume without a second charge. An operator with Daybreak and a desk draft could edit the new mixer, restart and keep the other slots intact.

These runs do not establish native installation, physical touch, VoiceOver, speaker output, thermals or performance on an iPhone or iPad.

## Verify the retained files

Run this from the repository root on a Mac with Xcode and the retained release files.

```sh
python3 -B tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-6 \
  build/ios/archives/HackerQuest-1.0.0-6.xcarchive \
  build/ios/testflight-1.0.0-6 1.0.0 6
```
