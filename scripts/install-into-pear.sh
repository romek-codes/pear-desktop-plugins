#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 /path/to/pear-desktop" >&2
  exit 1
fi

pear_root=$1
plugins_dir="$pear_root/src/plugins"
repo_root="$(cd "$(dirname "$0")/.." && pwd)"

if [[ ! -d "$pear_root" ]]; then
  echo "pear checkout not found: $pear_root" >&2
  exit 1
fi

if [[ ! -f "$pear_root/package.json" || ! -d "$pear_root/src/plugins" ]]; then
  echo "target does not look like a Pear Desktop checkout: $pear_root" >&2
  exit 1
fi

mkdir -p "$plugins_dir"

for plugin_path in "$repo_root"/plugins/*; do
  [[ -d "$plugin_path" ]] || continue
  plugin="$(basename "$plugin_path")"
  rm -rf "$plugins_dir/$plugin"
  cp -r "$plugin_path" "$plugins_dir/$plugin"
  echo "installed $plugin"
done
