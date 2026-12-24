#!/bin/bash
# Opens one watch file in Garmin's simulator and saves pictures and a log.
# Usage: ci/simulate.sh DayRing|Timeline|RunSplits
set -uo pipefail
app=$1
out=bin/sim
mkdir -p $out
apt-get update -qq && apt-get install -y -qq imagemagick xdotool x11-utils >/dev/null 2>&1
export DISPLAY=:1
Xvfb :1 -screen 0 1280x1024x24 >/dev/null 2>&1 &
sleep 2

open_it() {     # file, name for the pictures
    echo "== $2"
    simulator >"$out/$2.sim.log" 2>&1 &
    sleep 8
    timeout 60 monkeydo "$1" fr965 >"$out/$2.log" 2>&1 &
    sleep 20; import -window root "$out/$2-1.png"
    sleep 15; import -window root "$out/$2-2.png"
    xwininfo -root -tree | grep '"' | head
    cat "$out/$2.log"
    pkill -f simulator; pkill -f monkeydo; sleep 2
}

open_it "bin/$app.prg" "$app"

case $app in
    Timeline) jungle=timeline ;;
    RunSplits) jungle=run ;;
    *) exit 0 ;;
esac
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der
root=$PWD
(cd training-screens/preview && monkeyc -f $jungle.jungle -d fr965 -o "$root/bin/$app-sample.prg" -y /tmp/key.der) || exit 1
open_it "bin/$app-sample.prg" "$app-sample"
