# HackerQuest · Night Line · TestFlight 1.0.0 (5)

[Build 5 in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/4c7ca421-2d53-4060-9904-57a00c31b161) · [What to Test](../../submission/testflight-1.0.0-5.txt) · [12 screens before and after](../../night-line/neon/index.html) · [Interface guide](../../night-line/neon/README.md)

Update in place and choose **Continue** to pick up a saved job. Gold marks the current objective. Cyan marks a nearby action. For a new delivery, open **Quests → Find work**, visit Community dispatch in the Plaza and follow the job to its customer. Check **Receipts** after getting paid.

To replay the Platform 4B opening, choose **New game / Switch operator** and use an empty slot. Choose **Edit look** in **More** to change an existing operator.

## Internal delivery

[Apple confirmed](apple-status.json) **VALID** and **IN_BETA_TESTING** on December 29, 2026 at 21:02 UTC. The build, [single upload receipt](upload-receipt.json) and internal group all matched. The English testing notes matched the release commit exactly.

| Check | Result |
| --- | --- |
| App | HackerQuest · `6830754925` · `com.colibricodellc.hackerquest` |
| Build and delivery ID | `4c7ca421-2d53-4060-9904-57a00c31b161` |
| Audience | Internal iPhone Testing · all 3 accounts with app access were already members |
| App-level tester states | 1 installed, 2 invited. Apple reports these across builds. They do not confirm a build 5 installation. |
| [Apple validation](apple-validation.json) | Passed before upload |
| Upload | Complete with no processing errors or warnings |

Xcode reserved the delivery ID at export. Validation placed an asset description in the reservation. After transfer, Apple reported one complete IPA. Its size and transport checksum matched the signed file. The uploader logged a missing local resume file at the end of the transfer and exited successfully. Apple processed the same delivery ID. No team roles changed. This delivery stayed internal and did not submit the app for public review.

## Signed release

The [source manifest](source-manifest.json) covers 566 files from [`aad3954`](https://github.com/mikepitts25/HackerQuest/commit/aad395481e0558a5cb9821125de2fd8b827e0ff1). The export excluded the development plugin and MCP autoloads. Godot 4.7.2 generated the Xcode project. Xcode 27.3 built the portrait arm64 app for iPhone and iPad with an iOS 15 deployment target.

[Artifact checks](artifact-checks.json) verified the archive and IPA signatures, distribution entitlements, profile, signing certificate, executable and crash symbols. The exported, archived and packaged game data matched byte for byte. Xcode warned about a pragma in the generated dummy header and skipped metadata extraction because the game has no App Intents dependency.

| Artifact | Location or digest |
| --- | --- |
| IPA · 86,649,147 bytes | `build/ios/testflight-1.0.0-5/HackerQuest.ipa` |
| Archive with symbols | `build/ios/archives/HackerQuest-1.0.0-5.xcarchive` |
| IPA SHA-256 | `b48ac71d4ce29e29cc4059043ae8e2792490750fd76cedbfda282990c4d3e326` |
| Game pack SHA-256 | `108f8477fbf4d5cfe6dda2a20ce008dfcd275b5f612556c1e32c034f2b8fa9ed` |

## Verification

The [test record](verification.json) distinguishes the design runs, post-optimization checks, release previews and replays of the game data extracted from the signed IPA. All used isolated profiles on macOS.

* **Interface and gameplay** — The full redesign run passed 72 stages, 75,379 counted checks and 575 captures. After the panel and movement stick drawing changes, a clean import and 17 rendered stages passed 19,256 checks with 367 captures. Both focused release previews passed after the commit, including 40 job outcomes, 1,056 orders and 217 reloads.
* **Signed game data** — The title opened. The operator style, two full campaign routes with reloads and One Credit passed 4,283 headless checks. Four Metal runs passed 1,743 checks across the title, opening, street, map, duel, operator slots, character customization and customer visits.
* **Screenshots** — All 82 signed-pack captures matched the source dimensions. Of those, 41 were byte-identical. The largest mean absolute RGB difference in a pair was 0.3035 on a 0–255 scale, on the 360 × 640 view of the Platform 4B laptop. The controls and objective matched in that pair, the tall four-clip editor and the coffee delivery result.
* **Build 4 to build 5** — Two launches of the retained IPA game packs passed 69 checks across three operator slots. Custom looks, gear, saved voices, patch drafts, the rebuilt station, a parts discount and reduced motion survived. A coffee delivery resumed at its last stop. A paid cable job resumed on packet two with its clue intact and no repeat charge. Both jobs paid once and left a receipt after reloading.

These checks do not establish native installation, an in-place TestFlight update, physical touch, VoiceOver, speaker output, thermals or performance on an iPhone or iPad.

## Verify the retained files

From the repository root on a Mac with Xcode, use the stored receipts to check the signatures, release commit, manifest and packaged game data offline.

```sh
python3 -B tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-5 \
  build/ios/archives/HackerQuest-1.0.0-5.xcarchive \
  build/ios/testflight-1.0.0-5 1.0.0 5
```
