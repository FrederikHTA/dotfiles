#!/bin/bash
set -euo pipefail

export CONFIG_DIR="$(cd "$(dirname "$0")/.." && pwd)"
export MOCK_WORKSPACES=$'Deep Work\nBrowser\n'

# Record the configuration without changing the running bar.
flashspace() {
  [ "$*" = "list-workspaces" ] || return 1
  printf '%s' "$MOCK_WORKSPACES"
}
sketchybar() {
  printf '%s\n' "$*"
}
export -f flashspace sketchybar

output=$(bash "$CONFIG_DIR/sketchybarrc")
assert_contains() {
  if [[ "$output" != *"$1"* ]]; then
    printf 'FAIL: layout missing %s\n' "$1" >&2
    exit 1
  fi
}

assert_contains 'position=top height=40 color=0xf0241d3f blur_radius=0'
assert_contains 'topmost=window font_smoothing=on shadow=off padding_left=10 padding_right=5'
assert_contains '--add item flashspace.1 left'
assert_contains 'label=Deep Work'
assert_contains 'flashspace workspace --number 1'
assert_contains 'padding_left=3 padding_right=3 background.drawing=on background.color=0xc0241d3f'
assert_contains '--subscribe flashspace.1 flashspace_workspace_change'
if [[ "$output" == *'--add bracket workspaces'* ]]; then
  printf 'FAIL: workspace buttons were grouped into a shared bracket\n' >&2
  exit 1
fi
if [[ "$output" == *'front_app'* ]]; then
  printf 'FAIL: focused-app item is still configured\n' >&2
  exit 1
fi
assert_contains '--add item clock right'
assert_contains 'click_script=open -a Calendar'
assert_contains '--add item battery right'
assert_contains '--add item volume right'
assert_contains '--add item spotify right'
assert_contains '--add item weather right'
assert_contains 'update_freq=1800'
assert_contains '--subscribe weather system_woke'

export MOCK_WORKSPACES=''
output=$(bash "$CONFIG_DIR/sketchybarrc")
if [[ "$output" == *'--add item flashspace.'* ]]; then
  printf 'FAIL: empty workspace list created buttons\n' >&2
  exit 1
fi
printf 'PASS: full-width layout, workspace integration, and widgets\n'
