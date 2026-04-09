using Toybox.Time as Time;
using Toybox.Time.Gregorian as Gregorian;

enum {
    STATE_SIGN_OF_CROSS,
    STATE_CREDO,
    STATE_INTRO_OUR_FATHER,
    STATE_INTRO_HAIL_MARY,
    STATE_INTRO_GLORY_BE,
    STATE_MYSTERY_ANNOUNCE,
    STATE_DECADE_OUR_FATHER,
    STATE_DECADE_HAIL_MARY,
    STATE_DECADE_GLORY_BE,
    STATE_SALVE_REGINA,
    STATE_COMPLETE
}

enum {
    VIBE_NONE,
    VIBE_SHORT,
    VIBE_MEDIUM,
    VIBE_DECADE_END,
    VIBE_COMPLETE
}

enum {
    MYSTERY_JOYFUL,
    MYSTERY_SORROWFUL,
    MYSTERY_GLORIOUS,
    MYSTERY_LUMINOUS
}

class RosariModel {

    var currentState = STATE_SIGN_OF_CROSS;
    var hailMaryCount = 0;
    var decadeNumber = 0;
    var mysteryType = MYSTERY_JOYFUL;

    hidden var _joyfulMysteries = [
        "Annonciation",
        "Visitation",
        "Nativite",
        "Presentation",
        "Recouvrement"
    ];

    hidden var _sorrowfulMysteries = [
        "Agonie",
        "Flagellation",
        "Couronnement",
        "Portement",
        "Crucifixion"
    ];

    hidden var _gloriousMysteries = [
        "Resurrection",
        "Ascension",
        "Pentecote",
        "Assomption",
        "Couronnement"
    ];

    hidden var _luminousMysteries = [
        "Bapteme",
        "Noces de Cana",
        "Proclamation",
        "Transfiguration",
        "Eucharistie"
    ];

    function initialize() {
        mysteryType = getTodayMysteryType();
    }

    function getTodayMysteryType() {
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dow = today.day_of_week;
        switch (dow) {
            case 2: return MYSTERY_JOYFUL;
            case 7: return MYSTERY_JOYFUL;
            case 3: return MYSTERY_SORROWFUL;
            case 6: return MYSTERY_SORROWFUL;
            case 4: return MYSTERY_GLORIOUS;
            case 1: return MYSTERY_GLORIOUS;
            case 5: return MYSTERY_LUMINOUS;
        }
        return MYSTERY_JOYFUL;
    }

    function advance() {
        switch (currentState) {
            case STATE_SIGN_OF_CROSS:
                currentState = STATE_CREDO;
                return VIBE_NONE;

            case STATE_CREDO:
                currentState = STATE_INTRO_OUR_FATHER;
                return VIBE_MEDIUM;

            case STATE_INTRO_OUR_FATHER:
                currentState = STATE_INTRO_HAIL_MARY;
                hailMaryCount = 1;
                return VIBE_SHORT;

            case STATE_INTRO_HAIL_MARY:
                if (hailMaryCount < 3) {
                    hailMaryCount++;
                    return VIBE_SHORT;
                } else {
                    currentState = STATE_INTRO_GLORY_BE;
                    hailMaryCount = 0;
                    return VIBE_DECADE_END;
                }

            case STATE_INTRO_GLORY_BE:
                currentState = STATE_MYSTERY_ANNOUNCE;
                decadeNumber = 0;
                return VIBE_NONE;

            case STATE_MYSTERY_ANNOUNCE:
                currentState = STATE_DECADE_OUR_FATHER;
                return VIBE_MEDIUM;

            case STATE_DECADE_OUR_FATHER:
                currentState = STATE_DECADE_HAIL_MARY;
                hailMaryCount = 1;
                return VIBE_SHORT;

            case STATE_DECADE_HAIL_MARY:
                if (hailMaryCount < 10) {
                    hailMaryCount++;
                    return VIBE_SHORT;
                } else {
                    currentState = STATE_DECADE_GLORY_BE;
                    hailMaryCount = 0;
                    return VIBE_DECADE_END;
                }

            case STATE_DECADE_GLORY_BE:
                decadeNumber++;
                if (decadeNumber < 5) {
                    currentState = STATE_MYSTERY_ANNOUNCE;
                    return VIBE_NONE;
                } else {
                    currentState = STATE_SALVE_REGINA;
                    return VIBE_NONE;
                }

            case STATE_SALVE_REGINA:
                currentState = STATE_COMPLETE;
                return VIBE_COMPLETE;

            case STATE_COMPLETE:
                return VIBE_NONE;
        }
        return VIBE_NONE;
    }

    function goBack() {
        switch (currentState) {
            case STATE_SIGN_OF_CROSS:
                break;
            case STATE_CREDO:
                currentState = STATE_SIGN_OF_CROSS;
                break;
            case STATE_INTRO_OUR_FATHER:
                currentState = STATE_CREDO;
                break;
            case STATE_INTRO_HAIL_MARY:
                if (hailMaryCount > 1) {
                    hailMaryCount--;
                } else {
                    currentState = STATE_INTRO_OUR_FATHER;
                    hailMaryCount = 0;
                }
                break;
            case STATE_INTRO_GLORY_BE:
                currentState = STATE_INTRO_HAIL_MARY;
                hailMaryCount = 3;
                break;
            case STATE_MYSTERY_ANNOUNCE:
                if (decadeNumber == 0) {
                    currentState = STATE_INTRO_GLORY_BE;
                } else {
                    decadeNumber--;
                    currentState = STATE_DECADE_GLORY_BE;
                }
                break;
            case STATE_DECADE_OUR_FATHER:
                currentState = STATE_MYSTERY_ANNOUNCE;
                break;
            case STATE_DECADE_HAIL_MARY:
                if (hailMaryCount > 1) {
                    hailMaryCount--;
                } else {
                    currentState = STATE_DECADE_OUR_FATHER;
                    hailMaryCount = 0;
                }
                break;
            case STATE_DECADE_GLORY_BE:
                currentState = STATE_DECADE_HAIL_MARY;
                hailMaryCount = 10;
                break;
            case STATE_SALVE_REGINA:
                decadeNumber = 4;
                currentState = STATE_DECADE_GLORY_BE;
                break;
            case STATE_COMPLETE:
                currentState = STATE_SALVE_REGINA;
                break;
        }
    }

    function reset() {
        currentState = STATE_SIGN_OF_CROSS;
        hailMaryCount = 0;
        decadeNumber = 0;
    }

    function getCurrentPrayerName() {
        switch (currentState) {
            case STATE_SIGN_OF_CROSS:
                return "Signe de Croix";
            case STATE_CREDO:
                return "Je crois en Dieu";
            case STATE_INTRO_OUR_FATHER:
                return "Notre Pere";
            case STATE_INTRO_HAIL_MARY:
                return "Je vous salue";
            case STATE_INTRO_GLORY_BE:
                return "Gloire au Pere";
            case STATE_MYSTERY_ANNOUNCE:
                return getCurrentMysteryName();
            case STATE_DECADE_OUR_FATHER:
                return "Notre Pere";
            case STATE_DECADE_HAIL_MARY:
                return "Je vous salue";
            case STATE_DECADE_GLORY_BE:
                return "Gloire au Pere";
            case STATE_SALVE_REGINA:
                return "Salve Regina";
            case STATE_COMPLETE:
                return "Amen";
        }
        return "";
    }

    function getCurrentPrayerSubtitle() {
        switch (currentState) {
            case STATE_INTRO_HAIL_MARY:
                return "Marie " + hailMaryCount + "/3";
            case STATE_DECADE_HAIL_MARY:
                return "Marie " + hailMaryCount + "/10";
            case STATE_MYSTERY_ANNOUNCE:
                return "Dizaine " + (decadeNumber + 1) + "/5";
            case STATE_DECADE_OUR_FATHER:
                return "Dizaine " + (decadeNumber + 1) + "/5";
            case STATE_DECADE_GLORY_BE:
                return "Dizaine " + (decadeNumber + 1) + "/5";
            case STATE_COMPLETE:
                return "Chapelet termine !";
        }
        return "";
    }

    function getCurrentMysteryName() {
        var mysteries = getMysteries();
        if (decadeNumber >= 0 && decadeNumber < mysteries.size()) {
            return mysteries[decadeNumber];
        }
        return "";
    }

    function getMysteryTypeName() {
        switch (mysteryType) {
            case MYSTERY_JOYFUL:
                return "Myst. Joyeux";
            case MYSTERY_SORROWFUL:
                return "Myst. Douloureux";
            case MYSTERY_GLORIOUS:
                return "Myst. Glorieux";
            case MYSTERY_LUMINOUS:
                return "Myst. Lumineux";
        }
        return "";
    }

    function getMysteries() {
        switch (mysteryType) {
            case MYSTERY_JOYFUL:
                return _joyfulMysteries;
            case MYSTERY_SORROWFUL:
                return _sorrowfulMysteries;
            case MYSTERY_GLORIOUS:
                return _gloriousMysteries;
            case MYSTERY_LUMINOUS:
                return _luminousMysteries;
        }
        return _joyfulMysteries;
    }

    function getCurrentBeadTotal() {
        switch (currentState) {
            case STATE_INTRO_HAIL_MARY:
                return 3;
            case STATE_DECADE_HAIL_MARY:
                return 10;
        }
        return 0;
    }

    function getCurrentBeadCount() {
        return hailMaryCount;
    }

    function isInDecade() {
        return (currentState >= STATE_MYSTERY_ANNOUNCE && currentState <= STATE_DECADE_GLORY_BE);
    }

    function getProgress() {
        var total = 0;

        switch (currentState) {
            case STATE_SIGN_OF_CROSS:
                return 0.0;
            case STATE_CREDO:
                total = 1;
                break;
            case STATE_INTRO_OUR_FATHER:
                total = 2;
                break;
            case STATE_INTRO_HAIL_MARY:
                total = 2 + hailMaryCount;
                break;
            case STATE_INTRO_GLORY_BE:
                total = 6;
                break;
            case STATE_MYSTERY_ANNOUNCE:
            case STATE_DECADE_OUR_FATHER:
            case STATE_DECADE_HAIL_MARY:
            case STATE_DECADE_GLORY_BE:
                total = 7;
                total = total + decadeNumber * 12;
                if (currentState == STATE_DECADE_OUR_FATHER) {
                    total = total + 1;
                } else if (currentState == STATE_DECADE_HAIL_MARY) {
                    total = total + 1 + hailMaryCount;
                } else if (currentState == STATE_DECADE_GLORY_BE) {
                    total = total + 12;
                }
                break;
            case STATE_SALVE_REGINA:
                total = 67;
                break;
            case STATE_COMPLETE:
                return 1.0;
        }
        return total.toFloat() / 68.0;
    }
}
