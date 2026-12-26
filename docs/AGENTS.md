# AGENTS.md

<!-- Template: fill it from the repo; write TODO(author): <what to confirm> where the repo does not say; delete the comments.
     Write only what an agent cannot learn from the code or the config: a rule a linter enforces or a file shows is noise that hides the rest. Keep it near 100 lines and link longer detail. -->

Guidance for AI agents working in this repo: how <name> is built and how to change it. What it is for: `README.md` and `PRODUCT.md`. Setup: the README. Branches and commits: `CONTRIBUTING.md`.

## Project

<What it is, in two or three sentences. Language, framework, package or module names, platforms, minimum versions.>

## Where to read more

| File | Read it |
| --- | --- |
| `CONTRIBUTING.md` | Before a commit or a pull request: branches, commit format, checks |
| `PRODUCT.md`, `DESIGN.md` | Before any decision the user sees <drop the row without a UI> |
| <more rows: architecture, glossary, ...> | <when to read it> |

## Commands

```sh
# build, test, lint, format, run: the exact commands, one comment each
```

## Before you finish

<The check that proves a change works (tests, lint, type check) and what else must be true: docs and changelog updated, no leftover debug code.>

## Code map

<One line per top-level folder or module: what lives there and what it must not depend on.>

## Where data lives

<Databases, files, caches, config, secrets: the path, who writes it, how long it lives.>

## Non-obvious decisions

<What looks wrong and is right, each with its reason. A reader who "fixes" it must find the reason here first.>

## Conventions

<Naming, errors, logging, tests: only what differs from the language default.>

## Releases and versions

<How a release is made, where the version is kept, the tag format.>
