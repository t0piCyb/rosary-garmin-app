using Toybox.WatchUi as Ui;
using Toybox.Attention as Attention;

class RosariDelegate extends Ui.BehaviorDelegate {

    hidden var _model as RosariModel;

    function initialize(model as RosariModel) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    // Bouton SELECT ou tap ecran -> avancer
    function onSelect() as Boolean {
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

    // Tap ecran -> meme que select
    function onTap(clickEvent as Ui.ClickEvent) as Boolean {
        return onSelect();
    }

    // Bouton BACK -> retour en arriere
    function onBack() as Boolean {
        if (_model.currentState == STATE_SIGN_OF_CROSS) {
            // Quitter l'app si on est au tout debut
            return false;
        }
        _model.goBack();
        Ui.requestUpdate();
        return true;
    }

    // Vibration selon le type
    hidden function doVibration(vibeType as Number) as Void {
        if (!(Attention has :vibrate)) {
            return;
        }

        switch (vibeType) {
            case VIBE_SHORT:
                // Petite vibration pour Ave Maria
                Attention.vibrate([
                    new Attention.VibeProfile(50, 100)
                ]);
                break;

            case VIBE_MEDIUM:
                // Vibration moyenne pour Notre Pere
                Attention.vibrate([
                    new Attention.VibeProfile(75, 300)
                ]);
                break;

            case VIBE_DECADE_END:
                // Double vibration forte pour fin de dizaine
                Attention.vibrate([
                    new Attention.VibeProfile(100, 200),
                    new Attention.VibeProfile(0, 100),
                    new Attention.VibeProfile(100, 200)
                ]);
                break;

            case VIBE_COMPLETE:
                // Triple vibration pour chapelet termine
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
