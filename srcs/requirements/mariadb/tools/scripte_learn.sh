#!/bin/bash

set -e 

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld

if [! -d "/var/lib/mysql/mysql"] : then 
  mariadb-install db --user=mysql --datadire=/var/lib/mysql
  mariadb  --user=mysql --datadire=/var/lib/mysql --skip-networking &

  PID=$!

  until 

else 
    echo "Database already exists. Skipping initialization."
fi

