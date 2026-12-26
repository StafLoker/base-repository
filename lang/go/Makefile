# Template. The commands of the project under short names: the same as in AGENTS.md, the CI and the
# pre-commit hooks. Delete the targets the project does not have, and the comments when done.
.PHONY: lint format format-check test

# vet and golangci-lint
lint:
	go vet ./...
	golangci-lint run

format:
	gofmt -w .

format-check:
	@test -z "$$(gofmt -l .)" || { gofmt -l .; exit 1; }

test:
	go test ./... -race -count=1
