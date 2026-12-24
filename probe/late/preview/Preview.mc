using Toybox.Activity;
using Toybox.Application;
using Toybox.Lang;

// Day Ring with a made-up day: the same sample numbers as the approved design
// picture. Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.

// A run at 6:30 and basketball at noon, up to 5:42 PM. The 0 at 4:10 PM is a
// missing reading, which the ring should draw across.
const SAMPLE_TODAY = [60, 97, 134, 171, 83, 120, 157, 69, 106, 143, 180, 92, 129, 166, 78, 115, 152, 64, 101, 138, 175, 87, 124, 161, 73, 110, 147, 184, 96, 133, 170, 82, 119, 156, 68, 105, 142, 179, 91, 128, 165, 77, 114, 151, 63, 100, 137, 174, 86, 123, 160, 72, 109, 146, 183, 95, 132, 169, 81, 118, 155, 67, 104, 141, 178, 90, 127, 164, 76, 113, 150, 62, 99, 136, 173, 85, 122, 159, 71, 108, 145, 182, 94, 131, 168, 80, 117, 154, 66, 103, 140, 177, 89, 126, 163, 75, 112, 149, 61, 98, 135, 172, 84, 121, 158, 70, 107, 144, 181, 93, 130, 167, 79, 116, 153, 65, 102, 139, 176, 88, 125, 162, 74, 111, 148, 60, 97, 134, 171, 83, 120, 157, 69, 106, 143, 180, 92, 129, 166, 78, 115, 152, 64, 101] as Lang.Array<Lang.Number>;

const SAMPLE_YESTERDAY = [60, 113, 166, 94, 147, 75, 128, 181, 109, 162, 90, 143, 71, 124, 177, 105, 158, 86, 139, 67, 120, 173, 101, 154, 82, 135, 63, 116, 169, 97, 150, 78, 131, 184, 112, 165, 93, 146, 74, 127, 180, 108, 161, 89, 142, 70, 123, 176, 104, 157, 85, 138, 66, 119, 172, 100, 153, 81, 134, 62, 115, 168, 96, 149, 77, 130, 183, 111, 164, 92, 145, 73, 126, 179, 107, 160, 88, 141, 69, 122, 175, 103, 156, 84, 137, 65, 118, 171, 99, 152, 80, 133, 61, 114, 167, 95, 148, 76, 129, 182, 110, 163, 91, 144, 72, 125, 178, 106, 159, 87, 140, 68, 121, 174, 102, 155, 83, 136, 64, 117, 170, 98, 151, 79, 132, 60, 113, 166, 94, 147, 75, 128, 181, 109, 162, 90, 143, 71, 124, 177, 105, 158, 86, 139] as Lang.Array<Lang.Number>;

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
    var hour = 23;
    var min = 58;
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
