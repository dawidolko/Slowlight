#!/bin/bash
# Opens the real window and its icon, takes a picture, closes the window and measures what stays behind.
# On Linux it runs itself again inside a new X server with a window manager and a D-Bus session.
set -euo pipefail
programs=$1
out=$2
mkdir -p "$out"
if [ "$(uname)" = Linux ] && [ -z "${INSIDE:-}" ]; then
  unset WAYLAND_DISPLAY
  export INSIDE=1 WINIT_UNIX_BACKEND=x11
  exec dbus-run-session -- xvfb-run -a -s '-screen 0 1440x900x24' "$0" "$programs" "$out"
fi
export SLOWLIGHT_HOME=$PWD/$out/home-window
picture() { if [ "$(uname)" = Linux ]; then import -window root "$out/$1.png"; else screencapture -x "$out/$1.png"; fi; }
cost() { ps -o pid=,rss=,time= -p "$1"; }
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
[ "$(uname)" = Darwin ] || { openbox & sleep 1; }

"$programs/slowlight-window" tray 2> "$out/tray.log" &
tray=$!
sleep 4
kill -0 $tray || { cat "$out/tray.log"; exit 1; }
if [ "$(uname)" = Linux ]; then
  busctl --user list --no-legend | grep "StatusNotifierItem-$tray" | tee "$out/tray-name.txt"
fi
"$programs/slowlight-window" window 2> "$out/window.log" &
window=$!
sleep 14
picture "window-$(uname)"
kill -0 $window || { cat "$out/window.log"; exit 1; }
{
  echo "pid, memory in KB, processor time"
  echo "window open: $(cost $window)"
  echo "icon:        $(cost $tray)"
  sleep 30
  echo "window, 30 s later, untouched: $(cost $window)"
  echo "icon, 30 s later:              $(cost $tray)"
} | tee "$out/window-cost-$(uname).txt"
kill $window
wait $window || true
kill -0 $tray
"$programs/slowlight-window" tray
echo "a second icon ended by itself"
cat "$out/window.log" "$out/tray.log"
