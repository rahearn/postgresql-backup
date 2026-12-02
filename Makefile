IMAGE ?= rcahearn/postgresql-backup

# Directories named MAJOR or MAJOR.MINOR that contain a Dockerfile, sorted by version
VERSIONS := $(shell find . -mindepth 2 -maxdepth 2 -name Dockerfile \
	| cut -d/ -f2 | grep -E '^[0-9]+(\.[0-9]+)?$$' | sort -V)
LATEST := $(lastword $(VERSIONS))

.PHONY: update build push

update:
	python3 update.py

# Build every version tag, plus "latest" for the highest version
build:
	@set -e; for v in $(VERSIONS); do \
		echo "==> Building $(IMAGE):$$v"; \
		docker build --platform linux/amd64 -t $(IMAGE):$$v $$v; \
	done
	docker tag $(IMAGE):$(LATEST) $(IMAGE):latest

# Build and push every version tag and "latest"
push: build
	@set -e; for v in $(VERSIONS) latest; do \
		echo "==> Pushing $(IMAGE):$$v"; \
		docker push $(IMAGE):$$v; \
	done
