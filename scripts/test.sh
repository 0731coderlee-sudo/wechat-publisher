#!/usr/bin/env bash
# Local tests. Does not publish to WeChat.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

pass=0
fail=0

assert_ok() {
    local name="$1"
    shift
    if "$@"; then
        echo "PASS $name"
        pass=$((pass + 1))
    else
        echo "FAIL $name"
        fail=$((fail + 1))
    fi
}

assert_fail() {
    local name="$1"
    shift
    if "$@"; then
        echo "FAIL $name"
        fail=$((fail + 1))
    else
        echo "PASS $name"
        pass=$((pass + 1))
    fi
}

assert_ok "publish help" ./scripts/publish.sh --help
assert_ok "help mentions css" grep -q -- "--css" <(./scripts/publish.sh --help)
assert_ok "help mentions no-mac-style" grep -q -- "--no-mac-style" <(./scripts/publish.sh --help)
assert_ok "doctor" ./scripts/doctor.sh
assert_fail "missing file" ./scripts/publish.sh /tmp/wechat-publisher-missing.md
assert_fail "unknown option" ./scripts/publish.sh --render example.md --not-a-real-flag

TMPDIR_TEST="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_TEST"' EXIT

printf '%s\n' '# no frontmatter' > "$TMPDIR_TEST/no-fm.md"
assert_fail "missing title" ./scripts/publish.sh --render "$TMPDIR_TEST/no-fm.md"

assert_ok "render example" bash -c './scripts/publish.sh --render example.md > "'"$TMPDIR_TEST"'/example.html" && grep -q "wechat-publisher" "'"$TMPDIR_TEST"'/example.html"'

printf '%s\n' '#wenyan { color: #3f3f3f; }' > "$TMPDIR_TEST/theme.css"
assert_ok "render custom css" bash -c './scripts/publish.sh --render example.md --css "'"$TMPDIR_TEST"'/theme.css" --highlight github-dark --no-mac-style > "'"$TMPDIR_TEST"'/custom.html" && grep -q "rgb(63, 63, 63)\\|#3f3f3f\\|wechat-publisher" "'"$TMPDIR_TEST"'/custom.html"'
assert_fail "missing css file" ./scripts/publish.sh --render example.md --css "$TMPDIR_TEST/missing.css"

# credentials from .env, without printing secrets
assert_ok "load .env" bash -c '
  set -euo pipefail
  source "'"$ROOT"'/scripts/common.sh"
  tmp="'"$TMPDIR_TEST"'/.env"
  printf "%s\n" "WECHAT_APP_ID=testid" "WECHAT_APP_SECRET=testsecret" > "$tmp"
  unset WECHAT_APP_ID WECHAT_APP_SECRET || true
  WECHAT_ENV_FILE="$tmp" wechat_load_credentials
  wechat_have_credentials
  test "$WECHAT_APP_ID" = testid
'

assert_ok "load TOOLS.md" bash -c '
  set -euo pipefail
  source "'"$ROOT"'/scripts/common.sh"
  tmp="'"$TMPDIR_TEST"'/TOOLS.md"
  printf "%s\n" "export WECHAT_APP_ID=toolsid" "export WECHAT_APP_SECRET=toolssecret" > "$tmp"
  unset WECHAT_APP_ID WECHAT_APP_SECRET || true
  WECHAT_TOOLS_MD="$tmp" wechat_load_credentials
  test "$WECHAT_APP_ID" = toolsid
'

assert_ok "detect wenyan credential store" bash -c '
  set -euo pipefail
  source "'"$ROOT"'/scripts/common.sh"
  store="'"$TMPDIR_TEST"'/wenyan-md"
  mkdir -p "$store"
  printf "%s\n" "{\"wechat\":{\"testid\":{\"appSecret\":\"testsecret\"}}}" > "$store/credential.json"
  unset WECHAT_APP_ID WECHAT_APP_SECRET || true
  WECHAT_WENYAN_CONFIG_DIR="$store" wechat_have_wenyan_credentials
  WECHAT_WENYAN_CONFIG_DIR="$store" wechat_have_credentials
'

assert_fail "publish without credentials" bash -c '
  set -euo pipefail
  unset WECHAT_APP_ID WECHAT_APP_SECRET WECHAT_ENV_FILE WECHAT_TOOLS_MD || true
  export HOME="'"$TMPDIR_TEST"'/empty-home"
  export XDG_CONFIG_HOME="'"$TMPDIR_TEST"'/empty-config"
  mkdir -p "$HOME" "$XDG_CONFIG_HOME"
  "'"$ROOT"'/scripts/publish.sh" example.md
'

assert_ok "SKILL.md name" grep -q "^name: wechat-publisher$" SKILL.md
assert_ok "no hardcoded home path" bash -c '! grep -R "/Users/leebot\|/Users/bruce" -n SKILL.md AGENTS.md README.md references example.md scripts/publish.sh scripts/setup.sh scripts/doctor.sh scripts/common.sh'

echo
echo "passed=$pass failed=$fail"
[ "$fail" -eq 0 ]
