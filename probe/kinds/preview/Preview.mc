using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;

// Day Ring with a made-up day: the same sample numbers as the approved design
// picture. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.

// A run at 6:30 and basketball at noon, up to 5:42 PM. The 0 at 4:10 PM is a
// missing reading, which the ring should draw across.
const SAMPLE_TODAY = [
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 118, 150, 120, 90, 70, 70,
        70, 70, 70, 70, 70, 70, 70, 70, 70, 0, 0, 0, 0, 0, 0, 70, 70, 70,
        70, 0, 0, 0, 70, 70, 70, 70, 60, 68, 75, 82, 86, 88, 90, 92, 100, 84,
        66, 116, 140, 137, 112, 96, 97, 95, 96, 94, 91, 90, 88, 84, 80, 78, 74, 72,
        71, 0, 74, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    ] as Lang.Array<Lang.Number>;

const SAMPLE_YESTERDAY = [
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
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
        date = "Thu 24 Dec";
        temp = "19°F";
        uv = "UV 0";
        uvHigh = false;
        sky = :snow;
        battery = "39";
        stress = (newestValid(new PreviewSamples()) as Lang.Number).format("%d");
        active = "54";
        recovery = "17h";
        steps = "9.4k";
        notifications = "25";
        charge = 75;
        workouts = [[31, Activity.SPORT_TRAINING], [74, Activity.SPORT_BASKETBALL]] as Lang.Array;
        updateHeart();
    }

    function updateHeart() {
        Metrics.updateHeart();
        heart = "80";
    }
}

class PreviewClock {
    var hour = 15;
    var min = 25;
    var sec = 11;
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
