import Toybox.Lang;

// Mile (or km) splits worked out from distance, whatever the lap button does,
// with the heart rate along the way.
class Splits {
    const KEEP = 4;
    // The split under way is cut into this many equal stretches of distance.
    const PARTS = 90;

    var _unit = 1609.344;
    var _done = [];
    var _doneHeart = [];
    var _startTime = 0.0;
    var _startDistance = 0.0;
    var _lastTime = 0.0;
    var _lastDistance = 0.0;

    // Average heart rate for each stretch so far, null where there was none.
    var _parts = [];
    var _partSum = 0.0;
    var _partTime = 0.0;
    var _heartSum = 0.0;
    var _heartTime = 0.0;

    function initialize(unit) {
        _unit = unit;
    }

    // Seconds for each of the last four finished splits, oldest first.
    function done() {
        return _done;
    }

    // Average heart rate for each of the same splits, or null.
    function doneHeart() {
        return _doneHeart;
    }

    // heart is null when there is no reading.
    function update(distance, seconds, heart) {
        var time = seconds - _lastTime;
        while (distance - _startDistance >= _unit) {
            var mark = _startDistance + _unit;
            var moved = distance - _lastDistance;
            var share = moved > 0 ? (mark - _lastDistance) / moved : 1.0;
            var crossed = _lastTime + share * (seconds - _lastTime);
            _done.add(crossed - _startTime);
            _doneHeart.add(_heartTime > 0 ? _heartSum / _heartTime : heart);
            if (_done.size() > KEEP) {
                _done = _done.slice(1, null);
                _doneHeart = _doneHeart.slice(1, null);
            }
            _startTime = crossed;
            _startDistance = mark;
            _parts = [];
            _partSum = 0.0;
            _partTime = 0.0;
            _heartSum = 0.0;
            _heartTime = 0.0;
        }
        _lastTime = seconds;
        _lastDistance = distance;
        // Nothing to add while the timer is paused.
        if (time > 0) {
            _addHeart(heart, time);
        }
    }

    function _addHeart(heart, time) {
        var at = ((_lastDistance - _startDistance) / _unit * PARTS).toNumber();
        // A new stretch, or several at once after a jump in distance.
        while (_parts.size() <= at) {
            _parts.add(heart);
            _partSum = 0.0;
            _partTime = 0.0;
        }
        if (heart == null) {
            return;
        }
        _partSum += heart * time;
        _partTime += time;
        _parts[_parts.size() - 1] = _partSum / _partTime;
        _heartSum += heart * time;
        _heartTime += time;
    }

    function parts() {
        return _parts;
    }

    // Average heart rate since the split under way began, or null.
    function currentHeart() {
        return _heartTime > 0 ? _heartSum / _heartTime : null;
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
