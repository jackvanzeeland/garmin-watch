import Toybox.Activity;
import Toybox.Lang;
import Toybox.Math;

// Made-up workouts for the simulator: the same samples as the approved design
// pictures. Only the preview builds include this folder.
class FakeInfo {
    var currentHeartRate = null;
    var averageHeartRate = null;
    var currentCadence = 84;
    var currentSpeed = null;
    var elapsedDistance = 0.0;
    var timerTime = 0;
    var timerState = Activity.TIMER_STATE_ON;
}

class FakeClock {
    var hour = 18;
    var min = 42;
    var sec = 0;
}

module FakeRun {
    const ZONES = [98, 117, 137, 157, 176, 196];
    const MILE = 1609.344;
    const PACES = [532, 524, 541, 529, 517];

    // A workout with ups and downs, for Timeline.
    function heartRate(t) {
        if (t < 180) {
            return (95 + t * 0.28).toNumber();
        }
        var hr = 143 + 24 * Math.sin(t / 172.0) + 14 * Math.sin(t / 61.0 + 1) + 6 * Math.sin(t / 17.0);
        return Math.round(hr).toNumber();
    }

    // Meters a second for the second run screen, a little different each mile.
    function speed(t) {
        if (t > 2425) {
            return MILE / 509;
        }
        var end = 0;
        for (var i = 0; i < PACES.size(); i++) {
            end += PACES[i];
            if (t <= end) {
                return MILE / PACES[i];
            }
        }
        return MILE / 521;
    }
}
