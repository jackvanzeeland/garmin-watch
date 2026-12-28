# Garmin watch files

Two watch faces and two training screens for the Garmin Forerunner 965 and Forerunner 570 47mm:

- **DayRing.prg:** the Day Ring watch face
- **BlackTie.prg:** the Black Tie watch face, a dress watch with hands
- **Timeline.prg:** training screen for any activity
- **RunSplits.prg:** second screen for runs

Those are the Forerunner 965 files. For the Forerunner 570 47mm, take the ones ending in
`-fr570-47mm.prg`. The 570 42mm has a smaller screen and is not supported.

**[Download the newest files](https://github.com/jackvanzeeland/garmin-watch/tree/built)**

## How they look

Garmin's own simulator took these pictures in the last build, with made-up sample numbers.
Each build replaces them.

| Day Ring | Black Tie |
| :---: | :---: |
| <img src="pictures/DayRing.png" width="260" alt="Day Ring in the simulator"> | <img src="pictures/BlackTie.png" width="260" alt="Black Tie in the simulator"> |
| Everyday watch face | Dressy watch face |

| Timeline | Run Splits |
| :---: | :---: |
| <img src="pictures/Timeline.png" width="260" alt="Timeline in the simulator"> | <img src="pictures/RunSplits.png" width="260" alt="Run Splits in the simulator"> |
| Any activity | Runs only |

The watch faces when your wrist is down:

| Day Ring | Black Tie |
| :---: | :---: |
| <img src="pictures/DayRing-always-on.png" width="260" alt="Day Ring always-on look in the simulator"> | <img src="pictures/BlackTie-always-on.png" width="260" alt="Black Tie always-on look in the simulator"> |

## Put them on the watch from Windows

1. Close Garmin Express, plug the watch into the computer and open it in File Explorer.
2. Download the four `.prg` files for your watch and copy them into `GARMIN\APPS`, then unplug the watch.
3. **Watch face:** hold the menu button, choose Watch Face and pick Day Ring or Black Tie.
4. **Training screens:** hold the menu button, open Activities & Apps, the activity, its settings,
   then Data Screens. Add a custom screen with 1 field and pick Timeline from the Connect IQ
   fields. For runs, add another with Run Splits.

## How it is set up

- `day-ring`, `dress-face` and `training-screens` hold the code. Their `preview` folders hold made-up data, only for the simulator.
- `ci/build.sh` builds the files, and `ci/simulate.sh` opens them. Both run in a public image that holds Garmin's SDK.
- Every push to `main` builds the files, opens each one in the simulator and refreshes the pictures above.
- The signing key is made fresh for each build and thrown away, so none is stored here.
