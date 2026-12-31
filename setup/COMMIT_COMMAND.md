Use the single repository skill at `.github/skills/commit/SKILL.md`.

Run its complete, read-only audit first and then ask exactly:

> Commit these files?

Do not modify, stage, unstage, commit, or push anything unless the user explicitly
confirms. After confirmation, use only already-staged user files, ask for the
commit message, add the separate progression entry to `CHANGELOG.md` using the
existing helper, and push both commits to `origin` as described by the skill.
