#!/bin/bash

set -e

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

# Initialize the database only on the first startup
if [ ! -f "/var/lib/mysql/.initialized" ]; then
    echo "Initializing MariaDB..."

    mariadb-install-db \
        --user=mysql \
        --datadir=/var/lib/mysql

    echo "Starting temporary MariaDB server..."

    mariadbd \
        --user=mysql \
        --datadir=/var/lib/mysql \
        --skip-networking &
    
    pid="$!"

    echo "Waiting for MariaDB..."

    until mariadb-admin \
        --socket=/run/mysqld/mysqld.sock \
        ping --silent
    do
        sleep 1
    done

    echo "Creating database..."
    echo "DB_NAME=$DB_NAME"
    echo "DB_USER=$DB_USER"
    echo "DB_PASSWORD=$DB_PASSWORD"
    echo "DB_ROOT_PASSWORD=$DB_ROOT_PASSWORD"

    mariadb -uroot << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

CREATE DATABASE IF NOT EXISTS ${DB_NAME};

CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';

FLUSH PRIVILEGES;
EOF

        echo "Stopping temporary server..."

        mariadb-admin \
            -uroot \
            -p"${DB_ROOT_PASSWORD}" \
            shutdown

        wait "$pid"

        echo "Initialization complete."
    else 
        echo "DATABASE ALREADY EXISTS"
fi

echo "Starting MariaDB..."

exec mariadbd \
    --user=mysql \
    --datadir=/var/lib/mysql
