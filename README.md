# Rosary Garmin App

Application Garmin Connect IQ pour prier le chapelet sur montre.

## Fonctionnalites

- Guide complet du chapelet catholique (Signe de croix, Credo, 5 dizaines, Salve Regina)
- Vibrations haptiques differenciees :
  - Petite vibration pour chaque Je vous salue Marie
  - Vibration moyenne pour le Notre Pere
  - Double vibration forte en fin de dizaine
  - Triple vibration a la fin du chapelet
- Affichage visuel du chapelet avec perles animees, croix doree, arc de progression
- Mysteres du jour automatiques (Joyeux, Douloureux, Glorieux, Lumineux)
- Navigation intuitive : SELECT/tap pour avancer, BACK pour reculer

## Stack

Monkey C / Garmin Connect IQ SDK 3.1+

## Structure

```
source/
├── RosariApp.mc          # Point d'entree AppBase
├── RosariModel.mc        # Machine a etats du chapelet
├── RosariView.mc         # Affichage (perles, croix, texte, progression)
└── RosariDelegate.mc     # Gestion des inputs + vibrations
resources/
├── drawables/            # Icone
├── layouts/              # Layout XML
└── strings.xml           # Strings localisees
```

## Build

1. Installer le [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/)
2. Installer l'extension VS Code "Monkey C"
3. Ouvrir ce dossier dans VS Code
4. `Ctrl+Shift+P` -> "Monkey C: Build for Device"
5. Tester sur le simulateur Connect IQ

## Montres supportees

Fenix 5/5X/6/6S/6X/7/7S/7X, Epix 2, Venu/Venu 2/2S/2+/SQ/SQ2, Forerunner 245/255/265/945/955/965, Vivoactive 4/4S/5

## Utilisation

| Action | Effet |
|--------|-------|
| **SELECT / Tap** | Avancer a la priere suivante |
| **BACK** | Revenir a la priere precedente |
| **BACK (au debut)** | Quitter l'application |

## Chapelet

Le chapelet suit la structure traditionnelle :

1. Signe de la Croix
2. Credo
3. Notre Pere
4. 3 Je vous salue Marie
5. Gloire au Pere
6. **5 dizaines** (Notre Pere + 10 Je vous salue Marie + Gloire au Pere)
7. Salve Regina

Les mysteres sont selectionnes automatiquement selon le jour :
- **Lundi / Samedi** : Mysteres Joyeux
- **Mardi / Vendredi** : Mysteres Douloureux
- **Mercredi / Dimanche** : Mysteres Glorieux
- **Jeudi** : Mysteres Lumineux
