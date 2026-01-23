# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Go client library for NetBox that is automatically generated from NetBox's OpenAPI specification. The repository generates versioned Go clients (e.g., `v4.2.1/`) from a running NetBox instance.

## Architecture

### Code Generation Pipeline

The codebase uses `oapi-codegen` to generate Go client code from NetBox's OpenAPI spec:

1. **OpenAPI Spec Fetch**: The spec is fetched from a running NetBox instance (default: `http://localhost:8000`)
2. **Version Detection**: The version is automatically extracted from the spec's `.info.version` field
3. **Code Generation**: `oapi-codegen` generates models and client code into versioned directories
4. **Post-processing**: Generated code undergoes fixes for nil constants, formatting (`gofmt`), and import cleanup (`goimports`)

### Directory Structure

- `v{VERSION}/` - Generated Go client code for each NetBox version (e.g., `v4.2.1/`)
  - `openapi.json` - The fetched OpenAPI specification
  - `netbox.go` - Generated Go client and models (very large file, typically 12MB+)
  - `codegen.yml` - Code generation configuration
  - `go.mod`, `go.sum` - Go module files
- `bin/` - Utility scripts
  - `generate.sh` - Main generation script with colored output
- `codegen.tpl.yml` - Template for code generation configuration
- `compose.yml` - Docker Compose setup for local NetBox instance
- `netbox.env` - Environment variables for NetBox Docker setup

### Code Generation Configuration

The `codegen.tpl.yml` template configures `oapi-codegen`:
- Generates both models and client code
- Skips embedded spec to reduce file size
- Disables pruning and internal formatting (handled post-generation)
- Always prefixes enum values for compatibility

## Common Commands

### Generate Client Code

Generate a new client from the running NetBox instance:
```bash
make generate
```

This will:
- Fetch the OpenAPI spec from `http://localhost:8000` (configurable via `NETBOX_URL`)
- Detect the NetBox version automatically
- Generate the client in a versioned directory
- Fix nil constants, format code, and clean up imports

To generate from a different NetBox instance:
```bash
NETBOX_URL=https://netbox.example.com NETBOX_TOKEN=yourtoken make generate
```

### Linting

Lint the codebase:
```bash
make lint
```

Note: The root repository has no Go files. Linting must be run within versioned directories:
```bash
cd v4.2.1 && golangci-lint run --verbose
```

### Local NetBox Development Environment

Start local NetBox instance:
```bash
make up
```

Stop local NetBox instance:
```bash
make down
```

The Docker Compose setup includes:
- NetBox v4.2.1 (exposed on port 8000)
- PostgreSQL 17
- Valkey (Redis alternative) for caching and queuing
- Worker and housekeeping containers

## Generated Code Characteristics

- **Large Files**: Generated `netbox.go` files are typically 12MB+ and exceed standard file size limits for many tools
- **No Manual Edits**: All code in versioned directories is auto-generated and should not be manually edited
- **Multiple Framework Support**: Generated code includes server stubs for gin, echo, chi, fiber, iris, gorilla/mux, and net/http

## Important Notes

- The generation script automatically runs `goimports` to fix unused imports that may appear in generated code
- Nil constant issues (`= <nil>`) are automatically stripped via `sed` during generation
- Each NetBox version gets its own isolated Go module in a separate directory
- The default NetBox token in the Makefile is for local development only
