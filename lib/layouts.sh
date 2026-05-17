#!/usr/bin/env bash
# Helpers for reading versioned layout files from layouts/*.json.
# Layout files are JSON arrays with one window object per line so the
# bootstrap script can stay dependency free.

layout_dir() {
  printf '%s\n' "${TMUX_UP_LAYOUT_DIR:-${ROOT_DIR:-.}/layouts}"
}

valid_layout_name() {
  case "${1:-}" in
    ''|*[!a-z0-9_-]*) return 1 ;;
    *) return 0 ;;
  esac
}

layout_path() {
  printf '%s/%s.json\n' "$(layout_dir)" "$1"
}

layout_exists() {
  valid_layout_name "$1" || return 1
  [ -f "$(layout_path "$1")" ]
}

list_layouts() {
  local dir file
  dir="$(layout_dir)"
  [ -d "$dir" ] || return 0
  for file in "$dir"/*.json; do
    [ -e "$file" ] || continue
    basename "$file" .json
  done | sort
}

layout_windows() {
  local file line name command
  valid_layout_name "$1" || return 1
  file="$(layout_path "$1")"
  [ -f "$file" ] || return 1
  while IFS= read -r line; do
    case "$line" in
      *'"name"'*) ;;
      *) continue ;;
    esac
    name="$(printf '%s' "$line" | sed -n 's/.*"name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
    command="$(printf '%s' "$line" | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
    [ -n "$name" ] || continue
    printf '%s\t%s\n' "$name" "$command"
  done < "$file"
}
