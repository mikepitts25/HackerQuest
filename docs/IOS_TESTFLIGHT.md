# HackerQuest internal iOS delivery

Apple app: HackerQuest (`6830754925`)
Bundle ID: `com.colibricodellc.hackerquest`
Apple team: Colibri Code LLC (`33YM89B48D`)
Distribution profile: `HackerQuest App Store Colibri`
Internal audience: `Internal iPhone Testing`

[Night Line 1.0.0, build 7](qa/testflight-1.0.0-7/README.md) is available in
internal TestFlight with [Return Mail](night-line/return-mail/README.md),
eight district stories, ten nightly encounter decks and a new record at each original stop.
Earlier receipts remain in [build 6](qa/testflight-1.0.0-6/README.md),
[build 5](qa/testflight-1.0.0-5/README.md),
[build 4](qa/testflight-1.0.0-4/README.md),
[build 3](qa/testflight-1.0.0-3/README.md),
[build 2](qa/testflight-1.0.0-2/README.md) and
[build 1](qa/testflight-1.0.0-1/README.md). Local release files live
under the ignored `build/ios/` directory. Keep the latest signed archive and
IPA, with compressed symbols for earlier releases.

## Release procedure

1. Update the version/build in `export_presets.cfg` and tester notes in
   `docs/submission/`. Commit and merge the intended source onto `main`.
2. Run `tools/check_fun_pass.sh --preview` and `tools/check_local_work.sh --preview`
   **sequentially**. Native renderer windows can interfere with each other's
   pointer/focus tests. Tests use isolated user-data profiles. Mac preview
   checks also isolate native input in the temporary project so a desktop
   mouse movement cannot interrupt a simulated tap. Run the full
   `tools/check_night_line.sh --preview` suite for Night Line as well.
3. Use a matching non-Mono Godot 4.7.2 editor for import/export. The local Mono
   editor can abort in its threaded resource importer. Set `GODOT_BIN` when
   running the QA scripts. Keep `textures/vram_compression/import_etc2_astc=true`:
   Godot requires mobile texture imports for the iOS exporter.
4. Snapshot committed source with
   `python3 tools/prepare_ios_release.py build/ios/<delivery>/source`.
   The snapshot excludes developer/test/build files and strips MCP development
   autoloads and the editor plugin. Its source manifest records the exact commit
   and SHA-256 of every staged file. Never overwrite an old snapshot.
5. Import the snapshot, then export the `iOS` preset with `--export-release`.
   `application/export_project_only=true` produces an Xcode project for a separate
   archive/export step. Run `prepare_ios_release.py` with `--sanitize-plist` on
   its generated Info.plist to remove unused empty permission descriptions.
6. Archive the generated `HackerQuest` scheme for generic iOS, Release, with
   manual distribution signing. Pin the certificate SHA-1 embedded in the chosen
   active provisioning profile. Export using `app-store-connect`, the same
   profile, `manageAppVersionAndBuildNumber=false`, and
   `testFlightInternalTestingOnly=true`.
7. Verify the IPA signature, bundle/version/build, distribution entitlement,
   certificate/profile match, staged-source manifest and packaged PCK hash.
   Record the IPA SHA-256. Use `tools/check_night_line_pack.sh` on the extracted
   pack to boot, finish both campaign extremes, and play One Credit in a
   temporary profile. The pack run also covers district stories, crew, music and the street.
   Run `python3 -B tools/check_tide_upgrade.py <extracted-pck>` to load and reopen
   the three synthetic operators from each of builds 5 and 6. The fixtures
   came from the signed game data in those IPAs. The `--ipa` and `--from-build`
   options repeat an upgrade while the corresponding IPA is still available.
   Compare archived symbols with the retained ZIP and executable UUID before
   removing the older archive.
   Keep all private keys outside the repository.
8. Check for an existing delivery before uploading. Xcode export can reserve
   an `AWAITING_UPLOAD` record. Match its ID to the export log and inspect the
   uploaded files. Validation can leave an `ASSET_DESCRIPTION` XML file.
   Check for the IPA itself (`ASSET` with type `com.apple.ipa`) before sending
   anything. If the IPA is present or a transfer is in progress, follow that
   delivery and check the uploader logs.
9. Validate with Apple, upload once and retain the delivery receipt. Compare
   the completed IPA's byte count and file checksum in App Store Connect with
   the local IPA. Poll that build until processing is `VALID`. Read back its
   internal group, tester count, beta state and exact What to Test notes.
   Check eligible internal accounts against the live team list. Verify
   group access and individual invitation states separately.

A successful upload is separate from completed Apple processing and internal
availability. TestFlight delivery does not establish physical-device touch,
accessibility, audio, thermals, performance, or complete campaign balance.
Internal delivery does not submit the App Store draft for public review.
