import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Time of day, workout time, heart rate, and heart rate since the start.
class TimelineView extends WatchUi.DataField {
    var _track = new HrTrack();
    var _zones = null;
    var _hr = null;
    var _lastHr = null;
    var _avgHr = null;
    var _seconds = 0;

    function initialize() {
        DataField.initialize();
        _zones = Ui.readZones();
    }

    function onTimerStart() {
        _zones = Ui.readZones();
    }

    function onTimerReset() {
        _track = new HrTrack();
        _lastHr = null;
    }

    // About once a second, also while another screen is showing.
    function compute(info) {
        _hr = info.currentHeartRate;
        _avgHr = info.averageHeartRate;
        _seconds = info.timerTime == null ? 0 : info.timerTime / 1000;
        if (_hr != null) {
            _lastHr = _hr;
        }
        // Short sensor dropouts hold the last reading so the time scale stays right.
        if (Ui.isRunning(info) && _lastHr != null) {
            _track.add(_lastHr);
        }
    }

    function onUpdate(dc) {
        Ui.start(dc);
        var zone = Ui.zoneOf(_hr, _zones);
        var color = Ui.ZONE_COLORS[zone];
        if (dc.getHeight() < 400) {
            Ui.center(dc, dc.getWidth() / 2, dc.getHeight() / 2 + 20, 60, Ui.number(_hr), color);
            return;
        }

        _drawTimeOfDay(dc);

        var timer = Ui.clock(_seconds);
        var size = timer.length() <= 5 ? 120 : 100;
        Ui.center(dc, 227, 187, size, timer, Ui.WHITE);
        Ui.rule(dc, 70, 384, 206);

        Ui.heart(dc, 92, 250, color);
        Ui.left(dc, 124, 278, 84, Ui.number(_hr), color, true);
        var side = 134 + dc.getTextWidthInPixels(Ui.number(_hr), Ui.font(dc, 84, true));
        if (_hr != null) {
            Ui.left(dc, side, 244, 28, zone == 0 ? "Below Z1" : "Zone " + zone, color, true);
        }
        Ui.left(dc, side, 276, 28, "avg " + Ui.number(_avgHr), Ui.GRAY, false);

        // Ends early enough that the dot for now stays on the glass when the watch
        // moves the picture against burn-in (up to about 10 pixels).
        _drawChart(dc, 48, 300, 322, 78);
    }

    // On its own so the preview can hold the time still.
    function _timeNow() {
        return System.getClockTime();
    }

    function _drawTimeOfDay(dc) {
        var now = _timeNow();
        var minutes = now.min.format("%02d");
        if (System.getDeviceSettings().is24Hour) {
            Ui.center(dc, 227, 81, 68, now.hour.format("%02d") + ":" + minutes, Ui.WHITE);
            return;
        }
        var hour = now.hour % 12;
        if (hour == 0) {
            hour = 12;
        }
        var edge = Ui.centerEdge(dc, 227, 81, 68, hour.format("%d") + ":" + minutes, Ui.WHITE);
        Ui.left(dc, edge + 12, 81, 26, now.hour < 12 ? "AM" : "PM", Ui.TEAL, true);
    }

    function _drawChart(dc, x, y, w, h) {
        var points = _track.points();
        var n = points.size();
        if (n < 2) {
            Ui.label(dc, 227, 356, 26, "Your heart rate builds here");
            return;
        }
        var low = points[0];
        var high = points[0];
        for (var i = 1; i < n; i++) {
            if (points[i] < low) { low = points[i]; }
            if (points[i] > high) { high = points[i]; }
        }
        // At least 40 beats tall, so a steady run doesn't look jumpy.
        if (high - low < 40) {
            var middle = (high + low) / 2.0;
            low = middle - 20;
            high = middle + 20;
        }
        var step = w.toFloat() / (n - 1);
        var scale = h.toFloat() / (high - low);

        var fromX = x.toFloat();
        for (var i = 1; i < n; i++) {
            var toX = x + step * i;
            var top = y + (high - (points[i - 1] + points[i]) / 2.0) * scale;
            var left = fromX.toNumber();
            var right = toX.toNumber();
            dc.setColor(Ui.ZONE_FILLS[Ui.zoneOf(points[i], _zones)], Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(left, top.toNumber(), right - left, 454 - top.toNumber());
            fromX = toX;
        }

        dc.setPenWidth(5);
        var fromY = y + (high - points[0]) * scale;
        fromX = x.toFloat();
        for (var i = 1; i < n; i++) {
            var toX = x + step * i;
            var toY = y + (high - points[i]) * scale;
            dc.setColor(Ui.ZONE_COLORS[Ui.zoneOf(points[i], _zones)], Graphics.COLOR_TRANSPARENT);
            dc.drawLine(fromX, fromY, toX, toY);
            fromX = toX;
            fromY = toY;
        }
        dc.setColor(Ui.WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(fromX, fromY, 8);
    }
}
