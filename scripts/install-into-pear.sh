#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "usage: $0 /path/to/pear-desktop" >&2
  exit 1
fi

pear_root=$1
plugins_dir="$pear_root/src/plugins"

if [[ ! -d "$pear_root" ]]; then
  echo "pear checkout not found: $pear_root" >&2
  exit 1
fi

mkdir -p "$plugins_dir"

for plugin in better-fullscreen keyboard-hints; do
  rm -rf "$plugins_dir/$plugin"
  cp -r "$(cd "$(dirname "$0")/.." && pwd)/plugins/$plugin" "$plugins_dir/$plugin"
  echo "installed $plugin"
done
