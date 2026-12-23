# wechat-publisher

This repository is a portable Agent Skill.

1. Read `SKILL.md` first.
2. Run commands from the skill root.
3. Use `./scripts/doctor.sh` before publishing.
4. Use `./scripts/publish.sh --render <file>` to preview.
5. Use `./scripts/publish.sh <file>` to push a draft.
6. Pass `--theme`, `--css`, `--highlight`, and `--no-mac-style` when the account already has a fixed layout.

Do not hardcode machine-specific paths. Load credentials from the environment, `.env`, `TOOLS.md`, or the wenyan credential store.
