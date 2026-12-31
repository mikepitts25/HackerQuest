#!/bin/bash
# Replay both extremes of the campaign against a production or preview
# resource pack. Only the test drivers are external. Keep every save out of the bundle
# and out of the player's normal and playtest profiles.
set -euo pipefail
if [[ "$(uname -s)" != Darwin || "$#" -ne 2 || ! -f "$1" || "$1" != *.pck ]]; then
  echo 'Usage on macOS: GODOT_BIN=/path/to/godot tools/check_night_line_pack.sh game.pck output_directory' >&2
  exit 2
fi
root="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
if [[ ! -x "$godot" ]]; then echo "Set GODOT_BIN to a Godot 4.7 executable." >&2; exit 2; fi
godot="$(cd "$(dirname "$godot")" && pwd)/$(basename "$godot")"
pack="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
mkdir -p "$2"
out="$(cd "$2" && pwd)"
area="$(mktemp -d "${TMPDIR:-/tmp}/hq-pack.XXXXXXXX")"
trap 'rm -rf -- "$area"' EXIT
cd "$area"
area="$(pwd -P)"
# An export deliberately excludes res://tests. Redirect just the test driver
# dependencies to this temporary directory. The copy refuses to start unless
# Godot actually isolated the profile, even if a home override is ignored.
python3 - "$root/tests" "$area" <<'PY'
from pathlib import Path
import json,sys
source,root = map(Path,sys.argv[1:])
def load_driver(name, *dependencies):
    code = (source / name).read_text()
    for dependency in dependencies:
        ref = f'"res://tests/{dependency}"'
        if code.count(ref) != 1: raise RuntimeError(f"Check dependency in {name}")
        code = code.replace(ref,json.dumps(str(root/dependency)))
    return code
(root/'qa_shutdown.gd').write_bytes((source/'qa_shutdown.gd').read_bytes())
driver = load_driver("route_driver.gd","qa_shutdown.gd")
gate = "if not _test_profile():"
if driver.count(gate) != 1: raise RuntimeError("Missing save protection")
support = root / 'Library/Application Support'
support.mkdir(parents=True,exist_ok=True)
profiles = [support/'HackerQuest-Night-Line-Preview',support/'Godot/app_userdata/HackerQuest']
reject = "if OS.get_user_data_dir() not in " + json.dumps(list(map(str,profiles))) + ":"
driver = driver.replace(gate, reject)
boot = (source.parent/'tools/verify_night_line_pack.gd').read_text()
boot_gate = 'if ProjectSettings.get_setting("application/config/custom_user_dir_name","") != "HackerQuest-Night-Line-Preview":'
if boot.count(boot_gate) != 1: raise RuntimeError("Unexpected launch profile check")
(root/'verify_night_line_pack.gd').write_text(boot.replace(boot_gate,reject))
(root/'portrait_test.gd').write_text(load_driver("portrait_test.gd","route_driver.gd"))
(root/'navigation_test.gd').write_text(load_driver("navigation_test.gd","route_driver.gd"))
(root/'operator_style_test.gd').write_text(load_driver("operator_style_test.gd","navigation_test.gd"))
(root/'arcade_test.gd').write_text(load_driver("arcade_test.gd","portrait_test.gd"))
(root/'route_driver.gd').write_text(driver)
(root/'campaign_test.gd').write_text(load_driver("campaign_test.gd","route_driver.gd"))
for case in ("tide_travel_test.gd", "tide_play_test.gd"):
    (root/case).write_text(load_driver(case,"route_driver.gd"))
(root/'tide_supper_test.gd').write_text(load_driver("tide_supper_test.gd","tide_play_test.gd"))
(root/'shore_solver.gd').write_bytes((source/'shore_solver.gd').read_bytes())
for name in ("shore_rules_test.gd","shore_play_test.gd","shore_input_test.gd"):
    (root/name).write_text(load_driver(name,"route_driver.gd","shore_solver.gd"))
for name in ("shore_album_test.gd","shore_street_test.gd","shore_postscript_test.gd","shore_mix_test.gd"):
    (root/name).write_text(load_driver(name,"route_driver.gd"))
for name in ("bus_driver.gd","bus_rules_test.gd"):
    (root/name).write_text(load_driver(name,"route_driver.gd"))
for name in ("bus_seats_test.gd","bus_play_test.gd","bus_crew_test.gd","bus_calls_test.gd","bus_ambush_test.gd",
             "bus_street_test.gd","bus_weather_test.gd","bus_crossing_test.gd","bus_shift_test.gd"):
    (root/name).write_text(load_driver(name,"bus_driver.gd"))
(root/'bus_input_test.gd').write_text(load_driver("bus_input_test.gd","navigation_test.gd"))
(root/'bus_mix_test.gd').write_text(load_driver("bus_mix_test.gd","shore_mix_test.gd","bus_driver.gd"))
PY
replay() {
  local log="$out/pack-$1.log" code="$2" marker="$3" rc=0
  shift 3
  # The shutdown test waits for the real audio mixer to release its buffers.
  # Only accelerate drivers that explicitly drain the mixer before quitting.
  local pace=(--fixed-fps 60 --quit-after 60000)
  if [[ "$code" == verify_night_line_pack ]]; then pace=(--quit-after 600); fi
  if [[ "$code" == shore_mix_test ]]; then pace=(--max-fps 75 --quit-after 15000); fi
  if [[ "$code" == bus_mix_test ]]; then pace=(--max-fps 75 --quit-after 20000); fi
  HOME="$area" CFFIXED_USER_HOME="$area" "$godot" --headless --audio-driver Dummy \
    --main-pack "$pack" --script "$area/$code.gd" "${pace[@]}" "$@" >"$log" 2>&1 || rc=$?
  if [[ "$rc" -ne 0 ]] || grep -Eq 'ERROR:|WARNING:|FAIL:|ObjectDB instances leaked' "$log" ||
    ! grep -Fq "$marker" "$log" ||
    { [[ "$code" != verify_night_line_pack ]] && ! grep -Eq '^CHECKS [1-9][0-9]* FAILURES 0$' "$log"; }; then
    tail -14 "$log" >&2
    echo "Pack check failed. See $log." >&2
    return 1
  fi
  grep -E '^RUN |^CHECKS |^NIGHT LINE PACK PASSED|^ARCADE PASSED' "$log"
}
replay boot verify_night_line_pack 'NIGHT LINE PACK PASSED'
replay style operator_style_test 'OPERATOR STYLE PASSED'
replay voices campaign_test 'CAMPAIGN ROUTE COMPLETE'
replay fares campaign_test 'CAMPAIGN ROUTE COMPLETE' -- --fare
replay arcade arcade_test 'ARCADE PASSED'
replay tide_travel tide_travel_test 'TIDE TRAVEL PASSED'
replay tide_story tide_play_test 'B-SIDE PASSED'
replay tide_kitchen tide_supper_test 'SECOND HELPINGS PASSED'
replay shore_rules shore_rules_test 'RETURN MAIL RULES PASSED'
replay shore_route shore_play_test 'RETURN MAIL ROUTE PASSED'
replay shore_input shore_input_test 'RETURN MAIL INPUT PASSED'
replay shore_street shore_street_test 'RETURN MAIL STREET PASSED'
replay shore_epilogues shore_postscript_test 'POSTSCRIPTS PASSED'
replay shore_album shore_album_test 'RETURN MAIL ALBUM PASSED'
replay shore_mix shore_mix_test 'RETURN MAIL MIX PASSED'
replay bus_rules bus_rules_test 'NIGHT BUS RULES PASSED'
replay bus_seats bus_seats_test 'NIGHT BUS SEATS PASSED'
replay bus_play bus_play_test 'NIGHT BUS JOURNEY PASSED'
replay bus_crew bus_crew_test 'NIGHT BUS CREW PASSED'
replay bus_calls bus_calls_test 'NIGHT BUS CALLS PASSED'
replay bus_ambush bus_ambush_test 'NIGHT BUS AMBUSH PASSED'
replay bus_street bus_street_test 'NIGHT BUS STREETS PASSED'
replay bus_weather bus_weather_test 'NIGHT BUS WEATHER PASSED'
replay bus_crossing bus_crossing_test 'NIGHT BUS CROSSINGS PASSED'
replay bus_input bus_input_test 'NIGHT BUS INPUT PASSED'
replay bus_shift bus_shift_test 'NIGHT BUS SHIFTS PASSED'
replay bus_mix bus_mix_test 'NIGHT BUS MIX PASSED'
echo 'Both exported campaigns and their reloads passed.'
