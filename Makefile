#
# https://hub.docker.com/_/php  # tags: cli, cli-alpine
# https://hub.docker.com/_/composer  # tags: latest, 2
# https://hub.docker.com/_/node  # tags: lts, lts-slim, lts-alpine
#

# ------------------------------------------------------------------------------
# Variables
# ------------------------------------------------------------------------------

PROJECT_DIR := src
SAIL := ./vendor/bin/sail
UID := $(shell id -u)
GID := $(shell id -g)
DC := docker compose -f docker/docker-compose.yml

DOCKER_COMPOSER_IMAGE := composer:2

# ------------------------------------------------------------------------------
# Help
# ------------------------------------------------------------------------------

help: ## Показать список команд
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
	awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-18s\033[0m %s\n", $$1, $$2}'

# ------------------------------------------------------------------------------
# Installation
# ------------------------------------------------------------------------------

init-simple: ## Создание нового Laravel проекта без Livewire, пример: make 01-init-simple [V="12.*"]
	docker run --rm \
		--user $(UID):$(GID) \
		-v "$(shell pwd)":/app \
		-w /app \
		$(DOCKER_COMPOSER_IMAGE) \
		bash -c "composer create-project --prefer-dist laravel/laravel $(PROJECT_DIR) $(V)"

init-interactive: ## Интерактивная установка Livewire без SAIL
	docker run --rm --interactive --tty \
		--user $(UID):$(GID) \
		-v "$(shell pwd)":/app \
		-w /app \
		$(DOCKER_COMPOSER_IMAGE) \
		bash -c "composer global require laravel/installer && /tmp/vendor/bin/laravel new $(PROJECT_DIR)"

add-sail: ## Активировать Livewire SAIL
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

build: ## Сборка docker-образов. Использование: make 03-build [SAIL=1]
	@$(RUN_CMD) build --no-cache

up: ## Запуск контейнеров. Использование: make 04-up [SAIL=1]
	@$(RUN_CMD) up -d

down: ## Сборка docker-образов. Использование: make 05-down [SAIL=1]
	@$(RUN_CMD) down

logs: ## Просмотр логов
	@$(RUN_CMD) logs -f

shell: ## Вход в контейнер
	@$(RUN_CMD) exec laravel-app bash

# ------------------------------------------------------------------------------
# Artisan / Composer / NPM
# ------------------------------------------------------------------------------

artisan: ## Выполнить artisan команду: make artisan cmd="migrate"
	@$(RUN_CMD) artisan $(cmd)

composer: ## Выполнить composer команду: make composer cmd="require spatie/laravel-permission"
	@$(RUN_CMD) composer $(cmd)

npm: ## Выполнить npm команду: make npm cmd="run dev"
	@$(RUN_CMD) npm $(cmd)

# ------------------------------------------------------------------------------
# Database
# ------------------------------------------------------------------------------

migrate: ## Запуск миграций
	@$(RUN_CMD) artisan migrate

fresh: ## Полная пересборка БД
	@$(RUN_CMD) artisan migrate:fresh --seed

# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------

test: ## Запуск тестов
	@$(RUN_CMD) artisan test