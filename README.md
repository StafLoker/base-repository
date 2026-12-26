<div align="center">
   <h1><b>Base Repository</b></h1>
   <p><i>~ The files every repository starts with, set up by a person or by a coding agent ~</i></p>
</div>

<div align="center">
   <a href="https://github.com/StafLoker/base-repository/blob/main/LICENSE"><img src="https://img.shields.io/github/license/StafLoker/base-repository.svg?style=flat" alt="license"/></a>

   <p>Git and editor configuration, project documents, issue and pull request templates, CI workflows and pre-commit hooks for any project, on Gitea or GitHub. A script installs them for a person; the <code>/old-man:init</code> command fills them in for an agent, on a new repository or an existing one.</p>
</div>

# Features

- **Git:** a layered `.gitignore` (project, secrets, editors, macOS, Windows), `.gitattributes`, and pre-commit hooks that rewrite nothing: merge markers, large files, secrets (betterleaks) and Conventional Commits. Also a `.gitconfig` of the user, with one profile per kind of project, to copy by hand
- **Editor:** `.editorconfig`
- **Project documents:** templates of `AGENTS.md`, `PRODUCT.md`, `DESIGN.md`, `SECURITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md` and `WHATS_NEW.md`, with `TODO(author)` where the project has to answer
- **Forge:** issue and pull request templates, the scripts they call, and the workflows `ci`, `release` (a title, `## What's new`, then `## Changelog`) and `security` (secrets scan, vulnerable dependencies, and a weekly pull request that updates them, with a table of what was fixed and a changelog entry)
- **Four kinds of project:** solo, shared, company and open source each get only the files that fit them
- **Languages:** for Go, Python, Node, Rust and Android, a Makefile with the commands of the project (`make lint`, `make test`, ...), and the config of the formatter or linter for Python (ruff) and Node (oxfmt); for C and C++, formatting
- **Licenses:** MIT, Apache-2.0 and GPL-3.0
- **Existing repositories:** running it again adds what the kit learned since, and leaves what exists

# Installation

Copy this into your coding agent:

```text
Set up this repository with the base-repository kit. Run `/old-man:init`, show me the plan for approval before it writes anything, then check the result with `pre-commit run --all-files`.
```

`/old-man:init` comes with the [old-man](https://github.com/StafLoker/old-man) plugin. An agent without it can read and follow the playbook: https://raw.githubusercontent.com/StafLoker/old-man/main/commands/init.md

By hand, in the directory of your project (needs `curl` and [`yq`](https://github.com/mikefarah/yq)):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/StafLoker/base-repository/main/setup.sh)"
```

The script asks what kind of project it is, shows a menu (Basic, Standard or Custom), and downloads the files. Where a file exists it asks whether to replace, merge or skip.

To run it with a short command, install the `br-init` function once; it asks before writing to `~/.zshrc` or `~/.bashrc`:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/StafLoker/base-repository/main/setup.sh)" -- --alias
br-init   # in a new terminal
```

# Usage

## Kinds of project

[`manifest.yml`](manifest.yml) says which files each kind gets:

| Kind                                    | Gets                                                                                                                             |
| --------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `solo` (mine, or made once for someone) | Configuration, `AGENTS.md`, `PRODUCT.md`, changelog and release notes, issue templates, `ci`, `release` and `security` workflows |
| `shared` (with a colleague)             | `solo` plus `CONTRIBUTING.md` and the pull request template                                                                      |
| `company`                               | `shared` plus `SECURITY.md`. No license: the company sets its terms                                                              |
| `open` (open source)                    | Everything, with a license of your choice                                                                                        |

```bash
PROFILE=open bash setup.sh   # skip the question
```

## Menu and questions

The script asks, in this order, only what applies:

1. **Kind of project** (solo, shared, company, open, or 0 to exit). Skipped when `PROFILE` is set.
2. **Menu.** Skipped when the number is an argument: `setup.sh 2`.

   | Option      | Installs                                                                           |
   | ----------- | ---------------------------------------------------------------------------------- |
   | 1. Basic    | Git (`.gitignore`, `.gitattributes`, pre-commit) and editor configuration          |
   | 2. Standard | Basic, the project documents, the forge files, a license and the Makefile          |
   | 3. Custom   | Asks for each part: Git, editor, language, project documents, forge files, license |

3. **Questions of the parts you chose:**
   - Project documents: does the project have an interface? (adds `DESIGN.md`)
   - Forge files: Gitea, GitHub or skip
   - License, for an open source project only: which one, then your name and the year. The other kinds get no license
   - Standard and Custom: the language of the project, for its Makefile (Go, Python, Node, Rust, Android, C and C++, or none)
4. **A file that already exists:** replace it, merge (your lines go under `## Project ##`) or skip.

When the input ends before an answer (a pipe, an agent without a terminal), the script stops with an error.

# License

[MIT](LICENSE)
