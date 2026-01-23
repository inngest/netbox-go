.PHONY: up
up:
	docker-compose up -d

.PHONY: down
down:
	docker-compose stop

.PHONY: lint
lint:
	golangci-lint run --verbose

.PHONY: generate
generate: ## Generate Go client from NetBox OpenAPI spec
	@./bin/generate.sh
