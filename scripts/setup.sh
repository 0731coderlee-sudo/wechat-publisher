#!/usr/bin/env bash
# Load WeChat credentials into the current shell.
# Usage: source ./scripts/setup.sh

_WECHAT_SETUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$_WECHAT_SETUP_DIR/common.sh"

wechat_load_credentials

if wechat_have_env_credentials; then
    echo "WeChat credentials loaded."
    return 0 2>/dev/null || exit 0
fi

if wechat_have_wenyan_credentials; then
    echo "Wenyan credential store is available."
    return 0 2>/dev/null || exit 0
fi

echo "WECHAT_APP_ID / WECHAT_APP_SECRET not found."
echo "Set env vars, create .env / TOOLS.md, or run: wenyan credential -s"
echo "  WECHAT_APP_ID=your_app_id"
echo "  WECHAT_APP_SECRET=your_app_secret"
return 1 2>/dev/null || exit 1
