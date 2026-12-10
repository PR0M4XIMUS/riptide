#!/usr/bin/env bash
# Install the Riptide plugin for the Omarchy shell.
#   ./install.sh            build the engine, copy the plugin, put it on the bar
#   ./install.sh --no-bar   same, but leave the bar alone
#   ./install.sh --uninstall
set -euo pipefail

ID="pr0m4ximus.riptide"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_SRC="$ROOT/omarchy/$ID"
PLUGIN_DST="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/plugins/$ID"

if [[ ${1:-} == "--uninstall" ]]; then
  omarchy plugin disable "$ID" 2>/dev/null || true
  rm -rf "$PLUGIN_DST"
  omarchy-restart-shell &>/dev/null || true
  echo "Riptide removed."
  exit 0
fi

command -v go >/dev/null || { echo "Go is required to build the engine (pacman -S go)." >&2; exit 1; }

version="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo dev)"
mkdir -p "$PLUGIN_SRC/bin"
(cd "$ROOT" && go build -ldflags "-s -w -X main.version=$version" -o "$PLUGIN_SRC/bin/riptide" ./cmd/riptide)

mkdir -p "$(dirname "$PLUGIN_DST")"
# A real folder, not a symlink: the shell does not watch or validate linked plugins.
rm -rf "$PLUGIN_DST"
cp -r "$PLUGIN_SRC" "$PLUGIN_DST"

if [[ ${1:-} != "--no-bar" ]]; then
  omarchy bar put "$ID" --section right || echo "Add the widget manually: omarchy bar put $ID --section right"
fi
omarchy-restart-shell &>/dev/null || true   # the shell caches plugin code until restarted
echo "Riptide installed. Left click: waveform. Right click: full TUI."
