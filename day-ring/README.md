# Day Ring

A watch face for the Garmin Forerunner 965. The rim is a 24-hour clock of today's
heart rate: midnight at the bottom, noon at the top, workouts as orange and red hills.

The numbers: weather, UV, date, time, notifications, watch battery, body battery, heart rate,
stress, active minutes today, recovery time and steps.

## Build
Put this folder next to `garmin-face`, then in Terminal, in this folder:

    bash build.sh

It uses the Garmin SDK and developer key already set up for `garmin-face`. To look first
in the simulator, open this folder in VS Code and press F5. The simulator makes up its own
heart rate, so the ring won't look like a real day.

## Put it on the watch
1. Close Garmin Express, plug the watch in and copy `bin/DayRing.prg` to `GARMIN/APPS`.
   A Mac needs a file transfer app such as OpenMTP for this.
2. Unplug it. On the watch, hold the menu button, choose Watch Face and pick Day Ring.

## Extras
- **Ghost:** yesterday's heart rate is a faint line behind today's wave. It starts on the second day.
- **Workout badges:** each recorded workout is marked on its hill: a ball for basketball, a shoe
  for a run and a dumbbell for anything else.
- **Press and hold:** hold a number to open Garmin's own screen for it. `source/DayRingTouch.mc`
  lists what each spot opens. If the watch has no screen for one, nothing happens.

## Good to know
- The ring fills from the heart rate the watch has kept since its last restart, then saves its own copy.
- Always-on shows the date, time and thin workout marks, and stays under Garmin's 10% limit.
- The font is Barlow, under the SIL Open Font License (see `resources/fonts`). `tools/make_fonts.py` rebuilds it.
