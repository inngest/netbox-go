#!/usr/bin/env bash
set -euo pipefail

# NetBox configuration - override with environment variables
NETBOX_URL="${NETBOX_URL:-http://localhost:8000}"
NETBOX_TOKEN="${NETBOX_TOKEN:-0123456789abcdef0123456789abcdef01234567}"

echo "Fetching NetBox OpenAPI spec from ${NETBOX_URL}..."
curl -s -H "Authorization: Token ${NETBOX_TOKEN}" \
    -H "Accept: application/json" \
    "${NETBOX_URL}/api/schema/?format=json" \
    -o openapi.tmp.json
echo "✓ OpenAPI spec fetched"

echo "Extracting version from spec..."
VERSION="v$(jq -r '.info.version' openapi.tmp.json | cut -d' ' -f1)"
echo "✓ Detected version: ${VERSION}"

echo "Creating directory for version ${VERSION}..."
mkdir -p "${VERSION}"
mv openapi.tmp.json "${VERSION}/openapi.json"
echo "✓ Directory ${VERSION} created and spec saved"

echo "Copying codegen configuration..."
cp codegen.tpl.yml "${VERSION}/codegen.yml"
echo "✓ Configuration copied to ${VERSION}/codegen.yml"

echo "Generating Go client for ${VERSION}..."
cd "${VERSION}"
oapi-codegen -config codegen.yml openapi.json
echo "✓ Client generated at ${VERSION}/netbox.go"

echo "Fixing nil constant issues..."
sed -i.bak '/= <nil>$/d' netbox.go
rm -f netbox.go.bak
echo "✓ Fixed nil constants"

echo "Fetching dependencies..."
go mod tidy
echo "✓ Dependencies fetched"

echo "Formatting code..."
gofmt -w netbox.go
echo "✓ Code formatted"

echo "Fixing imports..."
goimports -w netbox.go
echo "✓ Imports fixed"

echo "✅ NetBox ${VERSION} client generated successfully!"
