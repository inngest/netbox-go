#!/usr/bin/env bash
set -euo pipefail

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
info() {
    echo -e "${BLUE}${1}${NC}"
}

success() {
    echo -e "${GREEN}${1}${NC}"
}

highlight() {
    echo -e "${YELLOW}${1}${NC}"
}

# NetBox configuration - override with environment variables
NETBOX_URL="${NETBOX_URL:-http://localhost:8000}"
NETBOX_TOKEN="${NETBOX_TOKEN:-0123456789abcdef0123456789abcdef01234567}"

info "Fetching NetBox OpenAPI spec from ${NETBOX_URL}..."
curl -s -H "Authorization: Token ${NETBOX_TOKEN}" \
    -H "Accept: application/json" \
    "${NETBOX_URL}/api/schema/?format=json" \
    -o openapi.tmp.json
success "✓ OpenAPI spec fetched"

info "Extracting version from spec..."
VERSION="v$(jq -r '.info.version' openapi.tmp.json | cut -d' ' -f1)"
success "✓ Detected version: ${YELLOW}${VERSION}${NC}"

info "Creating directory for version ${VERSION}..."
mkdir -p "${VERSION}"
mv openapi.tmp.json "${VERSION}/openapi.json"
success "✓ Directory ${VERSION} created and spec saved"

info "Copying codegen configuration..."
cp codegen.tpl.yml "${VERSION}/codegen.yml"
success "✓ Configuration copied to ${VERSION}/codegen.yml"

info "Generating Go client for ${VERSION}..."
cd "${VERSION}"
oapi-codegen -config codegen.yml openapi.json
success "✓ Client generated at ${VERSION}/netbox.go"

info "Fixing nil constant issues..."
sed -i.bak '/= <nil>$/d' netbox.go
rm -f netbox.go.bak
success "✓ Fixed nil constants"

info "Fetching dependencies..."
go mod tidy
success "✓ Dependencies fetched"

info "Formatting code..."
gofmt -w netbox.go
success "✓ Code formatted"

info "Fixing imports..."
goimports -w netbox.go
success "✓ Imports fixed"

highlight "✅ NetBox ${VERSION} client generated successfully!"
