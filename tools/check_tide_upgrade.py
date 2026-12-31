"""Upgrade synthetic operators from released IPAs or their tiny saved fixtures."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests/fixtures/upgrade"
FILES = ("save.json", "operator_2.json", "operator_3.json")


def replay(godot, home, pack, phase, build):
    env = dict(os.environ, HOME=str(home), CFFIXED_USER_HOME=str(home),
               HQ_UPGRADE_TEST=str(home), HQ_UPGRADE_FROM=str(build))
    cmd = [godot, "--headless", "--audio-driver", "Dummy",
           "--main-pack", str(pack), "--script", str(home / "upgrade.gd"),
           "--quit-after", "1000", "--", phase]
    result = subprocess.run(cmd, cwd=home, env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, timeout=100)
    print(result.stdout.strip())
    bad = ("ERROR:", "WARNING:", "FAIL:", "ObjectDB instances leaked")
    if result.returncode or any(word in result.stdout for word in bad) or "UPGRADE PASS " + phase not in result.stdout:
        raise SystemExit("Failed to verify " + phase)




def digest(data):
    return hashlib.sha256(data).hexdigest()


def verify(godot, build, args):
    release = json.loads((ROOT / f"docs/qa/testflight-1.0.0-{build}/artifact-checks.json").read_text())
    fixture = FIXTURES / f"build-{build}"
    manifest = {k: release[k] for k in ("build", "sourceRevision", "ipaSHA256", "pckSHA256")}
    with tempfile.TemporaryDirectory(prefix="hq-operator-") as dirname:
        home = Path(dirname).resolve()
        shutil.copyfile(ROOT / "tools/verify_tide_upgrade.gd", home / "upgrade.gd")
        support = home / "Library/Application Support"
        support.mkdir(parents=True)
        original = support / "Godot/app_userdata/HackerQuest"
        if args.ipa:
            if digest(args.ipa.read_bytes()) != manifest["ipaSHA256"]:
                raise SystemExit(f"The build {build} IPA does not match the project receipt.")
            with zipfile.ZipFile(args.ipa) as archive:
                data = archive.read("Payload/HackerQuest.app/HackerQuest.pck")
            if digest(data) != manifest["pckSHA256"]:
                raise SystemExit(f"The build {build} game data does not match its receipt.")
            old = home / f"build{build}.pck"
            old.write_bytes(data)
            print(f"Verified the build {build} IPA and game data.")
            replay(godot, home, old, "create", build)
            if args.capture:
                # The driver is confined to this fresh, private home. Do not
                # capture any existing profile, backups, logs or credentials.
                manifest["slots"] = {name: digest((original / name).read_bytes()) for name in FILES}
                fixture.mkdir(parents=True, exist_ok=False)
                for name in FILES:
                    shutil.copyfile(original / name, fixture / name)
                (fixture / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
                print(f"Captured three synthetic operators for build {build}.")
                return
        else:
            manifest["slots"] = {name: digest((fixture / name).read_bytes()) for name in FILES}
            if manifest != json.loads((fixture / "manifest.json").read_text()):
                raise SystemExit(f"Build {build} fixture provenance check failed.")
            original.mkdir(parents=True)
            for name in FILES:
                shutil.copyfile(fixture / name, original / name)
            print(f"Using verified synthetic saves from build {build}.")
        # iOS exports read the original slots in place. The Mac playtest has
        # its own profile, so make identical copies there as well.
        target = support / "HackerQuest-Night-Line-Preview"
        target.mkdir()
        for filename in FILES:
            shutil.copyfile(original / filename, target / filename)
        replay(godot, home, args.preview, "resume", build)
        replay(godot, home, args.preview, "reopen", build)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("preview", type=Path, nargs="?", help="New iOS game data or local macOS playtest .pck")
    parser.add_argument("--from-build", type=int, choices=[5, 6, 7], help="Run just one source version")
    parser.add_argument("--ipa", type=Path, help="Recreate the source saves in the specified archived release")
    parser.add_argument("--capture", action="store_true", help="Write missing test fixtures from the verified IPA")
    args = parser.parse_args()
    if args.ipa and not args.from_build:
        parser.error("--ipa requires --from-build")
    if args.capture and (not args.ipa or args.preview):
        parser.error("Use --capture only with --ipa and --from-build, without a destination pack.")
    if not args.capture and not args.preview:
        parser.error("Supply the destination game data.")
    if args.preview:
        args.preview = args.preview.resolve(strict=True)
        print("Destination SHA-256", digest(args.preview.read_bytes()))
    godot = os.environ.get("GODOT_BIN") or shutil.which("godot") or shutil.which("godot4")
    if sys.platform != "darwin" or not godot:
        parser.error("Use a Mac with GODOT_BIN set to the tested Godot 4.7.2 executable.")
    for build in ([args.from_build] if args.from_build else [5, 6, 7]):
        verify(str(Path(godot).resolve(strict=True)), build, args)


if __name__ == "__main__":
    main()
