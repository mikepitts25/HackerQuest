#!/bin/bash
# Godot 4.7 / Bash 3+. Every write, including the legacy-save test, lives in a
# disposable profile. Run --preview on a graphical host for real GPU captures.
set -euo pipefail
# Earlier regression entry points share this isolation and error handling.
scope=all
case "${1:-}" in
  --fun-pass) scope=fun; shift ;;
  --local-work) scope=work; shift ;;
esac
case "${1:-}" in
  ""|--preview) ;;
  --profile) [[ "$scope" == all ]] || exit 2 ;;
  *) echo "Usage: GODOT_BIN=/path/to/godot $0 [--preview|--profile]" >&2; exit 2 ;;
esac
root="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
if [[ -z "$godot" ]]; then
  for candidate in /Applications/Godot{,_mono}.app/Contents/MacOS/Godot; do
    if [[ -x "$candidate" ]]; then godot="$candidate"; break; fi
  done
fi
if [[ -z "$godot" || ! -x "$godot" ]]; then
  echo 'Set GODOT_BIN to a Godot 4.7 executable.' >&2
  exit 2
fi
scratch="$(mktemp -d "${TMPDIR:-/tmp}/hackerquest.XXXXXXXX")"
profile="HackerQuest-Fun-QA-Night-Line-${scratch##*.}"
case "$(uname -s)" in
  Darwin) data_root="$HOME/Library/Application Support" ;;
  *) data_root="${XDG_DATA_HOME:-$HOME/.local/share}" ;;
esac
user_dir="$data_root/$profile"
if [[ -e "$user_dir" || -L "$user_dir" ]]; then
  rmdir "$scratch"
  echo 'QA profile already exists. Run again for a new ID.' >&2
  exit 2
fi
cleanup_qa_project() {
  rm -rf -- "$scratch"
  if [[ "${user_dir##*/}" == HackerQuest-Fun-QA-Night-Line-???????? ]]; then
    rm -rf -- "$user_dir"
  fi
}
trap cleanup_qa_project EXIT
if [[ "$scope" == all ]]; then
  mkdir -p "$root/build/night-line"
  touch "$root/build/.gdignore"
  logs="$(mktemp -d "$root/build/night-line/qa.XXXXXXXX")"
  export HACKERQUEST_QA_OUTPUT="$logs"
  echo "Logs and captures in $logs"
else
  logs="$scratch/.logs"
  mkdir -p "$logs"
  # Preserve the older scripts' /tmp output convention for requested images
  # and the economy report. The temporary project and its logs are disposable.
  export HACKERQUEST_QA_OUTPUT="${HACKERQUEST_QA_OUTPUT:-/tmp}"
  mkdir -p "$HACKERQUEST_QA_OUTPUT"
fi
echo "Engine $("$godot" --version)"
rsync -a --exclude=.git --exclude=.godot --exclude=.claude --exclude=.agents --exclude=AGENTS.md --exclude=docs --exclude=build \
  --exclude=server --exclude=addons "$root/" "$scratch/"
python3 - "$scratch/project.godot" "$profile" "${1:-}" <<'PY'
from pathlib import Path
import re,sys
p=Path(sys.argv[1])
s=p.read_text()
assert s.count('[application]') == 1 and 'config/custom_user_dir_name=' not in s
s=s.replace('[application]', '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="'+sys.argv[2]+'"')
s=re.sub(r'^MCP.*\n','',s,flags=re.M)
s=re.sub(r'\[editor_plugins\][^\[]+','',s)
if sys.argv[3]=='--preview' and sys.platform=='darwin':
    # Even a hidden macOS window can receive mouse motion between the
    # driver's press and release. Keep only the test's viewport events.
    assert s.count('[autoload]') == 1
    s=s.replace('[autoload]', '[autoload]\nQAHostIsolation="*res://qa_host.gd"')
    p.with_name('qa_host.gd').write_text('''extends Node
func _ready() -> void:
    if DisplayServer.get_name() != "headless":
        DisplayServer.window_set_input_event_callback(_ignore_host_input)
func _ignore_host_input(_event: InputEvent) -> void:
    pass
''')
s+='\n[editor]\nimport/use_multiple_threads=false\n'
p.write_text(s)
PY
check_stage() {
  local name="$1" marker="$2" log="$logs/$1.log" rc=0
  shift 2
  "$godot" --path "$scratch" "$@" >"$log" 2>&1 || rc=$?
  if [[ "$rc" -ne 0 ]] || grep -Eq 'SCRIPT ERROR|Parse Error|SHADER ERROR|ERROR:|FAIL:|WARNING:|ObjectDB instances leaked' "$log" ||
    { [[ -n "$marker" ]] && ! grep -Fq "$marker" "$log"; }; then
    echo "$name failed (engine exit $rc). See $log." >&2
    grep -En 'ERROR|WARNING|FAIL:|ObjectDB' "$log" | head -15 >&2 || true
    tail -10 "$log" >&2
    return 1
  fi
  echo "PASS $name"
  if [[ "$scope" != all && -n "$marker" ]]; then grep -F "$marker" "$log"; fi
  grep -E '^(CHECKS |CITY ROUTES PASSED|NIGHT LINE PASSED|DUELS PASSED|RUN )' "$log" || true
}
check_script() {
  local name="$1" marker="$2" file="$3"
  shift 3
  check_stage "$name" "$marker" "${mode[@]}" --fixed-fps 60 --quit-after 90000 --script "res://tests/$file.gd" "$@"
}
check_stage import "" --headless --import
if [[ "${1:-}" == "--profile" ]]; then
  check_stage profile "STREET PROFILE COMPLETE" --audio-driver Dummy --rendering-method mobile \
    --disable-vsync --max-fps 0 --quit-after 3200 --script res://tests/street_profile.gd
  echo "Measurements and captures in $logs"
  exit 0
fi
mode=(--headless)
if [[ "$scope" != work ]]; then
  check_stage smoke "SMOKE TEST PASSED" --headless --fixed-fps 60 --quit-after 5000 res://tests/smoke_test.tscn
  check_script cache "STREET CACHE TEST PASSED" street_cache_test
  check_script ui "MODERN UI TEST PASSED" modern_ui_test
fi
if [[ "$scope" == all ]]; then
  check_script keyboard "NAVIGATION PASSED" navigation_test
  check_script aspect "PORTRAIT LAYOUTS PASSED" portrait_test
  check_script type "READABILITY PASSED" readability_test
fi
if [[ "$scope" != fun ]]; then
  check_script work "LOCAL WORK TEST PASSED" local_work_test
  check_script orders "JOB ROUTES PASSED" job_routes_test
  check_script visits "JOB VISITS PASSED" job_visits_test
fi
if [[ "$scope" != all ]]; then
  if [[ "${1:-}" == "--preview" ]]; then
    mode=(--audio-driver Dummy --rendering-method mobile)
    if [[ "$scope" == fun ]]; then
      check_script scenes "FUN PASS PREVIEW PASSED" fun_pass_preview
      check_script controls "MODERN UI PREVIEW PASSED" modern_ui_preview
    else
      check_script gigs "LOCAL WORK PREVIEW PASSED" local_work_preview
      check_script delivery_views "JOB VISITS PASSED" job_visits_test
    fi
  fi
  exit 0
fi
check_script bench "WORKBENCH PASSED" workbench_test
check_script storefront "MARKET PASSED" market_test
check_script arcade "ARCADE PASSED" arcade_test
check_script rewards "REWARD CHECKPOINTS PASSED" reward_checkpoint_test
check_script rules "NIGHT LINE PASSED" night_line_test
check_script patches "PATCH CHECKS PASSED" patch_checks
check_script balance "DUELS PASSED" duel_test
check_script bay "TERMINUS PASSED" terminus_test
check_script practice "FIRST DUEL PASSED" first_duel_test
check_script routes "CITY ROUTES PASSED" city_routes_test
check_script neighborhoods "WALKING MAP PASSED" neighborhood_test
check_script undercity "UNDERCITY PASSED" undercity_test
check_script tide_rules "TIDE RULES PASSED" tide_rules_test
check_script tide_travel "TIDE TRAVEL PASSED" tide_travel_test
check_script tide_story "B-SIDE PASSED" tide_play_test
check_script tide_kitchen "SECOND HELPINGS PASSED" tide_supper_test
check_script tide_sizes "TIDE VIEWS PASSED" tide_views_test
check_script shore_rules "RETURN MAIL RULES PASSED" shore_rules_test
check_script shore_route "RETURN MAIL ROUTE PASSED" shore_play_test
check_script shore_input "RETURN MAIL INPUT PASSED" shore_input_test
check_script bus_rules "NIGHT BUS RULES PASSED" bus_rules_test
check_script bus_seats "NIGHT BUS SEATS PASSED" bus_seats_test
bus_routes() {
  check_script bus_play "NIGHT BUS JOURNEY PASSED" bus_play_test
  check_script bus_crew "NIGHT BUS CREW PASSED" bus_crew_test
  check_script bus_calls "NIGHT BUS CALLS PASSED" bus_calls_test
  check_script bus_ambush "NIGHT BUS AMBUSH PASSED" bus_ambush_test
  check_script bus_street "NIGHT BUS STREETS PASSED" bus_street_test
  check_script bus_weather "NIGHT BUS WEATHER PASSED" bus_weather_test
  check_script bus_crossing "NIGHT BUS CROSSINGS PASSED" bus_crossing_test
  check_script bus_input "NIGHT BUS INPUT PASSED" bus_input_test
  check_script bus_shift "NIGHT BUS SHIFTS PASSED" bus_shift_test
}
if [[ "${1:-}" != "--preview" ]]; then bus_routes; fi
check_script platform "PLATFORM REPAIRS PASSED" platform_repairs_test
check_script street_life "STREET LIFE PASSED" street_life_test
check_script bells "BELL TRAIL PASSED" bells_test
check_script rest "NIGHTSTAND PASSED" nightstand_test
check_script repairs "STATION PROJECTS PASSED" projects_test
check_script risk "TRACE CHOICES PASSED" trace_test
check_script atmosphere "WEATHER PASSED" weather_test
check_script audio "RADIO MIX PASSED" radio_test
check_script windowrules "TRAIN WINDOWS PASSED" window_test
check_script services "SERVICES TEST PASSED" services_test
check_script saves "SAVE COMPATIBILITY PASSED" save_compatibility
check_script operators "OPERATOR SLOTS PASSED" operators_test
check_script style "OPERATOR STYLE PASSED" operator_style_test
check_script voices "CAMPAIGN ROUTE COMPLETE" campaign_test
check_script fares "CAMPAIGN ROUTE COMPLETE" campaign_test -- --fare
check_script runner "CAMPAIGN ROUTE COMPLETE" campaign_test -- --runner --mixed --full-pay
check_script face "CAMPAIGN ROUTE COMPLETE" campaign_test -- --face --mixed --fare
check_script scrapper "CAMPAIGN ROUTE COMPLETE" campaign_test -- --scrapper --fare --full-pay
if [[ "${1:-}" == "--preview" ]]; then
  # This check needs the mixer's actual clock, not a fixed simulation step.
  check_stage tide_mix "LIVE MIX PASSED" --headless --audio-driver Dummy --max-fps 75 --quit-after 2000 --script res://tests/tide_mix_test.gd
  check_stage shore_mix "RETURN MAIL MIX PASSED" --headless --audio-driver Dummy --max-fps 75 --quit-after 15000 --script res://tests/shore_mix_test.gd
  check_stage bus_mix "NIGHT BUS MIX PASSED" --headless --audio-driver Dummy --max-fps 75 --quit-after 20000 --script res://tests/bus_mix_test.gd
  mode=(--audio-driver Dummy --rendering-method mobile)
  check_script screens "PORTRAIT LAYOUTS PASSED" portrait_test
  check_script patch_views "PATCH CHECKS PASSED" patch_checks
  check_script print "READABILITY PASSED" readability_test
  check_script portraits "CAST PREVIEW PASSED" cast_preview
  check_script walking "WALKING MAP PASSED" neighborhood_test
  check_script scenes "FUN PASS PREVIEW PASSED" fun_pass_preview
  check_script controls "MODERN UI PREVIEW PASSED" modern_ui_preview
  check_script focus "NAVIGATION PASSED" navigation_test
  check_script gigs "LOCAL WORK PREVIEW PASSED" local_work_preview
  check_script delivery_views "JOB VISITS PASSED" job_visits_test
  check_script instruments "WORKBENCH PASSED" workbench_test
  check_script merchandise "MARKET PASSED" market_test
  check_script cabinet "ARCADE PASSED" arcade_test
  check_script encounters "SERVICES TEST PASSED" services_test
  check_script legacy "SAVE COMPATIBILITY PASSED" save_compatibility
  check_script profiles "OPERATOR SLOTS PASSED" operators_test
  check_script looks "OPERATOR PREVIEW PASSED" operator_preview
  check_script style_images "OPERATOR STYLE PASSED" operator_style_test
  check_script letters "BELL TRAIL PASSED" bells_test
  check_script overnight "NIGHTSTAND PASSED" nightstand_test
  check_script passages "UNDERCITY PASSED" undercity_test
  check_script tide_world "TIDE TRAVEL PASSED" tide_travel_test
  check_script tide_performance "B-SIDE PASSED" tide_play_test
  check_script tide_supper "SECOND HELPINGS PASSED" tide_supper_test
  check_script tide_layout "TIDE VIEWS PASSED" tide_views_test
  check_script shore_views "RETURN MAIL VIEWS PASSED" shore_views_test
  check_script shore_shows "RETURN MAIL SHOWS PASSED" shore_stage_test
  check_script shore_street "RETURN MAIL STREET PASSED" shore_street_test
  check_script shore_epilogues "POSTSCRIPTS PASSED" shore_postscript_test
  check_script shore_album "RETURN MAIL ALBUM PASSED" shore_album_test
  check_script shore_windows "RETURN MAIL WINDOWS PASSED" shore_windows_test
  bus_routes
  check_script bus_views "NIGHT BUS PORTRAITS PASSED" bus_views_test
  check_script bus_story "NIGHT BUS WITNESSES PASSED" bus_story_test
  check_script platform_views "PLATFORM REPAIRS PASSED" platform_repairs_test
  check_script residents "STREET LIFE PASSED" street_life_test
  check_script stations "STATION PROJECTS PASSED" projects_test
  check_script pursuit "TRACE CHOICES PASSED" trace_test
  check_script weather "WEATHER PASSED" weather_test
  check_script storage "REWARD CHECKPOINTS PASSED" reward_checkpoint_test
  check_script radio "RADIO MIX PASSED" radio_test
  check_script windows "TRAIN WINDOWS PASSED" window_test
  check_script sightlines "TERMINUS PASSED" terminus_test
  check_script rematch "FIRST DUEL PASSED" first_duel_test
  check_script campaign "CAMPAIGN ROUTE COMPLETE" campaign_test
fi
echo "Night Line checks passed. Evidence in $logs"
