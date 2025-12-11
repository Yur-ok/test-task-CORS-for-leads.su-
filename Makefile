# автоматический сгенерить заглушки для всех команд в файле
.PHONY: $(shell grep -E '^[a-zA-Z0-9_-]+:' Makefile | cut -d: -f1 | grep -v '.PHONY')

# основные команды
default: help

up: ## поднять контейнер
	docker-compose up -d

down: ## остановить и удалить контейнер
	docker-compose down -v

logs: ## показать логи
	docker-compose logs -f nginx

reload: ## перезапустить nginx (пересобрать cors-конфиг из .env)
	docker-compose restart nginx

shell: ## открыть консоль nginx
	docker-compose exec nginx sh

ps: ## показать список запущенных процессов
	docker-compose ps

test-cors: ## тестирование
	@echo "leads.su"
	@curl -sI -H "Origin: https://leads.su" http://localhost:8080 | grep -i access-control || echo "FAIL"
	@echo "api.leads.su"
	@curl -sI -H "Origin: https://api.leads.su" http://localhost:8080 | grep -i access-control || echo "FAIL"
	@echo "evil.com (должен быть пустой Access-Control-Allow-Origin)"
	@curl -sI -H "Origin: https://evil.com" http://localhost:8080 | grep -i access-control-allow-origin && echo "ERROR: пропущен!" || echo "OK → заблокирован"

clean: ## полная очистка (контейнеры + volumes)
	docker-compose down -v --remove-orphans

# справка — выполни: make или make help
help: ## показать эту справку
	@printf "\033[33m%s:\033[0m\n" 'Available commands'
	@awk 'BEGIN {FS = ":.*?## "} /^[\a-zA-Z0-9_-]+:.*?## / {printf "  \033[32m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
