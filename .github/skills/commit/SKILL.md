---
name: commit
description: Run the repository's read-only commit audit, then—with explicit user confirmation—commit already-staged changes, record the progression in CHANGELOG.md, and push to origin.
disable-model-invocation: true
---

# Commit Progression Changelog Builder

Use this skill only when the user explicitly invokes `/commit`. It is the single
repository commit skill and is also used by the root OpenCode `/commit` command.

## 1. Read-only audit

Before any write, staging, commit, or push:

1. List files (paths only) recursively inside `Source-Code/`, `apk/`, `assets/`,
   and `setup/`. Exclude any `.dart_tool/`, `build/`, or `.idea/` directory,
   `*.iml`, and `android/local.properties`. Do not print file contents. Redact
   paths that appear to disclose a secret (for example `.env`, credential,
   password, token, or secret filenames).
2. Check Flutter, Git, Python, ADB, and OpenCode installation. On Windows,
   verify each command with `Get-Command` and a successful `--version` call. If
   PowerShell blocks a command shim, retry it through `cmd.exe /c` before marking
   it missing;
   report each as `PASS` or `MISSING` without including version output or device
   identifiers. A command shim that fails to launch is `MISSING`. Check
   `opencode.json` parses and points to `.github/skills` and the `commit` command
   without printing configuration values.
3. Verify these paths and report `PASS` or `MISSING`:
   - `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md`
   - `.github/skills/commit/SKILL.md` (the active Copilot skill)
   - `setup/AGENTS.md`
   - `setup/COMMIT_COMMAND.md`
   - `opencode.json`
   - `setup/keylogger/Windows/logs/.gitkeep`
4. Report the current Git branch, whether the `origin` remote is configured
   (never print its URL), and separate lists of staged, unstaged, and untracked
   paths. Use path-only Git queries; redact sensitive-looking paths. Do not show
   diffs or file contents. For keylogger logs, show only whether at least one
   `.log` file exists; omit its filename from the report.
5. Present a complete, clearly labeled audit report, including empty file lists
   and missing checks. Then ask exactly: **Commit these files?**

The audit is strictly read-only. Never create, edit, stage, unstage, commit, or
push anything during the audit. Never read or reveal keylogger log contents;
report only whether a `.log` file exists and explicitly state that its contents
were not read.

## 2. Confirmation gate

Wait for an explicit affirmative answer to **Commit these files?** before any
write. A decline or ambiguous answer means stop without changes.

After confirmation:

- If there are no staged files, stop and ask the user to stage the intended files
  themselves. Never stage user files.
- If `CHANGELOG.md` is staged, stop and ask the user to unstage it themselves so
  it can remain a separate changelog commit. Never reset or alter the index.
- List staged paths and ask for the commit message. Wait for the user's message
  before committing.
- Do not include ignored machine-specific files or sensitive material. If a
  staged path appears sensitive, stop and ask the user to review it without
  displaying its contents.

## 3. Preserve the existing two-commit workflow

Once confirmation and a commit message are both present:

1. Review the staged change summary without printing file contents or secrets.
   Record the previous commit hashes and determine a concise 3–4-line
   Progression Summary.
2. Create the primary commit from the existing staged changes only:
   `git commit -m "<user commit message>"`.
3. Capture its short hash and the current IST timestamp.
4. Create a 3–4-line Keylogger Report based only on whether a `.log` file exists.
   Do not read, reconstruct, or compare log contents. State that contents were
   not read.
5. Run the existing helper from the repository root:

   ```powershell
   python .github/skills/commit/scripts/update_changelog.py `
     --changelog CHANGELOG.md `
     --from-git `
     --summary "<3-4 plain-English lines>" `
     --keylog-comparison "<3-4 privacy-safe lines>" `
     --auto-commit `
     --auto-push
   ```

   The helper preserves the existing `CHANGELOG.md` progression format, creates
   the separate `docs(changelog): record progression for <hash>` commit, and
   pushes to `origin`. Its staging of `CHANGELOG.md` is only for that separate
   changelog commit and happens only after the user has confirmed the workflow.
   Never force-push.
6. Report the primary and changelog commit hashes, push result, and the added
   changelog entry. Clearly surface any command failure; do not claim success if
   a step failed.
