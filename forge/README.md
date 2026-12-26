# Forge

Issue and pull request templates, the workflows, and the scripts they call, for Gitea and GitHub. Gitea Actions reads the GitHub format, so the two share one folder.

## Files

| In the kit                       | Installed as                                                          | What it is                                                                                                                        |
| -------------------------------- | --------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `MERGE_PULL_REQUEST_TEMPLATE.md` | `.gitea/PULL_REQUEST_TEMPLATE.md`, `.github/PULL_REQUEST_TEMPLATE.md` | What changed and why, related issues, type of change                                                                              |
| `github-based/ISSUE_TEMPLATE/`   | `.gitea/ISSUE_TEMPLATE/`, `.github/ISSUE_TEMPLATE/`                   | Issue forms: `bug_report.yaml`, `requirement.yaml` (type: functional, non-functional or UI/UX; MoSCoW priority) and `config.yaml` |
| `github-based/gitea/workflows/`  | `.gitea/workflows/`                                                   | The three workflows for Gitea                                                                                                     |
| `github-based/github/workflows/` | `.github/workflows/`                                                  | The same three for GitHub                                                                                                         |
| `scripts/`                       | `scripts/`                                                            | What the workflows call                                                                                                           |

The workflows:

- **`ci.yaml`** — Runs on pull requests and pushes; the release workflow calls it first
- **`release.yaml`** — On a `v*.*.*` tag: the release page with a title, `## What's new` from `WHATS_NEW.md` and `## Changelog` from `CHANGELOG.md`
- **`security.yaml`** — A secrets scan (betterleaks, the whole history) on every run. Vulnerable dependencies (osv-scanner) are reported on pull requests and pushes, and fixed by a weekly pull request: a table of what was fixed and what was not, the fixed ones added to `CHANGELOG.md`, one sentence for the users added to `WHATS_NEW.md` if it exists, and the labels `bot` and `security-update` (GitHub)

The scripts (POSIX `sh`, except `security-report.py`):

| Script                | What it does                                                                                                           | Used by                                       |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| `osv-scanner.sh`      | Runs osv-scanner of a pinned version                                                                                   | `security.yaml`                               |
| `security-report.py`  | Writes the pull request body of the weekly security update from two osv-scanner reports (needs `python3`)              | `security.yaml`                               |
| `gitea-pr-open.sh`    | Commits the changes, pushes a branch and opens a Gitea pull request, or updates the open one (needs `git`, `curl`, `jq`) | `security.yaml` of Gitea, which has no action for it |
| `release-notes.sh`    | Prints the notes of one version from `CHANGELOG.md` or `WHATS_NEW.md`                                                  | `release-body.sh`                             |
| `release-body.sh`     | Prints the body of a release: the title, `WHATS_NEW.md` and `CHANGELOG.md` for the version of the tag                  | `release.yaml`                                |

## Usage

Copy the templates and the workflows of your forge to `.gitea/` or `.github/`, and the scripts to `scripts/`; `setup.sh` and `/old-man:init` do it. The templates are in English: translate them to the language of the project's documents.

```bash
scripts/release-notes.sh CHANGELOG.md 1.2.0          # the section of 1.2.0
scripts/release-notes.sh WHATS_NEW.md 1.2.0 5000     # and fail if it is over 5000 characters
scripts/release-body.sh "My app" v1.2.0 > release_body.md  # title, what is new, changelog
scripts/osv-scanner.sh scan source --recursive .     # scan the lockfiles for known vulnerabilities
TOKEN=... API=https://gitea.example/api/v1/repos/o/r scripts/gitea-pr-open.sh bot/update main "Title" body.md "chore: update"
scripts/security-report.py before.json after.json body.md --changelog CHANGELOG.md \
  --whats-new WHATS_NEW.md --whats-new-text "Improved app security and stability ..."   # after.json: osv-scanner --all-packages
```

## Contents

The workflows are skeletons. Each has a `TODO(author)` where the project's own steps go:

- `ci.yaml` — the steps of the project's language: set it up, then the same commands as the pre-commit hooks and the `Makefile`
- `release.yaml` — building and publishing what the project ships, and a length limit for the notes if a store has one
- `security.yaml` — the commands that update a vulnerable dependency, the checks of the update, and the sentence added to `WHATS_NEW.md`
- `requirement.yaml` — delete the `UI/UX` type if the project has no user interface

Secrets and settings they use:

- `REGISTRY_TOKEN` — the Gitea release (`release.yaml`)
- `SECURITY_PR_TOKEN` — a token that can write the repository and its pull requests.
  - GitHub: without it the weekly pull request opens, but one made with the default token starts no CI. Use a PAT or a GitHub App token. The repository must allow Actions to create pull requests (Settings > Actions > General > Workflow permissions)
  - Gitea: without it the pull request opens, but Gitea starts no workflow for what the job token does, so the checks do not run on it. Use a token of a user that can write the repository. Checked in the source of Gitea 28.5
- The branches (`main` in the templates) are the project's real ones

`github.*` is used in both forges: Gitea Actions accept it, and `actionlint` knows it.

### Scripts

- **`release-notes.sh`** takes the section under `## X.Y.Z` or `## [X.Y.Z] - date`, up to the next `## `. Exit 1: the section is missing or empty. Exit 2: it is longer than the limit (the third argument, for a store with a maximum).
- **`osv-scanner.sh`** downloads the binary once, checks it against the checksum its release publishes, and keeps it in `~/.cache/osv-scanner/`. Works on Linux and macOS. `OSV_SCANNER_VERSION` overrides the pinned version.
- **`gitea-pr-open.sh`** does what the GitHub action does: it commits the changes of the working tree to the branch, force-pushes it, and looks for a pull request of the branch into the base. An open one gets the new title and body; otherwise a new one is opened. Exit 1: the lookup failed (a token without access, a wrong `API`); it prints the HTTP code.
- **`security-report.py`** reads the audit before the update and the one after it, which is made with `--all-packages` so that every installed package is listed. One row per installed package:
  - **Pull request body:** a table of the packages fixed (dependency, highest severity from the CVSS score, previous version, new version, advisories with their link). If something is left, a second table "Not fixed" with the installed version and the versions that fix it.
  - **`CHANGELOG.md`:** one line per package whose version changed, under `### Security` of `## [Unreleased]`: `` - `minimist` 1.2.0 → 1.2.6 ``.
  - **`WHATS_NEW.md`:** if the file exists and something was fixed, one sentence for the people who use the software goes under `## [Unreleased]` (created if missing), once: a second weekly run does not repeat it. The workflow holds the sentence, in the language of the file and in the voice of its other entries. Renaming `## [Unreleased]` to the version at release time is the author's step, in both files.
  - **Monorepo:** the tables have no Ecosystem column, because a project with one ecosystem would repeat the same value on every row. In a monorepo with several ecosystems (npm and PyPI, say), add the column after Dependency in both tables, with `r.ecosystem`: the same name can be two different packages. The script already keeps the ecosystem of each row.
  - **Output:** `fixed=N` and `unfixed=N` (packages), printed and appended to `$GITHUB_OUTPUT`. The workflow uses them in the title and to fail the run.
