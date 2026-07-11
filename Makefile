COMPOSE = docker compose -f srcs/docker-compose.yml

all: 
	$(COMPOSE) up --build

down:
	$(COMPOSE) down

clean: 
	$(COMPOSE) down -v
	docker image prune -af

.PHONY: all down clean