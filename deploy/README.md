# Déploiement (Docker)

Il faut un serveur Linux avec Docker, deux noms de domaine (`api.…` et `ws.…`)
qui pointent vers lui, et les ports 80 et 443 ouverts.

```bash
cd deploy
cp .env.production.example .env      # remplir les valeurs CHANGE
docker compose up -d --build
```

Services : `app` (API), `reverb` (WebSockets), `queue` (clôture des manches),
`scheduler` (filet de sécurité chaque minute), `migrate` (une fois),
`postgres`, `redis`, `caddy` (HTTPS automatique).

Dans l'app : `flutter build apk --dart-define=API_URL=https://api.example.com`.

## Mise à jour

```bash
git pull && docker compose up -d --build
```

Le conteneur `migrate` rejoue les migrations ; `queue` redémarre avec le nouveau code.

## Ce qui casse le plus souvent

1. **Adresses Reverb mélangées.** Les téléphones utilisent `REVERB_HOST/PORT/SCHEME`
   (public, 443, https). Le backend publie ses événements via `REVERB_PUBLISH_*`
   (interne, `reverb:8080`, http). Le serveur Reverb écoute sur `REVERB_SERVER_*`.
2. **Proxy sans WebSocket.** Caddy le gère seul. Avec Nginx il faut les en-têtes
   `Upgrade` / `Connection` et `proxy_read_timeout` d'au moins 300 s.
3. **Worker de file avec du vieux code** : `queue:work --max-time=3600` le recycle ;
   `docker compose restart queue` après un déploiement urgent.
4. **Plusieurs conteneurs Reverb** : il faut `REVERB_SCALING_ENABLED=true` (Redis).
   Rester à un seul conteneur tant que possible.
5. **Notifications push** : monter le JSON Firebase dans le conteneur et mettre
   son chemin dans `FIREBASE_CREDENTIALS`.

## Vérifier

```bash
curl https://api.example.com/up                 # 200
curl https://api.example.com/api/config         # "host": "ws.example.com", "port": 443
docker compose ps                               # tout "healthy" / "running"
```

**Non testé** : ces fichiers n'ont pas pu être construits ni lancés dans cet
environnement (pas de démon Docker utilisable). Premier lancement à surveiller.
