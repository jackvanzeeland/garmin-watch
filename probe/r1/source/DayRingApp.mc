using Toybox.Application;
using Toybox.WatchUi;

class DayRingApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new DayRingView(), new DayRingTouch() ];
    }
}
