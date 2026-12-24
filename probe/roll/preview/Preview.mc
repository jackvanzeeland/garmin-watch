using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.System;

// Day Ring with a made-up day: the same sample numbers as the approved design
// picture. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.

// A run at 6:30 and basketball at noon, up to 5:42 PM. The 0 at 4:10 PM is a
// missing reading, which the ring should draw across.
const SAMPLE_TODAY = [56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 56, 150, 152, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75, 76, 77, 78, 79, 80, 74, 75] as Lang.Array<Lang.Number>;

const SAMPLE_YESTERDAY = [
        50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50,
        50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50,
        50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50, 50,
        50, 50, 50, 50, 50, 50, 188, 188, 188, 188, 188, 188, 70, 70, 70, 70, 70, 70,
        70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70,
        70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70,
        70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70,
        70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70, 70
    ] as Lang.Array<Lang.Number>;

var LATE = false;

class PreviewLog extends HeartLog {
    function initialize() {
        HeartLog.initialize();
        _bins = SAMPLE_TODAY;
        _ghost = SAMPLE_YESTERDAY;
    }

    function update() {
        if (LATE && _day == 1) { _ghost = _bins; _bins = emptyDay(); _bins[0] = 58; _bins[1] = 64; }
        _day = LATE ? 2 : 1;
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
        sky = :cloud;
        battery = "39";
        stress = (newestValid(new PreviewSamples()) as Lang.Number).format("%d");
        active = "54";
        recovery = "17h";
        steps = "9.4k";
        notifications = "88";
        charge = 100;
        workouts = [[42, Activity.SPORT_RUNNING], [74, Activity.SPORT_BASKETBALL]] as Lang.Array;
        updateHeart();
    }

    function updateHeart() {
        Metrics.updateHeart();
        heart = "80";
    }
}

class PreviewClock {
    var hour = 19;
    var min = 21;
    var sec = 11;
}

class PreviewView extends DayRingView {
    hidden var _updates = 0;
    hidden var _t = 1432;

    function initialize() {
        DayRingView.initialize();
        _log = new PreviewLog();
        _metrics = new PreviewMetrics();
    }

    hidden function timeNow() {
        var k = new PreviewClock();
        k.hour = (_t / 60) % 24;
        LATE = _t >= 1440;
        k.min = _t % 60;
        return k;
    }

    function onUpdate(dc) {
        _updates += 1;
        if (_updates == 9999) { _asleep = true; }
        DayRingView.onUpdate(dc);
        if (_t < 1452) { _t += 2; WatchUi.requestUpdate(); }
        if (_t == 1452 && _updates < 2000) { _updates = 2000; System.println("reached 00:12"); }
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
