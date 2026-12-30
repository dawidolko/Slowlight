#!/bin/bash
# Starts the real program in the session of the runner, takes a picture, then covers the desktop with a window.
set -euo pipefail
program=$1
out=$2
mkdir -p "$out"
export SLOWLIGHT_HOME=$PWD/$out/home
swiftc -o "$out/cover" .tools/ci/cover.swift
"$program" screens
"$program" run --wallpaper tideline --verbose --for 40 --report "$out/macos.json" 2> "$out/macos.log" &
slowlight=$!
sleep 12
screencapture -x "$out/macos-desktop.png"
ps -o rss=,%cpu=,time= -p $slowlight | tee "$out/macos-process.txt"
"$out/cover" &
sleep 6
screencapture -x "$out/macos-covered.png"
wait $slowlight
rm "$out/cover"
cat "$out/macos.log" "$out/macos.json"
