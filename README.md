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
flutter test           # 30 tests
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
    nearby/            Duel Room : arbitre local, serveur WebSocket, découverte UDP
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

Pas encore fait : **tournois**.

Lancer le serveur : voir [`backend/README.md`](backend/README.md). Test de
bout en bout (2 clients de l'app contre un vrai serveur) :

```bash
cd app && E2E_API_URL=http://127.0.0.1:8000 flutter test test/e2e
```

## Phase 3 : refonte, Duel Room, défis

**Nouveau design** : fond violet animé à cercles concentriques, cartes
« verre », gros boutons 3D, police arrondie Fredoka, avatars et icônes en
SVG (personnages illustrés, robots pour l'IA, icônes couleur, drapeaux ronds). Le réglage système « réduire les
animations » coupe l'animation du fond.

**Duel Room (à proximité)** : jouer avec les gens autour de soi, sans
internet. Un téléphone crée le salon et en devient l'arbitre (mêmes règles
que le serveur) ; les autres le voient apparaître sur un radar et le
rejoignent.
- Fonctionne sur le même Wi-Fi, ou via le **partage de connexion** d'un des
  téléphones (aucune connexion internet nécessaire).
- Découverte automatique par annonces UDP ; si un réseau les bloque,
  « Rejoindre par adresse » avec l'IP affichée sur le téléphone hôte.
- **Bluetooth : pas pris en charge.** Android (Nearby Connections) et iOS
  (Multipeer Connectivity) n'utilisent pas le même protocole Bluetooth, donc
  un iPhone et un Android ne pourraient pas jouer ensemble. Le partage de
  connexion couvre le même besoin (pas d'internet) entre toutes les marques.
- iOS : la découverte automatique par diffusion UDP demande l'autorisation
  Apple « multicast networking » ; sans elle, l'iPhone peut toujours créer un
  salon ou rejoindre par adresse.

**Défis**
- 3 **missions du jour** (jouer, trouver des mots uniques, dire STOP en
  premier, partie complète…) avec récompense en XP.
- **Défi du jour classé** en ligne : même lettre et mêmes catégories pour
  tous, un essai par jour, chrono tenu par le serveur ; 10 pts par bonne
  réponse + 1 pt par seconde restante.

**Classements par pays** : classement *des pays* (somme des points de leurs
joueurs) en plus de « Monde », « Mon pays » et « Amis », par saison, depuis
toujours, ou pour le défi du jour.

Crédits (illustrations SVG, aucun emoji) :
- police [Fredoka](app/assets/fonts/OFL.txt) (SIL OFL) ;
- avatars générés avec [DiceBear](app/assets/avatars/LICENSE.txt) :
  « Avataaars » pour les joueurs, « Bottts » (robots) pour l'IA ;
- icônes couleur [Fluent UI System Icons](app/assets/icons/LICENSE-fluentui-system-icons.txt)
  (Microsoft, MIT) ;
- drapeaux ronds [circle-flags](app/assets/flags/LICENSE-circle-flags.md) (MIT).

## Nouveautés hors ligne

- **Partie complète (A → Z)** dans Classique et Duel : 26 manches, chaque
  lettre une fois.
- **Mes catégories** dans les Réglages : créer et supprimer ses catégories ;
  les réponses validées par contestation sont retenues et les IA s'en
  servent ensuite.
