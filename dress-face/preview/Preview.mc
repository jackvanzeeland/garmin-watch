using Toybox.Application;

// Black Tie at the approved design's time, 10:08 and 37 seconds on the 24th.
// Only the preview build includes this file.
// After 25 seconds it switches to the always-on look.
class PreviewClock {
    var hour = 10;
    var min = 8;
    var sec = 37;
}

class PreviewView extends BlackTieView {
    hidden var _updates = 0;

    function initialize() {
        BlackTieView.initialize();
    }

    hidden function timeNow() {
        return new PreviewClock();
    }

    hidden function dayNow() {
        return 24;
    }

    function onUpdate(dc) {
        _updates += 1;
        if (_updates == 25) { _asleep = true; }
        BlackTieView.onUpdate(dc);
    }
}

class PreviewApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new PreviewView() ];
    }
}
