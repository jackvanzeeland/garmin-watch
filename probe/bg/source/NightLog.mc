using Toybox.ActivityMonitor;
using Toybox.Application;
using Toybox.Background;
using Toybox.Lang;
using Toybox.System;
using Toybox.Time;

// Keeps heart rate while the screen is off. The face itself doesn't run then,
// and the watch only shares about the last four hours, so most of a night would
// be lost. Once an hour the watch wakes this for a moment to save what it has.
// HeartLog picks it up when the face is next on screen.
(:background)
class NightKeeper extends System.ServiceDelegate {
    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() {
        var now = Time.now().value();
        var kept = Application.Storage.getValue(NightLog.KEY) as Lang.Dictionary or Null;
        var it = ActivityMonitor.getHeartRateHistory(new Time.Duration(4 * 3600), false);
        Application.Storage.setValue(NightLog.KEY, NightLog.add(kept, it, now) as Lang.Dictionary<Lang.String, Lang.Number or Lang.Array<Lang.Number> >);
        System.println("background saved " + (Application.Storage.getValue(NightLog.KEY) as Lang.Dictionary)["rates"]);
        Background.exit(null);
    }
}

// Ten-minute averages for the last 30 hours. "first" is the first slot, counted
// from 1970, and "rates" one average for each slot from there, 0 for none.
(:background)
module NightLog {
    const KEY = "night";
    const SLOTS = 180;
    const SECONDS = 600;

    function add(kept, it, now) {
        var first = (now / SECONDS) - SLOTS + 1;
        var rates = [] as Lang.Array<Lang.Number>;
        for (var i = 0; i < SLOTS; i += 1) {
            rates.add(at(kept, first + i));
        }
        var slot = -1;
        var sum = 0;
        var count = 0;
        var s = (it != null) ? it.next() : null;
        while (s != null) {
            var hr = s.heartRate;
            var when = s.when;
            if (hr != null && when != null && hr > 0 && hr != ActivityMonitor.INVALID_HR_SAMPLE) {
                var j = (when.value() / SECONDS) - first;
                if (j != slot) {
                    put(rates, slot, sum, count);
                    slot = j;
                    sum = 0;
                    count = 0;
                }
                sum += hr;
                count += 1;
            }
            s = it.next();
        }
        put(rates, slot, sum, count);
        return { "first" => first, "rates" => rates };
    }

    function put(rates, i, sum, count) {
        if (count > 0 && i >= 0 && i < rates.size()) { rates[i] = sum / count; }
    }

    // The average kept for a slot, or 0.
    function at(kept, slot) as Lang.Number {
        if (kept == null) { return 0; }
        var i = slot - (kept["first"] as Lang.Number);
        var rates = kept["rates"] as Lang.Array<Lang.Number>;
        return (i >= 0 && i < rates.size()) ? rates[i] : 0;
    }
}
