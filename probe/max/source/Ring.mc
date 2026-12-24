using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;

// The ring around the edge: a dotted 24-hour circle, today's heart rate as a
// wave on it, and yesterday's outline behind.
//
// The watch stops a face that computes too much in one go, and a full evening
// ring is a lot of points. So the points are worked out once and kept: each
// minute only the last hour is redone, and each second they are only drawn.
//
// Points are kept for every half slot, k from 0 to 288. A slot is ten minutes.
class Ring {
    // The dots and the wave share one line, LINE pixels from the center. At rest
    // the wave is REST thick, with the line through its middle, and it rises
    // outward from there, LIFT pixels for each beat. It is kept thin and soft so
    // the numbers in the middle come first. The watch can move the whole picture a
    // few pixels against burn-in, so nothing goes past EDGE of the screen's 227.
    const LINE = 199;
    const REST = 3;
    const LIFT = 0.09;
    const INNER = LINE - (REST / 2.0);
    const EDGE = 218;

    hidden var _c;                          // the screen's center
    hidden var _sin = [] as Lang.Array<Lang.Float>;
    hidden var _cos = [] as Lang.Array<Lang.Float>;
    hidden var _in = [] as Lang.Array<Graphics.Point2D>;
    hidden var _out = [] as Lang.Array<Graphics.Point2D>;
    hidden var _color = [] as Lang.Array<Lang.Number>;     // -1 where there is no wave
    hidden var _bpm = [] as Lang.Array<Lang.Number>;       // 0 where there is no reading
    hidden var _dots = [] as Lang.Array<Lang.Array<Lang.Number> >;
    hidden var _ghost = [] as Lang.Array<Graphics.Point2D or Null>;
    hidden var _palette = {} as Lang.Dictionary<Lang.Number, Lang.Number>;
    hidden var _end = 0;                    // the wave's last point
    hidden var _now = -1.0;
    hidden var _day = -1;

    function initialize(center) {
        _c = center;
        for (var k = 0; k <= 288; k += 1) {
            // Midnight at the top, clockwise
            var a = k * Math.PI / 144.0;
            var s = Math.sin(a).toFloat();
            var o = Math.cos(a).toFloat();
            _sin.add(s);
            _cos.add(o);
            var p = [_c + (INNER * s), _c - (INNER * o)] as Graphics.Point2D;
            _in.add(p);
            _out.add(p);
            if (k < 288) { _color.add(-1); }
            if (k % 2 == 1) {
                _bpm.add(0);
                _dots.add([Math.round(_c + (LINE * s) - 1).toNumber(),
                    Math.round(_c - (LINE * o) - 1).toNumber()]);
            }
        }
    }

    // Heart rate in a slot, or 0.
    function bpm(slot) {
        return _bpm[slot];
    }

    // How far the wave rises at a heart rate.
    function height(bpm) {
        var over = bpm - 45;
        if (over < 0) { over = 0; }
        if (over > 125) { over = 125; }
        return REST + (over * LIFT);
    }

    // Call once a minute. now is the time of day in slots.
    function update(log, now) {
        var cur = now.toNumber();
        var from = cur - 6;
        if (log.day() != _day || now < _now || cur > _now + 1) {
            from = 0;
            if (log.day() != _day) { readGhost(log); }
        }
        if (from < 0) { from = 0; }
        _day = log.day();
        _now = now;
        for (var i = from; i < 144; i += 1) {
            _bpm[i] = (i <= cur) ? log.get(i) : 0;
        }
        shape(from, cur, now);
    }

    hidden function readGhost(log) {
        _ghost = [] as Lang.Array<Graphics.Point2D or Null>;
        for (var i = 0; i < 144; i += 1) {
            var rate = log.yesterday(i);
            if (rate > 0) {
                var r = INNER + height(rate);
                var k = (2 * i) + 1;
                _ghost.add([_c + (r * _sin[k]), _c - (r * _cos[k])] as Graphics.Point2D);
            } else {
                _ghost.add(null);
            }
        }
    }

    hidden function shape(from, cur, now) {
        var last = 288;
        var live = _bpm[cur] > 0;           // the wave reaches now
        if (live) {
            last = (now * 2).toNumber();
            if (last < now * 2) { last += 1; }
            if (last == 2 * cur) { last += 1; }
        } else {
            last = 2 * cur;
        }
        _end = last;

        var before = 0;
        for (var k = 2 * from; k <= last; k += 1) {
            var i = k / 2;
            var left = (k % 2 == 1) ? _bpm[i] : (i > 0 ? _bpm[i - 1] : 0);
            var right = (i < 144) ? _bpm[i] : 0;
            var rate = (left == 0) ? right : (right == 0 ? left : (left + right) / 2);

            // Full height, but easing down to REST at both ends of a stretch, so
            // the wave runs into the dots instead of stopping short.
            var ease = 1.0;
            if (left == 0 || right == 0) {
                ease = 0.0;
            } else if (k % 2 == 1 && (i == 0 || _bpm[i - 1] == 0 || i == 143 || (i != cur && _bpm[i + 1] == 0))) {
                ease = 0.75;
            }
            var s = _sin[k];
            var o = _cos[k];
            if (live) {
                var room = now - (k / 2.0);
                if (room <= 0) {
                    // The last point sits exactly at now.
                    var a = now * Math.PI / 72.0;
                    s = Math.sin(a).toFloat();
                    o = Math.cos(a).toFloat();
                    ease = 0.0;
                } else if (room < 1 && room * (2 - room) < ease) {
                    ease = room * (2 - room);
                }
            }
            var r = INNER + REST + ((height(rate) - REST) * ease);
            _in[k] = [_c + (INNER * s), _c - (INNER * o)] as Graphics.Point2D;
            _out[k] = [_c + (r * s), _c - (r * o)] as Graphics.Point2D;
            if (k > 2 * from) {
                _color[k - 1] = (_bpm[(k - 1) / 2] > 0) ? shade((before + rate) / 2) : -1;
            }
            before = rate;
        }
        for (var n = last; n < 288; n += 1) { _color[n] = -1; }
    }

    hidden function shade(rate) as Lang.Number {
        var known = _palette[rate];
        if (known == null) {
            known = Ink.mix(0x000000, Ink.heartColor(rate), strength(rate)) as Lang.Number;
            _palette[rate] = known;
        }
        return known;
    }

    // How much of its full color the wave shows. Calm hours are soft and workouts
    // stand out. Sleep keeps more, because dark blue is the hardest to see.
    hidden function strength(rate) {
        if (rate < 55) { return 0.78; }
        if (rate < 75) { return 0.78 - ((rate - 55) * 0.009); }
        if (rate < 100) { return 0.6; }
        if (rate < 120) { return 0.6 + ((rate - 100) * 0.0125); }
        return 0.85;
    }

    function draw(dc) {
        // Yesterday's outline, behind today's wave
        dc.setColor(0x4A515C, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        var p = _ghost[0];
        for (var g = 1; g < 144; g += 1) {
            var q = _ghost[g];
            if (p != null && q != null) { dc.drawLine(p[0], p[1], q[0], q[1]); }
            p = q;
        }

        // Dots where there is no wave
        dc.setColor(Ink.FAINT, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < 144; i += 1) {
            if (_bpm[i] == 0 || (i + 0.15 > _now)) {
                var d = _dots[i];
                dc.fillRectangle(d[0], d[1], 2, 2);
            }
        }

        // The wave. Each piece also covers the next one's place, which is drawn
        // over it, so no seam shows between them.
        var end = _end;
        var on = false;
        for (var k = 0; k < end; k += 1) {
            var color = _color[k];
            if (color < 0) {
                if (on) { cap(dc, k); }
                on = false;
                continue;
            }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            if (!on) { cap(dc, k); }
            on = true;
            if (k + 1 < end && _color[k + 1] >= 0) {
                dc.fillPolygon([_in[k], _out[k], _out[k + 1], _out[k + 2], _in[k + 2], _in[k + 1]]);
            } else {
                dc.fillPolygon([_in[k], _out[k], _out[k + 1], _in[k + 1]]);
            }
        }
        if (on) { cap(dc, end); }
    }

    // A round end, on the dots' line.
    hidden function cap(dc, k) {
        dc.fillCircle((_in[k][0] + _out[k][0]) / 2, (_in[k][1] + _out[k][1]) / 2, REST / 2);
    }
}
