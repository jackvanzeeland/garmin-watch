#!/bin/bash
# Opens one watch file in Garmin's simulator and saves pictures and a log.
# Usage: ci/simulate.sh DayRing|BlackTie|Timeline|RunSplits [fr965|fr57047mm]
set -uo pipefail
app=$1
watch=${2:-fr965}
case $watch in
    fr965) file=$app ;;
    fr57047mm) file=$app-fr570-47mm ;;
    *) echo "Unknown watch: $watch"; exit 1 ;;
esac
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
    timeout 60 monkeydo "$1" "$watch" >"$out/$2.log" 2>&1 &
    sleep 20; import -window root "$out/$2-1.png"
    sleep 15; import -window root "$out/$2-2.png"
    xwininfo -root -tree | grep '"' | head
    cat "$out/$2.log"
    pkill -f simulator; pkill -f monkeydo; sleep 2
}

open_it "bin/$file.prg" "$app"

# The same file again, fed made-up data, so every part of the screen is drawn.
case $app in
    DayRing) folder=day-ring/preview; jungle=preview ;;
    BlackTie) folder=dress-face/preview; jungle=preview ;;
    Timeline) folder=training-screens/preview; jungle=timeline ;;
    RunSplits) folder=training-screens/preview; jungle=run ;;
esac
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der
root=$PWD
(cd $folder && monkeyc -f $jungle.jungle -d "$watch" -o "$root/bin/$app-sample.prg" -y /tmp/key.der) || exit 1
open_it "bin/$app-sample.prg" "$app-sample"

# The pictures for the README, cut to the watch.
mkdir -p $out/pictures
cut() { convert "$out/$1.png" -crop 600x600+41+186 +repage -strip "$out/pictures/$2.png"; }
cut "$app-sample-1" "$app"
case $app in
    DayRing|BlackTie) cut "$app-sample-2" "$app-always-on" ;;
esac

# Garmin's simulator prints any crash to the log.
if grep -hiE "error|exception|watchdog" $out/*sample.log "$out/$app.log"; then exit 1; fi
