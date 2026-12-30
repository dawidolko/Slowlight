#!/bin/bash
# Starts the real program under Xvfb with a window manager, takes a picture, then covers the desktop with a window.
set -euo pipefail
program=$1
out=$2
mkdir -p "$out"
export DISPLAY=:99 SLOWLIGHT_HOME=$PWD/$out/home
unset WAYLAND_DISPLAY
Xvfb :99 -screen 0 1920x1080x24 >/dev/null 2>&1 &
server=$!
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
sleep 1
openbox &
sleep 1
"$program" screens
"$program" run --wallpaper dunes --fps 5 --scale 0.35 --for 40 --verbose --report "$out/x11.json" 2> "$out/x11.log" &
slowlight=$!
sleep 12
xterm -geometry 80x20+200+200 -e 'echo "a window over the wallpaper"; sleep 4' &
sleep 2
import -window root "$out/x11-desktop.png"
sleep 4
xterm -maximized -e 'sleep 12' &
sleep 6
import -window root "$out/x11-covered.png"
wait $slowlight
cat "$out/x11.log" "$out/x11.json"
kill $server
