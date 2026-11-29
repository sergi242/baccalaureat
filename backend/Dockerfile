# One image for every service (http, reverb, queue, scheduler, migrate).
FROM composer:2 AS vendor
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-interaction --prefer-dist --optimize-autoloader
COPY . .
RUN composer dump-autoload --no-dev --optimize

FROM dunglas/frankenphp:1-php8.4
RUN install-php-extensions pdo_pgsql redis pcntl opcache intl zip
WORKDIR /app
COPY --from=vendor /app /app
RUN mkdir -p storage/app/private/voice storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
ENV APP_ENV=production APP_DEBUG=false
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
# Default command: the HTTP API.
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
