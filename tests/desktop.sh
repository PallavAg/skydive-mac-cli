#!/bin/sh
# Opt in explicitly. Starts a local sample window and submits one real task.
set -eu
bin=build/skydive-mac-cli
"$bin" --setup
tmp=$(mktemp -d)
trap 'if [ -n "${pid:-}" ]; then kill "$pid" 2>/dev/null || true; fi; rm -rf "$tmp"' EXIT
xcrun swiftc Examples/Departures.swift -o "$tmp/board"
"$tmp/board" >"$tmp/window" &
pid=$!
sleep 1
test -s "$tmp/window"
"$bin" --timing --timeout 35 --json - >"$tmp/response" <<'TASK'
Read the Departures window. Return the destination, time and platform of the first express after 09:00. Use short text on one line.
TASK
answer=$(plutil -extract answer raw "$tmp/response")
printf '%s\n' "$answer" | grep -qi 'Harbor Point'
printf '%s\n' "$answer" | grep -q '9:16'
printf '%s\n' "$answer" | grep -Eiq 'platform *0?7'
echo 'Verified the sample destination, departure time and platform.'
