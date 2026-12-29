# HackerQuest · Night Line · TestFlight 1.0.0 (4)

[App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/bde298ae-f219-440b-8778-7e86b6efe2e9) · [What to Test](../../submission/testflight-1.0.0-4.txt) · [Leave a Light On](../../night-line/first-power/README.md) · [Hacking puzzles](../../night-line/patches/README.md)

Update in place and use **Continue** to pick up a saved job. To play the new opening, choose **New game / Switch operator**, select an empty slot, create your operator and choose **Go home**. Get the lamp and radio working on Platform 4B. Listen for Train Nine.

## Internal delivery

Apple confirmed **VALID** and **IN_BETA_TESTING** on December 29, 2026 at 11:02 UTC. The [App Store Connect record](apple-status.json) matched the [upload receipt](upload-receipt.json), the internal group and the English testing notes from the release commit. Apple recorded a completed upload with no processing errors or warnings.

| Check | Result |
| --- | --- |
| App | HackerQuest · 6830754925 · `com.colibricodellc.hackerquest` |
| Build and delivery ID | `bde298ae-f219-440b-8778-7e86b6efe2e9` |
| Audience | Internal iPhone Testing · all three eligible accounts already in the group |
| App-level tester states | 1 installed, 2 invited. These states do not confirm installation of this build. |
| Validation | [Apple validation](apple-validation.json) passed before the single upload. |

The uploader reported a missing local resume file after transfer. It exited successfully. Apple identified the processed build by the same delivery ID. No team roles changed and there was no external or public submission.

## Signed release

The [source manifest](source-manifest.json) covers 538 files from `919421daa4cc67afc6fb167562b4034b8207fb4c`. Godot 4.7.2 and Xcode 27.3 built the portrait arm64 release for iPhone and iPad with iOS 15 as the deployment target. The release excludes the development plugin and MCP autoloads.

[Artifact checks](artifact-checks.json) verified the archive and IPA signatures, distribution entitlements, profile, signing certificate, executable and crash symbols. The exported, archived and packaged game data matched byte for byte. Xcode warned about a pragma in the generated dummy header and skipped metadata extraction because the game has no App Intents dependency.

| Artifact | Location or digest |
| --- | --- |
| IPA · 84,311,104 bytes | `build/ios/testflight-1.0.0-4/HackerQuest.ipa` |
| Archive with symbols | `build/ios/archives/HackerQuest-1.0.0-4.xcarchive` |
| IPA SHA-256 | `397304d0fcc03842277963cf11effd38c9892e656ae606d42347cb2f615c6bea` |
| Game pack SHA-256 | `0b3e32ecf8bff58a6948a626f7565af33b98d8a9b7d06fe680adce0d8c30b0dc` |

## Verification

The [test record](verification.json) includes individual stages, capture sizes, signed game pack checks and the upgrade steps for all three operator slots. All runs used isolated profiles on macOS.

* **Source** — Both earlier preview suites passed. Night Line passed all 69 stages, with 67,079 counted checks across 61 stages and 535 captures. The remaining stages used a clean import or an explicit pass marker. Coverage included six campaign runs, both outcomes across 102 patch layouts, 2,304 instrument layouts, simulated touch and focus navigation, safe areas, text expansion and reduced motion.
* **Game data from the signed IPA** — The game reached the title and passed 4,270 headless checks covering operator style, both campaign extremes with reloads and One Credit. Five Metal runs passed 12,993 checks covering operators, patches, field work, home repairs and station projects.
* **Visual comparison** — All 108 captures matched the source dimensions. Of those, 58 were byte-identical, including 36 of the 37 patch captures. Differences included the passenger animation and rendered street and station backgrounds. Representative comparisons showed the same controls and layout. See the [power fault](../../night-line/first-power/tripped.png), [patch review](../../night-line/patches/review.png) and [failed boot](../../night-line/patches/failed-boot.png).
* **Build 3 to build 4** — Two launches using the retained IPA game packs passed 61 checks. All three profiles loaded. Completed decisions, a saved voice, equipment, housing upgrades, a parts discount and unfinished work survived. A paid cable job resumed on packet two with its clue intact, charged no extra energy and paid once.

These tests ran the game data in Godot on macOS. An in-place TestFlight update, native launch, touch, VoiceOver, audio output, thermals and performance still need a physical device.

### Recheck the retained files

From the repository root on a Mac with Xcode, verify the signatures, Git snapshot, game pack and stored Apple receipts offline. The stored tester states reflect the time of delivery.

```sh
python3 -B tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-4 \
  build/ios/archives/HackerQuest-1.0.0-4.xcarchive \
  build/ios/testflight-1.0.0-4 1.0.0 4
```
