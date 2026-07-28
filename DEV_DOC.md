# Developer Documentation

## Project Overview

The infrastructure consists of three custom Docker images:

- NGINX
- WordPress + PHP-FPM
- MariaDB

Docker Compose orchestrates all services using a custom bridge network.

---

# Prerequisites

Install:

- Docker
- Docker Compose
- GNU Make

The project must be executed inside a Linux Virtual Machine.

---

# Project Structure

```
.
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── srcs
    ├── docker-compose.yml
    ├── .env
    └── requirements
```

---

# Configuration

The project uses:

```
srcs/.env
```

Example variables:

```
DOMAIN_NAME=

MYSQL_DATABASE=
MYSQL_USER=

WP_ADMIN_USER=
WP_USER=
```

Passwords should not be committed to Git.

If Docker Secrets are used, they must be configured before starting the infrastructure.

---

# Building

```
make
```

Equivalent Docker Compose command:

```bash
docker compose -f srcs/docker-compose.yml up --build
```

---

# Restarting

```bash
make down
make
```

---

# Useful Commands

Containers:

```bash
docker ps
```

Images:

```bash
docker images
```

Volumes:

```bash
docker volume ls
```

Networks:

```bash
docker network ls
```

Inspect volumes:

```bash
docker volume inspect <volume>
```

Inspect network:

```bash
docker network inspect inception
```

Container logs:

```bash
docker logs <container>
```

Shell inside container:

```bash
docker exec -it <container> bash
```

---

# Data Persistence

MariaDB data:

```
/home/<login>/data/mariadb
```

WordPress files:

```
/home/<login>/data/wordpress
```

Docker named volumes are configured to use bind-backed storage under these directories.

Deleting a container does not remove the stored data.

---

# Networking

The infrastructure uses a custom Docker bridge network.

Communication:

```
NGINX
    │
    ▼
WordPress (PHP-FPM)
    │
    ▼
MariaDB
```

Containers communicate using Docker DNS:

```
wordpress
mariadb
```

No host networking or Docker links are used.

---

# PID 1

Each container runs exactly one foreground process:

- nginx → `nginx -g "daemon off;"`
- wordpress → `php-fpm8.2 -F`
- mariadb → `mariadbd`

No infinite-loop commands (`tail -f`, `sleep infinity`, `while true`) are used.

---

# Troubleshooting

## Containers not starting

Check:

```bash
docker compose -f srcs/docker-compose.yml logs
```

---

## MariaDB connection issues

Verify:

- database initialized
- Docker network
- environment variables
- MariaDB container status

---

## HTTPS unavailable

Verify:

- TLS certificate exists
- NGINX container running
- port 443 exposed
- domain configured in `/etc/hosts`