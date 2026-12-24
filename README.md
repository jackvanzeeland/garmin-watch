# Garmin watch files

Three files for the Garmin Forerunner 965:

- **DayRing.prg:** the Day Ring watch face
- **Timeline.prg:** training screen for any activity
- **RunSplits.prg:** second screen for runs

GitHub builds them on every push to `main`, then opens each one in Garmin's simulator.
The newest files are on the [built branch](../../tree/built), with the simulator's pictures.

## Put them on the watch from Windows

1. Close Garmin Express, plug the watch into the computer and open it in File Explorer.
2. Copy the three `.prg` files into `GARMIN\APPS`, then unplug the watch.
3. **Watch face:** hold the menu button, choose Watch Face and pick Day Ring.
4. **Training screens:** hold the menu button, open Activities & Apps, the activity, its settings,
   then Data Screens. Add a custom screen with 1 field and pick Timeline from the Connect IQ
   fields. For runs, add another with Run Splits.

## How it is set up

- `day-ring` and `training-screens` hold the code. Their `preview` folders hold made-up data, only for the simulator.
- `ci/build.sh` builds the files, and `ci/simulate.sh` opens them. Both run in a public image that holds Garmin's SDK.
- The signing key is made fresh for each build and thrown away, so none is stored here.
