# Petit Bac

Jeu mobile du baccalauréat (Petit Bac) pour **Android et iOS**, en Flutter.
Style néon, moderne et compétitif. Jouable **hors ligne contre l'IA** et **en ligne** entre amis ou contre des inconnus,
**multilingue** (français, anglais, espagnol, portugais).

## Phase 1 : jeu hors ligne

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
flutter test           # 26 tests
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
    online/            client en ligne : API, WebSocket (protocole Pusher), salons, écrans
    models/            catégories, joueurs, configuration, résultats
    state/             profil et réglages (sauvegardés sur le téléphone)
    l10n/              traductions (.arb)
    ui/                thème, écrans, composants
  test/                tests unitaires et widget
```

Ajouter des mots : éditer `app/assets/dict/<langue>.json` (catégories propres à
la langue) ou `common.json` (prénoms, villes, marques, célébrités, foot, films…).

## Phase 2 : en ligne (fait)

Backend dans [`backend/`](backend/README.md) : Laravel 13, PostgreSQL, Redis,
Reverb (WebSockets), Sanctum, notifications Firebase.

| Fonction | Détail |
| --- | --- |
| Salons | Partie privée avec code à 6 caractères, rejoindre par code, inviter des amis |
| Matchmaking | Jouer contre des inconnus de la même langue |
| Modes | Classique, Équipes (score cumulé par équipe) ; partie complète A → Z |
| Arbitrage | Serveur : tirage, chrono, collecte, notation, contestation par vote à la majorité |
| Social | Amis par code, demandes, invitations en direct + push, historique des confrontations, chat |
| Classements | Monde, par pays, entre amis ; par saison (mois) ou depuis toujours |
| Dictionnaire partagé | Les mots validés par vote enrichissent le dictionnaire de tous |

Pas encore fait : **tournois** (phase 3), défis quotidiens classés en ligne.

Lancer le serveur : voir [`backend/README.md`](backend/README.md). Test de
bout en bout (2 clients de l'app contre un vrai serveur) :

```bash
cd app && E2E_API_URL=http://127.0.0.1:8000 flutter test test/e2e
```

## Nouveautés hors ligne

- **Partie complète (A → Z)** dans Classique et Duel : 26 manches, chaque
  lettre une fois.
- **Mes catégories** dans les Réglages : créer et supprimer ses catégories ;
  les réponses validées par contestation sont retenues et les IA s'en
  servent ensuite.
