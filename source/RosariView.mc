using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Math as Math;

class RosariView extends Ui.View {

    hidden var _model;
    hidden var _w = 0;
    hidden var _h = 0;
    hidden var _cx = 0;
    hidden var _cy = 0;

    hidden const COLOR_GOLD = 0xFFD700;
    hidden const COLOR_DIM = 0x555555;
    hidden const COLOR_SUBTLE = 0x888888;
    hidden const COLOR_DARK = 0x333333;

    function initialize(model) {
        View.initialize();
        _model = model;
    }

    function onLayout(dc) {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _cx = _w / 2;
        _cy = _h / 2;
    }

    function onUpdate(dc) {
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        drawProgressArc(dc);
        drawCross(dc);
        drawBeads(dc);
        drawCenterContent(dc);
        drawDecadeIndicators(dc);
    }

    hidden function drawProgressArc(dc) {
        var progress = _model.getProgress();
        var radius = _cx - 3;

        dc.setPenWidth(2);
        dc.setColor(COLOR_DARK, Gfx.COLOR_TRANSPARENT);
        dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, 0, 360);

        if (progress > 0.0) {
            dc.setPenWidth(3);
            dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
            var startAngle = 90;
            var sweep = (progress * 360).toNumber();
            var endAngle = startAngle - sweep;
            if (endAngle < 0) { endAngle = endAngle + 360; }
            if (progress >= 1.0) {
                dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, 0, 360);
            } else {
                dc.drawArc(_cx, _cy, radius, Gfx.ARC_CLOCKWISE, startAngle, endAngle);
            }
        }
        dc.setPenWidth(1);
    }

    hidden function drawCross(dc) {
        var y = 18;
        dc.setPenWidth(2);
        dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
        dc.drawLine(_cx, y - 8, _cx, y + 8);
        dc.drawLine(_cx - 5, y - 2, _cx + 5, y - 2);
        dc.setPenWidth(1);
    }

    hidden function drawBeads(dc) {
        var beadTotal = _model.getCurrentBeadTotal();
        if (beadTotal == 0) {
            return;
        }

        var beadCount = _model.getCurrentBeadCount();
        var arcCenterY = _cy - 28;
        var radius = 42;
        var beadRadius = 4;

        if (beadTotal == 3) {
            beadRadius = 5;
            radius = 30;
        }

        var startAngle = 150.0;
        var endAngle = 30.0;
        var angleStep = (endAngle - startAngle) / (beadTotal - 1).toFloat();

        for (var i = 0; i < beadTotal; i++) {
            var angle = startAngle + (i * angleStep);
            var rad = angle * Math.PI / 180.0;
            var bx = _cx + (radius * Math.cos(rad)).toNumber();
            var by = arcCenterY - (radius * Math.sin(rad)).toNumber();

            if (i < beadCount) {
                dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(bx, by, beadRadius);
            } else if (i == beadCount) {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(bx, by, beadRadius + 1);
            } else {
                dc.setColor(COLOR_DIM, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(bx, by, beadRadius - 1);
            }
        }
    }

    hidden function drawCenterContent(dc) {
        var state = _model.currentState;
        var isAveMaria = (state == STATE_INTRO_HAIL_MARY || state == STATE_DECADE_HAIL_MARY);

        if (isAveMaria) {
            // Big count number
            var count = _model.hailMaryCount.toString();
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 5, Gfx.FONT_NUMBER_HOT, count,
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

            // "Ave Maria" below
            dc.setColor(COLOR_SUBTLE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 42, Gfx.FONT_XTINY, "Ave Maria",
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        } else if (state == STATE_COMPLETE) {
            dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy - 5, Gfx.FONT_MEDIUM, "Amen",
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
            dc.setColor(COLOR_SUBTLE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy + 22, Gfx.FONT_XTINY, "Chapelet termine",
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
        } else {
            // Prayer name centered
            var name = _model.getCurrentPrayerName();
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(_cx, _cy - 5, Gfx.FONT_MEDIUM, name,
                        Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);

            // Subtitle
            var sub = _model.getCurrentPrayerSubtitle();
            if (!sub.equals("")) {
                dc.setColor(COLOR_SUBTLE, Gfx.COLOR_TRANSPARENT);
                dc.drawText(_cx, _cy + 22, Gfx.FONT_TINY, sub,
                            Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
            }
        }
    }

    hidden function drawDecadeIndicators(dc) {
        var y = _h - 32;
        var spacing = 16;
        var startX = _cx - (2 * spacing);

        for (var i = 0; i < 5; i++) {
            var x = startX + (i * spacing);

            if (i < _model.decadeNumber) {
                dc.setColor(COLOR_GOLD, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 4);
            } else if (i == _model.decadeNumber && _model.isInDecade()) {
                dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 4);
            } else {
                dc.setColor(COLOR_DIM, Gfx.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, 2);
            }
        }

        // Mystery type
        dc.setColor(COLOR_DIM, Gfx.COLOR_TRANSPARENT);
        dc.drawText(_cx, _h - 15, Gfx.FONT_XTINY, _model.getMysteryTypeName(),
                    Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER);
    }
}
