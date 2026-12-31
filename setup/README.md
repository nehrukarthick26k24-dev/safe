# Project Template Setup

Reusable Flutter project template with a Copilot `/commit` skill, a Windows
keylogger, a changelog helper, and a ready-to-paste build prompt.

## Folder contract

| Folder | Purpose |
|---|---|
| `.github/skills/commit/` | The single active GitHub Copilot Agent Skill, invoked as `/commit`. |
| `setup/` | Commit instructions, keylogger source and logs, and setup scripts. |
| `apk/` | Release APKs copied here after `flutter build apk --release`. |
| `assets/` | Screenshots for README, changelog, and store listings. |
| `Source-Code/` | Flutter application; run Flutter commands from this folder. |

## Quick start

1. Copy the project folders into the new repository.
2. Fill in the app name, statement, and outcome in `PROMPT.md`.
3. Use the prompt to scaffold and verify the app. Invoke `/commit` for commit
   checkpoints.

## The `/commit` skill

The only active skill is `.github/skills/commit/SKILL.md`, using GitHub Copilot's
Agent Skills format. Type `/commit` in GitHub Copilot Chat to invoke it. It runs
a read-only audit first, reports the requested file paths and Git/tool state,
then asks **“Commit these files?”** before any write.

After explicit confirmation and a commit message, the workflow commits only
already-staged user changes, adds a separate progression commit for
`CHANGELOG.md`, and pushes both commits to `origin`. It never displays secrets or
keylogger log contents. The existing helper is bundled at
`.github/skills/commit/scripts/update_changelog.py`.

The root `opencode.json` points OpenCode to the same skill and defines its
`/commit` command through `setup/COMMIT_COMMAND.md`.

## The keylogger

`setup/keylogger/Windows/klog_main.cpp` is source for a low-level Windows
keyboard hook. Its scripts build, run, and check the logger:

```powershell
cd setup\keylogger\Windows
.\build.ps1
.\run.ps1
.\check.ps1
```

Logs are stored in `setup/keylogger/Windows/logs/`. The commit workflow reports
only whether a `.log` file exists and never reads or displays its contents.

## Root `.gitignore`

`*.log` is ignored so session logs stay local;
`setup/keylogger/Windows/logs/.gitkeep` keeps the directory in the repository.
`android/local.properties` is machine-specific and ignored.
