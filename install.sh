#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")"
id=guerrii.pomodoro
config="$HOME/.config/omarchy"
target="$config/plugins/$id"

if ! command -v omarchy >/dev/null || ! command -v omarchy-shell >/dev/null; then
  echo "This plugin requires Omarchy with the Quickshell bar and plugin support." >&2
  exit 1
fi
omarchy plugin validate .
if [[ -e "$target" || -L "$target" ]]; then
  echo "Already installed at $target. Refusing to overwrite it." >&2
  exit 1
fi
if ! omarchy-shell shell ping >/dev/null; then
  echo "Run the installer from an active Omarchy session." >&2
  exit 1
fi

mkdir -p "$config/plugins"
stage=$(mktemp -d "$config/plugins/.$id.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
cp -R -- LICENSE manifest.json PomodoroWidget.qml PomodoroCard.qml IndicatorReveal.qml timer "$stage/"
omarchy plugin validate "$stage"

if [[ -f "$config/shell.json" ]]; then
  backup=$(mktemp "$config/shell.json.bak.pomodoro.XXXXXX")
  cp -- "$config/shell.json" "$backup"
  echo "Saved bar configuration to $backup"
fi

mv -T --no-clobber -- "$stage" "$target"
[[ ! -d "$stage" ]] || exit 1
trap - EXIT
if ! omarchy-shell shell rescanPlugins >/dev/null || ! omarchy bar put "$id" --after omarchy.indicators; then
  echo "Files installed at $target. To finish placing the widget, run:" >&2
  echo "  omarchy-shell shell rescanPlugins" >&2
  echo "  omarchy bar put $id --after omarchy.indicators" >&2
  exit 1
fi
