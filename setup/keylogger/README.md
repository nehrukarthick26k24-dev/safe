# Keylogger Logs Directory

Store session `.log` files inside `setup/keylogger/Windows/logs/` (for example, `2026-12-10__14-05-33.log`).

The `/commit` skill (`.github/skills/commit/SKILL.md`) checks whether a `.log` file exists and
reports only that status in `CHANGELOG.md`. It never reads or displays log contents,
which may contain sensitive keystrokes.

## Scripts (in `Windows/`)

| Script | What it does |
|---|---|
| `build.ps1` | Compiles `klog_main.cpp` → `klog.exe` with MSVC (`cl.exe`). Reports clearly if no C++ toolchain is installed. |
| `run.ps1` | Starts `klog.exe` with the correct working directory (`logs/` is relative). `-Hidden` hides the console. |
| `check.ps1` | Read-only status report: `BUILT`, `RUNNING`, `LOGGING`, plus the newest log file. `-Start` launches it if stopped. |

`klog_main.cpp` is source only. Without Visual Studio Build Tools ("Desktop development with
C++" workload) there is no `klog.exe`, so the Keylogger Report will say no log was recorded.
