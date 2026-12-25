import Toybox.Application;
import Toybox.Lang;

class PreviewView extends RunView {
    var _at = 0;
    var _fake = new FakeInfo();

    function initialize() {
        RunView.initialize();
        _zones = FakeRun.ZONES;
    }

    function _timeNow() {
        return new FakeClock();
    }

    // The simulator calls this once a second. Each call plays a stretch of the run.
    function compute(info) {
        for (var i = 0; i < 300 && _at < 2452; i++) {
            _at += 1;
            _fake.currentHeartRate = FakeRun.runHeartRate(_at);
            _fake.currentSpeed = FakeRun.speed(_at);
            _fake.elapsedDistance += _fake.currentSpeed;
            _fake.timerTime = _at * 1000;
            RunView.compute(_fake);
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
