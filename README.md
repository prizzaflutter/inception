*This project has been created as part of the 42 curriculum by iaskour.*

<div align="center">
  <img src="assets/banner.png" alt="Inception — Containerized Infrastructure and DevOps" width="100%" />
  <p><a href="#01--project-overview">Overview</a> · <a href="#04--getting-started">Getting started</a> · <a href="DEV_DOC.md">Developer documentation</a> · <a href="USER_DOC.md">User documentation</a></p>
</div>

## 01 / Project overview

Inception is a system administration and containerization project from the 42 curriculum. Its objective is to build a reproducible web infrastructure using Docker and Docker Compose. Three custom Debian-based images run NGINX, WordPress with PHP-FPM, and MariaDB. Each service has its own container and communicates through a dedicated Docker bridge network.

<img src="assets/architecture.svg" alt="Architecture: browser over HTTPS to NGINX, FastCGI to WordPress PHP-FPM, then SQL to MariaDB; WordPress and MariaDB use persistent volumes." width="100%" />

| Service | Responsibility |
| --- | --- |
| NGINX | HTTPS entry point, TLS 1.2/1.3 and FastCGI communication |
| WordPress / PHP-FPM | Application installation, configuration and user management |
| MariaDB | Database initialization, users and persistent application data |

## 02 / Engineering features

<img src="assets/features.png" alt="Containerization, TLS security, persistent storage and network isolation" width="100%" />

- Custom service images rather than prebuilt NGINX, WordPress or MariaDB images.
- Automated service initialization and deployment through GNU Make.
- Named volumes backed by host directories for WordPress files and MariaDB data.
- Internal service discovery using Docker DNS and foreground service processes for lifecycle management.

## 03 / Technology stack

<img src="assets/technology-stack.png" alt="Docker, Docker Compose, NGINX, PHP-FPM, MariaDB, WordPress, Debian, Bash and Make" width="100%" />

```text
inception/
├── Makefile
├── README.md
├── DEV_DOC.md
├── USER_DOC.md
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        ├── wordpress/
        └── mariadb/
```

## 04 / Getting started

**Prerequisites:** Linux virtual machine, Docker, Docker Compose and GNU Make.

```bash
git clone https://github.com/prizzaflutter/inception.git
cd inception
```

Review the Compose configuration and configure the required environment variables and local domain in `/etc/hosts`. The Makefile uses `/home/iaskour/data` for persistent storage; adapt the Makefile and Compose paths together for your local user. Ensure the required TLS configuration and storage permissions are in place. Keep real credentials out of public version control.

```bash
make         # Build and start services
make status  # Check container status
make logs    # Follow logs
make down    # Stop and remove containers
```

| Command | Purpose |
| --- | --- |
| `make up` | Create host data directories and build/start services |
| `make start` | Start existing containers |
| `make stop` | Stop running services |
| `make clean` | Remove containers and Compose volumes |
| `make fclean` | Delete host data directories and prune unused Docker images |
| `make re` | Run destructive cleanup and rebuild |

> **Warning:** `make fclean` and `make re` delete persistent data and can prune unused Docker images beyond this project. Back up important data first. `make clean` removes Compose volumes but does not necessarily delete their bind-backed host data.

## 05 / Engineering decisions

| Decision | Rationale |
| --- | --- |
| Containers vs virtual machines | Containers share the host kernel and isolate processes; virtual machines provide a separate guest OS. This project runs containerized services inside a Linux VM. |
| Bridge vs host networking | A dedicated bridge network enables service-name resolution and separates internal communication from host networking. |
| Named volumes vs bind mounts | Named volumes provide Docker-managed references; this project backs them with host directories for persistent storage. |
| Configuration vs secrets | Environment variables provide flexible configuration; real passwords should be stored separately and excluded from version control. |
| Foreground processes | Running service processes in the foreground allows Docker to manage container lifecycle without artificial keep-alive loops. |

## 06 / Documentation and resources

- [Developer documentation](DEV_DOC.md) — setup, networking, persistence and troubleshooting.
- [User documentation](USER_DOC.md) — operating the deployed application.
- [Docker](https://docs.docker.com/) · [NGINX](https://nginx.org/en/docs/) · [MariaDB](https://mariadb.com/docs/) · [WordPress](https://wordpress.org/documentation/) · [PHP](https://www.php.net/docs.php) · [OpenSSL](https://docs.openssl.org/) · [Debian](https://www.debian.org/doc/)

## 07 / AI usage

AI tools were used as learning and documentation assistants for Docker concepts, container networking, PID 1, foreground processes, storage, TLS, Dockerfile and Compose review, Makefile organization and technical documentation. AI also assisted with this README's visual presentation. As recorded in the original README, the architecture, implementation, debugging, configuration, testing and validation were completed manually.

---

<div align="center">
  <strong>Idriss Askour</strong> · 1337 Coding School / 42 Network<br/>
  42 login: <code>iaskour</code><br/>
  <a href="https://github.com/prizzaflutter">GitHub</a> · <a href="https://www.linkedin.com/in/idriss-askour-6bb64726a/">LinkedIn</a>
  <p><em>Building systems behind the interface.</em></p>
</div>
