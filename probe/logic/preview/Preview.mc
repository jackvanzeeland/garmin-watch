using Toybox.Application;
using Toybox.Lang;
using Toybox.System;
using Toybox.WatchUi;

// A pretend watch that shares four hours of heart rate, one sample every two minutes.
var CLOCK = 0;
class T { hidden var _v; function initialize(v) { _v = v; } function value() { return _v; } }
class S { var heartRate; var when; function initialize(t) { when = new T(t); heartRate = 50 + (t / 600) % 100; } }
class It { hidden var _t; hidden var _e; function initialize(a, b) { _t = a; _e = b; } function next() { if (_t > _e) { return null; } var s = new S(_t); _t += 120; return s; } }
function hist(span) { var lim = 4 * 3600; if (span > lim) { span = lim; } var a = CLOCK - span; a = a + (120 - a % 120) % 120; return new It(a, CLOCK); }

class FakeLog extends HeartLog {
    var night = null;
    function initialize() { HeartLog.initialize(); }
    hidden function todayStart() as Lang.Number { return CLOCK - (CLOCK % 86400); }
    hidden function timeNow() as Lang.Number { return CLOCK; }
    hidden function history(span) { return hist(span); }
    hidden function nightLog() as Lang.Dictionary or Null { return night; }
    hidden function put(key, value) { }
    hidden function load() { if (_old != null) { _ghost = _old; } }
    var _old = null;
    function sleepOver() { _old = _bins; }
    function check(name, a, b, day) {
        var miss = 0; var wrong = 0; var arr = day ? _bins : _ghost;
        for (var i = a; i <= b; i += 1) {
            if (arr[i] == 0) { miss += 1; }
            else if (arr[i] != 50 + ((_day / 600) - (day ? 0 : 144) + i) % 100) { wrong += 1; }
        }
        System.println(name + ": slots " + a + "-" + b + " missing " + miss + " wrong " + wrong);
    }
}
class V extends WatchUi.WatchFace {
    var n = 0; var log = new FakeLog(); var plain = new FakeLog(); const D = 1798000000 - (1798000000 % 86400);
    function initialize() { WatchFace.initialize(); }
    function onUpdate(dc) {
        n += 1;
        dc.clear();
        if (n == 1) { CLOCK = D + 15 * 3600; log.update(); plain.update(); log.check("first day at 3 PM", 66, 89, true); }
        if (n == 2) { CLOCK += 7200; log.update(); plain.update(); log.check("screen off 2 h", 66, 101, true); }
        if (n >= 3 && n <= 8) { CLOCK += 3600; log.night = NightLog.add(log.night, hist(14400), CLOCK); if (n == 8) { log.sleepOver(); plain.sleepOver(); } }
        if (n >= 9 && n <= 15) { CLOCK += 3600; log.night = NightLog.add(log.night, hist(14400), CLOCK); }
        if (n == 16) { CLOCK += 1200; plain.update(); plain.check("wake 6:20 without saving, night", 0, 37, true); }
        if (n == 17) { log.update(); log.check("wake 6:20, night", 0, 37, true); log.check("wake 6:20, last evening", 66, 143, false); System.println("done"); }
        WatchUi.requestUpdate();
    }
}
class PreviewApp extends Application.AppBase {
    function initialize() { AppBase.initialize(); }
    function getInitialView() { return [ new V() ]; }
}
