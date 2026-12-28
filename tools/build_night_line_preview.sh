#!/bin/bash
# Export the current tree to a self-contained, locally signed Mac playtest.
# Neither this build nor its runtime shares the main game's profile.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
godot="${GODOT_BIN:-$(command -v godot || command -v godot4 || true)}"
if [[ -z "$godot" ]]; then
  for candidate in /Applications/Godot{,_mono}.app/Contents/MacOS/Godot; do
    if [[ -x "$candidate" ]]; then godot="$candidate"; break; fi
  done
fi
if [[ "$(uname -s)" != Darwin || ! -x "$godot" ]]; then
  echo 'Run on macOS and set GODOT_BIN to a Godot 4.7 executable.' >&2
  exit 2
fi
version="$("$godot" --version)"
release="${version%%.official*}"
templates="$HOME/Library/Application Support/Godot/export_templates"
archive="${GODOT_MACOS_TEMPLATE:-$templates/$release/macos.zip}"
if [[ ! -f "$archive" && -z "${GODOT_MACOS_TEMPLATE:-}" && "$release" != *.mono ]]; then
  archive="$templates/$release.mono/macos.zip"
fi
if [[ ! -f "$archive" ]]; then
  echo "Set GODOT_MACOS_TEMPLATE to macos.zip for $version." >&2
  exit 2
fi
mkdir -p build/night-line
touch build/.gdignore
dest="$(mktemp -d "$root/build/night-line/mac.XXXXXXXX")"
src="$(mktemp -d "${TMPDIR:-/tmp}/hq-mac.XXXXXXXX")"
trap 'rm -rf -- "$src"' EXIT
echo "Playtest directory $dest"
echo "$version" > "$dest/engine.txt"
rsync -a --exclude=proto --exclude=.DS_Store assets scenes scripts project.godot icon.svg icon.svg.import "$src/"
python3 - "$src/project.godot" <<'PY'
from pathlib import Path
import re,sys
p=Path(sys.argv[1])
s=p.read_text()
assert s.count('config/name="HackerQuest"')==1 and 'config/custom_user_dir_name=' not in s
s=re.sub(r'^MCP.*\n','',s,flags=re.M)
s=re.sub(r'\[editor_plugins\][^\[]+','',s)
s=s.replace('config/name="HackerQuest"','config/name="HackerQuest Night Line"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="HackerQuest-Night-Line-Preview"')
s=s.replace('window/size/window_width_override=720','window/size/window_width_override=450')
s=s.replace('window/size/window_height_override=1280','window/size/window_height_override=800')
p.write_text(s)
PY
cat > "$src/export_presets.cfg" <<EOF
[preset.0]
name="Night Line macOS"
platform="macOS"
runnable=true
advanced_options=true
export_filter="all_resources"
include_filter="assets/fonts/*.txt"
exclude_filter="**/.DS_Store"
export_path=""
script_export_mode=2
[preset.0.options]
custom_template/release="$archive"
application/bundle_identifier="local.colibricode.HackerQuest.NightLinePreview"
application/short_version="1.0"
application/version="1.0"
application/icon="res://assets/nightline/bell.svg"
application/architectures="universal"
codesign/codesign=0
EOF
check_task() {
  local log="$dest/$1.log" rc=0
  shift
  "$godot" --headless "$@" >"$log" 2>&1 || rc=$?
  if [[ "$rc" -ne 0 ]] || grep -Eq 'SCRIPT ERROR|Parse Error|SHADER ERROR|ERROR:|WARNING:|ObjectDB instances leaked' "$log"; then
    grep -En 'ERROR|WARNING|Failed|ObjectDB' "$log" | head -10 >&2 || true
    echo "Failure in $log." >&2
    exit 1
  fi
}
app="$dest/HackerQuest Night Line.app"
pack="$app/Contents/Resources/HackerQuest Night Line.pck"
zip="$dest/HackerQuest-Night-Line-macOS.zip"
# Godot 4.7.2 can crash in the concurrent font and texture import pass.
# Serialize this import in the disposable project and leave the export clean.
cp "$src/project.godot" "$dest/preview-project.tmp"
printf '\n[editor]\nimport/use_multiple_threads=false\n' >> "$src/project.godot"
check_task import --path "$src" --import
mv "$dest/preview-project.tmp" "$src/project.godot"
check_task export --path "$src" --export-release "Night Line macOS" "$app"
# This local playtest ships only GDScript. Sign the finished bundle with
# macOS so the Mono editor doesn't add unused JIT entitlements.
codesign --force --sign - --options runtime --timestamp=none "$app" >"$dest/sign.log" 2>&1
codesign --verify --deep --strict --verbose=2 "$app" >"$dest/signature.log" 2>&1
executable="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist")"
for arch in arm64 x86_64; do lipo "$app/Contents/MacOS/$executable" -verify_arch "$arch"; done
# Keep local files out of the resource search path during the pack check.
cd "$dest"
check_task boot --main-pack "$pack" --audio-driver Dummy --script "$root/tools/verify_night_line_pack.gd"
grep -q 'NIGHT LINE PACK PASSED' "$dest/boot.log"
"$app/Contents/MacOS/$executable" --headless --verbose --audio-driver Dummy --quit-after 20 >"$dest/native.log" 2>&1
if grep -Eq 'SCRIPT ERROR|ERROR:|WARNING:|ObjectDB instances leaked' "$dest/native.log" ||
    ! grep -Fq 'assets/audio/music/title.mp3' "$dest/native.log"; then
  echo "Check $dest/native.log for app startup or shutdown errors." >&2
  exit 1
fi
GODOT_BIN="$godot" "$root/tools/check_night_line_pack.sh" "$pack" "$dest"
ditto -c -k --keepParent "$app" "$zip"
unzip -tq "$zip" >"$dest/zip.log"
echo "Verified $app"
echo "Archive $zip"
