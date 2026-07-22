FROM debian:bookworm


## nginx : This package is a high-performance web server and reverse proxy server. it is used to serve static files, handle HTTP requests, and forward requests to other services (like PHP-FPM) for dynamic content generation.
## openssl : This package is a robust, full-featured open-source toolkit implementing the Secure Sockets Layer (SSL) and Transport Layer Security (TLS) protocols. it is used to generate SSL certificates for secure HTTPS connections.
## in my architecure, Nginx is responsible for.
        # accepting incoming HTTP/HTTPS requests from clients (like web browsers).
        ## using TLS certificates to encrypt the communication between clients and the server, ensuring data privacy and integrity.
        # serving static content (like images, CSS, and JavaScript files) directly to clients
        ## forwarding PHP requests to the PHP-FPM service for processing dynamic content (like WordPress pages).
        # acting as the entrypoint for the container, executing the setup.sh script to configure Nginx and start the service.


# openssl: is used to generte and manage TLS certificates, without openssl, Nginx would not be able to serve content over HTTPS, which is essential for secure communication between clients and the server.
RUN apt-get update && \
    apt-get install -y nginx openssl && \
    rm -rf /var/lib/apt/lists/*


# This copy my custom configuration from : /requirements/nginx/conf/nginx.conf into the image at /etc/nginx/nginx.conf.that path is Nginx's main configuration file, 
# and by replacing it with my custom configuration, I can control how Nginx behaves, including how it handles requests, serves files, and interacts with other services like PHP-FPM.
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/setup.sh /usr/local/bin/setup.sh

RUN chmod +x /usr/local/bin/setup.sh

ENTRYPOINT ["/usr/local/bin/setup.sh"]


# This Dockerfile builds a custom Nginx image from Debian Bookworm. It
# installs Nginx as the web server and OpenSSL for TLS certificate
# generation. It removes the APT package lists to reduce image size.
# 
# It copies my custom Nginx configuration into /etc/nginx/nginx.conf and
# copies the startup script into /usr/local/bin. The script is made
# executable and configured as the container entry point.
# 
# When the container starts, setup.sh prepares the TLS certificate and
# starts Nginx in the foreground. Nginx is the only public service in the
# infrastructure, accepts HTTPS requests on port 443, serves static
# WordPress files, and forwards PHP requests to the WordPress container
# on port 9000.