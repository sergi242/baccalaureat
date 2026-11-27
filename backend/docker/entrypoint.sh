#!/bin/sh
set -e
cd /app
# Caches need the runtime environment, so they are built at start, not at build time.
php artisan config:cache
php artisan route:cache
php artisan event:cache
exec "$@"
