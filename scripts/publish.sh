#!/usr/bin/env bash
# Publish Markdown to a WeChat Official Account draft box.
# Usage: ./scripts/publish.sh [--render] <markdown-file> [theme] [highlight]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

DEFAULT_THEME="${WECHAT_THEME:-lapis}"
DEFAULT_HIGHLIGHT="${WECHAT_HIGHLIGHT:-solarized-light}"
DEFAULT_CSS="${WECHAT_CSS:-}"
RENDER_ONLY=0
NO_MAC_STYLE=0
NO_FOOTNOTE=0
APP_ID="${WECHAT_PUBLISH_APP_ID:-}"

if [ "${WECHAT_NO_MAC_STYLE:-}" = "1" ] || [ "${WECHAT_NO_MAC_STYLE:-}" = "true" ]; then
    NO_MAC_STYLE=1
fi
if [ "${WECHAT_NO_FOOTNOTE:-}" = "1" ] || [ "${WECHAT_NO_FOOTNOTE:-}" = "true" ]; then
    NO_FOOTNOTE=1
fi

show_help() {
    cat <<EOF
Usage: $0 [--render] [options] <markdown-file> [theme] [highlight]

Examples:
  $0 article.md
  $0 article.md lapis
  $0 article.md lapis solarized-light
  $0 --render article.md
  $0 --render article.md --css ./theme.css --highlight github-dark --no-mac-style
  $0 article.md --theme geek --highlight github-dark --no-mac-style

Options:
  --render              Render HTML only. Does not need WeChat credentials.
  -t, --theme NAME      Wenyan theme name, including a registered custom theme.
  -c, --css PATH        Custom theme CSS file. Passed to wenyan as -c.
  --highlight NAME      Code highlight theme.
  --no-mac-style        Disable Mac-style code block chrome.
  --mac-style           Keep Mac-style code block chrome.
  --no-footnote         Do not convert links to footnotes.
  --app-id ID           Wenyan credential AppID when multiple accounts exist.
  -h, --help            Show this help.

Default theme: $DEFAULT_THEME
Default highlight: $DEFAULT_HIGHLIGHT
EOF
}

die() {
    echo "error: $*" >&2
    exit 1
}

THEME=""
HIGHLIGHT=""
CSS="$DEFAULT_CSS"
POSITIONAL=()

while [ "$#" -gt 0 ]; do
    case "$1" in
        -h|--help)
            show_help
            exit 0
            ;;
        --render)
            RENDER_ONLY=1
            shift
            ;;
        -t|--theme)
            [ "${2:-}" ] || die "missing value for $1"
            THEME="$2"
            shift 2
            ;;
        -c|--css)
            [ "${2:-}" ] || die "missing value for $1"
            CSS="$2"
            shift 2
            ;;
        --highlight)
            [ "${2:-}" ] || die "missing value for $1"
            HIGHLIGHT="$2"
            shift 2
            ;;
        --no-mac-style)
            NO_MAC_STYLE=1
            shift
            ;;
        --mac-style)
            NO_MAC_STYLE=0
            shift
            ;;
        --no-footnote)
            NO_FOOTNOTE=1
            shift
            ;;
        --app-id)
            [ "${2:-}" ] || die "missing value for $1"
            APP_ID="$2"
            shift 2
            ;;
        --)
            shift
            POSITIONAL+=("$@")
            break
            ;;
        -*)
            die "unknown option: $1"
            ;;
        *)
            POSITIONAL+=("$1")
            shift
            ;;
    esac
done

if [ "${#POSITIONAL[@]}" -eq 0 ]; then
    show_help
    exit 0
fi

FILE="${POSITIONAL[0]}"
if [ -z "$THEME" ]; then
    THEME="${POSITIONAL[1]:-$DEFAULT_THEME}"
fi
if [ -z "$HIGHLIGHT" ]; then
    HIGHLIGHT="${POSITIONAL[2]:-$DEFAULT_HIGHLIGHT}"
fi

[ -f "$FILE" ] || die "file not found: $FILE"
if [ -n "$CSS" ]; then
    [ -f "$CSS" ] || die "css file not found: $CSS"
fi

TITLE="$(wechat_frontmatter_value "$FILE" title)"
[ -n "$TITLE" ] || die "frontmatter title is required: $FILE"

CLI_ARGS=()
if [ "$RENDER_ONLY" -eq 1 ]; then
    CLI_ARGS+=(render)
else
    CLI_ARGS+=(publish)
fi
CLI_ARGS+=(-f "$FILE" -h "$HIGHLIGHT")
if [ -n "$CSS" ]; then
    CLI_ARGS+=(-c "$CSS")
else
    CLI_ARGS+=(-t "$THEME")
fi
if [ "$NO_MAC_STYLE" -eq 1 ]; then
    CLI_ARGS+=(--no-mac-style)
fi
if [ "$NO_FOOTNOTE" -eq 1 ]; then
    CLI_ARGS+=(--no-footnote)
fi
if [ -n "$APP_ID" ] && [ "$RENDER_ONLY" -eq 0 ]; then
    CLI_ARGS+=(--app-id "$APP_ID")
fi

if [ "$RENDER_ONLY" -eq 1 ]; then
    wechat_run_cli "${CLI_ARGS[@]}"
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
  wenyan credential store (~/.config/wenyan-md/credential.json)

Example:
  export WECHAT_APP_ID=your_app_id
  export WECHAT_APP_SECRET=your_app_secret
EOF
    exit 1
fi

echo "Publishing: $FILE"
if [ -n "$CSS" ]; then
    echo "CSS: $CSS"
else
    echo "Theme: $THEME"
fi
echo "Highlight: $HIGHLIGHT"
if [ "$NO_MAC_STYLE" -eq 1 ]; then
    echo "Mac style: off"
fi

wechat_run_cli "${CLI_ARGS[@]}"

echo "Published to the WeChat draft box: https://mp.weixin.qq.com/"
