
start:
	docker compose up -d

stop:
	docker compose down

restart:
	docker compose down
	docker compose up -d

logs:
	docker compose logs -f

open:
	open http://localhost:5678

llm-list:
	docker exec -it ollama ollama list

# example: make llm-pull llm=sam860/granite-4.0:3.2b
llm-pull:
	docker exec -it ollama ollama pull ${llm}

clean-volumes:
	docker volume rm -f n8n_data ollama_data

clean-all:
	@echo "Stopping all containers..."
	docker compose down -v
	@echo "Removing containers..."
	docker rm -f n8n ollama 2>/dev/null || true
	@echo "Removing volumes..."
	docker volume rm -f n8n_data ollama_data 2>/dev/null || true
	@echo "Removing images..."
	docker rmi -f n8nio/n8n:latest ollama/ollama:latest 2>/dev/null || true
	@echo "Pruning system..."
	docker system prune -f
	@echo "Clean complete!"

fresh-start: clean-all
	@echo "Starting fresh installation..."
	docker compose pull
	docker compose up -d
	@echo "Fresh start complete! Waiting for services to be ready..."
	sleep 5
	docker compose ps

.PHONY: init stop restart logs open llm-list llm-pull clean-volumes clean-all fresh-start