#!/usr/bin/env bash
# Petit Bac: one-shot install / update on a Linux server (Debian/Ubuntu).
#   curl -fsSL <raw url>/deploy/install.sh | bash        (first install)
#   bash ~/petitbac/deploy/install.sh                    (update)
# Variables (optional): DOMAIN, REPO, BRANCH, DIR, GITHUB_TOKEN (private repo)
set -euo pipefail

DOMAIN="${DOMAIN:-umoja.click}"
REPO="${REPO:-github.com/sergi242/baccalaureat.git}"
BRANCH="${BRANCH:-claude/cool-darwin-xtyb99}"
DIR="${DIR:-$HOME/petitbac}"
API="api.$DOMAIN"
WS="ws.$DOMAIN"

say() { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }
SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"

say "1/6 Docker"
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | $SUDO sh
fi
if ! docker info >/dev/null 2>&1; then
  # Not in the docker group yet: run docker through sudo for this script.
  $SUDO usermod -aG docker "$USER" || true
  docker() { $SUDO docker "$@"; }
fi
command -v git >/dev/null 2>&1 || $SUDO apt-get install -y git
command -v openssl >/dev/null 2>&1 || $SUDO apt-get install -y openssl

say "2/6 Code ($BRANCH)"
URL="https://$REPO"
[ -n "${GITHUB_TOKEN:-}" ] && URL="https://${GITHUB_TOKEN}@$REPO"
if [ -d "$DIR/.git" ]; then
  git -C "$DIR" fetch origin "$BRANCH"
  git -C "$DIR" checkout "$BRANCH"
  git -C "$DIR" reset --hard "origin/$BRANCH"
else
  git clone -b "$BRANCH" "$URL" "$DIR"
fi
# Do not keep the token in the remote URL.
git -C "$DIR" remote set-url origin "https://$REPO"
cd "$DIR/deploy"

say "3/6 DNS"
SERVER_IP="$(curl -fsS https://api.ipify.org 2>/dev/null || true)"
for h in "$API" "$WS"; do
  got="$(getent hosts "$h" | awk '{print $1}' | head -1 || true)"
  if [ -z "$got" ]; then
    echo "!! $h does not resolve yet. Add an A record -> ${SERVER_IP:-this server}."
  elif [ -n "$SERVER_IP" ] && [ "$got" != "$SERVER_IP" ]; then
    echo "!! $h points to $got but this server is $SERVER_IP."
  else
    echo "ok $h -> $got"
  fi
done

say "4/6 Configuration (.env)"
if [ -f .env ] && ! grep -qE '^[^#]*(CHANGE|example\.com|docker compose)' .env; then
  echo ".env already filled, kept as is."
else
  cp .env.production.example .env
  sed -i \
    -e "s#api\.example\.com#$API#g" \
    -e "s#ws\.example\.com#$WS#g" \
    -e "s#^APP_KEY=.*#APP_KEY=base64:$(openssl rand -base64 32)#" \
    -e "s#^DB_PASSWORD=.*#DB_PASSWORD=$(openssl rand -hex 16)#" \
    -e "s#^REVERB_APP_KEY=.*#REVERB_APP_KEY=$(openssl rand -hex 12)#" \
    -e "s#^REVERB_APP_SECRET=.*#REVERB_APP_SECRET=$(openssl rand -hex 24)#" \
    .env
  chmod 600 .env
  echo ".env generated with fresh secrets."
fi
if grep -qE '^[^#]*(CHANGE|example\.com)' .env; then
  echo "!! .env still has placeholders:"; grep -nE '^[^#]*(CHANGE|example\.com)' .env; exit 1
fi

say "5/6 Firewall + build + start"
if command -v ufw >/dev/null 2>&1; then
  $SUDO ufw allow 22/tcp >/dev/null 2>&1 || true
  $SUDO ufw allow 80,443/tcp >/dev/null 2>&1 || true
fi
# Who owns ports 80/443? An existing nginx/apache keeps them (we sit behind
# it); otherwise our own Caddy takes them and handles HTTPS.
if ss -tln 2>/dev/null | grep -qE ':(80|443) ' && ! docker ps --format '{{.Names}}' | grep -q caddy; then
  MODE=nginx
else
  MODE=caddy
fi
echo "front: $MODE"
if [ "$MODE" = caddy ]; then
  COMPOSE_PROFILES=caddy docker compose up -d --build
else
  docker rm -f deploy-caddy-1 >/dev/null 2>&1 || true
  docker compose up -d --build
  [ -x /usr/sbin/nginx ] || command -v nginx >/dev/null 2>&1 || { echo "!! ports 80/443 are used but not by nginx; stop that service or proxy $API -> 127.0.0.1:8100 and $WS -> 127.0.0.1:8101 yourself."; exit 1; }
  CONF=/etc/nginx/sites-available/petitbac
  $SUDO tee "$CONF" >/dev/null <<NGINX
server {
    listen 80;
    listen [::]:80;
    server_name $API;
    client_max_body_size 10m;
    location / {
        proxy_pass http://127.0.0.1:8100;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
server {
    listen 80;
    listen [::]:80;
    server_name $WS;
    location / {
        proxy_pass http://127.0.0.1:8101;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }
}
NGINX
  $SUDO ln -sf "$CONF" /etc/nginx/sites-enabled/petitbac
  $SUDO /usr/sbin/nginx -t
  $SUDO systemctl reload nginx
  if ! command -v certbot >/dev/null 2>&1; then
    $SUDO apt-get install -y certbot python3-certbot-nginx
  fi
  $SUDO certbot --nginx --non-interactive --agree-tos --redirect \
    --register-unsafely-without-email -d "$API" -d "$WS"
fi
docker compose ps

say "6/6 Health check"
ok=0
for i in $(seq 1 30); do
  if curl -fsS "https://$API/up" >/dev/null 2>&1; then ok=1; break; fi
  sleep 5
done
if [ "$ok" = 1 ]; then
  echo "API up: https://$API/up"
  curl -fsS "https://$API/api/config" || true; echo
  echo
  echo "App build:  flutter build apk --release --dart-define=API_URL=https://$API"
else
  echo "!! https://$API/up not answering yet (certificate or DNS pending?)."
  echo "   docker compose logs --tail=60 app reverb"
  exit 1
fi
