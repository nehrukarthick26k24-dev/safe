# Repository workflow

## `/commit` workflow

Use the single GitHub Copilot Agent Skill at
[`.github/skills/commit/SKILL.md`](../.github/skills/commit/SKILL.md). It is
available as `/commit` in GitHub Copilot Chat and is wired to OpenCode through
the root `opencode.json` and this repository's `setup/COMMIT_COMMAND.md`.

The first phase is a read-only audit. It lists paths and Git state without
displaying file contents, diffs, remote URLs, or keylogger log contents. It asks
“Commit these files?” before any write. Without explicit affirmative confirmation,
do not modify, stage, unstage, commit, or push anything.

After confirmation and a commit message, the existing workflow commits only
already-staged user changes, updates `CHANGELOG.md` with the progression entry,
creates a separate `docs(changelog): record progression for <hash>` commit, and
pushes both commits to `origin`. Never stage user files or force-push.

The changelog helper is
`.github/skills/commit/scripts/update_changelog.py`. Keylogger log contents must
not be accessed; report only whether a `.log` file exists and explicitly state
that its contents were not read.
