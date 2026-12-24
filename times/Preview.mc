using Toybox.Application;
using Toybox.System;
class PreviewClock { var hour; var min; var sec; function initialize(h, m, s) { hour = h; min = m; sec = s; } }
class PreviewView extends BlackTieView {
    hidden var _n = -1;
    function initialize() { BlackTieView.initialize(); }
    hidden function pick() { return (_n / 6) % 4; }
    hidden function timeNow() {
        var p = pick();
        if (p == 0) { return new PreviewClock(15, 27, 27); }
        if (p == 1) { return new PreviewClock(17, 29, 8); }
        if (p == 2) { return new PreviewClock(18, 31, 50); }
        return new PreviewClock(12, 33, 31);
    }
    hidden function dayNow() { return 24; }
    function onUpdate(dc) {
        _n += 1;
        _asleep = _n >= 24;
        BlackTieView.onUpdate(dc);
        if (_n % 6 == 0) { System.println("n " + _n + " mem " + System.getSystemStats().usedMemory + " of " + System.getSystemStats().totalMemory); }
    }
}
class PreviewApp extends Application.AppBase {
    function initialize() { AppBase.initialize(); }
    function getInitialView() { return [ new PreviewView() ]; }
}
