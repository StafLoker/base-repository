# Template. The commands of the project under short names: the same as in AGENTS.md, the CI and the
# pre-commit hooks. Delete the targets the project does not have, and the comments when done.
.PHONY: lint format format-check test

# clippy, with the warnings as errors
lint:
	cargo clippy --locked --all-targets -- -D warnings

format:
	cargo fmt

format-check:
	cargo fmt --check

test:
	cargo test --locked
