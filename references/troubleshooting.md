# 故障排查

先在 skill 根目录运行：

```bash
./scripts/doctor.sh
./scripts/publish.sh --render example.md
```

## 1. 缺少 title

`wenyan publish` 需要 frontmatter 里的 `title`。缺了会报：`未能找到文章标题`。

```markdown
---
title: 文章标题
cover: ./assets/default-cover.jpg
---
```

`cover` 建议保留。微信草稿通常需要封面。

## 2. 缺少凭证

报错里出现 `WECHAT_APP_ID` / `WECHAT_APP_SECRET`，或 `未找到公众号凭据`。

```bash
export WECHAT_APP_ID=your_app_id
export WECHAT_APP_SECRET=your_app_secret
```

也可以写到 `.env`、`~/.wechat-publisher.env` 或 `TOOLS.md`。OpenClaw 仍可读 `~/.openclaw/workspace/TOOLS.md`。

## 3. IP 不在白名单

获取公网 IP：`curl ifconfig.me`  
到 https://mp.weixin.qq.com/ 的开发配置里加入该 IP。

## 4. wenyan-cli 不可用

```bash
npm install -g @wenyan-md/cli
```

没有全局安装时，脚本会尝试 `npx --yes @wenyan-md/cli`。

## 5. 凭证无效

`invalid appid` 表示 AppID / AppSecret 不对。到公众号后台重新核对。

## 6. 发布成功但前台看不到

文章在草稿箱，需要登录后台审核发布。

## 7. 调试

```bash
./scripts/publish.sh --help
wenyan publish --help
```
