.PHONY: lint format format-check test

lint:
	go vet ./...
	golangci-lint run

format:
	gofmt -w .

format-check:
	@test -z "$$(gofmt -l .)" || { gofmt -l .; exit 1; }

test:
	go test ./... -race -count=1
