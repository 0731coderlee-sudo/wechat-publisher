#!/usr/bin/env bash
# Load WeChat credentials into the current shell.
# Usage: source ./scripts/setup.sh

_WECHAT_SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$_WECHAT_SETUP_DIR/common.sh"

wechat_load_credentials

if ! wechat_have_credentials; then
    echo "WECHAT_APP_ID / WECHAT_APP_SECRET not found."
    echo "Set env vars, or create .env / TOOLS.md with:"
    echo "  WECHAT_APP_ID=your_app_id"
    echo "  WECHAT_APP_SECRET=your_app_secret"
    return 1 2>/dev/null || exit 1
fi

echo "WeChat credentials loaded."
echo "  WECHAT_APP_ID=${WECHAT_APP_ID:0:6}..."
echo "  WECHAT_APP_SECRET=******"
