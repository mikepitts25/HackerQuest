"""Exercise an upgrade from the retained build 5 IPA to a local Night Line pack."""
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
REFERENCE = ROOT / "docs/qa/testflight-1.0.0-5/artifact-checks.json"


def replay(godot, home, pack, phase):
    env = dict(os.environ, HOME=str(home), CFFIXED_USER_HOME=str(home), HQ_UPGRADE_TEST=str(home))
    cmd = [godot, "--headless", "--audio-driver", "Dummy",
           "--main-pack", str(pack), "--script", str(home / "upgrade.gd"),
           "--quit-after", "1000", "--", phase]
    result = subprocess.run(cmd, cwd=home, env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, timeout=100)
    print(result.stdout.strip())
    bad = ("ERROR:", "WARNING:", "FAIL:", "ObjectDB instances leaked")
    if result.returncode or any(word in result.stdout for word in bad) or "UPGRADE PASS " + phase not in result.stdout:
        raise SystemExit("Failed to verify " + phase)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("preview", type=Path, help="New iOS game data or local macOS playtest .pck")
    parser.add_argument("--ipa", type=Path, default=ROOT / "build/ios/testflight-1.0.0-5/HackerQuest.ipa")
    args = parser.parse_args()
    godot = os.environ.get("GODOT_BIN") or shutil.which("godot") or shutil.which("godot4")
    if sys.platform != "darwin" or not godot:
        parser.error("Use a Mac with GODOT_BIN set to the tested Godot 4.7.2 executable.")
    godot = str(Path(godot).resolve(strict=True))
    pack = args.preview.resolve(strict=True)
    release = json.loads(REFERENCE.read_text())
    if hashlib.sha256(args.ipa.read_bytes()).hexdigest() != release["ipaSHA256"]:
        parser.error("The retained build 5 IPA does not match the project receipt.")
    with zipfile.ZipFile(args.ipa) as archive:
        data = archive.read("Payload/HackerQuest.app/HackerQuest.pck")
    if hashlib.sha256(data).hexdigest() != release["pckSHA256"]:
        parser.error("The build 5 game data does not match its receipt.")
    with tempfile.TemporaryDirectory(prefix="hq-operator-") as dirname:
        home = Path(dirname).resolve()
        old = home / "build5.pck"
        old.write_bytes(data)
        shutil.copyfile(ROOT / "tools/verify_tide_upgrade.gd", home / "upgrade.gd")
        support = home / "Library/Application Support"
        support.mkdir(parents=True)
        print("Build 5 package and game data match. Preview SHA-256", hashlib.sha256(pack.read_bytes()).hexdigest())
        replay(godot, home, old, "create")
        # iOS exports read the original slots in place. The Mac playtest has
        # its own profile, so make identical copies there as well.
        original = support / "Godot/app_userdata/HackerQuest"
        target = support / "HackerQuest-Night-Line-Preview"
        target.mkdir()
        for filename in ("save.json", "operator_2.json", "operator_3.json"):
            shutil.copyfile(original / filename, target / filename)
        replay(godot, home, pack, "resume")
        replay(godot, home, pack, "reopen")


if __name__ == "__main__":
    main()
