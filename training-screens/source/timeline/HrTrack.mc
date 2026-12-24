import Toybox.Lang;

// Heart rate for the whole workout in a fixed amount of memory. Each point is
// an average. When the list fills up, neighbors merge and each point then
// covers twice the time, so the chart always runs from the start until now.
class HrTrack {
    const MAX_POINTS = 120;

    var _points = [];
    var _secondsPerPoint = 1;
    var _sum = 0;
    var _count = 0;

    function initialize() {
    }

    // Finished points plus the one being filled, so the line ends at now.
    function points() {
        if (_count == 0) {
            return _points;
        }
        var all = _points.slice(0, null);
        all.add(_sum.toFloat() / _count);
        return all;
    }

    function add(hr) {
        _sum += hr;
        _count += 1;
        if (_count < _secondsPerPoint) {
            return;
        }
        _points.add(_sum.toFloat() / _count);
        _sum = 0;
        _count = 0;
        if (_points.size() >= MAX_POINTS) {
            var merged = [];
            for (var i = 0; i + 1 < _points.size(); i += 2) {
                merged.add((_points[i] + _points[i + 1]) / 2.0);
            }
            _points = merged;
            _secondsPerPoint = _secondsPerPoint * 2;
        }
    }
}
