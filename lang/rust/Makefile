.PHONY: lint format format-check test

lint:
	cargo clippy --locked --all-targets -- -D warnings

format:
	cargo fmt

format-check:
	cargo fmt --check

test:
	cargo test --locked
