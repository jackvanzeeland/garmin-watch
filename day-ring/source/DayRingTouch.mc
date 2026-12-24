using Toybox.Complications;
using Toybox.System;
using Toybox.WatchUi;

// Press and hold a number to open Garmin's own screen for it.
class DayRingTouch extends WatchUi.WatchFaceDelegate {
    function initialize() {
        WatchFaceDelegate.initialize();
    }

    function onPress(clickEvent) {
        var at = clickEvent.getCoordinates();
        var kind = kindAt(at[0] - (System.getDeviceSettings().screenWidth / 2), at[1]);
        if (kind == null) { return false; }
        try {
            Complications.exitTo(new Complications.Id(kind));
            return true;
        } catch (e) {
            return false;   // this watch has no screen for that number
        }
    }

    // What is drawn at a spot. x counts from the center, y from the top.
    function kindAt(x, y) {
        if (x < -150 || x > 150) { return null; }
        if (y >= 66 && y < 102) { return Complications.COMPLICATION_TYPE_CURRENT_WEATHER; }
        if (y >= 102 && y < 138) { return Complications.COMPLICATION_TYPE_CALENDAR_EVENTS; }
        if (y >= 236 && y < 268) {
            if (x < -45) { return Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT; }
            if (x > 45) { return Complications.COMPLICATION_TYPE_BATTERY; }
            return null;
        }
        if (y >= 268 && y < 346) {
            if (x < -71) { return Complications.COMPLICATION_TYPE_BODY_BATTERY; }
            if (x < 0) { return Complications.COMPLICATION_TYPE_HEART_RATE; }
            if (x < 71) { return Complications.COMPLICATION_TYPE_STRESS; }
            return Complications.COMPLICATION_TYPE_INTENSITY_MINUTES;
        }
        if (y >= 346 && y < 394) {
            return (x < 0) ? Complications.COMPLICATION_TYPE_RECOVERY_TIME
                : Complications.COMPLICATION_TYPE_STEPS;
        }
        return null;
    }
}
