# Rosary Garmin App

## Project Overview

Application Garmin Connect IQ pour prier le chapelet catholique sur montre. Ecrite en Monkey C.

## Architecture

- **RosariApp.mc** : Point d'entree, cree le View + Delegate
- **RosariModel.mc** : Machine a etats du chapelet. Gere la progression (etats, compteurs, mysteres). Methode `advance()` retourne un type de vibration
- **RosariView.mc** : Dessin custom sur DrawContext (perles en arc, croix, texte, progression). Pas de layout XML, tout est dessine en code
- **RosariDelegate.mc** : BehaviorDelegate pour boutons/tap. Appelle `model.advance()` puis `doVibration()` puis `Ui.requestUpdate()`

## Key Patterns

- Machine a etats avec enum (STATE_SIGN_OF_CROSS -> STATE_COMPLETE)
- Types de vibration avec enum (VIBE_NONE, VIBE_SHORT, VIBE_MEDIUM, VIBE_DECADE_END, VIBE_COMPLETE)
- Toutes les positions de perles calculees trigonometriquement en fonction de la taille ecran
- Couleurs : fond noir, dore (0xFFD700) pour les perles priees, blanc pour la perle courante, gris pour les restantes

## Build

Monkey C via Connect IQ SDK. Build dans VS Code avec extension Monkey C ou `monkeyc` CLI.

## Conventions

- Noms de classes en PascalCase prefixes "Rosari"
- Variables privees prefixees `_`
- Tous les textes en francais
- Compatibilite avec ecrans ronds (240x240+)
