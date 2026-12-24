import Toybox.Application;
import Toybox.Lang;

class RunApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new RunView()];
    }
}
