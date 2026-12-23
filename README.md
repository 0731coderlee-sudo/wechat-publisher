# wechat-publisher

Markdown → 微信公众号草稿箱。通用 Agent Skill，底层是 [wenyan-cli](https://github.com/caol64/wenyan-cli)。

任意能读 `SKILL.md` 并执行 shell 的 Agent 都能用，包括 Hermes、Claude、ChatGPT、Cursor、OpenClaw。

```bash
export WECHAT_APP_ID=...
export WECHAT_APP_SECRET=...
./scripts/doctor.sh
./scripts/publish.sh --render example.md
./scripts/publish.sh example.md
```

文章顶部需要 `title`，建议同时给 `cover`。安装位置见 [references/install.md](references/install.md)。

```text
SKILL.md                 Agent Skills 说明
AGENTS.md                给 Agent 的入口
scripts/                 doctor · publish · setup
references/              install · themes · troubleshooting
assets/default-cover.jpg 默认封面
```

MIT
