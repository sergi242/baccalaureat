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
flutter test           # 47 tests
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

Les **tournois** sont décrits plus bas (phase 4).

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

**Duel Room (à proximité)** : jouer avec les gens autour de soi, sans internet. Un
téléphone crée le salon et en devient l'arbitre (mêmes règles que le serveur) ; les
autres le voient sur un radar et le rejoignent. Chaque salon affiche comment on le
rejoint, et un même salon vu par deux moyens n'apparaît qu'une fois.

| Moyen | Qui peut jouer ensemble | Comment |
| --- | --- | --- |
| **Wi-Fi** | tous les téléphones, iPhone et Android mélangés | même réseau Wi-Fi, ou partage de connexion d'un des téléphones ; aucun internet nécessaire |
| **Bluetooth, Android** | Android avec Android | Google Nearby Connections (paquet `nearby_connections`) |
| **Bluetooth, iPhone** | iPhone avec iPhone | Apple Multipeer Connectivity, via un petit module Swift maison (`app/packages/petitbac_mpc`) |

Un iPhone et un Android ne peuvent jouer ensemble que par le Wi-Fi : les deux
Bluetooth ne se parlent pas. Wi-Fi et Bluetooth se règlent (puces) dans l'écran Duel
Room ; l'hôte peut proposer son salon sur les deux à la fois, et les invités le
rejoignent par le Wi-Fi en priorité.

Le protocole de jeu est le même partout (`RoomServer`, `ChannelTransport`) ; seul le
« tuyau » change (`Channel`). Si le Bluetooth est refusé ou éteint, le Wi-Fi reste actif.

Limites à connaître, **non testées ici (pas de téléphone)** :
- Le code Bluetooth Android et le module Swift iPhone n'ont **jamais tourné sur un
  vrai appareil** (pas de SDK Android, pas de Xcode ni de compilateur Swift ici). Le
  module Swift n'a même pas été compilé. Ce qui est testé : le protocole, le découpage
  des gros messages, la fusion Wi-Fi + Bluetooth, et la partie Dart de l'iPhone avec un
  faux module natif.
- « Bluetooth » est le nom courant : Android et iPhone utilisent le Bluetooth pour se
  trouver, puis souvent le Wi-Fi direct pour échanger. Une dizaine de joueurs est
  réaliste en Wi-Fi ; en Bluetooth, compter plutôt 4 à 7 invités (non mesuré).
- Android : il faut les services Google (pas de Huawei récent), le Bluetooth allumé
  et les autorisations « appareils à proximité » (et la localisation avant Android 13).
- iPhone : l'app doit rester au premier plan (iOS suspend Multipeer en arrière-plan).
- Hôte Android en Bluetooth : le passage en Wi-Fi direct peut couper le Wi-Fi de
  l'hôte, donc ses invités Wi-Fi. En cas de doute, désactiver Bluetooth ou Wi-Fi.
- iPhone, découverte Wi-Fi : depuis iOS 14, la diffusion UDP demande une autorisation
  spéciale d'Apple (`multicast networking`) que l'app n'a pas. La découverte Wi-Fi
  peut donc ne pas fonctionner sur iPhone ; le Bluetooth iPhone ou « Rejoindre par
  adresse » restent possibles.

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

## Phase 4 : tournois, notifications, déploiement

**Tournois** (élimination directe, 1 contre 1, de 3 à 16 joueurs)
- Un joueur crée le tournoi et partage son code ; il se lance à la main (3 joueurs
  minimum) ou tout seul quand il est plein.
- Tableau complet à l'écran. Les têtes de série (par XP) sont placées pour ne se
  rencontrer qu'en fin de tableau, et reçoivent les **qualifications d'office** quand
  le nombre de joueurs n'est pas une puissance de 2.
- Chaque match est une partie en ligne normale de 3 manches, créée dès que ses deux
  joueurs sont connus. Une alerte « Ton match est prêt ! » apparaît où que l'on soit
  (et en notification push).
- **Égalité** : jusqu'à 2 manches décisives, puis la meilleure tête de série passe.
- **Absent** : 2 minutes pour ouvrir le match, sinon forfait (si personne ne vient,
  la meilleure tête de série passe, le tableau ne se bloque jamais).
- **Quitter un match en cours** = forfait. Pas de contestation en 1 contre 1 : le
  dictionnaire tranche. Les manches s'enchaînent seules après 12 s de revue.
- Un filet de sécurité (planificateur, chaque minute) règle les matchs en retard
  même si une tâche de file a été perdue.

**Notifications push** : le serveur sait les envoyer (invitation, match prêt) et
l'app les reçoit dès que Firebase est configuré. Sans configuration l'app marche
pareil, sans notification. Pour les activer :
```bash
flutter build apk \
  --dart-define=API_URL=https://api.example.com \
  --dart-define=FCM_API_KEY=... --dart-define=FCM_APP_ID=... \
  --dart-define=FCM_SENDER_ID=... --dart-define=FCM_PROJECT_ID=...
```
(valeurs dans la console Firebase, « Paramètres du projet »), et mettre le chemin
de la clé de compte de service dans `FIREBASE_CREDENTIALS` côté serveur. Sur iOS :
activer les capacités Push Notifications et Background Modes (remote notifications),
et envoyer une clé APNs à Firebase. Non testé sur un vrai téléphone.

**Déploiement** : voir [`deploy/README.md`](deploy/README.md) (Docker Compose :
PostgreSQL, Redis, API, Reverb, file, planificateur, HTTPS automatique). Les fichiers
n'ont pas pu être construits ici : premier lancement à surveiller.

## Nouveautés hors ligne

- **Partie complète (A → Z)** dans Classique et Duel : 26 manches, chaque
  lettre une fois.
- **Mes catégories** dans les Réglages : créer et supprimer ses catégories ;
  les réponses validées par contestation sont retenues et les IA s'en
  servent ensuite.
