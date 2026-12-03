#!/bin/sh
set -eu

WEB_ROOT="/var/www/html"
DATA_DIR="/opt/mikhmon/data"

CONFIG_FILE="$DATA_DIR/config.php"
CONFIG_TEMPLATE="$WEB_ROOT/include/config.default.php"
WEB_CONFIG="$WEB_ROOT/include/config.php"

echo "=========================================="
echo "       Mikhmon initialization"
echo "=========================================="

echo "[1/5] Preparing data directory..."
mkdir -p "$DATA_DIR"

echo "[2/5] Checking persistent configuration..."
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Creating default configuration..."
    cp "$CONFIG_TEMPLATE" "$CONFIG_FILE"
else
    echo "Persistent configuration already exists."
fi

echo "[3/5] Configuring application..."
rm -f "$CONFIG_TEMPLATE"

if [ -L "$WEB_CONFIG" ]; then
    rm "$WEB_CONFIG"
elif [ -e "$WEB_CONFIG" ]; then
    echo "ERROR: $WEB_CONFIG exists and is not a symlink."
    exit 1
fi

ln -s "$CONFIG_FILE" "$WEB_CONFIG"

echo "[4/5] Setting application ownership..."
chown -R nginx:nginx "$WEB_ROOT"
chown -R nginx:nginx "$DATA_DIR"

echo "[5/5] Starting PHP-FPM and Nginx..."

php-fpm84 -F &
PHP_FPM_PID=$!

sleep 1

if ! kill -0 "$PHP_FPM_PID" 2>/dev/null; then
    echo "ERROR: PHP-FPM failed to start."
    exit 1
fi

nginx -g "daemon off;" &
NGINX_PID=$!

shutdown() {
    echo "Stopping PHP-FPM and Nginx..."
    kill -TERM "$NGINX_PID" "$PHP_FPM_PID" 2>/dev/null || true
}

trap shutdown TERM INT

set +e
wait "$NGINX_PID"
STATUS=$?

kill -TERM "$PHP_FPM_PID" 2>/dev/null
wait "$PHP_FPM_PID" 2>/dev/null

exit "$STATUS"