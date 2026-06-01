.PHONY: help up down build restart logs ps shell-api shell-frontend migrate fixtures jwt-keys

# ─────────────────────────────────────────
# VARIABLES
# ─────────────────────────────────────────
COMPOSE = docker compose
API     = $(COMPOSE) exec api
FRONT   = $(COMPOSE) exec frontend

# ─────────────────────────────────────────
# AIDE
# ─────────────────────────────────────────
help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# ─────────────────────────────────────────
# DOCKER
# ─────────────────────────────────────────
up: ## Démarrer tous les services
	$(COMPOSE) --profile dev up -d

up-prod: ## Démarrer en mode production (sans Adminer)
	$(COMPOSE) up -d

down: ## Arrêter tous les services
	$(COMPOSE) --profile dev down

build: ## Rebuild les images
	$(COMPOSE) build --no-cache

restart: down up ## Redémarrer tous les services

logs: ## Voir les logs de tous les services
	$(COMPOSE) logs -f

logs-api: ## Voir les logs de l'API
	$(COMPOSE) logs -f api

logs-frontend: ## Voir les logs du frontend
	$(COMPOSE) logs -f frontend

ps: ## Statut des conteneurs
	$(COMPOSE) ps

# ─────────────────────────────────────────
# SHELLS
# ─────────────────────────────────────────
shell-api: ## Ouvrir un shell dans le conteneur API
	$(API) bash

shell-frontend: ## Ouvrir un shell dans le conteneur Frontend
	$(FRONT) bash

shell-db: ## Ouvrir MySQL CLI
	$(COMPOSE) exec db mysql -u$${MYSQL_USER} -p$${MYSQL_PASSWORD} $${MYSQL_DATABASE}

# ─────────────────────────────────────────
# API PLATFORM
# ─────────────────────────────────────────
migrate: ## Lancer les migrations Doctrine
	$(API) php bin/console doctrine:migrations:migrate --no-interaction

migrate-diff: ## Générer une migration depuis les entités
	$(API) php bin/console doctrine:migrations:diff

fixtures: ## Charger les fixtures
	$(API) php bin/console doctrine:fixtures:load --no-interaction

jwt-keys: ## Générer les clés JWT
	$(API) php bin/console lexik:jwt:generate-keypair --overwrite

cache-clear-api: ## Vider le cache de l'API
	$(API) php bin/console cache:clear

# ─────────────────────────────────────────
# FRONTEND
# ─────────────────────────────────────────
cache-clear-front: ## Vider le cache du Frontend
	$(FRONT) php bin/console cache:clear

# ─────────────────────────────────────────
# TESTS
# ─────────────────────────────────────────
test-api: ## Lancer les tests de l'API
	$(API) php bin/phpunit

test-frontend: ## Lancer les tests du Frontend
	$(FRONT) php bin/phpunit

test-all: test-api test-frontend ## Lancer tous les tests

# ─────────────────────────────────────────
# INSTALLATION COMPLÈTE
# ─────────────────────────────────────────
install: ## Installation complète du projet
	@echo "🚀 Démarrage de CESIZen..."
	@cp -n .env.example .env || true
	$(COMPOSE) build
	$(COMPOSE) --profile dev up -d
	@echo "⏳ Attente de la base de données..."
	@sleep 10
	$(API) composer install
	$(API) php bin/console lexik:jwt:generate-keypair
	$(API) php bin/console doctrine:migrations:migrate --no-interaction
	$(API) php bin/console doctrine:fixtures:load --no-interaction
	$(FRONT) composer install
	@echo "✅ CESIZen est prêt !"
	@echo "   Frontend : http://localhost"
	@echo "   API      : http://api.localhost"
	@echo "   Swagger  : http://api.localhost/api/docs"
	@echo "   Adminer  : http://adminer.localhost"
