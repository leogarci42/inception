COMPOSE_FILE = ./srcs/docker-compose.yml
DOCKER_COMPOSE = docker compose -f $(COMPOSE_FILE)
SSL_DIR = ./ssl
SSL_KEY = $(SSL_DIR)/server.key
SSL_CERT = $(SSL_DIR)/server.crt

.DEFAULT_GOAL := generate-build-up

.PHONY: generate-build-up up down build logs restart shell dbshell generate-ssl re all fclean clean

generate-build-up: generate-ssl build up

up:
	@echo "$(BOLD)Starting services...$(RESET)"
	@$(DOCKER_COMPOSE) up -d

down:
	@echo "$(RED)Stopping and removing services...$(RESET)"
	@$(DOCKER_COMPOSE) down

build:
	@echo "$(GREEN)Building services...$(RESET)"
	@$(DOCKER_COMPOSE) build

logs:
	@echo "$(BLUE)Viewing logs...$(RESET)"
	@$(DOCKER_COMPOSE) logs -f

clean: down

fclean: clean
	@if [ -d $(SSL_DIR) ]; then \
		echo "$(RED)Removing SSL directory...$(RESET)"; \
		rm -rf $(SSL_DIR); \
	else \
		echo "$(RED)SSL directory not found, skipping removal.$(RESET)"; \
	fi

re: fclean generate-build-up

all: re

restart: down up

wpshell:
	@echo "$(BLUE)Accessing WordPress container shell...$(RESET)"
	@docker exec -it srcs-wordpress-1 bash

dbshell:
	@echo "$(BLUE)Accessing MariaDB container shell...$(RESET)"
	@docker exec -it srcs-mariadb-1 bash

generate-ssl:
	@echo "$(BOLD)Generating SSL key and certificate...$(RESET)"
	@if [ ! -d $(SSL_DIR) ]; then mkdir -p $(SSL_DIR); fi
	@openssl req -newkey rsa:2048 -nodes -keyout $(SSL_KEY) -x509 -days 365 -out $(SSL_CERT) -subj "/C=US/ST=State/L=City/O=Organization/OU=Unit/CN=example.com"
	@echo "$(GREEN)SSL key and certificate generated at $(SSL_DIR)/$(RESET)"

RESET  = \033[0m
RED    = \033[31m
GREEN  = \033[32m
YELLOW = \033[33m
BLUE   = \033[34m
BOLD   = \033[1m
