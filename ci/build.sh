#!/bin/bash
# Builds the four watch files. Runs inside the image named in build.yml.
# The signing key is made fresh here and thrown away with the container.
set -uo pipefail
root=$PWD
mkdir -p bin
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der

failed=0
build() {
    echo "== $3"
    (cd "$1" && monkeyc -f "$2" -d fr965 -o "$root/bin/$3" -y /tmp/key.der -r -w) || failed=1
}
build day-ring monkey.jungle DayRing.prg
build dress-face monkey.jungle BlackTie.prg
build training-screens timeline.jungle Timeline.prg
build training-screens run.jungle RunSplits.prg
rm -f bin/*.debug.xml
ls -l bin
exit $failed
