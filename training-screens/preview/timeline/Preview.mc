import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;

class PreviewView extends TimelineView {
    var _at = 0;
    var _fake = new FakeInfo();
    var _total = 0;

    function initialize() {
        TimelineView.initialize();
        _zones = FakeRun.ZONES;
    }

    function _timeNow() {
        return new FakeClock();
    }

    // The simulator calls this once a second. Each call plays a stretch of the workout.
    function compute(info) {
        for (var i = 0; i < 300 && _at < 2538; i++) {
            _at += 1;
            var hr = FakeRun.heartRate(_at);
            _total += hr;
            _fake.currentHeartRate = hr;
            _fake.averageHeartRate = Math.round(_total.toFloat() / _at).toNumber();
            _fake.timerTime = _at * 1000;
            TimelineView.compute(_fake);
        }
    }
}

class PreviewApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new PreviewView()];
    }
}
