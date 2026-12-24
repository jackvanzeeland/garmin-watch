#!/bin/bash
set -uo pipefail
app=$1; out=bin/sim; mkdir -p $out
apt-get update -qq && apt-get install -y -qq imagemagick xdotool x11-utils >/dev/null 2>&1
export DISPLAY=:1; Xvfb :1 -screen 0 1280x1024x24 >/dev/null 2>&1 & 
export DISPLAY=:1; sleep 2
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der
root=$PWD
(d=probe/$app/preview; j=preview.jungle; [ $app = bg ] && { d=probe/bg; j=monkey.jungle; }; cd $d && monkeyc -f $j -d fr965 -o "$root/bin/$app.prg" -y /tmp/key.der -w) || exit 1
simulator >/dev/null 2>&1 & sleep 8
timeout 400 monkeydo bin/$app.prg fr965 >$out/$app.log 2>&1 & sleep 18
import -window root /tmp/a.png; convert /tmp/a.png -crop 454x454+114+259 +repage $out/$app.png; cat $out/$app.log
[[ $app = design || $app = lateaod ]] && { sleep 14; import -window root /tmp/a.png; convert /tmp/a.png -crop 454x454+114+259 +repage $out/$app-aod.png; }; [ $app = bg ] && { sleep 330; cat $out/$app.log; import -window root /tmp/a.png; convert /tmp/a.png $out/bg2.png; }; exit 0
