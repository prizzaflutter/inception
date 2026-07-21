FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive



# php-fpm : This is the move important package.
# many peaple wordpress is a web server. it isn't , wordpressis simple PHP code. so we need a PHP interpreter to run it. php-fpm is a FastCGI Process Manager for PHP, which allows PHP code to be executed efficiently in a web server environment.
# php-mysql : This package allows PHP to speak The MYSQL/MariaDB protocol. without it, Wordpress would fail with error like "Error establishing a database connection"
# curl : This package is a command-line tool for transferring data with URLs. curl is simply an http client. it is used to download files from the internet, make HTTP requests, and interact with web services. in this case, it is used to download wordpress from the internet.
# mariadb-client : This package provides the command-line client for MariaDB. it allows you to connect to a MariaDB server, execute SQL queries, and manage databases from the command line.

RUN  apt-get update && \
    apt-get install -y php-fpm \
    php-mysql curl mariadb-client && \
    curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o  /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp && \
    rm -rf /var/lib/apt/lists/*

COPY tools/setup.sh /usr/local/bin/setup.sh

RUN chmod +x /usr/local/bin/setup.sh

ENTRYPOINT [ "/usr/local/bin/setup.sh" ]

# This Dockerfile builds a custom WordPress image starting from Debian Bookworm.
# During the image build, it installs PHP-FPM to execute PHP scripts, the php-mysql 
#extension so PHP can communicate with MariaDB, curl for downloading resources such as WordPress or WP-CLI,
# and the MariaDB client utilities so the startup script can verify that the database is ready. 
#It removes the APT package lists to reduce the final image size, copies my startup script into /usr/local/bin,
# makes it executable, and sets it as the container's ENTRYPOINT. When a container starts, Docker executes setup.sh, 
#which performs the WordPress initialization and finally replaces itself with the PHP-FPM process using exec,
# so PHP-FPM becomes PID 1 and the container remains running.