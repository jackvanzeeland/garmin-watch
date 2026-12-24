import Toybox.Application;
import Toybox.Lang;

class PreviewView extends TimelineView {
    var _at = 0;
    var _fake = new FakeInfo();

    function initialize() {
        TimelineView.initialize();
    }

    // The simulator calls this once a second. Each call plays a stretch of the run.
    function compute(info) {
        for (var i = 0; i < 300 && _at < FakeRun.SECONDS; i++) {
            _at += 1;
            FakeRun.fill(_fake, _at);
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
