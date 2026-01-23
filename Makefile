.PHONY: up
up:
	docker-compose up -d

.PHONY: down
down:
	docker-compose stop

.PHONY: lint
lint:
	golangci-lint run --verbose

# NetBox configuration - override these with environment variables if needed
# Usage: NETBOX_URL=https://netbox.example.com NETBOX_TOKEN=yourtoken make generate-netbox-client
NETBOX_URL ?= http://localhost:8000
NETBOX_TOKEN ?= 0123456789abcdef0123456789abcdef01234567
VERSION ?= v4.2.1

.PHONY: generate
generate: ## Generate Go client from NetBox OpenAPI spec
	@echo "Creating directory for version $(VERSION)..."
	@mkdir -p $(VERSION)
	@echo "✓ Directory $(VERSION) created"
	@echo "Fetching NetBox OpenAPI spec from $(NETBOX_URL)..."
	@curl -s -H "Authorization: Token $(NETBOX_TOKEN)" \
		-H "Accept: application/json" \
		"$(NETBOX_URL)/api/schema/?format=json" \
		-o $(VERSION)/openapi.json
	@echo "✓ OpenAPI spec saved to $(VERSION)/openapi.json"
	@echo "Copying codegen configuration..."
	@cp codegen.tpl.yml $(VERSION)/codegen.yml
	@echo "✓ Configuration copied to $(VERSION)/codegen.yml"
	@echo "Generating Go client for $(VERSION)..."
	@cd $(VERSION) && oapi-codegen -config codegen.yml openapi.json
	@echo "✓ Client generated at $(VERSION)/netbox.go"
	@echo "✅ NetBox $(VERSION) client generated successfully!"
