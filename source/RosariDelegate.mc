using Toybox.WatchUi as Ui;
using Toybox.Attention as Attention;

class RosariDelegate extends Ui.BehaviorDelegate {

    hidden var _model;

    function initialize(model) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    function onSelect() {
        if (_model.currentState == STATE_COMPLETE) {
            _model.reset();
            Ui.requestUpdate();
            return true;
        }

        var vibeType = _model.advance();
        doVibration(vibeType);
        Ui.requestUpdate();
        return true;
    }

    function onBack() {
        if (_model.currentState == STATE_SIGN_OF_CROSS) {
            return false;
        }
        _model.goBack();
        Ui.requestUpdate();
        return true;
    }

    hidden function doVibration(vibeType) {
        if (!(Attention has :vibrate)) {
            return;
        }

        switch (vibeType) {
            case VIBE_SHORT:
                Attention.vibrate([
                    new Attention.VibeProfile(50, 100)
                ]);
                break;

            case VIBE_MEDIUM:
                Attention.vibrate([
                    new Attention.VibeProfile(75, 300)
                ]);
                break;

            case VIBE_DECADE_END:
                Attention.vibrate([
                    new Attention.VibeProfile(100, 200),
                    new Attention.VibeProfile(0, 100),
                    new Attention.VibeProfile(100, 200)
                ]);
                break;

            case VIBE_COMPLETE:
                Attention.vibrate([
                    new Attention.VibeProfile(100, 300),
                    new Attention.VibeProfile(0, 150),
                    new Attention.VibeProfile(100, 300),
                    new Attention.VibeProfile(0, 150),
                    new Attention.VibeProfile(100, 300)
                ]);
                break;
        }
    }
}
