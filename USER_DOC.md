# User Documentation

## Overview

This project provides a secure Docker-based web infrastructure composed of three services:

- NGINX (HTTPS reverse proxy)
- WordPress (PHP-FPM)
- MariaDB (database)

NGINX is the only service exposed to the outside world through HTTPS (port 443).

---

# Services

| Service | Purpose |
|----------|---------|
| NGINX | HTTPS reverse proxy |
| WordPress | Website and administration panel |
| MariaDB | Stores WordPress data |

---

# Starting the Project

Run:

```bash
make
```

This command:

- builds all Docker images
- creates the Docker network
- creates the required Docker volumes
- starts every container

---

# Stopping the Project

Stop the infrastructure:

```bash
make down
```

---

# Removing the Infrastructure

Remove containers and volumes:

```bash
make clean
```

Remove everything including Docker images:

```bash
make fclean
```

---

# Accessing the Website

Open your browser:

```
https://<your-login>.42.fr
```

Example:

```
https://iaskour.42.fr
```

---

# Accessing the WordPress Administration Panel

```
https://<your-login>.42.fr/wp-admin
```

Login using the administrator account configured in the project.

---

# Credentials

Project configuration is stored in:

```
srcs/.env
```

Sensitive passwords are stored using Docker Secrets (or the configured secret files if your project uses them).

Never hardcode passwords inside Dockerfiles.

---

# Checking Running Services

Show running containers:

```bash
docker ps
```

or

```bash
docker compose -f srcs/docker-compose.yml ps
```

---

# Viewing Logs

```bash
docker compose -f srcs/docker-compose.yml logs
```

Follow logs continuously:

```bash
docker compose -f srcs/docker-compose.yml logs -f
```

---

# Checking Persistent Data

WordPress files:

```
/home/<login>/data/wordpress
```

MariaDB data:

```
/home/<login>/data/mariadb
```

These directories remain even if containers are recreated.