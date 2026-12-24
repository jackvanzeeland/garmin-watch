using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

// Day Ring: the rim is a 24-hour clock of today's heart rate, midnight at the
// bottom and noon at the top. Workouts stand out as orange and red hills.
//
// Wrist raised: everything, redrawn each second.
// Always on: date, time and thin workout marks, redrawn each minute. Garmin
// allows 10% of the screen's pixels there.
class DayRingView extends WatchUi.WatchFace {
    hidden const RING = 190;        // where the wave starts, from the center

    hidden var _metrics;
    hidden var _log;
    hidden var _asleep = false;
    hidden var _dimWhenAsleep = false;
    hidden var _minute = -1;

    hidden var _time;
    hidden var _timeThin;
    hidden var _date;
    hidden var _dateThin;
    hidden var _text;
    hidden var _bold;
    hidden var _big;
    hidden var _small;

    function initialize() {
        WatchFace.initialize();
        _metrics = new Metrics();
        _log = new HeartLog();
    }

    function onLayout(dc) {
        _dimWhenAsleep = System.getDeviceSettings().requiresBurnInProtection;
        _time = WatchUi.loadResource(Rez.Fonts.TimeBold);
        _timeThin = WatchUi.loadResource(Rez.Fonts.TimeThin);
        _date = WatchUi.loadResource(Rez.Fonts.DateText);
        _dateThin = WatchUi.loadResource(Rez.Fonts.DateThin);
        _text = WatchUi.loadResource(Rez.Fonts.BodyText);
        _bold = WatchUi.loadResource(Rez.Fonts.BodyBold);
        _big = WatchUi.loadResource(Rez.Fonts.BigNumber);
        _small = WatchUi.loadResource(Rez.Fonts.SmallText);
        Ink.icons = WatchUi.loadResource(Rez.Fonts.Icons);
    }

    function onExitSleep() {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onHide() {
        _log.save();
    }

    // On its own so the preview can hold the time still.
    hidden function timeNow() {
        return System.getClockTime();
    }

    function onUpdate(dc) {
        var clock = timeNow();
        if (clock.min != _minute) {
            _minute = clock.min;
            _metrics.update();
            _log.update();
        } else if (!_asleep) {
            _metrics.updateHeart();
        }

        dc.setAntiAlias(true);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var c = dc.getWidth() / 2;
        if (_asleep && _dimWhenAsleep) {
            drawAlwaysOn(dc, c, clock);
        } else {
            drawRing(dc, c, clock);
            drawFace(dc, c, clock);
        }
    }

    // --- wrist raised ---

    hidden function drawRing(dc, c, clock) {
        var now = ((clock.hour * 60) + clock.min) / 10.0;
        // Yesterday's outline, behind today's wave
        Ink.pen(dc, 0x7A8494);
        dc.setPenWidth(2);
        for (var g = 0; g < 143; g += 1) {
            var y0 = _log.yesterday(g);
            var y1 = _log.yesterday(g + 1);
            if (y0 > 0 && y1 > 0) {
                var p = polar(c, RING + barLength(y0), angle(g + 0.5));
                var q = polar(c, RING + barLength(y1), angle(g + 1.5));
                dc.drawLine(p[0], p[1], q[0], q[1]);
            }
        }

        for (var i = 0; i < 144; i += 1) {
            var a = angle(i + 0.5);
            var s = Math.sin(a);
            var k = Math.cos(a);
            var bpm = _log.get(i);
            if (i > now || bpm == 0) {
                Ink.pen(dc, Ink.FAINT);
                dc.fillRectangle(c + (191 * s) - 1, c - (191 * k) - 1, 2, 2);
            } else {
                var before = between(i, i - 1);
                var after = between(i, i + 1);
                // Each piece runs a pixel past the next one's start, so no seam shows.
                wavePiece(dc, c, i, i + 0.65, before, bpm);
                wavePiece(dc, c, i + 0.5, i + 1.15, bpm, after);
            }
        }

        // What each workout was, on its hill
        for (var w = 0; w < _metrics.workouts.size(); w += 1) {
            var job = _metrics.workouts[w] as Lang.Array<Lang.Number>;
            var slot = job[0];
            if (slot >= 0 && slot < 144 && _log.get(slot) > 110) {
                var bpm = _log.get(slot);
                var half = barLength(bpm) / 2.0;
                var at = polar(c, RING + (half > 14 ? half : 14), angle(slot + 0.5));
                Ink.sport(dc, job[1], at[0], at[1], Ink.heartColor(bpm));
            }
        }

        // The white pointer marks the time now.
        var t = angle(now);
        Ink.pen(dc, Ink.WHITE);
        dc.fillPolygon([
            polar(c, 187, t),
            polar(c, 177, t - 0.045),
            polar(c, 177, t + 0.045)
        ]);

        // Noon and midnight marks step aside while the pointer passes them.
        if (now < 68 || now > 76) { Ink.sun(dc, c, 52, 10, Ink.AMBER); }
        if (now > 4 && now < 140) { Ink.moon(dc, c, 403, 8, Ink.SKY); }
    }

    // Half a slot of the wave, rising or falling from one heart rate to another.
    hidden function wavePiece(dc, c, from, to, bpm0, bpm1) {
        var a0 = angle(from);
        var a1 = angle(to);
        Ink.pen(dc, Ink.heartColor((bpm0 + bpm1) / 2.0));
        dc.fillPolygon([
            polar(c, RING, a0),
            polar(c, RING + barLength(bpm0), a0),
            polar(c, RING + barLength(bpm1), a1),
            polar(c, RING, a1)
        ]);
    }

    // Heart rate where a slot meets its neighbor.
    hidden function between(slot, next) {
        var here = _log.get(slot);
        var there = (next < 0 || next > 143) ? here : _log.get(next);
        if (there == 0) { there = here; }
        return (here + there) / 2.0;
    }

    hidden function drawFace(dc, c, clock) {
        var m = _metrics;

        // Weather and UV
        var tw = dc.getTextWidthInPixels(m.temp, _text);
        var uw = dc.getTextWidthInPixels(m.uv, _text);
        var x = c - ((26 + 7 + tw + 28 + uw) / 2);
        Ink.sky(dc, m.sky, x + 13, 84, 13);
        left(dc, x + 33, 92, _text, FontBase.TEXT, m.temp, Ink.WHITE);
        divider(dc, x + 33 + tw + 14, 92);
        left(dc, x + 33 + tw + 28, 92, _text, FontBase.TEXT, m.uv,
            m.uvHigh ? Ink.RED : Ink.AMBER);

        middle(dc, c, 129, _date, FontBase.DATE, m.date, Ink.SOFT);
        middle(dc, c, 221, _time, FontBase.TIME, timeText(clock), Ink.WHITE);

        // A thin outline, tight around the time
        var bw = dc.getTextWidthInPixels(timeText(clock), _time) + 22;
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(c - (bw / 2), 141, bw, 91, 15);

        // AM or PM, then seconds
        var under = "";
        if (!System.getDeviceSettings().is24Hour) {
            under = (clock.hour >= 12) ? "PM" : "AM";
        }
        if (!_asleep) {
            under = under + (under.length() > 0 ? "  " : "") + clock.sec.format("%02d");
        }
        middle(dc, c, 254, _small, FontBase.SMALL, under, Ink.TEAL);

        // Body battery, heart rate, active minutes
        Ink.person(dc, c - 105, 285, 12.5, Ink.GREEN);
        middle(dc, c - 105, 330, _big, FontBase.BIG, m.battery, Ink.WHITE);
        Ink.heart(dc, c - 35, 285, 12.5, Ink.RED);
        middle(dc, c - 35, 330, _big, FontBase.BIG, m.heart, Ink.RED);
        Ink.stress(dc, c + 35, 285, 12.5, Ink.AMBER);
        middle(dc, c + 35, 330, _big, FontBase.BIG, m.stress, Ink.WHITE);
        Ink.timer(dc, c + 105, 285, 12.5, Ink.MAGENTA);
        middle(dc, c + 105, 330, _big, FontBase.BIG, m.active, Ink.WHITE);

        // Notifications and watch battery, either side of the seconds
        Ink.bubble(dc, c - 112, 246, 10, Ink.SOFT);
        left(dc, c - 96, 254, _bold, FontBase.BOLD, m.notifications, Ink.WHITE);
        Ink.battery(dc, c + 72, 246, 11, m.charge, Ink.GREEN);
        left(dc, c + 88, 254, _bold, FontBase.BOLD, m.charge.format("%d") + "%", Ink.WHITE);

        // Recovery time and steps
        var rw = dc.getTextWidthInPixels(m.recovery, _bold);
        var sw = dc.getTextWidthInPixels(m.steps, _bold);
        x = c - ((22 + 7 + rw + 28 + 20 + 7 + sw) / 2);
        Ink.recovery(dc, x + 11, 365, 11, Ink.TEAL);
        left(dc, x + 29, 372, _bold, FontBase.BOLD, m.recovery, Ink.WHITE);
        divider(dc, x + 29 + rw + 14, 372);
        Ink.feet(dc, x + 29 + rw + 38, 364, Ink.SOFT);
        left(dc, x + 29 + rw + 55, 372, _bold, FontBase.BOLD, m.steps, Ink.WHITE);
    }

    // --- always on ---

    hidden function drawAlwaysOn(dc, c, clock) {
        // Everything moves a little each minute, so no pixel stays lit for long.
        var step = clock.min % 4;
        var dx = (step == 1 || step == 2) ? 5 : -5;
        var dy = (step >= 2) ? 5 : -5;
        var turn = (step - 1.5) * 0.2;

        // Thinner marks on a very long training day keep it under the 10%.
        var busy = 0;
        for (var j = 0; j < 144; j += 1) {
            if (_log.get(j) > 110) { busy += 1; }
        }

        dc.setPenWidth(busy > 36 ? 1 : 2);
        for (var i = 0; i < 144; i += 1) {
            var bpm = _log.get(i);
            if (bpm > 110) {
                var a = angle(i + 0.5 + turn);
                var s = Math.sin(a);
                var k = Math.cos(a);
                var end = RING + barLength(bpm);
                Ink.pen(dc, Ink.mix(0x000000, Ink.heartColor(bpm), 0.55));
                dc.drawLine(c + (RING * s), c - (RING * k), c + (end * s), c - (end * k));
            }
        }
        middle(dc, c + dx, 129 + dy, _dateThin, FontBase.DATE_THIN, _metrics.date, 0x787E88);
        middle(dc, c + dx, 226 + dy, _timeThin, FontBase.TIME_THIN, timeText(clock), 0xAAB0BA);
    }

    // --- helpers ---

    // Radians clockwise from the top for a ten-minute slot. Slot 0 is midnight.
    hidden function angle(slot) {
        return Math.PI + (slot * Math.PI / 72.0);
    }

    hidden function polar(c, r, a) as Graphics.Point2D {
        return [c + (r * Math.sin(a)), c - (r * Math.cos(a))];
    }

    hidden function barLength(bpm) {
        var over = bpm - 45;
        if (over < 0) { over = 0; }
        if (over > 125) { over = 125; }
        return 4 + (over * 29 / 125.0);
    }

    hidden function timeText(clock) {
        var h = clock.hour;
        if (!System.getDeviceSettings().is24Hour) {
            h = h % 12;
            if (h == 0) { h = 12; }
        }
        return h.format("%02d") + ":" + clock.min.format("%02d");
    }

    // Text sits on the baseline y. "base" is the font's top-to-baseline height.
    hidden function middle(dc, x, y, font, base, text, color) {
        Ink.pen(dc, color);
        dc.drawText(x, y - base, font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    hidden function left(dc, x, y, font, base, text, color) {
        Ink.pen(dc, color);
        dc.drawText(x, y - base, font, text, Graphics.TEXT_JUSTIFY_LEFT);
    }

    hidden function divider(dc, x, y) {
        Ink.pen(dc, Ink.LINE);
        dc.setPenWidth(2);
        dc.drawLine(x, y - 20, x, y + 1);
    }
}
