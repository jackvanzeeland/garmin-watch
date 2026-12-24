using Toybox.ActivityMonitor;
using Toybox.Application;
using Toybox.Lang;
using Toybox.Time;

// Today's heart rate in 144 ten-minute averages, for the ring.
//
// The watch only shares about the last four hours, so the averages are also saved
// in the face's own storage. A restart then loses nothing. NightLog saves them
// while the screen is off.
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
        var today = todayStart();
        var now = timeNow();
        var bin = ((now - today) / BIN_SECONDS).toNumber();
        if (bin > BINS - 1) { bin = BINS - 1; }

        var from;
        var away = true;
        if (today != _day) {
            // First run, or midnight has passed. The end of yesterday may still
            // be missing, so look back past midnight too.
            save();
            _day = today;
            _lastBin = -1;
            _bins = emptyDay();
            load();
            from = now - (5 * 3600);
            if (from > today) { from = today; }
        } else {
            // From the last update on, which is longer ago if the screen was off.
            // The slot before it is redone too, so each one ends complete.
            from = today + ((_lastBin - 1) * BIN_SECONDS);
            away = (bin > _lastBin + 1);
        }

        readHistory(from, now);
        if (away) { fillFromNight(); }

        if (bin != _lastBin) {
            _lastBin = bin;
            save();
        }
    }

    // What was saved while the screen was off, for slots with nothing better.
    hidden function fillFromNight() {
        var kept = nightLog();
        if (kept == null) { return; }
        var first = _day / BIN_SECONDS;
        for (var i = 0; i < BINS; i += 1) {
            if (_bins[i] == 0) { _bins[i] = NightLog.at(kept, first + i); }
            if (_ghost[i] == 0) { _ghost[i] = NightLog.at(kept, first - BINS + i); }
        }
    }

    // These four are on their own so a test can stand in for the watch.
    hidden function todayStart() as Lang.Number {
        return Time.today().value();
    }

    hidden function timeNow() as Lang.Number {
        return Time.now().value();
    }

    hidden function history(span) {
        return ActivityMonitor.getHeartRateHistory(new Time.Duration(span), false);
    }

    hidden function nightLog() as Lang.Dictionary or Null {
        return Application.Storage.getValue(NightLog.KEY) as Lang.Dictionary or Null;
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
            it = history(span);
        } catch (e) {
            it = null;
        }
        if (it == null) { return; }

        var cur = -1000;
        var sum = 0;
        var count = 0;
        var s = it.next();
        while (s != null) {
            var hr = s.heartRate;
            var when = s.when;
            if (hr != null && when != null && hr > 0
                    && hr != ActivityMonitor.INVALID_HR_SAMPLE
                    && when.value() >= from) {
                // Slots before midnight count down from -1.
                var i = (when.value() / BIN_SECONDS) - (_day / BIN_SECONDS);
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
        if (count == 0) { return; }
        if (i >= 0 && i < BINS) {
            _bins[i] = (sum / count).toNumber();
        } else if (i < 0 && i >= -BINS && _ghost[i + BINS] == 0) {
            _ghost[i + BINS] = (sum / count).toNumber();
        }
    }

    hidden function emptyDay() as Lang.Array<Lang.Number> {
        var a = [] as Lang.Array<Lang.Number>;
        for (var i = 0; i < BINS; i += 1) { a.add(0); }
        return a;
    }
}
