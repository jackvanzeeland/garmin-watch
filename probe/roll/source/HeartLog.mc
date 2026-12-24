using Toybox.ActivityMonitor;
using Toybox.Application;
using Toybox.Lang;
using Toybox.Time;

// Today's heart rate in 144 ten-minute averages, for the ring.
//
// The watch only keeps heart rate back to its last restart, so the averages
// are also saved in the face's own storage. A restart then loses nothing.
// An average of 0 means no reading for those ten minutes.
class HeartLog {
    const BINS = 144;
    const BIN_SECONDS = 600;
    const MAX_GAP = 3;

    hidden var _bins as Lang.Array<Lang.Number>;
    hidden var _ghost as Lang.Array<Lang.Number>;
    hidden var _day as Lang.Number;
    hidden var _lastBin as Lang.Number;

    function initialize() {
        _bins = emptyDay();
        _ghost = emptyDay();
        _day = 0;
        _lastBin = -1;
    }

    function get(i) {
        return bridged(_bins, i);
    }

    // The day these readings belong to.
    function day() {
        return _day;
    }

    // The same slot, yesterday.
    function yesterday(i) {
        return bridged(_ghost, i);
    }

    // A slot's own reading. Up to half an hour with none, between two real
    // readings, is drawn as a straight line from one to the other. A longer
    // stretch stays empty, so the ring never makes up a workout or a nap.
    hidden function bridged(bins as Lang.Array<Lang.Number>, i as Lang.Number) as Lang.Number {
        if (bins[i] > 0) { return bins[i]; }
        var a = i - 1;
        while (a >= 0 && i - a < MAX_GAP && bins[a] == 0) { a -= 1; }
        var b = i + 1;
        while (b < BINS && b - i < MAX_GAP && bins[b] == 0) { b += 1; }
        if (a < 0 || b >= BINS || bins[a] == 0 || bins[b] == 0 || b - a - 1 > MAX_GAP) { return 0; }
        return bins[a] + ((bins[b] - bins[a]) * (i - a) / (b - a));
    }

    // Call once a minute.
    function update() {
        var today = Time.today().value();
        var now = Time.now().value();
        var bin = ((now - today) / BIN_SECONDS).toNumber();
        if (bin > BINS - 1) { bin = BINS - 1; }

        var from;
        if (today != _day) {
            // First run, or midnight has passed.
            save();
            _day = today;
            _lastBin = -1;
            _bins = emptyDay();
            load();
            from = today;
        } else {
            // Redo the previous ten minutes too, so each one ends complete.
            from = today + ((bin - 1) * BIN_SECONDS);
            if (from < today) { from = today; }
        }

        readHistory(from, now);

        if (bin != _lastBin) {
            _lastBin = bin;
            save();
        }
    }

    function save() {
        if (_day == 0) { return; }
        try {
            put("bins", _bins);
            put("day", _day);
            put("ghost", _ghost);
        } catch (e) {
            // Storage full or unavailable: the ring still works until a restart.
        }
    }

    hidden function put(key, value) {
        Application.Storage.setValue(key, value);
    }

    hidden function load() {
        try {
            var day = Application.Storage.getValue("day") as Lang.Number or Null;
            var bins = Application.Storage.getValue("bins") as Lang.Array<Lang.Number> or Null;
            var ghost = Application.Storage.getValue("ghost") as Lang.Array<Lang.Number> or Null;
            if (ghost != null && ghost.size() == BINS) { _ghost = ghost; }
            // The last saved day becomes yesterday, if that is what it was.
            if (day != null && day != _day) {
                _ghost = emptyDay();
                if (bins != null && bins.size() == BINS
                        && day < _day && _day - day < 100000) {
                    _ghost = bins;
                }
            }
            if (day != null && bins != null && day == _day && bins.size() == BINS) {
                _bins = bins;
            }
        } catch (e) {
            // Nothing usable saved: start from the watch's own history.
        }
    }

    hidden function readHistory(from, now) {
        var span = now - from;
        if (span < 60) { span = 60; }

        var it = null;
        try {
            it = ActivityMonitor.getHeartRateHistory(new Time.Duration(span), false);
        } catch (e) {
            it = null;
        }
        if (it == null) { return; }

        var cur = -1;
        var sum = 0;
        var count = 0;
        var s = it.next();
        while (s != null) {
            var hr = s.heartRate;
            var when = s.when;
            if (hr != null && when != null && hr > 0
                    && hr != ActivityMonitor.INVALID_HR_SAMPLE
                    && when.value() >= from) {
                var i = ((when.value() - _day) / BIN_SECONDS).toNumber();
                if (i != cur) {
                    commit(cur, sum, count);
                    cur = i;
                    sum = 0;
                    count = 0;
                }
                sum += hr;
                count += 1;
            }
            s = it.next();
        }
        commit(cur, sum, count);
    }

    hidden function commit(i, sum, count) {
        if (count > 0 && i >= 0 && i < BINS) {
            _bins[i] = (sum / count).toNumber();
        }
    }

    hidden function emptyDay() as Lang.Array<Lang.Number> {
        var a = [] as Lang.Array<Lang.Number>;
        for (var i = 0; i < BINS; i += 1) { a.add(0); }
        return a;
    }
}
