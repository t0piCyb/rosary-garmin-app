using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Math as Math;

class RosariView extends Ui.View {

    hidden var _model as RosariModel;
    hidden var _w as Number = 0;
    hidden var _h as Number = 0;
    hidden var _cx as Number = 0;
    hidden var _cy as Number = 0;

    // Couleurs
    hidden const COLOR_GOLD = 0xFFD700;
    hidden const COLOR_BEAD_DONE = 0xFFD700;
    hidden const COLOR_BEAD_CURRENT = 0xFFFFFF;
    hidden const COLOR_BEAD_EMPTY = 0x555555;
    hidden const COLOR_CROSS = 0xFFD700;
    hidden const COLOR_TEXT_PRIMARY = 0xFFFFFF;
    hidden const COLOR_TEXT_SECONDARY = 0xAAAAAA;
    hidden const COLOR_PROGRESS_BG = 0x333333;

    function initialize(model as RosariModel) {
        View.initialize();
        _model = model;
    }

    function onLayout(dc as Gfx.Dc) as Void {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _cx = _w / 2;
        _cy = _h / 2;
    }

    function onUpdate(dc as Gfx.Dc) as Void {
        // Fond noir
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        // Dessiner les elements
        drawProgressArc(dc);
        drawCross(dc);
        drawBeads(dc);
        drawDecadeIndicators(dc);
        drawPrayerInfo(dc);
        drawMysteryInfo(dc);
    }

    // Arc de progression autour de l'ecran
    hidden function drawProgressArc(dc as Gfx.Dc) as Void {
        var progress = _model.getProgress();
        if (progress > 0.0) {
            var radius = _cx - 4;
            var startAngle = 90;
            var endAngle = 90 - (progress * 360).toNumber();
            if (endAngle < 0) {
                endAngle = endAngle + 360;
            }

            dc.setPenWidth(3);
            // Fond de l'arc
            dc.setColor(COLOR_PROGRESS_BG, Gfx.COLOR_TRANSPARENT);
            dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, 0, 360);

            // Arc de progression
            dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
            if (progress >= 1.0) {
                dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, 0, 360);
            } else {
                dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, startAngle, endAngle);
            }
            dc.setPenWidth(1);
        }
    }

    // Croix en haut de l'ecran
    hidden function drawCross(dc as Gfx.Dc) as Void {
        var crossX = _cx;
        var crossY = 22;

        dc.setPenWidth(2);
        dc.setColor(COLOR_CROSS, Gfx.COLOR_TRANSPARENT);
        // Barre verticale
        dc.drawLine(crossX, crossY - 10, crossX, crossY + 10);
        // Barre horizontale
        dc.drawLine(crossX - 6, crossY - 3, crossX + 6, crossY - 3);
        dc.setPenWidth(1);
    }

    // Perles du chapelet en arc
    hidden function drawBeads(dc as Gfx.Dc) as Void {
        var beadTotal = _model.getCurrentBeadTotal();
        if (beadTotal == 0) {
            // Pas dans un etat avec des perles (Ave Maria)
            // Afficher un cercle decoratif
            drawDecorativeRing(dc);
            return;
        }

        var beadCount = _model.getCurrentBeadCount();
        var radius = _cx - 38;
        var beadRadius = 0;

        if (beadTotal == 3) {
            beadRadius = 7;
        } else {
            beadRadius = 6;
        }

        // Disposer les perles en arc de cercle (de -120 a +120 degres, en haut)
        var startAngle = 210.0;
        var endAngle = 330.0;
        var angleStep = (endAngle - startAngle) / (beadTotal - 1).toFloat();

        for (var i = 0; i < beadTotal; i++) {
            var angle = startAngle + (i * angleStep);
            var rad = angle * Math.PI / 180.0;
            var bx = _cx + (radius * Math.cos(rad)).toNumber();
            var by = _cy - (radius * Math.sin(rad)).toNumber();

            if (i < beadCount) {
                // Perle priee (remplie, doree)
                dc.setColor(COLOR_BEAD_DONE, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(bx, by, beadRadius);
            } else if (i == beadCount) {
                // Perle courante (plus grande, blanche, avec halo)
                dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
                dc.drawCircle(bx, by, beadRadius + 3);
                dc.setColor(COLOR_BEAD_CURRENT, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(bx, by, beadRadius);
            } else {
                // Perle restante (vide, grise)
                dc.setColor(COLOR_BEAD_EMPTY, Gfx.COLOR_TRANSPARENT);
                dc.drawCircle(bx, by, beadRadius);
            }
        }
    }

    // Anneau decoratif quand pas dans les Ave Maria
    hidden function drawDecorativeRing(dc as Gfx.Dc) as Void {
        var radius = _cx - 38;
        dc.setColor(COLOR_PROGRESS_BG, Gfx.COLOR_TRANSPARENT);
        dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, 210, 330);
    }

    // 5 indicateurs de dizaine en bas
    hidden function drawDecadeIndicators(dc as Gfx.Dc) as Void {
        var y = _h - 42;
        var spacing = 18;
        var startX = _cx - (2 * spacing);
        var dotRadius = 5;

        for (var i = 0; i < 5; i++) {
            var x = startX + (i * spacing);

            if (i < _model.decadeNumber) {
                // Dizaine completee
                dc.setColor(COLOR_BEAD_DONE, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, dotRadius);
            } else if (i == _model.decadeNumber && _model.isInDecade()) {
                // Dizaine courante
                dc.setColor(COLOR_BEAD_CURRENT, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, dotRadius);
                dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, dotRadius + 2);
            } else {
                // Dizaine pas encore atteinte
                dc.setColor(COLOR_BEAD_EMPTY, Gfx.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, dotRadius);
            }
        }
    }

    // Texte central : nom de la priere et compteur
    hidden function drawPrayerInfo(dc as Gfx.Dc) as Void {
        var prayerName = _model.getCurrentPrayerName();
        var subtitle = _model.getCurrentPrayerSubtitle();

        // Nom de la priere
        dc.setColor(COLOR_TEXT_PRIMARY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(_cx, _cy - 18, Gfx.FONT_MEDIUM, prayerName,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

        // Sous-titre (compteur ou info)
        if (!subtitle.equals("")) {
            dc.setColor(COLOR_TEXT_SECONDARY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 12, Gfx.FONT_SMALL, subtitle,
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        }

        // Instruction en bas (si au debut ou fin)
        if (_model.currentState == STATE_SIGN_OF_CROSS) {
            dc.setColor(COLOR_TEXT_SECONDARY, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 35, Gfx.FONT_XTINY, "Appuyer pour commencer",
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        } else if (_model.currentState == STATE_COMPLETE) {
            dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 35, Gfx.FONT_XTINY, "Appuyer pour recommencer",
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        }
    }

    // Info mystere en bas
    hidden function drawMysteryInfo(dc as Gfx.Dc) as Void {
        var mysteryTypeName = _model.getMysteryTypeName();
        dc.setColor(COLOR_TEXT_SECONDARY, Gfx.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h - 22, Gfx.FONT_XTINY, mysteryTypeName,
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
    }
}
