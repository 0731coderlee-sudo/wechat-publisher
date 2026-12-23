# wechat-publisher

Markdown → 微信公众号草稿箱。OpenClaw skill，底层是 [wenyan-cli](https://github.com/caol64/wenyan-cli)。

```bash
npm i -g @wenyan-md/cli
export WECHAT_APP_ID=...
export WECHAT_APP_SECRET=...
./scripts/publish.sh example.md
./scripts/publish.sh article.md lapis solarized-light
```

公众号后台需要把运行机器的 IP 加进白名单。未设置环境变量时，`publish.sh` 会读 `~/.openclaw/workspace/TOOLS.md`，也可以 `source ./scripts/setup.sh`。

文章顶部需要：

```yaml
---
title: 标题
cover: ./assets/default-cover.jpg
---
```

默认主题 `lapis`，代码高亮 `solarized-light`。主题与排错见 [references/themes.md](references/themes.md)、[references/troubleshooting.md](references/troubleshooting.md)。

```text
scripts/                 publish.sh · setup.sh
references/              themes · troubleshooting
SKILL.md                 OpenClaw skill
example.md               示例文章
assets/default-cover.jpg 1080×864
wechat-publisher.skill   打包文件
```

MIT
