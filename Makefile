COMPOSE = docker compose -f srcs/docker-compose.yml

all: 
	mkdir -p /home/iaskour/data/mariadb
	mkdir -p /home/iaskour/data/wordpress
	$(COMPOSE) up --build

down:
	$(COMPOSE) down

clean: 
	$(COMPOSE) down -v
	docker image prune -af

.PHONY: all down clean