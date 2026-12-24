using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;

// Day Ring with a made-up day: the same sample numbers as the approved design
// picture. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.

// A run at 6:30 and basketball at noon, up to 5:42 PM.
const SAMPLE_TODAY = [56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 150, 152, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75] as Lang.Array<Lang.Number>;

const SAMPLE_YESTERDAY = [55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55, 140, 140, 140, 140, 140, 140, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76, 76] as Lang.Array<Lang.Number>;

class PreviewLog extends HeartLog {
    function initialize() {
        HeartLog.initialize();
        _bins = SAMPLE_TODAY;
        _ghost = SAMPLE_YESTERDAY;
    }

    function update() {
    }

    function save() {
    }
}

class PreviewMetrics extends Metrics {
    function initialize() {
        Metrics.initialize();
    }

    // Reads the simulator first, so that code still runs, then shows the samples.
    function update() {
        Metrics.update();
        date = "Wed 23 Dec";
        temp = "31°F";
        uv = "UV 0";
        uvHigh = false;
        sky = :cloud;
        battery = "64";
        stress = "35";
        active = "43";
        recovery = "14h";
        steps = "8.2k";
        notifications = "3";
        charge = 82;
        workouts = [[41, Activity.SPORT_RUNNING], [75, Activity.SPORT_BASKETBALL]] as Lang.Array;
        updateHeart();
    }

    function updateHeart() {
        Metrics.updateHeart();
        heart = "66";
    }
}

class PreviewClock {
    var hour = 23;
    var min = 58;
    var sec = 38;
}

class PreviewView extends DayRingView {
    hidden var _updates = 0;

    function initialize() {
        DayRingView.initialize();
        _log = new PreviewLog();
        _metrics = new PreviewMetrics();
    }

    hidden function timeNow() {
        return new PreviewClock();
    }

    function onUpdate(dc) {
        _updates += 1;
        if (_updates == 9999) { _asleep = true; }
        DayRingView.onUpdate(dc);
    }
}

class PreviewApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new PreviewView(), new DayRingTouch() ];
    }
}
