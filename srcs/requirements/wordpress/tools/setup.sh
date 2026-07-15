#!/bin/bash

set -e 

mkdir -p /run/php

echo "Waiting for MariaDB..."

until mariadb \
    -hmariadb \
    -u"${DB_USER}" \
    -p"${DB_PASSWORD}" \
    -e "SELECT 1;">/dev/null 2>&1
    do
        sleep 2
    done

    echo "MariaDB is ready."

curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar

chmod +x wp-cli.phar

mv wp-cli.phar /usr/local/bin/wp

mkdir -p /var/www/html

echo "am over here right now"


cd /var/www/html

if [ ! -f wp-config.php ]; then 
    echo "Downloading WordPress..."
    wp core download --allow-root

    echo "Creating wp-config.php...."

    wp config create \
        --dbname="${DB_NAME}" \
        --dbuser="${DB_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

fi

if ! wp core is-installed --allow-root; then 
    echo "Installing WordPress..."

    wp core install \
        --url="${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root

fi

wp user create \
    "${WP_USER}" \
    "${WP_USER_EMAIL}" \
    --user_pass="${WP_USER_PASSWORD}" \
    --role=author \
    --allow-root || true

sed -i 's|^listen = .*|listen = 9000|' \
/etc/php/8.2/fpm/pool.d/www.conf

exec php-fpm8.2 -F