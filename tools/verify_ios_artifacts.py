"""Cross-check a HackerQuest release on macOS, with no network or private key access."""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import pathlib
import plistlib
import re
import subprocess
import tempfile
import tarfile
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
APP, BUNDLE = "6830754925", "com.colibricodellc.hackerquest"
TEAM, PROFILE = "33YM89B48D", "HackerQuest App Store Colibri"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def command(*args):
    return subprocess.run(args, cwd=ROOT, check=True, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE).stdout


def plist(path):
    return plistlib.loads(path.read_bytes())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_manifest(stage, retained):
    manifest = json.loads((stage / "source-manifest.json").read_text())
    rev = manifest["revision"]
    require(re.fullmatch("[0-9a-f]{40}", rev), "Expected full release SHA")
    require(command("git", "rev-parse", rev + "^{commit}").decode().strip() == rev, "Unknown revision")
    source = stage / "source"
    names = command("git", "ls-tree", "-r", "--name-only", "-z", rev).decode().split("\0")
    excluded = {"docs", "tests", "tools", "server", "addons", "build"}
    expected = {p for p in names if p and p.split("/")[0] not in excluded
                and not p.startswith("scenes/proto/") and not any(x.startswith(".") for x in p.split("/"))}
    require(expected == set(manifest["files"]), "Committed source set mismatch")
    # Recompute the manifest from the release commit. Stream Git's tar output
    # so the same check works after the disposable export workspace is gone.
    checked = set()
    with subprocess.Popen(["git", "archive", "--format=tar", rev], cwd=ROOT, stdout=subprocess.PIPE) as proc:
        with tarfile.open(fileobj=proc.stdout, mode="r|") as tree:
            for entry in tree:
                if entry.name not in expected:
                    continue
                require(entry.isfile(), "Non-file in release tree " + entry.name)
                data = tree.extractfile(entry).read()
                if entry.name == "project.godot":
                    text = "\n".join(line for line in data.decode().split("\n") if not line.startswith(
                        ("MCPScreenshot=", "MCPInputService=", "MCPGameInspector=")))
                    data = re.sub(r"\[editor_plugins\]\s*enabled=.*?\n", "", text, flags=re.S).encode()
                    require(b"MCP" not in data and b"[editor_plugins]" not in data and
                            b"custom_user_dir_name" not in data, "Unexpected runtime configuration")
                checksum = manifest["files"][entry.name]
                require(hashlib.sha256(data).hexdigest() == checksum, "Source mismatch " + entry.name)
                if not retained:
                    require(digest(source / entry.name) == checksum, "Modified staged source " + entry.name)
                checked.add(entry.name)
        proc.stdout.read()
        require(proc.wait() == 0 and checked == expected, "Failed to verify every committed source file")
    if not retained:
        require(not any((source / name).exists() for name in excluded), "Developer directory in snapshot")
    return rev, len(expected)


def check_app(app, version, build, cert):
    command("codesign", "--verify", "--deep", "--strict", app)
    info = plist(app / "Info.plist")
    for key, expected in {
        "CFBundleIdentifier": BUNDLE, "CFBundleVersion": build,
        "CFBundleShortVersionString": version, "UIDeviceFamily": [1, 2],
        "UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait"],
        "ITSAppUsesNonExemptEncryption": False,
    }.items():
        require(info.get(key) == expected, "Unexpected " + key)
    require(not [key for key in info if key.endswith("UsageDescription") and not info[key]],
            "Empty permission note")
    require(command("lipo", "-archs", app / info["CFBundleExecutable"]).decode().split() == ["arm64"],
            "Unexpected architecture")
    ent = plistlib.loads(command("codesign", "-d", "--entitlements", ":-", app))
    profile = plistlib.loads(command("security", "cms", "-D", "-i", app / "embedded.mobileprovision"))
    require(profile["Name"] == PROFILE and profile["TeamIdentifier"] == [TEAM], "Wrong distribution profile")
    require(profile["ExpirationDate"].replace(tzinfo=dt.timezone.utc) > dt.datetime.now(dt.timezone.utc),
            "Profile expired")
    require(not profile.get("ProvisionedDevices") and not profile.get("ProvisionsAllDevices"),
            "Expected App Store distribution")
    for values in (ent, profile["Entitlements"]):
        require(values["application-identifier"] == TEAM + "." + BUNDLE and
                values["get-task-allow"] is False and values["beta-reports-active"] is True and
                values["com.apple.developer.team-identifier"] == TEAM, "Entitlements mismatch")
    with tempfile.TemporaryDirectory() as work:
        prefix = pathlib.Path(work) / "signer"
        command("codesign", "-d", "--extract-certificates=" + str(prefix), app)
        leaf = prefix.with_name("signer0").read_bytes()
        require(leaf in profile["DeveloperCertificates"] and hashlib.sha1(leaf).hexdigest().upper() == cert,
                "Embedded signing certificate mismatch")
    return info, profile["UUID"]


def check_receipts(stage, result):
    """Match the historical TestFlight readback to this exact signed build."""
    status = json.loads((stage / "apple-status.json").read_text())
    receipt = json.loads((stage / "upload-receipt.json").read_text())
    validation = json.loads((stage / "apple-validation.json").read_text())
    for data, action in [(validation, "validate"), (receipt, "upload")]:
        require(data["operation"] == action and data["success"] and data["exitCode"] == 0,
                "Unsuccessful " + action)
        require(all(data[k] == result[k] for k in ("version", "build", "ipaSHA256")),
                "Wrong IPA for " + action)
    require(receipt["ipaBytes"] == result["ipaBytes"] and receipt["deliveryId"] and
            receipt["deliveryId"] == status["deliveryId"] == status["buildId"] and
            all(result[k] == status[k] for k in ("appId", "bundleId", "version", "build")),
            "Delivery receipt mismatch")
    group = status["internalGroup"]
    require(status["processingState"] == "VALID" and status["buildAudienceType"] == "INTERNAL_ONLY" and
            status["beta"]["internalBuildState"] == "IN_BETA_TESTING" and
            group["name"] == "Internal iPhone Testing" and group["isInternalGroup"] and
            group["buildAssigned"] and sum(status["testerStates"].values()) == group["testerCount"] > 0,
            "Incomplete internal TestFlight readback")
    name = "docs/submission/testflight-{}-{}.txt".format(result["version"], result["build"])
    # App Store Connect received the text without the file's final newline.
    notes = command("git", "show", result["sourceRevision"] + ":" + name).rstrip(b"\n")
    require(notes and status["testerNotesVerified"] and
            hashlib.sha256(notes).hexdigest() == status["testerNotesSha256"], "Tester notes mismatch")


def verify(stage, archive, delivery, version, build, retained=False):
    rev, count = source_manifest(stage, retained)
    record = json.loads((stage / "artifact-checks.json").read_text()) if retained else {}
    opts = plist(delivery / "ExportOptions.plist")
    require(opts["method"] == "app-store-connect" and opts["testFlightInternalTestingOnly"] is True
            and opts["manageAppVersionAndBuildNumber"] is False and opts["teamID"] == TEAM
            and opts["signingStyle"] == "manual" and opts["provisioningProfiles"][BUNDLE] == PROFILE,
            "Expected a manually signed internal export")
    cert = opts["signingCertificate"]
    if not retained:
        require(cert == plist(stage / "export-options.plist")["signingCertificate"], "Signing identity changed")
    ipa = delivery / "HackerQuest.ipa"
    report = plist(delivery / "DistributionSummary.plist")[ipa.name][0]
    require(report["certificate"]["type"] == "Apple Distribution" and
            report["certificate"]["SHA1"].upper() == cert and report["buildNumber"] == build,
            "Wrong export identity or build")
    saved = archive / "Products/Applications/HackerQuest.app"
    symbols = archive / "dSYMs/HackerQuest.app.dSYM"
    binary = saved / "HackerQuest"
    uuid = command("dwarfdump", "--uuid", binary).decode().split()[1]
    require(command("dwarfdump", "--uuid", symbols).decode().split()[1] == uuid, "Mismatched dSYM")
    with tempfile.TemporaryDirectory() as scratch:
        with zipfile.ZipFile(ipa) as z:
            require(z.testzip() is None, "Damaged IPA")
            require(not any(n.lower().endswith((".p8", ".p12", ".pem")) for n in z.namelist()),
                    "Private credential filename in app")
        command("ditto", "-x", "-k", ipa, scratch)
        exported = pathlib.Path(scratch) / "Payload/HackerQuest.app"
        _, aid = check_app(saved, version, build, cert)
        info, eid = check_app(exported, version, build, cert)
        require(aid == eid, "Archive and IPA profiles differ")
        require(uuid == command("dwarfdump", "--uuid", exported / "HackerQuest").decode().split()[1],
                "IPA does not correspond to this archive")
        pack_hash = record["pckSHA256"] if retained else digest(stage / "HackerQuest.pck")
        require(all(digest(x / "HackerQuest.pck") == pack_hash for x in (saved, exported)),
                "Staged, archived and exported packs differ")
    result = dict(version=version, build=build, appId=APP, bundleId=BUNDLE, team=TEAM, sourceRevision=rev,
                sourceFiles=count, sourceManifestVerified=True, developmentMCPExcluded=True,
                distributionProfile=PROFILE, certificateMatches=True, internalOnly=True,
                signatureVerified=True, symbolsMatch=True, executableUUID=uuid,
                ipaSHA256=digest(ipa), ipaBytes=ipa.stat().st_size, pckSHA256=pack_hash,
                sdk=info["DTSDKName"], minimumOS=info["MinimumOSVersion"], devices=info["UIDeviceFamily"],
                orientations=info["UISupportedInterfaceOrientations"])
    if retained:
        require(result == record, "Release artifacts do not match the stored verification")
        check_receipts(stage, result)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ["stage", "archive", "delivery"]:
        parser.add_argument(key, type=lambda s: pathlib.Path(s).resolve())
    parser.add_argument("--retained", action="store_true",
                        help="Use the receipt directory as stage after removing the temporary Xcode project")
    parser.add_argument("version")
    parser.add_argument("build")
    print(json.dumps(verify(**vars(parser.parse_args())), indent=2))
