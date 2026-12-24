import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Pace, distance, this split, heart rate, cadence, and the last few splits.
class RunView extends WatchUi.DataField {
    var _miles = true;
    var _unit = 1609.344;
    var _splits = null;
    var _zones = null;
    var _hr = null;
    var _cadence = null;
    var _distance = 0.0;
    var _speed = null;

    function initialize() {
        DataField.initialize();
        _miles = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
        _unit = _miles ? 1609.344 : 1000.0;
        _splits = new Splits(_unit);
        _zones = Ui.readZones();
    }

    function onTimerStart() {
        _zones = Ui.readZones();
    }

    function onTimerReset() {
        _splits = new Splits(_unit);
        _speed = null;
    }

    function compute(info) {
        _hr = info.currentHeartRate;
        _cadence = info.currentCadence;
        // Some Garmin firmware counts strides, not steps. No run is under 110 steps.
        if (_cadence != null && _cadence > 0 && _cadence < 110) {
            _cadence = _cadence * 2;
        }
        // Smooth pace over a few seconds so it stays readable.
        if (info.currentSpeed == null) {
            _speed = null;
        } else if (_speed == null) {
            _speed = info.currentSpeed.toFloat();
        } else {
            _speed = _speed * 0.7 + info.currentSpeed * 0.3;
        }
        if (info.elapsedDistance != null && info.timerTime != null) {
            _distance = info.elapsedDistance.toFloat();
            _splits.update(_distance, info.timerTime / 1000.0);
        }
    }

    // Slower than 30 minutes per unit reads as standing still.
    function _pace(seconds) {
        if (seconds == null || seconds >= 1800) {
            return "--:--";
        }
        return Ui.clock(seconds + 0.5);
    }

    function onUpdate(dc) {
        Ui.start(dc);
        var pace = _pace(_speed == null || _speed < 0.3 ? null : _unit / _speed);
        var far = (_distance / _unit).format("%.2f");
        if (dc.getHeight() < 400) {
            Ui.center(dc, dc.getWidth() / 2, dc.getHeight() / 2 + 20, 60, far, Ui.WHITE);
            return;
        }
        _drawRing(dc, _splits.progress());

        var name = _miles ? "mi" : "km";
        var edge = Ui.centerEdge(dc, 227, 92, 58, pace, Ui.WHITE);
        Ui.left(dc, edge + 10, 92, 26, "/" + name, Ui.GRAY, false);
        edge = Ui.centerEdge(dc, 227, 206, far.length() <= 4 ? 136 : (far.length() == 5 ? 120 : 98), far, Ui.WHITE);
        Ui.left(dc, edge + 10, 206, 28, name, Ui.GRAY, false);
        Ui.rule(dc, 60, 394, 224);

        var current = _splits.current();
        Ui.center(dc, 116, 276, 50, _pace(current), Ui.TEAL);
        Ui.label(dc, 116, 302, 22, _miles ? "this mile" : "this km");
        Ui.center(dc, 227, 276, 50, Ui.number(_hr), Ui.ZONE_COLORS[Ui.zoneOf(_hr, _zones)]);
        Ui.label(dc, 227, 302, 22, "heart rate");
        Ui.center(dc, 334, 276, 50, Ui.number(_cadence), Ui.WHITE);
        Ui.label(dc, 334, 302, 22, "cadence");

        _drawSplits(dc, _splits.done(), current);
    }

    // Fills clockwise from the top over each mile (or km). The watch moves data
    // fields around by up to about 10 pixels against burn-in, which the simulator
    // doesn't show, so the ring stays 15 pixels off the edge.
    function _drawRing(dc, progress) {
        dc.setPenWidth(4);
        dc.setColor(0x122226, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(227, 227, 207);
        // An arc that starts and ends on the same degree draws a full circle.
        var sweep = (progress * 360).toNumber();
        if (sweep >= 1) {
            dc.setPenWidth(10);
            dc.setColor(Ui.TEAL, Graphics.COLOR_TRANSPARENT);
            var end = sweep > 90 ? 450 - sweep : 90 - sweep;
            dc.drawArc(227, 227, 207, Graphics.ARC_CLOCKWISE, 90, end);
        }
    }

    // Taller is faster. The split under way is the teal bar on the right.
    function _drawSplits(dc, done, current) {
        var paces = [] as Lang.Array<Lang.Numeric>;
        for (var i = 0; i < done.size(); i++) {
            paces.add(done[i]);
        }
        if (current != null) {
            paces.add(current);
        }
        var n = paces.size();
        if (n == 0) {
            return;
        }
        var fast = paces[0];
        var slow = paces[0];
        for (var i = 1; i < n; i++) {
            if (paces[i] < fast) { fast = paces[i]; }
            if (paces[i] > slow) { slow = paces[i]; }
        }
        var spread = slow - fast < 30 ? 30.0 : slow - fast;
        var x = 227 - (n * 49 - 5) / 2.0;
        for (var i = 0; i < n; i++) {
            var isCurrent = current != null && i == n - 1;
            var height = (20 + 26 * (slow - paces[i]) / spread).toNumber();
            dc.setColor(isCurrent ? Ui.TEAL : 0x3B5F66, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x, 359 - height, 44, height, 4);
            var pace = _pace(paces[i]);
            Ui.text(dc, x + 22, 382, pace.length() <= 4 ? 23 : 19, pace,
                isCurrent ? Ui.TEAL : Ui.GRAY, Graphics.TEXT_JUSTIFY_CENTER, false);
            x += 49;
        }
    }
}
