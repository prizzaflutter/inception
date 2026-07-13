FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN  apt-get update && \
    apt-get install -y \
    php-fpm \
    php-mysql \
    curl \
    mariadb-client && \
    rm -rf /var/lib/apt/list/*

COPY tools/setup.sh /use/local/bin/setup.sh

RUN chmod +x /use/local/bin/setup.sh

ENTRYPOINT [ "/use/local/bin/setup.sh" ]