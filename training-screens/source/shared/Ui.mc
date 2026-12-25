import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.UserProfile;

// Drawing and heart rate helpers used by both screens.
module Ui {
    const WHITE = 0xFFFFFF;
    const GRAY = 0xB8C2CC;
    const LINE = 0x39424A;
    const TEAL = 0x19D3C5;

    // Index 0 is below zone 1.
    const ZONE_COLORS = [0x9AA4AE, 0x9AA4AE, 0x4DA3FF, 0x3DDC84, 0xFFA726, 0xFF4D4D];
    // The same colors at about 28%, for the fill under the chart.
    const ZONE_FILLS = [0x2B2E31, 0x2B2E31, 0x162E47, 0x113E25, 0x472F0B, 0x471616];

    // Width of ten digits divided by the font's em size, for each face.
    const BOLD_RATIO = 5.054;
    const REGULAR_RATIO = 4.937;

    var fontCache = {};

    // size is the em size used in the design. The watch may read :size as line
    // height instead, so measure once and ask again with the size corrected.
    function font(dc, size, bold) {
        var key = bold ? size : -size;
        if (fontCache.hasKey(key)) {
            return fontCache[key];
        }
        var face = bold ? "RobotoCondensedBold" : "RobotoCondensedRegular";
        var ratio = bold ? BOLD_RATIO : REGULAR_RATIO;
        var made = Graphics.getVectorFont({:face => face, :size => size});
        if (made != null) {
            var width = dc.getTextWidthInPixels("0123456789", made);
            if (width > 0) {
                var wanted = (size * size * ratio / width + 0.5).toNumber();
                if (wanted != size) {
                    made = Graphics.getVectorFont({:face => face, :size => wanted});
                }
            }
        }
        if (made == null) {
            made = size > 90 ? Graphics.FONT_NUMBER_MEDIUM : (size > 45 ? Graphics.FONT_MEDIUM : Graphics.FONT_XTINY);
        }
        fontCache.put(key, made);
        return made;
    }

    // y is the baseline, as in the design.
    function text(dc, x, y, size, str, color, justify, bold) {
        var f = font(dc, size, bold);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y - Graphics.getFontAscent(f), f, str, justify);
    }

    function center(dc, x, y, size, str, color) {
        text(dc, x, y, size, str, color, Graphics.TEXT_JUSTIFY_CENTER, true);
    }

    function label(dc, x, y, size, str) {
        text(dc, x, y, size, str, GRAY, Graphics.TEXT_JUSTIFY_CENTER, false);
    }

    function left(dc, x, y, size, str, color, bold) {
        text(dc, x, y, size, str, color, Graphics.TEXT_JUSTIFY_LEFT, bold);
    }

    // Draws str centered and returns the x of its right edge.
    function centerEdge(dc, x, y, size, str, color) {
        center(dc, x, y, size, str, color);
        return x + dc.getTextWidthInPixels(str, font(dc, size, true)) / 2.0;
    }

    // 6:42 with a small PM beside it, or 18:42 when the watch is set to 24 hours.
    function timeOfDay(dc, now, y, size) {
        var minutes = now.min.format("%02d");
        if (System.getDeviceSettings().is24Hour) {
            center(dc, 227, y, size, now.hour.format("%02d") + ":" + minutes, WHITE);
            return;
        }
        var hour = now.hour % 12;
        if (hour == 0) {
            hour = 12;
        }
        var edge = centerEdge(dc, 227, y, size, hour.format("%d") + ":" + minutes, WHITE);
        left(dc, edge + 12, y, 26, now.hour < 12 ? "AM" : "PM", TEAL, true);
    }

    function start(dc) {
        dc.setColor(WHITE, 0x000000);
        dc.clear();
        dc.setAntiAlias(true);
    }

    function rule(dc, x1, x2, y) {
        dc.setColor(LINE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(x1, y, x2, y);
    }

    function heart(dc, x, y, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x - 9, y - 7, 10);
        dc.fillCircle(x + 9, y - 7, 10);
        dc.fillPolygon([[x - 18, y - 3], [x, y - 9], [x + 18, y - 3], [x, y + 19]]);
    }

    // 42:18 or 1:04:18
    function clock(seconds) {
        var s = seconds.toNumber();
        var h = (s / 3600).toNumber();
        var m = (s / 60).toNumber() % 60;
        var tail = (s % 60).format("%02d");
        if (h > 0) {
            return h.format("%d") + ":" + m.format("%02d") + ":" + tail;
        }
        return m.format("%d") + ":" + tail;
    }

    function number(value) {
        return value == null ? "--" : value.toNumber().format("%d");
    }

    function isRunning(info) {
        return info.timerState != null && info.timerState == Activity.TIMER_STATE_ON;
    }

    // Jack's own zones from the watch, for the sport being recorded.
    function readZones() {
        return UserProfile.getHeartRateZones(UserProfile.getCurrentSport());
    }

    // 0 is below zone 1, then 1 to 5.
    function zoneOf(hr, zones) {
        if (hr == null || zones == null || zones.size() < 6 || hr < zones[0]) {
            return 0;
        }
        for (var i = 1; i < 5; i++) {
            if (hr <= zones[i]) {
                return i;
            }
        }
        return 5;
    }
}
