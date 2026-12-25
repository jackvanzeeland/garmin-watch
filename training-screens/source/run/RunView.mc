import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Pace, distance, this split, heart rate, cadence, and the last few splits.
// The ring and the splits take the color of the heart rate zone they were run in,
// the same colors as on Timeline.
class RunView extends WatchUi.DataField {
    var _miles = true;
    var _unit = 1609.344;
    var _splits = null;
    var _zones = null;
    var _hr = null;
    var _heldHr = null;
    var _heldAt = 0.0;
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
        _heldHr = null;
        _heldAt = 0.0;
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
            var seconds = info.timerTime / 1000.0;
            // A short sensor dropout keeps the last reading. A longer one shows as teal.
            if (_hr != null) {
                _heldHr = _hr;
                _heldAt = seconds;
            } else if (seconds - _heldAt > 10) {
                _heldHr = null;
            }
            _splits.update(_distance, seconds, _heldHr);
        }
    }

    // Teal means there was no heart rate to go by.
    function _heartColor(heart) {
        return heart == null ? Ui.TEAL : Ui.ZONE_COLORS[Ui.zoneOf(heart, _zones)];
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
        _drawRing(dc, _splits.progress(), _splits.parts());

        var name = _miles ? "mi" : "km";
        var edge = Ui.centerEdge(dc, 227, 92, 58, pace, Ui.WHITE);
        Ui.left(dc, edge + 10, 92, 26, "/" + name, Ui.GRAY, false);
        edge = Ui.centerEdge(dc, 227, 206, far.length() <= 4 ? 136 : (far.length() == 5 ? 120 : 98), far, Ui.WHITE);
        Ui.left(dc, edge + 10, 206, 28, name, Ui.GRAY, false);
        Ui.rule(dc, 60, 394, 224);

        var current = _splits.current();
        Ui.center(dc, 116, 276, 50, _pace(current), _heartColor(_splits.currentHeart()));
        Ui.label(dc, 116, 302, 22, _miles ? "this mile" : "this km");
        Ui.center(dc, 227, 276, 50, Ui.number(_hr), Ui.ZONE_COLORS[Ui.zoneOf(_hr, _zones)]);
        Ui.label(dc, 227, 302, 22, "heart rate");
        Ui.center(dc, 334, 276, 50, Ui.number(_cadence), Ui.WHITE);
        Ui.label(dc, 334, 302, 22, "cadence");

        _drawSplits(dc, _splits.done(), _splits.doneHeart(), current, _splits.currentHeart());
    }

    // Fills clockwise from the top over each mile (or km). The watch moves data
    // fields around by up to about 10 pixels against burn-in, which the simulator
    // doesn't show, so the ring stays 15 pixels off the edge.
    function _drawRing(dc, progress, parts) {
        dc.setPenWidth(4);
        dc.setColor(0x122226, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(227, 227, 207);
        var sweep = (progress * 360).toNumber();
        dc.setPenWidth(10);
        // One arc for each stretch in the same color.
        var from = 0;
        for (var i = 0; i < parts.size() && from < sweep; i++) {
            var color = _heartColor(parts[i]);
            if (i + 1 < parts.size() && _heartColor(parts[i + 1]) == color) {
                continue;
            }
            var to = i + 1 < parts.size() ? (i + 1) * 360 / _splits.PARTS : sweep;
            if (to > sweep) {
                to = sweep;
            }
            if (to > from) {
                // Starting a degree early leaves no seam where the color changes.
                dc.setColor(color, Graphics.COLOR_TRANSPARENT);
                dc.drawArc(227, 227, 207, Graphics.ARC_CLOCKWISE, _angle(from > 0 ? from - 1 : 0), _angle(to));
            }
            from = to;
        }
    }

    // Degrees clockwise from the top, as the watch counts them.
    function _angle(degrees) {
        return degrees > 90 ? 450 - degrees : 90 - degrees;
    }

    // Taller is faster. The split under way is on the right, with its time in white.
    function _drawSplits(dc, done, hearts, current, currentHeart) {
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
            dc.setColor(_heartColor(isCurrent ? currentHeart : hearts[i]), Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x, 359 - height, 44, height, 4);
            var pace = _pace(paces[i]);
            Ui.text(dc, x + 22, 382, pace.length() <= 4 ? 23 : 19, pace,
                isCurrent ? Ui.WHITE : Ui.GRAY, Graphics.TEXT_JUSTIFY_CENTER, false);
            x += 49;
        }
    }
}
