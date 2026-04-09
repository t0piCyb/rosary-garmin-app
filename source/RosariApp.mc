using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class RosariApp extends App.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var model = new RosariModel();
        return [new RosariView(model), new RosariDelegate(model)];
    }
}
