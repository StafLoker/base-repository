# Git

Git configuration: the files of a project (ignored files, attributes, hooks) and, in `os/`, the one of the user.

## Files

- **`.gitignore`** — File patterns to ignore (macOS, Windows, editors, secrets), and an empty `## Project ##` section for the languages of the project
- **`.pre-commit-config.yaml`** — Hooks run before each commit: merge markers, large files, secrets (betterleaks, on the staged changes) and the Conventional Commits format. None of them rewrites files, so it is safe on an old repository. The project's own lint and test hooks go in its `local` section.
- **`.gitattributes`** — Line ending normalization and text file configuration
- **`os/`** — The Git configuration of the user, not of a project: `.gitconfig` with one profile per kind of project (own README)

## Usage

Copy these files to your project root.

## Contents

### .gitignore
Includes common patterns for:
- macOS system files (.DS_Store, etc.)
- Windows system files (Thumbs.db, etc.)
- Editors (VS Code, JetBrains, Sublime Text, Vim, Emacs)
- Secrets (`.env`, keys, keystores); commit a `.env.template` instead
- The order is Project, Secrets, Editors, macOS, Windows, so the part you write is first

Add project-specific patterns in the `## Project ##` section.

### .pre-commit-config.yaml
Hooks that do not rewrite files: merge markers, large files (500 KB), secrets (betterleaks, on the staged changes) and Conventional Commits. Install them once per clone with `pre-commit install`; the project's own lint and test hooks go in the `local` section.

### .gitattributes
Configures:
- Automatic line ending normalization (LF in repository)
- Specific line endings for scripts (.sh → LF, .bat/.cmd → CRLF)
