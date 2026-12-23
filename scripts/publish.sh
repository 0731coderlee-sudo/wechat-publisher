#!/usr/bin/env bash
# Publish Markdown to a WeChat Official Account draft box.
# Usage: ./scripts/publish.sh [--render] <markdown-file> [theme] [highlight]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

DEFAULT_THEME="lapis"
DEFAULT_HIGHLIGHT="solarized-light"
RENDER_ONLY=0

show_help() {
    cat <<EOF
Usage: $0 [--render] <markdown-file> [theme] [highlight]

Examples:
  $0 article.md
  $0 article.md lapis
  $0 article.md lapis solarized-light
  $0 --render article.md

Options:
  --render    Render HTML only. Does not need WeChat credentials.
  -h, --help  Show this help.

Default theme: $DEFAULT_THEME
Default highlight: $DEFAULT_HIGHLIGHT
EOF
}

die() {
    echo "error: $*" >&2
    exit 1
}

ARGS=()
for arg in "$@"; do
    case "$arg" in
        -h|--help)
            show_help
            exit 0
            ;;
        --render)
            RENDER_ONLY=1
            ;;
        *)
            ARGS+=("$arg")
            ;;
    esac
done

if [ "${#ARGS[@]}" -eq 0 ]; then
    show_help
    exit 0
fi

FILE="${ARGS[0]}"
THEME="${ARGS[1]:-$DEFAULT_THEME}"
HIGHLIGHT="${ARGS[2]:-$DEFAULT_HIGHLIGHT}"

[ -f "$FILE" ] || die "file not found: $FILE"

TITLE="$(wechat_frontmatter_value "$FILE" title)"
[ -n "$TITLE" ] || die "frontmatter title is required: $FILE"

if [ "$RENDER_ONLY" -eq 1 ]; then
    wechat_run_cli render -f "$FILE" -t "$THEME" -h "$HIGHLIGHT"
    exit 0
fi

wechat_load_credentials
if ! wechat_have_credentials; then
    cat >&2 <<'EOF'
error: WECHAT_APP_ID / WECHAT_APP_SECRET are not set.

Set them in the environment, or put them in one of:
  ./.env
  <skill-root>/.env
  ~/.wechat-publisher.env
  ./TOOLS.md
  ~/.openclaw/workspace/TOOLS.md

Example:
  export WECHAT_APP_ID=your_app_id
  export WECHAT_APP_SECRET=your_app_secret
EOF
    exit 1
fi

echo "Publishing: $FILE"
echo "Theme: $THEME"
echo "Highlight: $HIGHLIGHT"

wechat_run_cli publish -f "$FILE" -t "$THEME" -h "$HIGHLIGHT"

echo "Published to the WeChat draft box: https://mp.weixin.qq.com/"
