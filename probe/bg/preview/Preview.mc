using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;

// Day Ring with a made-up day: the same sample numbers as the approved design
// picture. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.

// A run at 6:30 and basketball at noon, up to 5:42 PM. The 0 at 4:10 PM is a
// missing reading, which the ring should draw across.
const SAMPLE_TODAY = [
        50, 52, 50, 53, 52, 55, 55, 53, 54, 53, 53, 53, 51, 50, 51, 50, 50, 49,
        46, 46, 46, 46, 45, 47, 46, 47, 46, 46, 47, 49, 49, 49, 51, 50, 52, 53,
        52, 57, 64, 142, 149, 153, 153, 134, 89, 85, 82, 79, 75, 76, 70, 62, 65, 58,
        63, 61, 65, 67, 67, 74, 78, 78, 75, 73, 73, 68, 65, 65, 62, 62, 64, 67,
        149, 160, 154, 131, 131, 151, 162, 106, 91, 88, 85, 82, 63, 60, 72, 70, 73, 76,
        77, 78, 76, 72, 66, 65, 61, 0, 62, 62, 68, 71, 73, 76, 78, 77, 71, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    ] as Lang.Array<Lang.Number>;

const SAMPLE_YESTERDAY = [
        50, 51, 52, 53, 54, 54, 54, 54, 54, 53, 53, 52, 51, 49, 48, 47, 46, 45,
        45, 45, 45, 45, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 54, 54, 54, 54,
        53, 53, 52, 51, 49, 80, 78, 76, 73, 70, 67, 64, 63, 63, 63, 65, 67, 70,
        74, 76, 79, 80, 80, 80, 78, 76, 73, 69, 67, 64, 63, 63, 63, 65, 68, 71,
        74, 77, 79, 80, 80, 80, 78, 75, 72, 69, 66, 64, 63, 63, 63, 65, 68, 71,
        74, 77, 79, 80, 80, 80, 78, 75, 72, 69, 66, 64, 63, 63, 63, 136, 145, 158,
        163, 156, 142, 136, 142, 155, 96, 93, 89, 86, 83, 79, 63, 63, 63, 65, 68, 71,
        74, 77, 79, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58, 58
    ] as Lang.Array<Lang.Number>;

class PreviewLog extends HeartLog {
    function initialize() {
        HeartLog.initialize();
        _bins = SAMPLE_TODAY;
        _ghost = SAMPLE_YESTERDAY;
    }

    function update() {
        _day = 1;
    }

    function save() {
    }
}

// The newest samples empty, as they are on the watch while you move.
class PreviewSample {
    var when = null;
    var data = null;
    function initialize(value) {
        data = value;
    }
}

class PreviewSamples {
    hidden var _left = [null, null, -1, 35];
    function next() {
        if (_left.size() == 0) { return null; }
        var value = _left[0];
        _left = _left.slice(1, null);
        return new PreviewSample(value);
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
        stress = (newestValid(new PreviewSamples()) as Lang.Number).format("%d");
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
    var hour = 17;
    var min = 42;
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
        if (_updates == 25) { _asleep = true; }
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
