using Toybox.Application;
using Toybox.Background;
using Toybox.Time;
using Toybox.WatchUi;

(:background)
class DayRingApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        // Saves heart rate every hour, also while the screen is off.
        if (Background.getTemporalEventRegisteredTime() == null) {
            Background.registerForTemporalEvent(new Time.Duration(3600));
        }
        return [ new DayRingView(), new DayRingTouch() ];
    }

    function getServiceDelegate() {
        return [ new NightKeeper() ];
    }
}
