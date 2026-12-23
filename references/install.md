# 安装到各类 Agent

本仓库本身就是 skill 目录，根上有 `SKILL.md`。把它放到对应 Agent 的 skills 目录即可。

通用做法：

```bash
git clone https://github.com/0731coderlee-sudo/wechat-publisher.git
```

| Agent | 放置位置 |
| --- | --- |
| Cursor | `.cursor/skills/wechat-publisher/` 或 `~/.cursor/skills/wechat-publisher/` |
| Claude | `.claude/skills/wechat-publisher/` 或 `~/.claude/skills/wechat-publisher/` |
| ChatGPT / Codex | 作为 skill 目录安装，或按产品说明上传 `SKILL.md` |
| Hermes | 放到 Hermes 的 skills 目录，保持文件夹名为 `wechat-publisher` |
| OpenClaw | 放到 OpenClaw workspace 的 skill 目录 |
| 其他 Agent | 让 Agent 读取本仓库的 `SKILL.md`，并允许执行 `scripts/` |

也可以解压打包文件：

```bash
curl -LO https://github.com/0731coderlee-sudo/wechat-publisher/raw/main/wechat-publisher.skill
unzip wechat-publisher.skill
```

安装后在 skill 根目录运行：

```bash
./scripts/doctor.sh
```
