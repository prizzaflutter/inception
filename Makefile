COMPOSE = docker compose -f srcs/docker-compose.yml
DIR = /home/iaskour/data

all: up

up: 
	mkdir -p $(DIR)/mariadb
	mkdir -p $(DIR)/wordpress
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

logs:
	$(COMPOSE) logs -f

status:
	$(COMPOSE) ps

clean: 
	$(COMPOSE) down -v

fclean:
	sudo rm -rf $(DIR)/mariadb
	sudo rm -rf $(DIR)/wordpress
	docker image prune -af

re: fclean all