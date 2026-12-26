# Template. The commands of the project under short names: the same as in AGENTS.md, the CI and the
# pre-commit hooks. Delete the targets the project does not have, and the comments when done.
.PHONY: lint lint-fix format format-check test

lint:
	uv run ruff check .

lint-fix:
	uv run ruff check . --fix

format:
	uv run ruff format .

format-check:
	uv run ruff format . --check

test:
	uv run pytest -q
