#!/usr/bin/env bash
# Dependency-free checks for the tmux-up bootstrap script.
set -u

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
export ROOT_DIR
# shellcheck source=../lib/layouts.sh
. "${ROOT_DIR}/lib/layouts.sh"

failures=0

check() {
  local label="$1"
  shift
  if "$@"; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s\n' "$label"
    failures=$((failures + 1))
  fi
}

contains() {
  case "$1" in
    *"$2"*) return 0 ;;
    *) return 1 ;;
  esac
}

run_dry() {
  "${ROOT_DIR}/bin/tmux-up" --dry-run "$@"
}

out="$(run_dry --list)"
check "list includes dev" contains "$out" "dev"
check "list includes review" contains "$out" "review"

out="$(run_dry --layout dev --session work)"
check "dry run creates the session" contains "$out" "new-session -d -s work -n edit"
check "dry run adds the logs window" contains "$out" "new-window -t work: -n logs"
check "dry run ends with attach" contains "$out" "attach-session -t work"

out="$(run_dry --layout review --session pr)"
check "review layout starts with diff" contains "$out" "new-session -d -s pr -n diff"

out="$(run_dry --help)"
check "help mentions the layout flag" contains "$out" "--layout"

"${ROOT_DIR}/bin/tmux-up" --layout missing --dry-run >/dev/null 2>&1
status=$?
check "unknown layout exits 2" [ "$status" -eq 2 ]

"${ROOT_DIR}/bin/tmux-up" --session "Bad Name" --dry-run >/dev/null 2>&1
status=$?
check "invalid session exits 2" [ "$status" -eq 2 ]

if command -v python3 >/dev/null 2>&1; then
  check "layout files are valid json" python3 -c 'import glob,json,sys; [json.load(open(p)) for p in glob.glob(sys.argv[1] + "/*.json")]' "${ROOT_DIR}/layouts"
fi

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all checks passed\n'
