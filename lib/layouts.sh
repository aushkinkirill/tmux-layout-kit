# shellcheck shell=bash

layout_root() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  echo "$script_dir"
}

layout_dir() {
  local root
  root="$(layout_root)"
  echo "$root/layouts"
}

layout_path() {
  local name="$1"
  local dir
  dir="$(layout_dir)"
  echo "$dir/$name.yml"
}

layout_exists() {
  local name="$1"
  local path
  path="$(layout_path "$name")"
  [[ -f "$path" ]]
}

layout_field() {
  local file="$1"
  local key="$2"
  awk -v key="$key" '
    $0 ~ "^[[:space:]]*" key ":[[:space:]]*" {
      sub("^[[:space:]]*" key ":[[:space:]]*", "", $0)
      print $0
      exit
    }
  ' "$file"
}

layout_windows() {
  local file="$1"
  awk '
    function emit() {
      if (name != "") {
        print name "|" panes "|" layout
      }
    }
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*windows:[[:space:]]*$/ { in_windows = 1; next }
    in_windows && /^[[:space:]]*-[[:space:]]*name:/ {
      emit()
      name = $0
      sub(/^[[:space:]]*-[[:space:]]*name:[[:space:]]*/, "", name)
      panes = 1
      layout = "tiled"
      next
    }
    in_windows && /^[[:space:]]*panes:[[:space:]]*/ {
      line = $0
      sub(/^[[:space:]]*panes:[[:space:]]*/, "", line)
      panes = line
      next
    }
    in_windows && /^[[:space:]]*layout:[[:space:]]*/ {
      line = $0
      sub(/^[[:space:]]*layout:[[:space:]]*/, "", line)
      layout = line
      next
    }
    END { emit() }
  ' "$file"
}

layout_validate() {
  local file="$1"
  local name
  local windows
  name="$(layout_field "$file" "name")"
  if [[ -z "$name" ]]; then
    echo "layout is missing name: $file" >&2
    return 1
  fi
  windows="$(layout_windows "$file")"
  if [[ -z "$windows" ]]; then
    echo "layout has no windows: $file" >&2
    return 1
  fi
  while IFS='|' read -r window panes layout; do
    if [[ ! "$panes" =~ ^[1-9][0-9]*$ ]]; then
      echo "invalid pane count for $window: $panes" >&2
      return 1
    fi
    if [[ ! "$layout" =~ ^[a-z-]+$ ]]; then
      echo "invalid layout name for $window: $layout" >&2
      return 1
    fi
  done <<< "$windows"
  return 0
}

layout_list() {
  local dir
  dir="$(layout_dir)"
  local file
  local name
  for file in "$dir"/*.yml; do
    [[ -e "$file" ]] || continue
    name="$(layout_field "$file" "name")"
    if [[ -n "$name" ]]; then
      echo "$name"
    fi
  done
}
