using Toybox.Graphics;
using Toybox.Lang;
using Toybox.Math;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.WatchUi;

// Black Tie: a dress watch with gold bars, pointed hands, a small seconds dial
// and the date by 3.
//
// The dial is a picture made by tools/make_art.js. The hands are drawn shapes,
// which come out smoother than turned pictures.
//
// Wrist raised: everything, redrawn each second.
// Always on: the same dial in darker gold without the seconds, redrawn each
// minute. About 3% of the pixels are lit, and Garmin allows 10%.
class BlackTieView extends WatchUi.WatchFace {
    hidden const SECONDS_Y = 100;       // the small dial, below the center
    hidden const GOLD = 0xE2B550;
    hidden const QUIET_GOLD = 0xA37D36; // the seconds hand, so the main hands stand out

    hidden var _asleep = false;
    hidden var _dimWhenAsleep = false;
    hidden var _shown = null;           // which set of pictures is loaded

    hidden var _dial;
    hidden var _hub;
    hidden var _pin;
    hidden var _font;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc) {
        _dimWhenAsleep = System.getDeviceSettings().requiresBurnInProtection;
        _font = WatchUi.loadResource(Rez.Fonts.DateText);
        _pin = WatchUi.loadResource(Rez.Drawables.Pin);
    }

    function onExitSleep() {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    // On their own so the preview can hold them still.
    hidden function timeNow() {
        return System.getClockTime();
    }

    hidden function dayNow() {
        return Gregorian.info(Time.now(), Time.FORMAT_SHORT).day;
    }

    // Only one full-screen dial is held at a time, to go easy on memory.
    hidden function load(dim) {
        if (_shown == dim) { return; }
        _shown = dim;
        _dial = null;
        _dial = WatchUi.loadResource(dim ? Rez.Drawables.DialDim : Rez.Drawables.Dial);
        _hub = WatchUi.loadResource(dim ? Rez.Drawables.HubDim : Rez.Drawables.Hub);
    }

    function onUpdate(dc) {
        var clock = timeNow();
        var dim = _asleep && _dimWhenAsleep;
        load(dim);

        dc.setAntiAlias(true);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var x = dc.getWidth() / 2;
        var y = dc.getHeight() / 2;
        var sec = clock.sec;
        if (dim) {
            // The whole face moves a little each minute, which protects the screen.
            x += [0, 2, 2, 0, -2, -2, -2, 0, 2][clock.min % 9];
            y += [0, 0, 2, 2, 2, 0, -2, -2, -2][clock.min % 9];
            sec = 0;
        }

        dc.drawBitmap(x - Art.HALF, y - Art.HALF, _dial);
        dc.setColor(dim ? 0x8A7549 : 0xD8B974, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + Art.DATE_X, y + Art.DATE_Y, _font, dayNow().toString(), Graphics.TEXT_JUSTIFY_CENTER);

        if (!dim) {
            hand(dc, x, y + SECONDS_Y, sec * 6, Art.SECOND, QUIET_GOLD, QUIET_GOLD);
            dc.drawBitmap(x - Art.PIN, y + SECONDS_Y - Art.PIN, _pin);
        }

        var minutes = clock.min + (sec / 60.0);
        var light = dim ? 0xA88438 : GOLD;
        var dark = dim ? 0x664716 : 0x8A5F1C;
        var hours = ((clock.hour % 12) * 30) + (minutes / 2.0);
        // A black edge first, so the hands stand clear of the seconds dial and the date.
        edge(dc, x, y, hours, Art.HOUR);
        edge(dc, x, y, minutes * 6, Art.MINUTE);
        hand(dc, x, y, hours, Art.HOUR, light, dark);
        hand(dc, x, y, minutes * 6, Art.MINUTE, light, dark);
        dc.drawBitmap(x - Art.HUB, y - Art.HUB, _hub);
    }

    // A hand with a bright and a dark half. The light comes from the upper left,
    // so the bright half swaps sides as the hand goes around.
    hidden function hand(dc, x, y, degrees, shape, light, dark) {
        var a = Math.toRadians(degrees);
        var s = Math.sin(a);
        var k = Math.cos(a);
        var bright = (s + k) > 0 ? -1 : 1;

        // The whole outline in the dark color, then the bright half on top
        var last = shape.size() - 1;
        var whole = [] as Lang.Array<Graphics.Point2D>;
        var half = [] as Lang.Array<Graphics.Point2D>;
        for (var i = 0; i <= last; i += 1) {
            var p = shape[i] as Lang.Array<Lang.Numeric>;
            whole.add(spot(x, y, s, k, bright * p[0], p[1]));
            half.add(spot(x, y, s, k, bright * p[0], p[1]));
        }
        for (var j = last; j >= 0; j -= 1) {
            var q = shape[j] as Lang.Array<Lang.Numeric>;
            whole.add(spot(x, y, s, k, -bright * q[0], q[1]));
        }
        half.add(spot(x, y, s, k, 0, shape[last][1]));
        half.add(spot(x, y, s, k, 0, shape[0][1]));

        dc.setColor(dark, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(whole);
        dc.setColor(light, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(half);
    }

    // A hand's outline in black, 2 pixels bigger all around.
    hidden function edge(dc, x, y, degrees, shape) {
        var a = Math.toRadians(degrees);
        var s = Math.sin(a);
        var k = Math.cos(a);
        var last = shape.size() - 1;
        var pts = [] as Lang.Array<Graphics.Point2D>;
        for (var i = 0; i < 2 * shape.size(); i += 1) {
            var n = i <= last ? i : (2 * last) + 1 - i;
            var p = shape[n] as Lang.Array<Lang.Numeric>;
            var wide = (p[0] + 2) * (i <= last ? -1 : 1);
            var out = p[1] + (n == 0 ? -2 : (n == last ? 2 : 0));
            pts.add(spot(x, y, s, k, wide, out));
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(pts);
    }

    // A point on a turned hand: side is across it, out is along it.
    hidden function spot(x, y, s, k, side, out) {
        return [x + (side * k) + (out * s), y + (side * s) - (out * k)];
    }
}
