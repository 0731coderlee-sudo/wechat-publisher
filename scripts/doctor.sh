#!/usr/bin/env bash
# Preflight checks for any agent runtime.
# Usage: ./scripts/doctor.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

ROOT="$(wechat_skill_root)"
fail=0

check() {
    local label="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "ok  $label"
    else
        echo "err $label"
        fail=1
    fi
}

check "SKILL.md exists" test -f "$ROOT/SKILL.md"
check "example.md exists" test -f "$ROOT/example.md"
check "default cover exists" test -f "$ROOT/assets/default-cover.jpg"
check "node exists" command -v node
check "wenyan or npx exists" wechat_resolve_cli

wechat_load_credentials
if wechat_have_env_credentials; then
    echo "ok  credentials loaded"
elif wechat_have_wenyan_credentials; then
    echo "ok  credentials available in wenyan credential store"
else
    echo "warn credentials missing (needed only for publish)"
fi

TITLE="$(wechat_frontmatter_value "$ROOT/example.md" title)"
COVER="$(wechat_frontmatter_value "$ROOT/example.md" cover)"
check "example.md has title" test -n "$TITLE"
check "example.md has cover" test -n "$COVER"

if [ "$fail" -ne 0 ]; then
    exit 1
fi

echo "doctor passed"
