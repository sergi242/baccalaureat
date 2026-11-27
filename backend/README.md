# Petit Bac – backend

API Laravel 13 + temps réel Laravel Reverb pour le mode en ligne de l'app.
Le serveur est l'arbitre : il tire les lettres, tient le chrono, collecte et
note les réponses (même dictionnaire et même barème que l'app).

## Lancer en local

```bash
composer install
cp .env.example .env && php artisan key:generate
touch database/database.sqlite && php artisan migrate
php artisan serve                 # API  http://127.0.0.1:8000
php artisan reverb:start          # WebSocket ws://localhost:8080
php artisan queue:work            # clôture les manches à l'heure
```

Dans l'app : Réglages → Serveur en ligne (par défaut `http://10.0.2.2:8000`,
l'adresse de l'ordinateur vue depuis l'émulateur Android), ou au build :
`flutter run --dart-define=API_URL=https://ton-serveur`.

## Production

- **PostgreSQL** (`DB_CONNECTION=pgsql`) : suite de tests validée dessus.
- **Redis** pour cache et file (`CACHE_STORE=redis`, `QUEUE_CONNECTION=redis`).
- Reverb derrière un proxy TLS ; `REVERB_HOST`/`REVERB_PORT`/`REVERB_SCHEME`
  sont les valeurs que les téléphones utilisent pour se connecter
  (renvoyées par `GET /api/config`). Changer `REVERB_APP_KEY`/`SECRET`.
- `FIREBASE_CREDENTIALS` : clé de compte de service Firebase pour les
  notifications push d'invitation (sinon elles sont seulement journalisées).
- Superviser `reverb:start` et `queue:work` (Supervisor, systemd…).

## Tests

```bash
php artisan test        # 30 tests (SQLite en mémoire, aussi validés sur PostgreSQL)
```

## API (préfixe `/api`, jeton Bearer Sanctum)

| Méthode | Route | Rôle |
| --- | --- | --- |
| POST | `auth/guest` | Compte invité (pseudo, avatar, pays, langue) → jeton |
| POST | `auth/register`, `auth/login` | Sécuriser le compte par e-mail / se reconnecter |
| GET/PATCH | `me` | Profil, niveau, stats, code ami |
| GET | `config` | Paramètres Reverb pour l'app |
| POST | `rooms` | Créer une partie privée (catégories, perso, chrono, manches, `full_alphabet`, `mode` classic/teams, joueurs max) |
| POST | `matchmaking` | Rejoindre ou ouvrir une partie publique (démarre à 6 joueurs ou après 45 s à 2+) |
| GET | `rooms/{code}` | État complet du salon |
| POST | `rooms/{code}/join`, `leave` | Entrer / sortir (l'hôte est transmis) |
| PATCH | `rooms/{code}/settings` | Modifier le salon (hôte, avant le début) |
| POST | `rooms/{code}/start` | Lancer (hôte, 2 joueurs min ; équipes tirées au sort) |
| POST | `rooms/{code}/stop` | STOP avec une grille complète |
| POST | `rooms/{code}/answers` | Envoyer ses réponses (après STOP ou fin du chrono) |
| POST | `rooms/{code}/next` | Manche suivante ou résultats (hôte) |
| POST | `rooms/{code}/messages` | Chat |
| POST | `rooms/{code}/invite` | Inviter un ami (socket + push) |
| POST | `answers/{id}/contest`, `vote` | Contester sa réponse / voter (majorité des autres joueurs) |
| GET/POST/DELETE | `friends…` | Amis par code, demandes, historique des confrontations |
| GET | `leaderboard?scope=global\|country\|friends\|countries&period=season\|all` | Classements (saison = mois) ; `countries` classe les pays |
| GET/POST | `tournaments`, `tournaments/{code}` | Mes tournois, créer, état + tableau (règle aussi les matchs en retard) |
| POST | `tournaments/{code}/join`, `leave`, `start` | S'inscrire, quitter (forfait si match en cours), lancer (hôte, 3 joueurs min) |
| GET | `daily` | Défi du jour : lettre, catégories, ma tentative |
| POST | `daily/start`, `daily/submit` | Un essai par jour, chrono tenu par le serveur |
| GET | `daily/leaderboard?scope=global\|country\|countries` | Classement du défi du jour |

## Temps réel

- `presence-room.{code}` : `player.joined`, `player.left`, `room.updated`,
  `round.started`, `round.stopped`, `round.scored`, `contest.updated`,
  `game.finished` (chacun porte l'état complet du salon), `chat.message`.
- `private-user.{id}` : `invitation`, `friend.request`, `friend.accepted`, `match.ready`.
- `private-tournament.{code}` : `tournament.started`, `tournament.updated`, `tournament.finished` (tableau complet).

Autorisation des canaux : `POST /api/broadcasting/auth` avec le jeton.

## Règles côté serveur

- 4 s d'animation de tirage avant de pouvoir écrire ; 5 s de grâce après
  un STOP pour recevoir les réponses des autres.
- Partie complète : 26 manches, chaque lettre une fois.
- Contestation : acceptée si plus de la moitié des autres joueurs valident.
  Un mot accepté dans une catégorie intégrée entre dans le dictionnaire
  partagé (`learned_words`) pour toutes les parties suivantes.
- `resources/dict` doit rester identique à `app/assets/dict` (un test le vérifie).
