# Petit Bac

Jeu mobile du baccalauréat (Petit Bac) pour **Android et iOS**, en Flutter.
Style néon, moderne et compétitif. Jouable **hors ligne contre l'IA**,
**multilingue** (français, anglais, espagnol, portugais).

## Phase 1 : jeu hors ligne (ce dépôt)

| Fonction | Détail |
| --- | --- |
| Modes | Classique (1 à 5 IA), Duel, Battle Royale (élimination à chaque manche), Survie (zéro erreur, le chrono raccourcit), Défi du jour (même lettre et mêmes catégories pour tous) |
| Partie | Tirage de lettre animé, chrono configurable, bouton STOP quand la grille est pleine, les IA peuvent dire STOP |
| Catégories | 20 catégories intégrées + catégories perso créées par le joueur |
| Correction | Dictionnaire intégré (~4 000 entrées), accents et majuscules ignorés, pluriels, fautes de frappe corrigées, nom de famille seul accepté pour les célébrités |
| Barème | Unique 10 pts, doublon 5 pts, faux ou vide 0, contesté et validé 10 |
| Profil | Pseudo, avatar, niveau et XP, statistiques, historique, 11 trophées |
| Langues | FR, EN, ES, PT : interface **et** dictionnaire suivent la langue choisie |
| Effets | Vibrations, son au STOP, compte à rebours qui pulse, podium animé |

Les réponses absentes du dictionnaire (ou des catégories perso) sont marquées
« Inconnu » : le joueur peut les **contester**. Hors ligne, la contestation
est acceptée ; en ligne, elle deviendra un vote des joueurs.

## Lancer

```bash
cd app
flutter pub get
flutter run            # téléphone ou émulateur branché
flutter test           # 22 tests
```

Flutter 3.50+ (Dart 3.14). L'app utilise `package:material_ui`.

## Structure

```
app/
  assets/dict/         dictionnaires : common.json (noms propres) + fr/en/es/pt.json
  lib/
    core/              normalisation du texte, distance de Levenshtein
    data/              chargement et recherche dans le dictionnaire
    game/              notation, IA, déroulement de la partie (GameController)
    models/            catégories, joueurs, configuration, résultats
    state/             profil et réglages (sauvegardés sur le téléphone)
    l10n/              traductions (.arb)
    ui/                thème, écrans, composants
  test/                tests unitaires et widget
```

Ajouter des mots : éditer `app/assets/dict/<langue>.json` (catégories propres à
la langue) ou `common.json` (prénoms, villes, marques, célébrités, foot, films…).

## Phase 2 : en ligne (à venir)

Les entrées « En ligne » de l'accueil (partie privée, code, inconnus, équipes,
tournoi) et les classements mondiaux sont affichées comme « Bientôt ».
Architecture prévue :

| Composant | Technologie |
| --- | --- |
| Backend | Laravel |
| Base de données | PostgreSQL |
| Temps réel | Laravel Reverb (WebSockets) |
| Cache / synchro | Redis |
| Authentification | Laravel Sanctum |
| Notifications | Firebase |

Le moteur de notation (`lib/game/scoring.dart`) ne dépend pas de Flutter : la
même logique sera reprise côté serveur pour arbitrer les parties en ligne.
