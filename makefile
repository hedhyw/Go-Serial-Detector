GOLANGCI_LINT_VER:=v2.12.2

all: lint test
.PHONY: all

test:
	go test \
		-race \
		-coverpkg=github.com/hedhyw/Go-Serial-Detector/pkg/... \
		-covermode=atomic \
		-coverprofile=coverage.out \
		./...
	go tool cover -func=coverage.out
.PHONY: test

lint: bin/golangci-lint
	./bin/golangci-lint run --timeout=10m ./...
.PHONY: lint

bin/golangci-lint:
	GOBIN=$(PWD)/bin go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@$(GOLANGCI_LINT_VER)
