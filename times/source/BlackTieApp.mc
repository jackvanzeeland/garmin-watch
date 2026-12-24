using Toybox.Application;
using Toybox.WatchUi;

class BlackTieApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new BlackTieView() ];
    }
}
