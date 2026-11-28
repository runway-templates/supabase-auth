TOOL := go run github.com/runway-templates/schema/cmd/tool@latest

.PHONY: test lint build run-dev

test: lint

lint:
	$(TOOL) lint template.yaml

build:
	@echo "nothing to build"

# Runs Supabase Auth on http://localhost:9999 with a throwaway Postgres,
# locked down like on Runway. All data is gone when it stops.
run-dev:
	docker compose -f compose.dev.yaml up --abort-on-container-exit; \
	docker compose -f compose.dev.yaml down
