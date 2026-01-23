.PHONY: up
up:
	docker-compose up -d

.PHONY: down
down:
	docker-compose stop

# NetBox configuration - override these with environment variables if needed
# Usage: NETBOX_URL=https://netbox.example.com NETBOX_TOKEN=yourtoken make generate-netbox-client
NETBOX_URL ?= http://localhost:8000
NETBOX_TOKEN ?= 0123456789abcdef0123456789abcdef01234567
VERSION ?= v4.2.1

.PHONY: generate
generate: ## Generate Go client from NetBox OpenAPI spec
	@echo "Fetching NetBox OpenAPI spec from $(NETBOX_URL)..."
	@curl -s -H "Authorization: Token $(NETBOX_TOKEN)" \
		-H "Accept: application/json" \
		"$(NETBOX_URL)/api/schema/?format=json" \
		-o pkg/netbox/openapi.json
	@echo "✓ OpenAPI spec saved to pkg/netbox/openapi.json"
	@echo "Generating Go client..."
	@cd pkg/netbox && oapi-codegen -config codegen.yml openapi.json
	@echo "✓ Client generated"
	@echo "Fixing nil constant issues..."
	@sed -i.bak '/= <nil>$$/d' pkg/netbox/api/client.go
	@rm -f pkg/netbox/api/client.go.bak
	@echo "✓ Fixed nil constants"
	@echo "Formatting code..."
	@goimports -w pkg/netbox/api/client.go
	@echo "✓ Code formatted"
	@echo "Building to verify..."
	@go build ./pkg/netbox/api/...
	@echo "✅ NetBox client generated successfully!"
