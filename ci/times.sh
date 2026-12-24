#!/bin/bash
out=bin/sim; mkdir -p $out
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der
root=$PWD
(cd times && monkeyc -f preview.jungle -d fr965 -o "$root/bin/Times.prg" -y /tmp/key.der -w) || exit 1
apt-get update -qq && apt-get install -y -qq imagemagick x11-utils >/dev/null 2>&1
export DISPLAY=:1; Xvfb :1 -screen 0 1280x1024x24 >/dev/null 2>&1 &
sleep 2; export DISPLAY=:1
simulator >$out/sim.log 2>&1 &
sleep 8
timeout 120 monkeydo bin/Times.prg fr965 >$out/times.log 2>&1 &
for i in $(seq 10 32); do sleep 2.5; import -window root $out/t$i.png; done
cat $out/times.log
