import Toybox.Activity;
import Toybox.Lang;
import Toybox.Math;

// A made-up 42 minute run, so the simulator has something to draw.
// Only the preview builds include this folder.
class FakeInfo {
    var currentHeartRate = null;
    var averageHeartRate = 148;
    var currentCadence = null;
    var currentSpeed = null;
    var elapsedDistance = null;
    var timerTime = 0;
    var timerState = Activity.TIMER_STATE_ON;
}

module FakeRun {
    const SECONDS = 2538;

    // Fills in second s of the run.
    function fill(info, s) {
        var hill = Math.sin(s / 190.0);
        info.currentHeartRate = s < 5 ? null : (150 + 22 * hill - 40 * Math.pow(2.718, -s / 120.0)).toNumber();
        info.currentSpeed = 3.0 + 0.25 * Math.sin(s / 500.0);
        info.currentCadence = 84;
        info.elapsedDistance = 3.0 * s + 125.0 * (1 - Math.cos(s / 500.0));
        info.timerTime = s * 1000;
    }
}
