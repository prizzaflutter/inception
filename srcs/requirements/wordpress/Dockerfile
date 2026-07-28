FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN  apt-get update && \
    apt-get install -y php-fpm \
    php-mysql curl mariadb-client && \
    curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o  /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp && \
    rm -rf /var/lib/apt/lists/*

COPY tools/setup.sh /usr/local/bin/setup.sh

RUN chmod +x /usr/local/bin/setup.sh

ENTRYPOINT [ "/usr/local/bin/setup.sh" ]