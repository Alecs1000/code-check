# code-check

One Claude Code command that runs two reviews on the same target and merges them into a single numbered report in plain English:

- **Correctness**: [ponytail](https://github.com/DietrichGebert/ponytail) review/audit: bugs, security, behaviour under load, missing tests, unneeded code.
- **Structure**: Cursor's [thermo-nuclear code quality review](https://github.com/cursor/plugins/tree/main/cursor-team-kit/skills/thermo-nuclear-code-quality-review).
- **Optional deep pass**: pieces of [pstack](https://github.com/cursor/plugins/tree/main/pstack): adversary agents that prove findings by running code, plus a blast-radius check.

Nothing loads until you type the command: zero cost in other sessions.

## Install

```
/plugin marketplace add Alecs1000/code-check
/plugin install code-check@code-check
```

## Usage

```
/code-check [target] [deep] [--fix] [--comments]
```

| Target | Reviews |
|---|---|
| *(none)* | Uncommitted changes; if none, the last commit |
| `staged` | Staged changes |
| `branch` | Everything since the merge base with main/master |
| PR URL | The PR diff (needs `gh`) |
| a path | That file or folder |
| `audit [folder]` | The whole repo, or one folder |

| Flag | Effect | Cost |
|---|---|---|
| `deep` | Two agents try to break the change and must prove each finding by running something; then a blast-radius check | High (starts agents) |
| `--fix` | Applies **Must fix** items only, then runs tests/linters | Edits files |
| `--comments` | An agent lists comments to delete; nothing is deleted until you approve | One agent |

Output: findings grouped **Must fix / Should fix / Nice to have**, numbered, each with `file:line`. Reply with numbers, e.g. "fix 1 and 3".

## Full pstack for one session

`/code-check` ships only the pstack pieces it needs. For the whole pstack plugin in a single session, without installing it:

```
git clone https://github.com/cursor/plugins
claude --plugin-dir plugins/harness/pstack/claude-code
```

Don't run pstack's `setup-pstack` unless you want it everywhere: it writes `~/.claude/rules/pstack-models.md`, which loads into every session.

## Upstream updates

`skills/code-check/vendor/` holds copies of the upstream files, pinned to the commits in `vendor/SOURCES.txt`. A weekly GitHub Action (`.github/workflows/sync-upstream.yml`) fetches the latest versions and opens a pull request when something changed. It never merges by itself: the files are instructions Claude follows, so a human reads the diff first. Run it any time from the Actions tab, or locally with `bash scripts/sync-upstream.sh`.

## Licenses

This repo: MIT. Vendored files keep their upstream MIT licenses (`vendor/*/LICENSE`).
