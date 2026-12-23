# wechat-publisher

This repository is a portable Agent Skill.

1. Read `SKILL.md` first.
2. Run commands from the skill root.
3. Use `./scripts/doctor.sh` before publishing.
4. Use `./scripts/publish.sh --render <file>` to preview.
5. Use `./scripts/publish.sh <file>` to push a draft.

Do not hardcode machine-specific paths. Load credentials from the environment, `.env`, or `TOOLS.md`.
