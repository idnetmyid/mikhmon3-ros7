FROM alpine:3.24

# Nginx + PHP 8.4.28 FPM dan ekstensi sesuai PHP lokal
RUN apk add --no-cache \
    nginx \
    php84 \
    php84-fpm \
    php84-bcmath \
    php84-calendar \
    php84-ctype \
    php84-curl \
    php84-dom \
    php84-iconv \
    php84-mbstring \
    php84-mysqli \
    php84-mysqlnd \
    php84-opcache \
    php84-openssl \
    php84-pdo \
    php84-pdo_sqlite \
    php84-phar \
    php84-session \
    php84-simplexml \
    php84-sockets \
    php84-sqlite3 \
    php84-tokenizer \
    php84-xml \
    php84-xmlreader \
    php84-xmlwriter \
    php84-zip

# Gunakan nginx sebagai user PHP-FPM
RUN sed -i \
    -e 's/^;[[:space:]]*user = .*/user = nginx/' \
    -e 's/^;[[:space:]]*group = .*/group = nginx/' \
    -e 's/^user = .*/user = nginx/' \
    -e 's/^group = .*/group = nginx/' \
    -e 's|^[;[:space:]]*listen =.*|listen = 127.0.0.1:9000|' \
    /etc/php84/php-fpm.d/www.conf

# Direktori aplikasi
WORKDIR /var/www/html

COPY app/ /var/www/html/

# Konfigurasi Nginx
COPY nginx/default.conf /etc/nginx/http.d/default.conf

# Entrypoint Aplikasi
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
