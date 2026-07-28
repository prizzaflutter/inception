#!/bin/bash

set -e

mkdir -p /run/mysqld

chown mysql:mysql /run/mysqld

if [ ! -d "/var/lib/mysql/mysql" ]; then 
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql



    mariadbd --user=mysql --datadir=/var/lib/mysql --skip-networking &
    
    pid="$!"

    until mariadb-admin --socket=/run/mysqld/mysqld.sock ping --silent
    do
        sleep 1
    done
    mariadb -uroot << EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

CREATE DATABASE IF NOT EXISTS ${DB_NAME};

CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';

FLUSH PRIVILEGES;
EOF

        mariadb-admin -uroot -p"${DB_ROOT_PASSWORD}" shutdown
        wait "$pid"
    else 
        echo "DATABASE ALREADY EXISTS"
fi
exec mariadbd --user=mysql --datadir=/var/lib/mysql
