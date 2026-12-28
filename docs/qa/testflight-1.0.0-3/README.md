# HackerQuest · Night Line · TestFlight 1.0.0 (3)

[Open the build in App Store Connect](https://appstoreconnect.apple.com/apps/6830754925/testflight/ios/6a597988-b779-4709-8cfe-11e3ecb24ac8) · [What to Test](../../submission/testflight-1.0.0-3.txt) · [First call](../../night-line/screens/first-call.png) · [Operator creator](../../night-line/screens/operator-profile.png)

The opening call now explains why Pix needs a connection to Train Nine. Players can follow the relay and hear the reply before making a permanent choice in the Plaza. The new creator includes an optional gender label, 12 hairstyles, face and makeup controls, and a live preview. Existing operators can use **More → Edit look** without starting over.

## Delivery

Apple reported **VALID** and **IN_BETA_TESTING** on December 28, 2026 at 20:32 UTC. The [Apple readback](apple-status.json) confirms the exact build in **Internal iPhone Testing**, with the English tester notes matching the committed text. This build is internal only. There was no external or public submission.

| Check | Result |
| --- | --- |
| App | HackerQuest · 6830754925 · `com.colibricodellc.hackerquest` |
| Build and delivery ID | `6a597988-b779-4709-8cfe-11e3ecb24ac8` |
| Internal group | Three members at readback, 1 installed, 2 invited. One eligible internal tester was added. No team roles changed. |
| Distribution | [Apple validation](apple-validation.json) passed. The [upload](upload-receipt.json) completed once. Apple’s uploader also reported a local resume-file warning. The receipt and the processed build have the same ID. |

Tester states refer to this app. They do not establish that anyone has installed or played build 3.

## Signed source

Local main commit `5aa3e0a75b7e01c28d10d2f6f4ec15d9c7c33867` supplied the [source manifest](source-manifest.json) with 448 files. The export excludes the development plugin and MCP autoloads. The app keeps the existing bundle identifier and player profile. Godot 4.7.2 and Xcode 27.3 produced a portrait arm64 release for iPhone and iPad, with a minimum of iOS 15.

The [artifact checks](artifact-checks.json) cover both signatures, distribution entitlements, the profile and certificate, the executable and crash symbols, and the game pack. The exported pack, archived pack and pack inside the IPA matched byte for byte.

| File | Local path |
| --- | --- |
| IPA | `build/ios/testflight-1.0.0-3/HackerQuest.ipa` |
| Signed archive with symbols | `build/ios/archives/HackerQuest-1.0.0-3.xcarchive` |
| IPA SHA-256 | `2b860d9b97d6ced4277d39646b3686ca43c84495b2e9083fd2fb09e2140cb8dd` |

## Verification

[Results](verification.json) cover 61 distinct passing stages with 41,284 counted checks across 53 stages and 373 unique captures. The remaining stages use explicit pass markers or a clean import. Both earlier preview commands passed. The suite covered old saves, slot switching, simulated write failure, focus and touch controls, phone insets, five campaign paths and the first call.

Two earlier desktop previews missed simulated clicks during the job flow, and the rendered map test missed a walk command. The job flow passed with input logging and with the original driver. The remaining rendered stages ran from the map onward in a disposable profile that isolated desktop events from simulated input. Map previews passed for 59 destinations. The test also walked to a destination in each of seven neighborhoods. No failed attempt is included in the totals. A focused job preview passed again after adding the input isolation to the preview script. That script runs only in the temporary test project.

The game pack extracted from the signed IPA booted at the title. In isolated profiles, it passed 255 operator checks, 527 on the voice route, 525 on the fare route and 2,621 in One Credit. Both campaign routes included reloads. A separate Metal run of that pack passed 277 operator checks. All 22 captures matched the source byte for byte, including the first call, operator editing and five creator tabs at 589 × 1280.

These checks used Godot on macOS. Physical iPhone launch, touch, VoiceOver, audio output, performance and an in-place TestFlight update still need device play. Xcode warned about a generated header pragma and skipped App Intents metadata because there is no App Intents dependency.

### Recheck the retained files

Run this from the repository root with Xcode installed. It verifies the local files, Git snapshot and stored receipts offline. Live Apple status can change.

```sh
python3 tools/verify_ios_artifacts.py --retained \
  docs/qa/testflight-1.0.0-3 \
  build/ios/archives/HackerQuest-1.0.0-3.xcarchive \
  build/ios/testflight-1.0.0-3 1.0.0 3
```
