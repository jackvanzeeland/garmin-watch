#!/bin/bash
# Builds the four watch files for each watch. Runs inside the image named in build.yml.
# The signing key is made fresh here and thrown away with the container.
set -uo pipefail
root=$PWD
mkdir -p bin
openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out /tmp/key.der

failed=0
build() {     # folder, jungle, name
    one "$1" "$2" fr965 "$3.prg"
    one "$1" "$2" fr57047mm "$3-fr570-47mm.prg"
}
one() {       # folder, jungle, watch, file
    echo "== $4"
    (cd "$1" && monkeyc -f "$2" -d "$3" -o "$root/bin/$4" -y /tmp/key.der -r -w) || failed=1
}
build day-ring monkey.jungle DayRing
build dress-face monkey.jungle BlackTie
build training-screens timeline.jungle Timeline
build training-screens run.jungle RunSplits
rm -f bin/*.debug.xml
ls -l bin
exit $failed
