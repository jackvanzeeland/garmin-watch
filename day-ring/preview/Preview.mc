using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;
using Toybox.WatchUi;

// Day Ring with a made-up day, so the simulator shows a full ring, yesterday's
// line and the workout badges. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.
class PreviewLog extends HeartLog {
    function initialize() {
        HeartLog.initialize();
        _bins = day(39, 74);
        _ghost = day(45, 111);
    }

    function update() {
    }

    function save() {
    }

    // Asleep until 7, awake after, with a workout at each slot given.
    hidden function day(first, second) as Lang.Array<Lang.Number> {
        var a = emptyDay();
        for (var i = 0; i < BINS; i += 1) {
            a[i] = (i < 42) ? 50 + (i % 5) : 72 + ((i * 7) % 15);
            if ((i >= first && i < first + 5) || (i >= second && i < second + 9)) {
                a[i] = 148 + ((i * 5) % 22);
            }
        }
        return a;
    }
}

class PreviewMetrics extends Metrics {
    function initialize() {
        Metrics.initialize();
    }

    function update() {
        Metrics.update();
        workouts = [[41, Activity.SPORT_RUNNING], [78, Activity.SPORT_BASKETBALL]] as Lang.Array;
        active = "143";
        steps = "18.2k";
        notifications = "12";
    }
}

class PreviewView extends DayRingView {
    hidden var _updates = 0;

    function initialize() {
        DayRingView.initialize();
        _log = new PreviewLog();
        _metrics = new PreviewMetrics();
    }

    function onUpdate(dc) {
        _updates += 1;
        if (_updates == 25) { _asleep = true; }
        DayRingView.onUpdate(dc);
    }
}

class PreviewApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new PreviewView(), new DayRingTouch()];
    }
}
