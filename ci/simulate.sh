#!/bin/bash
# Opens each watch file in Garmin's simulator and saves a picture of it.
set -uo pipefail
mkdir -p bin/sim
apt-get update -qq && apt-get install -y -qq imagemagick xdotool x11-utils >/dev/null 2>&1
export DISPLAY=:1
Xvfb :1 -screen 0 1280x1024x24 >/dev/null 2>&1 &
sleep 2
for app in DayRing Timeline RunSplits; do
    echo "== $app"
    simulator >"bin/sim/$app.sim.log" 2>&1 &
    sim=$!
    sleep 8
    timeout 40 monkeydo "bin/$app.prg" fr965 >"bin/sim/$app.log" 2>&1 &
    sleep 25
    import -window root "bin/sim/$app.png"
    xwininfo -root -tree | grep '"' | head -20
    cat "bin/sim/$app.log"
    kill $sim; pkill -f simulator; sleep 2
done
