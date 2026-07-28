FROM debian:bookworm

RUN  apt-get update && apt-get install -y nginx openssl && \
        rm -rf /var/lib/apt/lists/*

COPY nginx.conf /etc/nginx/nginx.conf

COPY index.html /var/www/html/index.html

COPY fruits/index.html /var/www/html/fruits/index.html

COPY askour/askour.html /var/www/html/askour/askour.html

COPY count/count.html /var/askour/html/count/count.html

CMD ["nginx", "-g", "daemon off;"]


