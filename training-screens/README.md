# Training screens for the Forerunner 965

Two full screen data fields:

- **Timeline:** time of day, workout time, heart rate with your own zone, average, and a heart rate chart for the whole workout. For any activity.
- **Run Splits:** distance as the big number, then pace, this mile's pace, heart rate, cadence, and your last four miles as bars. Taller is faster. The ring around the edge fills up over each mile. It uses miles or km, whichever the watch is set to.

## Build

Put this folder next to `garmin-face`, then in Terminal:

    bash build.sh

It uses the Garmin SDK and developer key from the watch face project. To look first in the simulator, open this folder in VS Code and press F5. That runs Timeline. For Run Splits, change `timeline.jungle` to `run.jungle` in `.vscode/settings.json`.

## Put them on the watch

1. Plug the watch in and copy `bin/Timeline.prg` and `bin/RunSplits.prg` to `GARMIN/APPS`. A Mac needs a file transfer app such as OpenMTP for this, with Garmin Express closed.
2. Unplug it. On the watch, hold the menu button, then open Activities & Apps, the activity, its settings, and Data Screens.
3. Add a new custom screen with 1 field, then choose Timeline from the Connect IQ fields.
4. For Run, add a second one with Run Splits. Garmin users report a limit of two Connect IQ fields per activity, so these two fill it.
