#!/bin/bash
set -euo pipefail
exec "$(dirname "$0")/check_night_line.sh" --local-work "$@"
