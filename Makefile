usage:
	@echo ""
	@echo "Usage: make <target>"
	@echo ""
	@echo "Targets:"
	@echo "  usage          Show this help message"
	@echo "  clean          Remove local build cache and images"
	@echo "  lint           Run pre-commit linters on all files"
	@echo "  build          Build multi-arch image locally (no push)"
	@echo "  tags           Tag the most recently built local image"
	@echo "  build-amd64    Build image for linux/amd64, load into local Docker"
	@echo "  build-arm64    Build image for linux/arm64, load into local Docker"
	@echo "  build-release  Build multi-arch image and push to registry"
	@echo "  verify         Build then verify Ruby + jemalloc (local tag)"
	@echo "  verify-amd64   Build then verify amd64 image"
	@echo "  verify-arm64   Build then verify arm64 image"
	@echo "  verify-release Build-release then verify both architectures"
	@echo "  push           Push latest tag to registry"
	@echo "  push-arm64     Push arm64 image to registry"
	@echo "  pull-arm64     Pull arm64 image from registry"
	@echo ""
	@echo "Variables (override with make VAR=value):"
	@echo "  REGISTRY              $(REGISTRY)"
	@echo "  MULTIARCH_TAG         $(MULTIARCH_TAG)"
	@echo "  MULTIARCH_PLATFORMS   $(MULTIARCH_PLATFORMS)"
	@echo "  MULTIARCH_CACHE_DIR   $(MULTIARCH_CACHE_DIR)"
	@echo ""

REGISTRY ?= ghcr.io/umnlibraries/ruby2.6-jemalloc
MULTIARCH_TAG ?= sha-$(shell git rev-parse --short HEAD 2>/dev/null || echo local)
MULTIARCH_PLATFORMS ?= linux/amd64,linux/arm64
MULTIARCH_CACHE_DIR ?= .buildx-cache
VERSION := $(shell cat version.txt)

.PHONY: clean lint build tags push

clean:
	-rm -rf .buildx-cache .buildx-cache-new
	-docker rmi --force ruby2.6-jemalloc:local

lint:
	pre-commit run --all-file

init:
	pre-commit install --install-hooks

.PHONY: update upgrade
update upgrade:
	pre-commit autoupdate

build:
	docker build --progress=plain --platform "$(MULTIARCH_PLATFORMS)" --tag $(REGISTRY):latest .

build-amd64:
	docker buildx build --platform linux/amd64 --load -t ruby2.6-jemalloc:amd64 .

build-arm64:
	docker buildx build --platform linux/arm64 --load -t ruby2.6-jemalloc:arm64 .

tags:
	docker tag $(REGISTRY):latest $(REGISTRY):$(VERSION)

push:
	docker push $(REGISTRY):latest
	docker push $(REGISTRY):$(VERSION)

test:
	docker run --rm -it $(REGISTRY):$(VERSION) ruby -ropenssl -e 'puts OpenSSL::X509::DEFAULT_CERT_FILE; puts File.exist?(OpenSSL::X509::DEFAULT_CERT_FILE)'

verify: build
	./scripts/verify-ruby-jemalloc.sh $(REGISTRY):latest

verify-amd64: build-amd64
	./scripts/verify-ruby-jemalloc.sh ruby2.6-jemalloc:amd64 linux/amd64

verify-arm64: build-arm64
	./scripts/verify-ruby-jemalloc.sh ruby2.6-jemalloc:arm64 linux/arm64
