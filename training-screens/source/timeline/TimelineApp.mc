import Toybox.Application;
import Toybox.Lang;

class TimelineApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new TimelineView()];
    }
}
