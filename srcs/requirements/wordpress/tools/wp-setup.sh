#!/bin/bash

set -e

cd /var/www/html

if [ -z "$MARIADB_NAME" ] || [ -z "$MARIADB_USER" ] || [ -z "$MARIADB_PASSWORD" ]; then
    echo "ERROR: Missing required environment variables (MARIADB_NAME, MARIADB_USER, MARIADB_PASSWORD)"
    exit 1
fi

timeout 30 bash -c 'until nc -z mariadb 3306 2>/dev/null; do echo "MariaDB is unavailable - sleeping"; sleep 1; done' || {
    exit 1
}

if [ ! -f wp-config.php ]; then
  curl -O https://wordpress.org/latest.tar.gz
  tar -xzf latest.tar.gz --strip-components=1
  rm latest.tar.gz

  cp wp-config-sample.php wp-config.php
  sed -i "s/database_name_here/$MARIADB_NAME/" wp-config.php
  sed -i "s/username_here/$MARIADB_USER/" wp-config.php
  sed -i "s/password_here/$MARIADB_PASSWORD/" wp-config.php
  sed -i "s/localhost/mariadb/" wp-config.php
else
  sed -i -E "s|define\( 'DB_NAME', .*\);|define( 'DB_NAME', '$MARIADB_NAME' );|g" wp-config.php
  sed -i -E "s|define\( 'DB_USER', .*\);|define( 'DB_USER', '$MARIADB_USER' );|g" wp-config.php
  sed -i -E "s|define\( 'DB_PASSWORD', .*\);|define( 'DB_PASSWORD', '$MARIADB_PASSWORD' );|g" wp-config.php
  sed -i -E "s|define\( 'DB_HOST', .*\);|define( 'DB_HOST', 'mariadb' );|g" wp-config.php
fi

exec php-fpm8.2 -F
