# Template. The commands of the project under short names: the same as in AGENTS.md, the CI and the
# pre-commit hooks. Delete the targets the project does not have, and the comments when done.
.PHONY: lint format format-check type-check test

lint:
	pnpm lint

format:
	pnpm exec oxfmt

format-check:
	pnpm exec oxfmt --check

type-check:
	pnpm type-check

test:
	pnpm test
