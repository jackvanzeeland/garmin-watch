import Toybox.Lang;

// Mile (or km) splits worked out from distance, whatever the lap button does.
class Splits {
    const KEEP = 4;

    var _unit = 1609.344;
    var _done = [];
    var _startTime = 0.0;
    var _startDistance = 0.0;
    var _lastTime = 0.0;
    var _lastDistance = 0.0;

    function initialize(unit) {
        _unit = unit;
    }

    // Seconds for each of the last four finished splits, oldest first.
    function done() {
        return _done;
    }

    function update(distance, seconds) {
        while (distance - _startDistance >= _unit) {
            var mark = _startDistance + _unit;
            var moved = distance - _lastDistance;
            var share = moved > 0 ? (mark - _lastDistance) / moved : 1.0;
            var crossed = _lastTime + share * (seconds - _lastTime);
            _done.add(crossed - _startTime);
            if (_done.size() > KEEP) {
                _done = _done.slice(1, null);
            }
            _startTime = crossed;
            _startDistance = mark;
        }
        _lastTime = seconds;
        _lastDistance = distance;
    }

    // Pace of the split under way in seconds per unit, or null in its first 80 m.
    function current() {
        var covered = _lastDistance - _startDistance;
        if (covered < 80) {
            return null;
        }
        return (_lastTime - _startTime) * _unit / covered;
    }

    // How far through the split under way, 0 to 1.
    function progress() {
        return (_lastDistance - _startDistance) / _unit;
    }
}
