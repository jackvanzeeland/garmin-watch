using Toybox.Activity;
using Toybox.ActivityMonitor;
using Toybox.Lang;
using Toybox.SensorHistory;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.UserProfile;
using Toybox.Weather;

// Every number on the face as ready-to-draw text. A missing reading is "--".
class Metrics {
    var date = "";
    var temp = "--";
    var uv = "UV --";
    var uvHigh = false;
    var sky = :cloud;
    var battery = "--";     // body battery
    var heart = "--";
    var active = "--";      // active minutes today
    var recovery = "--";
    var steps = "--";
    var stress = "--";
    var notifications = "0";
    var workouts = [] as Lang.Array;
    var charge = 0;         // watch battery, percent

    hidden var _untilWorkouts = 0;
    hidden const DAYS = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    hidden const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                           "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

    // Call once a minute.
    function update() {
        readDate();
        readWeather();
        readActivity();
        readBodyBattery();
        updateHeart();
        readWatch();
        if (_untilWorkouts == 0) { readWorkouts(); }
        _untilWorkouts = (_untilWorkouts + 1) % 5;
    }

    // Today's recorded workouts as [ten-minute slot of the middle, sport].
    hidden function readWorkouts() {
        workouts = [] as Lang.Array;
        var midnight = Time.today().value();
        var it = UserProfile.getUserActivityHistory();
        var a = (it != null) ? it.next() : null;
        while (a != null) {
            var start = a.startTime;
            var length = a.duration;
            if (start != null && length != null) {
                var from = start.value();
                // Some watches count these from 1989 instead of 1970.
                if (from < midnight - 315360000) { from += 631065600; }
                if (from >= midnight) {
                    workouts.add([((from + (length.value() / 2) - midnight) / 600).toNumber(), a.type]);
                }
            }
            a = it.next();
        }
    }

    // Watch battery, notifications and stress.
    hidden function readWatch() {
        charge = System.getSystemStats().battery.toNumber();
        var n = System.getDeviceSettings().notificationCount;
        notifications = (n == null) ? "0" : n.format("%d");
        stress = "--";
        var it = SensorHistory.getStressHistory({:period => 1});
        var s = (it != null) ? it.next() : null;
        if (s != null && s.data != null) { stress = s.data.toNumber().format("%d"); }
    }

    // Call every second while the wrist is raised.
    function updateHeart() {
        var hr = null;
        var info = Activity.getActivityInfo();
        if (info != null) { hr = info.currentHeartRate; }
        if (hr == null) {
            var it = ActivityMonitor.getHeartRateHistory(1, true);
            var s = (it != null) ? it.next() : null;
            if (s != null && s.heartRate != null
                    && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                hr = s.heartRate;
            }
        }
        heart = (hr == null) ? "--" : hr.format("%d");
    }

    hidden function readDate() {
        var d = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        date = DAYS[(d.day_of_week as Lang.Number) - 1] + " " + d.day.format("%d") + " " + MONTHS[(d.month as Lang.Number) - 1];
    }

    hidden function readWeather() {
        temp = "--";
        uv = "UV --";
        uvHigh = false;
        sky = :cloud;
        var w = Weather.getCurrentConditions();
        if (w == null) { return; }

        var t = w.temperature;
        if (t != null) {
            if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) {
                temp = round((t * 9.0 / 5.0) + 32.0).format("%d") + "°F";
            } else {
                temp = round(t).format("%d") + "°C";
            }
        }
        var u = (w has :uvIndex) ? w.uvIndex : null;
        if (u != null) {
            uv = "UV " + round(u).format("%d");
            uvHigh = (u >= 7.5);
        }
        var c = w.condition;
        if (c != null) { sky = skyFor(c); }
    }

    hidden function skyFor(c) {
        if (c == Weather.CONDITION_CLEAR || c == Weather.CONDITION_MOSTLY_CLEAR
                || c == Weather.CONDITION_FAIR) { return :sun; }
        if (c == Weather.CONDITION_RAIN || c == Weather.CONDITION_LIGHT_RAIN
                || c == Weather.CONDITION_HEAVY_RAIN || c == Weather.CONDITION_DRIZZLE
                || c == Weather.CONDITION_THUNDERSTORMS) { return :rain; }
        if (c == Weather.CONDITION_SNOW || c == Weather.CONDITION_LIGHT_SNOW
                || c == Weather.CONDITION_HEAVY_SNOW) { return :snow; }
        return :cloud;
    }

    hidden function readActivity() {
        active = "--";
        recovery = "--";
        steps = "--";
        var info = ActivityMonitor.getInfo();
        if (info == null) { return; }
        var minutes = info.activeMinutesDay;
        if (minutes != null) { active = minutes.total.format("%d"); }
        var hours = info.timeToRecovery;
        if (hours != null) { recovery = hours.format("%d") + "h"; }
        var n = info.steps;
        if (n != null) {
            steps = (n >= 1000) ? (n / 1000.0).format("%.1f") + "k" : n.format("%d");
        }
    }

    hidden function readBodyBattery() {
        battery = "--";
        var it = SensorHistory.getBodyBatteryHistory({:period => 1});
        var s = (it != null) ? it.next() : null;
        if (s != null && s.data != null) {
            battery = s.data.toNumber().format("%d");
        }
    }

    hidden function round(v) {
        return (v < 0) ? (v - 0.5).toNumber() : (v + 0.5).toNumber();
    }
}
