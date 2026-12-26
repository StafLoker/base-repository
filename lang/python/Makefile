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
