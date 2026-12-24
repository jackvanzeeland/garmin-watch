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
    // The dots and the wave share one line, LINE pixels from the center. At rest
    // the wave is REST thick, with the line through its middle, and it rises
    // outward from there. The watch can move the whole picture a few pixels
    // against burn-in, so nothing goes past 218 of the screen's 227.
    hidden const LINE = 190;
    hidden const REST = 5;
    hidden const RING = 187.5;      // the wave's inner edge

    hidden var _metrics;
    hidden var _log;
    hidden var _asleep = false;
    hidden var _dimWhenAsleep = false;
    hidden var _minute = -1;
    hidden var _wave = [] as Lang.Array<Lang.Number>;
    hidden var _waveAt = -1;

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

        if (_waveAt != now) { readWave(now); }
        for (var i = 0; i < 144; i += 1) {
            if (hasWave(i)) {
                waveSlot(dc, c, i, now);
            } else if (i + 0.5 > now + 0.35 || i + 1 <= now) {
                var a = angle(i + 0.5);
                Ink.pen(dc, Ink.FAINT);
                dc.fillRectangle(Math.round(c + (LINE * Math.sin(a)) - 1),
                    Math.round(c - (LINE * Math.cos(a)) - 1), 2, 2);
            }
        }

        // What each workout was, on its hill
        for (var w = 0; w < _metrics.workouts.size(); w += 1) {
            var job = _metrics.workouts[w] as Lang.Array<Lang.Number>;
            var slot = job[0];
            if (slot >= 0 && slot < 144 && _log.get(slot) > 110) {
                var bpm = _log.get(slot);
                var half = barLength(bpm) / 2.0;
                var at = polar(c, RING + (half > 14.5 ? half : 14.5), angle(slot + 0.5));
                Ink.sport(dc, job[1], at[0], at[1], Ink.heartColor(bpm));
            }
        }

        // The white pointer marks the time now.
        var t = angle(now);
        Ink.pen(dc, Ink.WHITE);
        dc.fillPolygon([
            polar(c, 184, t),
            polar(c, 174, t - 0.045),
            polar(c, 174, t + 0.045)
        ]);

        // Noon and midnight marks step aside while the pointer passes them.
        if (now < 68 || now > 76) { Ink.sun(dc, c, 54, 10, Ink.AMBER); }
        if (now > 4 && now < 140) { Ink.moon(dc, c, 401, 8, Ink.SKY); }
    }

    // Today's readings up to now, looked up once a minute instead of each second.
    hidden function readWave(now) {
        _waveAt = now;
        _wave = [] as Lang.Array<Lang.Number>;
        for (var i = 0; i < 144; i += 1) {
            _wave.add(i <= now ? _log.get(i) : 0);
        }
    }

    hidden function hasWave(slot) {
        return slot >= 0 && slot < 144 && _wave[slot] > 0;
    }

    // One ten-minute slot of the wave, in two halves. The last slot stops at now.
    hidden function waveSlot(dc, c, i, now) {
        var last = !hasWave(i + 1);
        var end = (last && now < i + 1) ? now : i + 1;
        var mid = (end > i + 0.5) ? i + 0.5 : end;
        Ink.pen(dc, Ink.heartColor(rate(i + 0.25)));
        // Each piece runs a pixel past the next one's start, so no seam shows.
        wavePiece(dc, c, i, (mid == end && last) ? mid : mid + 0.15, now);
        if (!hasWave(i - 1)) { roundEnd(dc, c, i); }
        if (end > mid) {
            Ink.pen(dc, Ink.heartColor(rate(i + 0.75)));
            wavePiece(dc, c, mid, last ? end : end + 0.15, now);
        }
        if (last) { roundEnd(dc, c, end); }
    }

    hidden function wavePiece(dc, c, from, to, now) {
        var a0 = angle(from);
        var a1 = angle(to);
        dc.fillPolygon([
            polar(c, RING, a0),
            polar(c, RING + height(from, now), a0),
            polar(c, RING + height(to, now), a1),
            polar(c, RING, a1)
        ]);
    }

    hidden function roundEnd(dc, c, slot) {
        var at = polar(c, LINE, angle(slot));
        dc.fillCircle(at[0], at[1], 2);
    }

    // The wave's thickness at a point of the day. It eases down to REST at both
    // ends of a stretch, so the wave runs into the dots instead of stopping short.
    hidden function height(at, now) {
        var i = at.toNumber();
        var from = i;
        while (i - from < 2 && hasWave(from - 1)) { from -= 1; }
        var to = i;
        while (to - i < 2 && hasWave(to)) { to += 1; }
        if (to > now) { to = now; }
        var room = at - from;
        if (to - at < room) { room = to - at; }
        if (room < 0) { room = 0; }
        var ease = (room > 1) ? 1.0 : room * (2.0 - room);
        return REST + ((barLength(rate(at)) - REST) * ease);
    }

    // Heart rate at a point of the day, in a straight line from the middle of
    // one slot to the middle of the next.
    hidden function rate(at) {
        var i = (at + 143.5).toNumber() - 144;
        var a = hasWave(i) ? _wave[i] : 0;
        var b = hasWave(i + 1) ? _wave[i + 1] : 0;
        if (a == 0) { return b; }
        if (b == 0) { return a; }
        return a + ((b - a) * (at - i - 0.5));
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

        // Notifications and watch battery, the same distance from the center
        Ink.bubble(dc, c - 122, 246, 10, Ink.SOFT);
        left(dc, c - 106, 254, _bold, FontBase.BOLD, m.notifications, Ink.WHITE);
        var charge = m.charge.format("%d") + "%";
        x = c + 132 - dc.getTextWidthInPixels(charge, _bold);
        Ink.battery(dc, x - 16, 246, 11, m.charge, Ink.GREEN);
        left(dc, x, 254, _bold, FontBase.BOLD, charge, Ink.WHITE);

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
        return REST + (over * 25 / 125.0);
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
