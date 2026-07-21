#!/bin/bash

set -e 


# PHP-FPM commonly uses /run/php for runtime files such as:
    # PID files;
    # Unix sockets;
    # temporary runtime state.
# The directory /run is temporary and is normally recreated when the container starts, so creating it at runtime is appropriate.
# The -p option means:
    # create the directory if it does not exist;
    # do not fail if it already exists.
mkdir -p /run/php

echo "Waiting for MariaDB..."

# if the result is 1 that means : 
#That means:
        #Docker DNS found mariadb
        #TCP connected to port 3306
        #Authentication succeeded
        #MariaDB executed SQL
        #The result came back 
until mariadb -hmariadb -u"${DB_USER}" -p"${DB_PASSWORD}" -e "QUIT"
do
    sleep 2
done
 
    echo "MariaDB is ready."

# This directory is where the WordPress files will be stored. The -p option means:
    # create the directory if it does not exist;
    # do not fail if it already exists.
# this ensures that the wordpress document root exists.
mkdir -p /var/www/html

echo "am over here right now"


cd /var/www/html


# Check if wp-config.php exists. If it does not, download WordPress and create the configuration file.
if [ ! -f wp-config.php ]; then 
    echo "Downloading WordPress..."
    
    # Download WordPress core files using the WP-CLI command-line tool. The --allow-root option allows the command to be run as the root user.
                # index.php 
                # wp-admin/
                # wp-content/
                # wp-includes/
    # Why --allow-root? Because the script is running as root inside the container, and WP-CLI normally discourages running commands as root for security reasons. However, in a containerized environment, it's common to run processes as root, so this option is necessary to bypass that restriction.
    wp core download --allow-root

    echo "Creating wp-config.php...."
    # Create the wp-config.php file using the WP-CLI command-line tool. The --dbname, --dbuser, --dbpass, and --dbhost options specify the database name, user, password, and host for the WordPress installation. The --allow-root option allows the command to be run as the root user.
    wp config create \
        --dbname="${DB_NAME}" \
        --dbuser="${DB_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

fi

# Check if WordPress is already installed. If it is not, install WordPress using the WP-CLI command-line tool. The --url, --title, --admin_user, --admin_password, and --admin_email options specify the site URL, title, admin username, password, and email for the WordPress installation. The --allow-root option allows the command to be run as the root user.
if ! wp core is-installed --allow-root; then 
    echo "Installing WordPress..."

    # this performs the initial wordpress database installation.
    # it.
       # creates wordpress database tables;
       # creates the administrator ;
       # saves the site URL and title in the database.
    wp core install \
        --url="${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root

fi

# Create a new WordPress user with the specified username, email, password, and role. The --allow-root option allows the command to be run as the root user. The || true at the end ensures that if the command fails (for example, if the user already exists), the script will continue without exiting due to the set -e option.
wp user create \
    "${WP_USER}" \
    "${WP_USER_EMAIL}" \
    --user_pass="${WP_USER_PASSWORD}" \
    --role=author \
    --allow-root || true


# Update the PHP-FPM configuration to listen on port 9000 instead of the default port. The sed command searches for the line starting with "listen =" in the /etc/php/8.2/fpm/pool.d/www.conf file and replaces it with "listen = 9000". The -i option means that the file will be edited in place.
# sed : stream editor for filtering and transforming text
# -i : edit files in place (makes backup if extension supplied)

# .* : mean 
    # .  any character except a newline;
    # *  zero or more times.
sed -i 's|^listen = .*|listen = 9000|' /etc/php/8.2/fpm/pool.d/www.conf


# Start the PHP-FPM service in the foreground. The -F option means that the service will run in the foreground, which is necessary for Docker containers to keep running. The exec command replaces the current shell process with the php-fpm8.2 process, ensuring that it receives signals directly and can be managed properly by Docker.
exec php-fpm8.2 -F