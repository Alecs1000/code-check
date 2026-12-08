---
name: code-check
description: Code review + cleanup in one pass. ponytail (bugs, security, load, tests, lean) + thermo-nuclear (structure). `deep` adds proof-by-run adversaries and blast radius. Usage /code-check [target|audit] [deep] [--fix] [--comments].
argument-hint: "[uncommitted|staged|branch|<PR url>|<path>|audit] [deep] [--fix] [--comments]"
disable-model-invocation: true
---

# /code-check

Sources live in `vendor/` next to this SKILL.md. `$V` below means the absolute path of that folder: this skill's base directory + `/vendor`. Quote it (paths may contain spaces). Read vendored files with the Read tool, never the Skill tool. Upstream commits are in `$V/SOURCES.txt`.

This skill is active only for this command. Do not keep any reviewer's rules on for the rest of the session.

## 0. Parse args and pick the target

- Target (first non-flag arg):
  - none: uncommitted changes (`git diff HEAD`); if clean, the last commit.
  - `staged`, `branch` (diff from merge base with main/master), a PR URL (`gh pr diff`), or a path.
  - `audit`: the whole repo (or the named folder after it).
- Not a git repo: the target must be a path. If none given, ask which files.
- Flags: `deep`, `--fix`, `--comments`. Anything else: ask.
- State in one line: target, mode, flags.

## 1. Ponytail pass (correctness)

Read and follow, as a report only:
- diff target: `$V/ponytail/skills/ponytail-review/SKILL.md`
- `audit`: `$V/ponytail/skills/ponytail-audit/SKILL.md`

Keep its findings internally; don't print yet.

## 2. Thermo-nuclear pass (structure)

Read `$V/thermo/SKILL.md` and apply its review to the same target. For `audit`, focus on the largest and most-changed files (`git log --format= --name-only | sort | uniq -c | sort -rn | head`).

Report only. Keep findings internally.

## 3. Deep pass (only with `deep`)

Costly: spawns agents. Do not run without the flag. The vendored pstack files reference pstack skills we don't ship (`arena`, `unslop`, `in-your-own-words`, `why`); use the inline version below instead.

**a. Interrogate.** State the change's intent in 2 sentences (from the user, commits, PR text). Spawn 2 `general-purpose` agents in parallel, each with `isolation: "worktree"` (copy uncommitted changes in), the scope, the intent, and this brief:

> Break this change. Prove each finding with a run against the real code, such as a failing test, a repro script, or command output that shows the wrong behavior. For a design or plan, run a prototype or probe the current tree. Keep repros in your own worktree. Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run. That covers style, naming, structure, and risks that need a future change to matter. No findings is a valid result.

Also give each one the top 3 Must-fix candidates from steps 1–2 to try to prove or refute. Then re-run every reported command yourself. Keep only findings whose output shows the failure. Merge findings with one root cause.

**b. Blast radius.** Read `$V/pstack/skills/blast-radius/SKILL.md`. Follow steps 1–5. Skip step 6 (arena) and the `unslop` line. Prove the one safety fact with a script you actually run, or mark it unproven.

## 4. Merge

Combine all findings. De-duplicate (same root cause = one finding, keep the best case).

Conflict rule: ponytail says no new abstractions and split by job only; thermo pushes extraction and the 1k-line rule. A thermo finding survives only if its fix deletes code, branches or concepts, or the file actually crosses 1000 lines because of this change. Otherwise drop it.

Severity check before printing: a wrong result, crash, corrupted data or state, or a security hole on reachable code is **Must fix**, never Should/Nice. The verdict follows from Must fix only.

Use ponytail-review's output format (numbered, four parts each, plain English):
- **Must fix** / **Should fix** / **Nice to have**, each with `file:line`.
- Deep findings carry `Proven:` with the command and its output.
- End with `Verdict:`, `Lean: -N lines possible` if any, `Not checked:`.

## 5. Fix (only with `--fix`)

- Without `--fix`: stop after the report. The user can say "fix 1 and 3". If the reply doesn't name numbers ("apply both", "fix those"), restate the exact numbers you will apply and wait for a yes.
- With `--fix`: apply the Must-fix items only, following the rules in `$V/ponytail/AGENTS.md` (smallest complete change; ignore its session-wide "lazy mode" framing). Then run the project's tests/linters if they exist and report pass/fail with output. Ask before touching Should/Nice items.

## 6. Comment cleanup (only with `--comments`)

Spawn one `general-purpose` agent with the full text of `$V/pstack/agents/comment-sicko.md` as its brief, plus the scope. Tell it: report only, edit nothing. Show its kill list. Delete the comments only after the user approves.
