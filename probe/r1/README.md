# Day Ring

A watch face for the Garmin Forerunner 965. The rim is a 24-hour clock of today's
heart rate: midnight at the bottom, noon at the top, workouts as orange and red hills.

The numbers: weather, UV, date, time, notifications, watch battery, body battery, heart rate,
stress, active minutes today, recovery time and steps.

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
