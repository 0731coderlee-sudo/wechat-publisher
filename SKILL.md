---
name: wechat-publisher
description: Publish a Markdown article to a WeChat Official Account draft box. Use when the user asks to publish, upload, or push Markdown to WeChat, 微信公众号, 公众号, or 草稿箱.
license: MIT
compatibility: Requires bash, Node.js, network access to api.weixin.qq.com, and WeChat Official Account credentials. Works with any agent that can read SKILL.md and run shell commands.
version: 1.1.0
author: 0731coderlee-sudo
metadata:
  author: 0731coderlee-sudo
  version: "1.1.0"
  hermes:
    tags: [WeChat, Markdown, Publishing]
    category: productivity
    requires_toolsets: [terminal]
  openclaw:
    emoji: "📱"
    homepage: https://github.com/0731coderlee-sudo/wechat-publisher
    primaryEnv: WECHAT_APP_ID
    envVars:
      - name: WECHAT_APP_ID
        required: true
        description: WeChat Official Account AppID
      - name: WECHAT_APP_SECRET
        required: true
        description: WeChat Official Account AppSecret
    install:
      - kind: node
        package: "@wenyan-md/cli"
        bins: [wenyan]
required_environment_variables:
  - name: WECHAT_APP_ID
    prompt: WeChat Official Account AppID
    help: https://mp.weixin.qq.com/
    required_for: Publishing to the WeChat draft box
  - name: WECHAT_APP_SECRET
    prompt: WeChat Official Account AppSecret
    help: https://mp.weixin.qq.com/
    required_for: Publishing to the WeChat draft box
---

# wechat-publisher

把 Markdown 发布到微信公众号草稿箱。底层调用 [wenyan-cli](https://github.com/caol64/wenyan-cli)。任意能读 `SKILL.md` 并执行 shell 的 Agent 都可以用，包括 Hermes、Claude、ChatGPT、Cursor、OpenClaw。

## When to Use

- 用户要把一篇 Markdown 发到微信公众号或草稿箱
- 用户给出 `.md` 路径，要求排版、上传图片并推送

不要用于：直接群发、改已发布文章、非微信平台发布。

## Prerequisites

1. Node.js 可用。`wenyan` 不在 PATH 时，脚本会走 `npx --yes @wenyan-md/cli`。
2. 发布需要凭证，按这个顺序读取：
   - 环境变量 `WECHAT_APP_ID`、`WECHAT_APP_SECRET`
   - `WECHAT_ENV_FILE` 指向的 `.env`
   - skill 根目录或当前目录的 `.env`
   - `~/.wechat-publisher.env`
   - `WECHAT_TOOLS_MD`、skill 根目录或当前目录的 `TOOLS.md`
   - OpenClaw 兼容路径 `~/.openclaw/workspace/TOOLS.md`
3. 公众号后台已把当前机器公网 IP 加进白名单。
4. Markdown 顶部有 frontmatter，且包含 `title`。`cover` 建议提供，可用 `assets/default-cover.jpg`。

凭证示例：

```bash
export WECHAT_APP_ID=your_app_id
export WECHAT_APP_SECRET=your_app_secret
```

## How to Run

在 skill 根目录执行。路径一律相对 skill 根目录，不要写死本机绝对路径。

```bash
./scripts/doctor.sh
./scripts/publish.sh --render example.md
./scripts/publish.sh example.md
./scripts/publish.sh article.md lapis solarized-light
```

`--render` 只出 HTML，不需要公众号凭证。

## Quick Reference

| 动作 | 命令 |
| --- | --- |
| 环境检查 | `./scripts/doctor.sh` |
| 本地预览 | `./scripts/publish.sh --render article.md` |
| 发布草稿 | `./scripts/publish.sh article.md` |
| 指定主题 | `./scripts/publish.sh article.md lapis solarized-light` |
| 加载凭证 | `source ./scripts/setup.sh` |

默认主题 `lapis`，默认高亮 `solarized-light`。更多主题见 [references/themes.md](references/themes.md)。

## Procedure

1. 确认目标 Markdown 路径。没有文件就先向用户要路径或正文。
2. 检查 frontmatter。缺 `title` 就补上；缺 `cover` 时优先写入 `assets/default-cover.jpg` 或用户给的封面。
3. 运行 `./scripts/doctor.sh`。缺 Node 或 CLI 时先安装依赖。
4. 用户只要看排版时，运行 `./scripts/publish.sh --render <file>`。
5. 用户要发布时，确认凭证已加载，再运行 `./scripts/publish.sh <file> [theme] [highlight]`。
6. 成功后告诉用户文章在草稿箱，需要到 https://mp.weixin.qq.com/ 审核发布。

文章模板：

```markdown
---
title: 文章标题
cover: ./assets/default-cover.jpg
---

# 正文
```

相对路径的封面从 Markdown 文件所在目录计算。示例见 [example.md](example.md)。

## Pitfalls

- 当前 `wenyan publish` 缺 `title` 会报 `未能找到文章标题`。
- 发布成功只表示进入草稿箱，不会自动群发。
- `invalid appid`、IP 白名单、凭证错误见 [references/troubleshooting.md](references/troubleshooting.md)。
- 不要把 AppSecret 写进文章、日志或回复。
- 不要假设某个 Agent 的专属目录；先定位本 skill 的根目录再执行脚本。

## Verification

- `./scripts/doctor.sh` 输出 `doctor passed`
- `--render` 生成含正文的 HTML
- 真正发布后，命令成功退出，并提示草稿箱地址
