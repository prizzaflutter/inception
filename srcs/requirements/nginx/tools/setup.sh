#!/bin/bash

set -e 

mkdir -p /etc/nginx/mysslcertificate

if [ ! -f /etc/nginx/mysslcertificate/nginx.key ]; then 
       openssl genrsa -out /etc/nginx/mysslcertificate/nginx.key 2048
fi

openssl req -new -key /etc/nginx/mysslcertificate/nginx.key -out /etc/nginx/mysslcertificate/nginx.csr -subj "/C=MA/ST=Khouribga/L=Khouribga/O=1337/CN=${DOMAIN_NAME}"

if [ ! -f /etc/nginx/mysslcertificate/nginx.crt ]; then 
        openssl x509  -req \
                -in /etc/nginx/mysslcertificate/nginx.csr \
                -signkey /etc/nginx/mysslcertificate/nginx.key \
                -days 365 \
                -out /etc/nginx/mysslcertificate/nginx.crt
fi

rm -f /etc/nginx/mysslcertificate/nginx.csr

exec nginx -g "daemon off;"