*This project has been created as part of the 42 curriculum by iaskour.*

# Inception

## Description

Inception is a system administration and containerization project from the 42 curriculum. Its objective is to build a secure and reproducible web infrastructure using Docker and Docker Compose.

The project consists of creating several custom Docker images, each responsible for a single service. These services communicate through an isolated Docker network while persisting their data using Docker volumes.

The mandatory infrastructure includes:

- NGINX configured with TLS (TLSv1.2/TLSv1.3)
- WordPress running with PHP-FPM
- MariaDB database
- Docker Compose orchestration
- Persistent Docker volumes
- Environment variable configuration
- Automatic deployment through a Makefile

No official Docker images (such as `nginx`, `wordpress`, or `mariadb`) are used. Every service is built from custom Dockerfiles based on Debian.

---

# Project Architecture

```
                HTTPS (443)
                     │
                     ▼
               ┌────────────┐
               │   NGINX    │
               └─────┬──────┘
                     │ FastCGI
                     ▼
             ┌───────────────┐
             │   PHP-FPM     │
             │  (WordPress)  │
             └──────┬────────┘
                    │
                    ▼
             ┌───────────────┐
             │   MariaDB     │
             └───────────────┘
```

Each service runs inside its own dedicated Docker container and communicates through a custom bridge network.

---

# Project Structure

```
.
├── Makefile
├── README.md
└── srcs
    ├── docker-compose.yml
    ├── .env
    └── requirements
        ├── nginx
        ├── wordpress
        └── mariadb
```

---

# Design Choices

## Docker

Docker allows applications and their dependencies to be packaged into lightweight containers. Every container provides a single responsibility, making the infrastructure modular, reproducible, and easy to maintain.

Each service is isolated while sharing only the required network and persistent volumes.

---

## Sources Included

The project contains three custom-built services:

### NGINX

- HTTPS reverse proxy
- TLSv1.2 / TLSv1.3 only
- Entry point of the infrastructure
- Communicates with PHP-FPM using FastCGI

### WordPress

- PHP-FPM running in foreground
- Automatically installs and configures WordPress
- Creates administrator and standard user
- Connects to MariaDB

### MariaDB

- Stores WordPress data
- Automatically initializes database and users
- Uses persistent storage

---

# Virtual Machines vs Docker

| Virtual Machine                             | Docker |
|---------------------------------------------|---------|         
| Includes a complete operating system        | Shares the host kernel |
| Heavy resource usage                        | Lightweight |
| Boots entire OS                             | Starts processes almost instantly |
| Larger disk usage                           | Smaller images |
| Suitable for complete system virtualization | Suitable for application deployment |

For this project, Docker provides lightweight isolation while the whole infrastructure itself runs inside a virtual machine.

---

# Secrets vs Environment Variables

## Environment Variables

Environment variables are used to configure services.

Examples:

- database name
- domain name
- usernames
- ports

Advantages:

- Easy to configure
- Flexible
- Portable

Disadvantage:

- Values are visible inside the container environment.

---

## Docker Secrets

Docker Secrets store sensitive information separately from the image.

Examples:

- database passwords
- WordPress passwords
- API keys

Advantages:

- Better security
- Not stored inside Dockerfiles
- Not exposed in image history

For this project, environment variables are used for configuration, while Docker Secrets are recommended for confidential information.

---

# Docker Network vs Host Network

## Docker Network

Containers communicate using their service names.

Example:

```
wordpress
mariadb
nginx
```

Advantages:

- Isolation
- Automatic DNS
- Better security
- Independent from host networking

---

## Host Network

Containers directly share the host network.

Advantages:

- Slightly lower network overhead

Disadvantages:

- Less isolation
- Potential port conflicts
- Forbidden by the project subject

---

# Docker Volumes vs Bind Mounts

## Docker Volumes

Managed by Docker.

Advantages:

- Portable
- Easy backup
- Better integration with Docker

Used in this project for:

- MariaDB data
- WordPress files

---

## Bind Mounts

Directly map host directories.

Example:

```
/home/iaskour/data
```

Advantages:

- Easy inspection from host

Disadvantages:

- Strong dependency on host filesystem
- Less portable

In this project, Docker named volumes are configured to use bind-backed storage located under `/home/iaskour/data`.

---

# Instructions

## Requirements

- Linux Virtual Machine
- Docker
- Docker Compose
- GNU Make

---

## Build

```bash
make
```

---

## Stop

```bash
make down
```

---

## Clean

```bash
make clean
```

---

## Rebuild

```bash
make re
```

---

# Technologies Used

- Docker
- Docker Compose
- Debian
- NGINX
- MariaDB
- WordPress
- PHP-FPM
- OpenSSL
- Bash
- GNU Make

---

# Resources

Official documentation:

- Docker Documentation
- Docker Compose Documentation
- NGINX Documentation
- MariaDB Documentation
- WordPress Documentation
- PHP-FPM Documentation
- OpenSSL Documentation
- Debian Documentation

Useful learning resources:

- Docker Deep Dive — Nigel Poulton
- Play with Docker
- DigitalOcean Docker Tutorials

---

# AI Usage

Artificial Intelligence was used as a learning and documentation assistant during this project.

It was used to:

- clarify Docker concepts
- understand container networking
- explain PID 1 and foreground processes
- understand Docker volumes and bind mounts
- review Dockerfiles and Docker Compose configuration
- explain TLS configuration
- review Makefile organization
- improve technical documentation

All architecture, implementation, debugging, configuration, testing, and validation were completed and verified manually.

---

# Author

**Idriss Askour**

42 Login: **iaskour**