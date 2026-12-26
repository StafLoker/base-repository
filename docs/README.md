# Docs

Templates of the documents every project should have, for a person or an agent to fill in.

## Files

- **`AGENTS.md`** — How the project is built and how to change it, for AI agents: commands, code map, where data lives, decisions that look wrong and are right
- **`PRODUCT.md`** — Who uses the product and why it exists: users, purpose, positioning, constraints, evidence
- **`DESIGN.md`** — The design system, in the [DESIGN.md format](https://github.com/google-labs-code/design.md): tokens in the front matter and eight fixed sections. Only for projects with an interface
- **`SECURITY.md`** — Supported versions, how to report a vulnerability, scope and what is not protected
- **`CONTRIBUTING.md`** — Languages, branches, commit format, pull requests, checks and releases
- **`CHANGELOG.md`** — The log for developers, in the Keep a Changelog format
- **`WHATS_NEW.md`** — The release notes for the people who use the software

## Usage

Copy a file to your project root and fill it in, or let `/old-man:init` do it from the code. Each file starts with a comment that says how to fill it and what does not belong there; delete the comment when done.

## Contents

- A hole is written `<like this>`. Where nothing in the project answers it, write `TODO(author): <what to confirm>`, so a search for `TODO` finds every open point.
- Documents for people are written in the language of the product; `AGENTS.md` in English.
- Which project kinds get which file is in [`manifest.yml`](../manifest.yml).
