#!/bin/bash

set -e 


# i create this directory where my TLS certificates will be stored. 
# after running the openssl command, the generated TLS certificate and private key will be saved in this directory.
        # nginx.crt : This is the public TLS certificate that corresponds to the private key.
        # nginx.key : This is the private key for the TLS certificate.
mkdir -p /etc/nginx/mysslcertificate


# opensll req : this is the OpenSSL program.
# openssl is one of the most widely used tools for working with SSL/TLS certificates and cryptographic keys. It provides a command-line interface for generating, managing, and converting certificates and keys.
# it can :
        # create private keys;
        # generate certificate signing requests (CSRs);
        # encrypt and decrypt data;
        # verify certificates;
# in my project, I use it to generate a self-signed TLS certificate and private key for Nginx to enable HTTPS support.
#          What is TLS       #
# when you visit a website that uses HTTPS, your browser establishes a secure connection with the web server using the TLS protocol. This ensures that the data exchanged between your browser and the server is encrypted and cannot be intercepted or tampered with by malicious actors.
# without TLS, browser would communicate with the server using plain HTTP, which is not secure. TLS provides encryption, authentication, and data integrity, making it essential for protecting sensitive information transmitted over the internet.

# req : stands for "request" and is used to generate a new certificate signing request (CSR) or a self-signed certificate. In this case, it's used to create a self-signed TLS certificate.
# -x509 : This option tells OpenSSL to generate a self-signed certificate instead of a certificate signing request (CSR). Self-signed certificates are often used for testing or internal purposes, but they are not trusted by default in web browsers.
# -nodes : This option stands for "no DES" and indicates that the private key should not be encrypted with a passphrase. This is useful for automated setups where you don't want to be prompted for a passphrase when starting the web server.
# -days 365 : This option specifies the validity period of the certificate in days. In this case, the certificate will be valid for 365 days (1 year) from the date of creation.
# -newkey rsa:2048 : This option tells OpenSSL to generate a new RSA private key with a length of 2048 bits. 
                # this tell openssl to create : 
                                # a new private key 
                                # using RSA algorithm
                                # with size of 2048 bits
                # what is RSA algorithm?
                # RSA (Rivest-Shamir-Adleman) is one of most common public-key cryptographic algorithms. it generates two keys 
                                # public key : used for encryption
                                # private key : used for decryption
# -keyout /etc/nginx/ssl/nginx.key : This option specifies the file where the generated private key will be saved. In this case, it's saved to /etc/nginx/ssl/nginx.key.
# -out /etc/nginx/ssl/nginx.crt : This option specifies the file where the generated self-signed certificate will be saved. In this case, it's saved to /etc/nginx/ssl/nginx.crt.
# -subj "/C=MA/ST=Khouribga/L=Khouribga/O=1337/CN=${DOMAIN_NAME}" : This option allows you to specify the subject information for the certificate in a single string. The subject includes details about the organization and the domain name for which the certificate is issued. In this case:
        # C=MA : Country code (MA for Morocco)
        # ST=Khouribga : State or province (Khouribga)
        # L=Khouribga : Locality or city (Khouribga)
        # O=1337 : Organization name (1337)
        # CN=${DOMAIN_NAME} : Common Name (CN) is the fully qualified domain name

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

# After generating the TLS certificate and private key, this command starts the Nginx web server in the foreground. The -g "daemon off;" option tells Nginx to run in the foreground (not as a background daemon), which is important when running Nginx inside a Docker container. Running in the foreground allows Docker to manage the Nginx process and ensures that the container remains running as long as Nginx is active.
exec nginx -g "daemon off;"

#This script prepares the Nginx container before starting the web server.
#It creates the SSL directory, generates a self-signed X.509 certificate
#and an RSA 2048-bit private key using OpenSSL, and fills in the
#certificate information non-interactively with the -subj option. The
#Common Name (CN) is set to the configured domain name so the certificate
#matches the website hostname.
#
#Before starting Nginx, the configuration can be validated with `nginx -t`.
#Finally, the script uses `exec nginx -g "daemon off;"` so Nginx runs in
#the foreground as PID 1. This keeps the Docker container alive and allows
#Docker to send signals directly to the Nginx process for graceful
#shutdown.