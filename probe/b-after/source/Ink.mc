using Toybox.Activity;
using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;

// Colors and small drawings. Icons take a center point and a half-size.
module Ink {
    const WHITE = 0xFFFFFF;
    const SOFT = 0xC8CDD4;
    const LINE = 0x5C636E;
    const FAINT = 0x3E4550;
    const TEAL = 0x00E5D0;
    const RED = 0xFF4848;
    const GREEN = 0x4ADE80;
    const AMBER = 0xFFB432;
    const MAGENTA = 0xE83EDC;
    const SKY = 0x93B4FF;

    // Heart rate to color: blue asleep, green moving, red working hard.
    function heartColor(bpm) {
        if (bpm < 45) { bpm = 45; }
        if (bpm < 65) { return mix(0x466EFF, 0x3CC8DC, (bpm - 45) / 20.0); }
        if (bpm < 85) { return mix(0x3CC8DC, 0x4ADE80, (bpm - 65) / 20.0); }
        if (bpm < 115) { return mix(0x4ADE80, 0xFACC3C, (bpm - 85) / 30.0); }
        if (bpm < 140) { return mix(0xFACC3C, 0xFF8C32, (bpm - 115) / 25.0); }
        if (bpm < 170) { return mix(0xFF8C32, 0xFF3C46, (bpm - 140) / 30.0); }
        return 0xFF3C46;
    }

    function mix(a, b, t) {
        var r = channel((a >> 16) & 0xFF, (b >> 16) & 0xFF, t);
        var g = channel((a >> 8) & 0xFF, (b >> 8) & 0xFF, t);
        var bl = channel(a & 0xFF, b & 0xFF, t);
        return (r << 16) | (g << 8) | bl;
    }

    function channel(a, b, t) {
        return (a + ((b - a) * t)).toNumber();
    }

    function pen(dc, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
    }

    // A line. A thick one gets rounded ends. On the watch even the smallest
    // circle is wider than a 3 pixel line, so thinner lines go without.
    function stroke(dc, x0, y0, x1, y1, w) {
        dc.setPenWidth(w);
        dc.drawLine(x0, y0, x1, y1);
        if (w >= 5) {
            dc.fillCircle(x0, y0, 1);
            dc.fillCircle(x1, y1, 1);
        }
    }

    function person(dc, x, y, k, color) {
        pen(dc, color);
        dc.fillCircle(x, y - (k * 0.72), k * 0.27);
        stroke(dc, x, y - (k * 0.25), x, y + (k * 0.2), 5);
        stroke(dc, x - (k * 0.55), y - (k * 0.55), x, y - (k * 0.18), 3);
        stroke(dc, x + (k * 0.55), y - (k * 0.55), x, y - (k * 0.18), 3);
        stroke(dc, x - 1, y + (k * 0.2), x - (k * 0.34), y + (k * 0.88), 3);
        stroke(dc, x + 1, y + (k * 0.2), x + (k * 0.34), y + (k * 0.88), 3);
    }

    function heart(dc, x, y, k, color) {
        pen(dc, color);
        var pts = [] as Lang.Array<Graphics.Point2D>;
        for (var i = 0; i < 40; i += 1) {
            var t = i * Math.PI / 20.0;
            var s = Math.sin(t);
            pts.add([
                x + (k * s * s * s),
                y - (k * ((13 * Math.cos(t)) - (5 * Math.cos(2 * t))
                    - (2 * Math.cos(3 * t)) - Math.cos(4 * t)) / 16.0)
            ]);
        }
        dc.fillPolygon(pts);
    }

    function timer(dc, x, y, k, color) {
        pen(dc, color);
        dc.setPenWidth(2);
        dc.drawCircle(x, y + (k * 0.16), k * 0.7);
        stroke(dc, x - (k * 0.26), y - (k * 0.9), x + (k * 0.26), y - (k * 0.9), 2);
        stroke(dc, x, y - (k * 0.9), x, y - (k * 0.6), 2);
        stroke(dc, x, y + (k * 0.16), x + (k * 0.26), y - (k * 0.18), 2);
        stroke(dc, x + (k * 0.6), y - (k * 0.56), x + (k * 0.74), y - (k * 0.42), 2);
    }

    // Two shoe prints.
    function feet(dc, x, y, color) {
        glyph(dc, "f", x, y, color);
    }

    // The icon font, from the view. It is drawn at the exact size it is shown,
    // so small icons stay crisp. tools/make_icons.py makes it.
    var icons = null;

    function glyph(dc, letter, x, y, color) {
        pen(dc, color);
        dc.drawText(x, y - 16, icons, letter, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // An arrow curling back on itself.
    function recovery(dc, x, y, k, color) {
        pen(dc, color);
        dc.setPenWidth(3);
        dc.drawArc(x, y, k * 0.72, Graphics.ARC_CLOCKWISE, 88, 148);
        dc.fillPolygon([
            [x + (k * 0.05), y - (k * 1.17)],
            [x + (k * 0.05), y - (k * 0.27)],
            [x - (k * 0.52), y - (k * 0.72)]
        ]);
    }

    function sun(dc, x, y, k, color) {
        pen(dc, color);
        dc.fillCircle(x, y, (k * 0.46).toNumber());
        for (var i = 0; i < 8; i += 1) {
            var a = i * Math.PI / 4.0;
            var c = Math.cos(a);
            var s = Math.sin(a);
            stroke(dc, x + (k * 0.78 * c), y + (k * 0.78 * s),
                x + (k * 1.0 * c), y + (k * 1.0 * s), 2);
        }
    }

    function moon(dc, x, y, k, color) {
        pen(dc, color);
        dc.fillCircle(x, y, k * 0.8);
        pen(dc, 0x000000);
        dc.fillCircle(x + (k * 0.42), y - (k * 0.25), k * 0.68);
    }

    // A pulse line.
    function stress(dc, x, y, k, color) {
        pen(dc, color);
        stroke(dc, x - k, y + (k * 0.1), x - (k * 0.5), y + (k * 0.1), 3);
        stroke(dc, x - (k * 0.5), y + (k * 0.1), x - (k * 0.15), y - (k * 0.8), 3);
        stroke(dc, x - (k * 0.15), y - (k * 0.8), x + (k * 0.25), y + (k * 0.8), 3);
        stroke(dc, x + (k * 0.25), y + (k * 0.8), x + (k * 0.55), y + (k * 0.1), 3);
        stroke(dc, x + (k * 0.55), y + (k * 0.1), x + k, y + (k * 0.1), 3);
    }

    function bubble(dc, x, y, k, color) {
        pen(dc, color);
        dc.fillEllipse(x, y - (k * 0.1), k, k * 0.75);
        dc.fillPolygon([
            [x - (k * 0.5), y + (k * 0.3)],
            [x - (k * 0.65), y + k],
            [x + (k * 0.1), y + (k * 0.55)]
        ]);
    }

    function battery(dc, x, y, k, percent, color) {
        pen(dc, color);
        dc.setPenWidth(2);
        var top = y - (k * 0.55).toNumber() + 1;
        var tall = (k * 1.1).toNumber() - 1;
        dc.drawRoundedRectangle(x - k, top, k * 1.8, tall, 3);
        dc.fillRectangle(x - k + 3, top + 3, ((k * 1.8) - 6) * percent / 100.0, tall - 6);
        dc.fillRectangle(x + (k * 0.85), y - (k * 0.2), 2, k * 0.4);
    }

    // A dark badge: basketball, shoe, or dumbbell for anything else. The disc in
    // the hill's own color keeps all of it readable on a hill narrower than it.
    function sport(dc, kind, x, y, hill) {
        pen(dc, hill);
        dc.fillCircle(x, y, 14);
        var letter = (kind == Activity.SPORT_BASKETBALL) ? "b"
            : ((kind == Activity.SPORT_RUNNING) ? "s" : "d");
        glyph(dc, letter, x, y, 0x000000);
    }

    function sky(dc, kind, x, y, k) {
        if (kind == :sun) {
            sun(dc, x, y, k, AMBER);
            return;
        }
        var wet = (kind == :rain || kind == :snow);
        var cy = wet ? y - 5 : y;
        glyph(dc, "c", x, cy, SKY);
        // Rain or snow, just clear of the cloud.
        for (var i = -1; wet && i <= 1; i += 1) {
            var dx = x + (i * 7);
            if (kind == :rain) {
                stroke(dc, dx + 1, cy + 12, dx - 1, cy + 17, 2);
            } else {
                dc.fillCircle(dx, cy + 14, 1);
            }
        }
    }
}
