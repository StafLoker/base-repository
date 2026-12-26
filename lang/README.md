# Languages

Files that depend on the language of the project: a `Makefile` with the commands of its toolchain under short names, and the config of its formatter or linter. `setup.sh` and `/old-man:init` install the ones of the language the person picks.

## Folders

| Folder | Toolchain | Targets | Config |
| --- | --- | --- | --- |
| `go/` | `go`, `golangci-lint` | `lint` `format` `format-check` `test` | |
| `python/` | `uv`, `ruff`, `pytest` | `lint` `lint-fix` `format` `format-check` `test` | `ruff.toml` |
| `node/` | `pnpm`, [oxfmt](https://oxc.rs/docs/guide/usage/formatter) | `lint` `format` `format-check` `type-check` `test` | `.oxfmtrc.json` |
| `rust/` | `cargo`, `clippy` | `lint` `format` `format-check` `test` | |
| `android/` | Gradle | `lint` `test` | |
| `c-family/` | `clang-format` | `format` `format-check` | `.clang-format` (own README) |

The names are the same in every language, as the commands of the CI, the pre-commit hooks and `AGENTS.md`. There is no `build`, `install` or `release` target: they depend on the project.

## Usage

Copy the `Makefile` to the project root and delete the targets it does not have. In a project with two languages, merge the two: one target per name, calling both. A project that already has a `Makefile` keeps its targets and adds the missing names above.

## Config files

- **`python/ruff.toml`** is the config of ruff, for the lint and the format: line 120, double quotes, the rules `E W F I N UP B C4 SIM RET ARG`, blind `except`, `try`-`except`-`pass`, too many returns (`PLR0911`), too many arguments (`PLR0913`, more than 6) and `global`. Change `target-version` to the Python of the project. A project that keeps its ruff settings in `pyproject.toml` merges them there and drops this file.
- **`node/.oxfmtrc.json`** is the config of oxfmt: no semicolons, single quotes, 100 columns, and it leaves the `.md` files alone, so the project documents keep their `TODO(author)` markers. `printWidth` and the quotes are a preference: change them in the file. The `lint` and `type-check` targets call the scripts of the same name in `package.json`, which the project defines.

## Not here

The steps of the CI and of the weekly security update: they depend on what the project needs, and the agent writes them in the workflows from the project's toolchain.

A language that is not here follows the same shape: a `Makefile` with the targets above, using the commands of its toolchain.
