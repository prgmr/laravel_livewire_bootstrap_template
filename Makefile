#
# https://hub.docker.com/_/php  # tags: cli, cli-alpine
# https://hub.docker.com/_/composer  # tags: latest, 2
# https://hub.docker.com/_/node  # tags: lts, lts-slim, lts-alpine
#
SHELL := /bin/bash

# ------------------------------------------------------------------------------
# Variables
# ------------------------------------------------------------------------------

PROJECT_DIR := src
SAIL := ./vendor/bin/sail
UID := $(shell id -u)
GID := $(shell id -g)
DC := docker compose -f docker/docker-compose.yml

#DOCKER_COMPOSER_IMAGE := laravelsail/php84-composer:latest
DOCKER_COMPOSER_IMAGE := composer:2
#DOCKER_PHP_IMAGE := php:8.5-cli

# ------------------------------------------------------------------------------
# Help
# ------------------------------------------------------------------------------

help: ## Показать список команд
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
	awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}'

# ------------------------------------------------------------------------------
# Installation
# ------------------------------------------------------------------------------

01-init-simple: ## Создание нового Laravel проекта без Livewire, пример: make 01-init-simple [V="12.*"]
	docker run --rm \
		--user $(UID):$(GID) \
		-v "$(shell pwd)":/app \
		-w /app \
		$(DOCKER_COMPOSER_IMAGE) \
		bash -c "composer create-project --prefer-dist laravel/laravel $(PROJECT_DIR) $(V)"

01-init-interactive: ## Интерактивная установка Livewire без SAIL
	docker run --rm --interactive --tty \
		--user $(UID):$(GID) \
		-v "$(shell pwd)":/app \
		-w /app \
		$(DOCKER_COMPOSER_IMAGE) \
		bash -c "composer global require laravel/installer && /tmp/vendor/bin/laravel new $(PROJECT_DIR)"

02-add-sail: ## Активировать Livewire SAIL
	docker run --rm --interactive --tty \
		--user $(UID):$(GID) \
		-v "$(shell pwd)":/app \
		-w /app \
		$(DOCKER_COMPOSER_IMAGE) \
		bash -c "cd $(PROJECT_DIR) && php artisan sail:install --with=none"

# ------------------------------------------------------------------------------
# Docker control
# ------------------------------------------------------------------------------

ifeq ($(SAIL),1)
    RUN_CMD = cd $(PROJECT_DIR) && $(SAIL)
else
    RUN_CMD = $(DC)
endif

03-build: ## Сборка docker-образов. Использование: make 03-build [SAIL=1]
	@$(RUN_CMD) build --no-cache

04-up: ## Запуск контейнеров. Использование: make 04-up [SAIL=1]
	@$(RUN_CMD) up -d

05-down: ## Сборка docker-образов. Использование: make 05-down [SAIL=1]
	@$(RUN_CMD) down


logs: ## Просмотр логов
	cd $(PROJECT_DIR) && $(SAIL) logs -f

05-shell: ## Вход в контейнер
	cd $(PROJECT_DIR) && $(SAIL) shell

# ------------------------------------------------------------------------------
# Artisan / Composer / NPM
# ------------------------------------------------------------------------------

artisan: ## Выполнить artisan команду: make artisan cmd="migrate"
	cd $(PROJECT_DIR) && $(SAIL) artisan $(cmd)

composer: ## Выполнить composer команду: make composer cmd="require spatie/laravel-permission"
	cd $(PROJECT_DIR) && $(SAIL) composer $(cmd)

npm: ## Выполнить npm команду: make npm cmd="run dev"
	cd $(PROJECT_DIR) && $(SAIL) npm $(cmd)

# ------------------------------------------------------------------------------
# Database
# ------------------------------------------------------------------------------

migrate: ## Запуск миграций
	cd $(PROJECT_DIR) && $(SAIL) artisan migrate

fresh: ## Полная пересборка БД
	cd $(PROJECT_DIR) && $(SAIL) artisan migrate:fresh --seed

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------

test: ## Запуск тестов
	cd $(PROJECT_DIR) && $(SAIL) artisan test