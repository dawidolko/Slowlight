#!/bin/bash
# Starts the real program in a headless Sway with two outputs, takes a picture, then covers one output with a window.
# At the end the window of Slowlight is opened over a wallpaper that runs.
set -euo pipefail
program=$(realpath "$1")
out=$2
mkdir -p "$out"
export XDG_RUNTIME_DIR=$(mktemp -d) SLOWLIGHT_HOME=$PWD/$out/home
chmod 700 "$XDG_RUNTIME_DIR"
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 WLR_HEADLESS_OUTPUTS=2
unset DISPLAY
cat > "$out/sway.conf" <<'C'
output HEADLESS-1 resolution 1920x1080 position 0 0
output HEADLESS-2 resolution 1600x900 position 1920 0 scale 1.25
default_border none
for_window [app_id="cover"] fullscreen enable
for_window [app_id="small"] floating enable
for_window [app_id="pl.dawidolko.slowlight"] floating enable
bar {
  position top
  status_command while date +%H:%M; do sleep 60; done
}
C
sway -c "$out/sway.conf" > "$out/sway.log" 2>&1 &
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
sleep 3
export WAYLAND_DISPLAY=$(basename "$(ls "$XDG_RUNTIME_DIR"/wayland-? | head -1)")
export SWAYSOCK=$(ls "$XDG_RUNTIME_DIR"/sway-ipc.* | head -1)
"$program" screens
"$program" run --wallpaper papercut --fps 5 --scale 0.35 --for 40 --verbose --report "$out/wayland.json" 2> "$out/wayland.log" &
slowlight=$!
sleep 12
swaymsg focus output HEADLESS-1 >/dev/null
foot --app-id small sh -c 'echo "a window over the wallpaper"; sleep 4' 2>/dev/null &
sleep 2
grim "$out/wayland-desktop.png"
sleep 4
foot --app-id cover sleep 12 2>/dev/null &
sleep 6
grim "$out/wayland-covered.png"
wait $slowlight
cat "$out/wayland.log" "$out/wayland.json"

"$program" set balloons
"$program" start
sleep 3
swaymsg focus output HEADLESS-1 >/dev/null
"$(dirname "$program")/slowlight-window" window 2> "$out/wayland-window.log" &
window=$!
sleep 14
grim "$out/wayland-window.png"
kill -0 $window || { cat "$out/wayland-window.log"; exit 1; }
kill $window
"$program" stop
