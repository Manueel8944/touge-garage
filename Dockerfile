FROM php:8.3-cli

ENV PORT=8080 \
    COMPOSER_ALLOW_SUPERUSER=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        $PHPIZE_DEPS \
        libssl-dev \
        pkg-config \
        unzip \
    && pecl install mongodb \
    && docker-php-ext-enable mongodb \
    && apt-get purge -y --auto-remove $PHPIZE_DEPS libssl-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app

COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader

COPY db/ ./db/
COPY public/ ./public/
RUN touch .env \
    && sed -i 's#http://localhost:3000/api#/api#' public/constants/api.js

EXPOSE 8080

CMD ["sh", "-c", "php -S 0.0.0.0:${PORT} -t public db/server.php"]