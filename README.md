# Garmin watch files

Three files for the Garmin Forerunner 965:

- **DayRing.prg:** the Day Ring watch face
- **Timeline.prg:** training screen for any activity
- **RunSplits.prg:** second screen for runs

**[Download the newest files](https://github.com/jackvanzeeland/garmin-watch/tree/built)**

## How they look

Garmin's own simulator took these pictures in the last build, with made-up sample numbers.
Each build replaces them.

| Day Ring | Timeline | Run Splits |
| :---: | :---: | :---: |
| <img src="pictures/DayRing.png" width="260" alt="Day Ring in the simulator"> | <img src="pictures/Timeline.png" width="260" alt="Timeline in the simulator"> | <img src="pictures/RunSplits.png" width="260" alt="Run Splits in the simulator"> |
| Watch face | Any activity | Runs only |

Day Ring when your wrist is down:

<img src="pictures/DayRing-always-on.png" width="260" alt="Day Ring always-on look in the simulator">

## Put them on the watch from Windows

1. Close Garmin Express, plug the watch into the computer and open it in File Explorer.
2. Download the three `.prg` files and copy them into `GARMIN\APPS`, then unplug the watch.
3. **Watch face:** hold the menu button, choose Watch Face and pick Day Ring.
4. **Training screens:** hold the menu button, open Activities & Apps, the activity, its settings,
   then Data Screens. Add a custom screen with 1 field and pick Timeline from the Connect IQ
   fields. For runs, add another with Run Splits.

## How it is set up

- `day-ring` and `training-screens` hold the code. Their `preview` folders hold made-up data, only for the simulator.
- `ci/build.sh` builds the files, and `ci/simulate.sh` opens them. Both run in a public image that holds Garmin's SDK.
- Every push to `main` builds the files, opens each one in the simulator and refreshes the pictures above.
- The signing key is made fresh for each build and thrown away, so none is stored here.
