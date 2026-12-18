#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

bash -n bin/tmux-up
bash -n lib/layouts.sh
bash -n tests/run.sh

for file in layouts/*.yml; do
  grep -q '^name:' "$file"
  grep -q '^windows:' "$file"
done

list_output="$(bin/tmux-up --list)"
echo "$list_output" | grep -qx "standard"
echo "$list_output" | grep -qx "export-review"

dry_output="$(bin/tmux-up --dry-run --layout standard --session ci-check)"
echo "$dry_output" | grep -q "new-session -d -s ci-check -n shell"
echo "$dry_output" | grep -q "select-layout -t ci-check:shell even-horizontal"

if missing_output="$(bin/tmux-up --layout missing --dry-run 2>&1)"; then
  echo "missing layout should fail" >&2
  exit 1
fi
echo "$missing_output" | grep -q "layout not found: missing"

export_output="$(bin/tmux-up --dry-run --layout export-review --session export-check)"
echo "$export_output" | grep -q "new-window -t export-check -n checks"
echo "all checks passed"
