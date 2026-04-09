using Toybox.Time as Time;
using Toybox.Time.Gregorian as Gregorian;

// Etats de la machine a etats du chapelet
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

// Types de vibration
enum {
    VIBE_NONE,
    VIBE_SHORT,       // Ave Maria
    VIBE_MEDIUM,      // Notre Pere
    VIBE_DECADE_END,  // Fin de dizaine
    VIBE_COMPLETE     // Chapelet termine
}

// Types de mysteres
enum {
    MYSTERY_JOYFUL,
    MYSTERY_SORROWFUL,
    MYSTERY_GLORIOUS,
    MYSTERY_LUMINOUS
}

class RosariModel {

    var currentState as Number = STATE_SIGN_OF_CROSS;
    var hailMaryCount as Number = 0;
    var decadeNumber as Number = 0;  // 0-4 (5 dizaines)
    var mysteryType as Number = MYSTERY_JOYFUL;

    // Noms des mysteres
    hidden var _joyfulMysteries as Array<String> = [
        "Annonciation",
        "Visitation",
        "Nativite",
        "Presentation",
        "Recouvrement"
    ] as Array<String>;

    hidden var _sorrowfulMysteries as Array<String> = [
        "Agonie",
        "Flagellation",
        "Couronnement",
        "Portement",
        "Crucifixion"
    ] as Array<String>;

    hidden var _gloriousMysteries as Array<String> = [
        "Resurrection",
        "Ascension",
        "Pentecote",
        "Assomption",
        "Couronnement"
    ] as Array<String>;

    hidden var _luminousMysteries as Array<String> = [
        "Bapteme",
        "Noces de Cana",
        "Proclamation",
        "Transfiguration",
        "Eucharistie"
    ] as Array<String>;

    function initialize() {
        mysteryType = getTodayMysteryType();
    }

    // Determine le type de mystere selon le jour
    function getTodayMysteryType() as Number {
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dow = today.day_of_week;
        // 1=Sun, 2=Mon, 3=Tue, 4=Wed, 5=Thu, 6=Fri, 7=Sat
        switch (dow) {
            case 2: // Lundi
            case 7: // Samedi
                return MYSTERY_JOYFUL;
            case 3: // Mardi
            case 6: // Vendredi
                return MYSTERY_SORROWFUL;
            case 4: // Mercredi
            case 1: // Dimanche
                return MYSTERY_GLORIOUS;
            case 5: // Jeudi
                return MYSTERY_LUMINOUS;
        }
        return MYSTERY_JOYFUL;
    }

    // Avancer a la priere suivante, retourne le type de vibration
    function advance() as Number {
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

    // Retour en arriere
    function goBack() as Void {
        switch (currentState) {
            case STATE_SIGN_OF_CROSS:
                // Deja au debut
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

    // Reset complet
    function reset() as Void {
        currentState = STATE_SIGN_OF_CROSS;
        hailMaryCount = 0;
        decadeNumber = 0;
    }

    // Nom de la priere courante
    function getCurrentPrayerName() as String {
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

    // Sous-titre (deuxieme ligne)
    function getCurrentPrayerSubtitle() as String {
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

    // Nom du mystere courant
    function getCurrentMysteryName() as String {
        var mysteries = getMysteries();
        if (decadeNumber >= 0 && decadeNumber < mysteries.size()) {
            return mysteries[decadeNumber] as String;
        }
        return "";
    }

    // Nom du type de mystere
    function getMysteryTypeName() as String {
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

    // Liste des mysteres selon le type
    function getMysteries() as Array<String> {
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

    // Nombre de perles a afficher pour l'etat courant
    function getCurrentBeadTotal() as Number {
        switch (currentState) {
            case STATE_INTRO_HAIL_MARY:
                return 3;
            case STATE_DECADE_HAIL_MARY:
                return 10;
        }
        return 0;
    }

    // Nombre de perles completes
    function getCurrentBeadCount() as Number {
        return hailMaryCount;
    }

    // Est-on dans une dizaine ?
    function isInDecade() as Boolean {
        return (currentState >= STATE_MYSTERY_ANNOUNCE && currentState <= STATE_DECADE_GLORY_BE);
    }

    // Progression totale (0.0 - 1.0)
    function getProgress() as Float {
        var total = 0;

        // Intro : 6 etapes (croix, credo, NP, 3 Ave, Gloria)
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
                total = 7; // intro done
                // Chaque dizaine = 12 etapes (annonce + NP + 10 Ave + Gloria)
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
        // Total steps ~68
        return total.toFloat() / 68.0;
    }
}
