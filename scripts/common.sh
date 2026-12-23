#!/usr/bin/env bash
# Shared helpers for wechat-publisher. Safe to source from any agent runtime.

wechat_skill_root() {
    local here
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    printf '%s\n' "$here"
}

wechat_strip() {
    local value="$1"
    value="${value%$'\r'}"
    value="${value#\"}"
    value="${value%\"}"
    value="${value#\'}"
    value="${value%\'}"
    printf '%s' "$value"
}

wechat_load_env_file() {
    local file="$1"
    local line key value
    [ -f "$file" ] || return 1
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        case "$line" in
            ''|\#*) continue ;;
        esac
        line="${line#export }"
        case "$line" in
            WECHAT_APP_ID=*|WECHAT_APP_SECRET=*)
                key="${line%%=*}"
                value="$(wechat_strip "${line#*=}")"
                if [ -z "${!key:-}" ] && [ -n "$value" ]; then
                    export "$key=$value"
                fi
                ;;
        esac
    done < "$file"
}

wechat_load_tools_md() {
    local file="$1"
    local id secret
    [ -f "$file" ] || return 1
    id="$(grep -E '^[[:space:]]*(export[[:space:]]+)?WECHAT_APP_ID=' "$file" | head -1 | sed -E 's/^[[:space:]]*(export[[:space:]]+)?WECHAT_APP_ID=//')"
    secret="$(grep -E '^[[:space:]]*(export[[:space:]]+)?WECHAT_APP_SECRET=' "$file" | head -1 | sed -E 's/^[[:space:]]*(export[[:space:]]+)?WECHAT_APP_SECRET=//')"
    id="$(wechat_strip "$id")"
    secret="$(wechat_strip "$secret")"
    if [ -z "${WECHAT_APP_ID:-}" ] && [ -n "$id" ]; then
        export WECHAT_APP_ID="$id"
    fi
    if [ -z "${WECHAT_APP_SECRET:-}" ] && [ -n "$secret" ]; then
        export WECHAT_APP_SECRET="$secret"
    fi
}

wechat_wenyan_config_dir() {
    if [ -n "${WECHAT_WENYAN_CONFIG_DIR:-}" ]; then
        printf '%s\n' "$WECHAT_WENYAN_CONFIG_DIR"
        return 0
    fi
    if [ -n "${XDG_CONFIG_HOME:-}" ]; then
        printf '%s\n' "$XDG_CONFIG_HOME/wenyan-md"
        return 0
    fi
    if [ -n "${APPDATA:-}" ]; then
        printf '%s\n' "$APPDATA/wenyan-md"
        return 0
    fi
    printf '%s\n' "$HOME/.config/wenyan-md"
}

wechat_wenyan_credential_file() {
    printf '%s\n' "$(wechat_wenyan_config_dir)/credential.json"
}

wechat_have_wenyan_credentials() {
    local file
    file="$(wechat_wenyan_credential_file)"
    [ -f "$file" ] || return 1
    command -v node >/dev/null 2>&1 || return 1
    node -e '
        const fs = require("fs");
        const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
        const wechat = data && data.wechat ? data.wechat : {};
        const ok = Object.entries(wechat).some(([id, item]) => id && item && item.appSecret);
        process.exit(ok ? 0 : 1);
    ' "$file" >/dev/null 2>&1
}

wechat_load_credentials() {
    local root
    root="$(wechat_skill_root)"

    [ -n "${WECHAT_ENV_FILE:-}" ] && wechat_load_env_file "$WECHAT_ENV_FILE" || true
    wechat_load_env_file "$root/.env" || true
    wechat_load_env_file "$PWD/.env" || true
    wechat_load_env_file "$HOME/.wechat-publisher.env" || true

    [ -n "${WECHAT_TOOLS_MD:-}" ] && wechat_load_tools_md "$WECHAT_TOOLS_MD" || true
    wechat_load_tools_md "$root/TOOLS.md" || true
    wechat_load_tools_md "$PWD/TOOLS.md" || true
    wechat_load_tools_md "$HOME/.openclaw/workspace/TOOLS.md" || true
}

wechat_have_env_credentials() {
    [ -n "${WECHAT_APP_ID:-}" ] && [ -n "${WECHAT_APP_SECRET:-}" ]
}

wechat_have_credentials() {
    wechat_have_env_credentials && return 0
    wechat_have_wenyan_credentials
}

wechat_resolve_cli() {
    if command -v wenyan >/dev/null 2>&1; then
        WECHAT_CLI=(wenyan)
        return 0
    fi
    if command -v npx >/dev/null 2>&1; then
        WECHAT_CLI=(npx --yes @wenyan-md/cli)
        return 0
    fi
    return 1
}

wechat_run_cli() {
    wechat_resolve_cli || {
        echo "wenyan-cli not found. Install Node.js, then run: npm install -g @wenyan-md/cli" >&2
        return 1
    }
    "${WECHAT_CLI[@]}" "$@"
}

wechat_frontmatter_value() {
    local file="$1"
    local key="$2"
    awk -v key="$key" '
        BEGIN { in_fm=0 }
        NR==1 && $0=="---" { in_fm=1; next }
        in_fm && $0=="---" { exit }
        in_fm && $0 ~ ("^" key ":") {
            sub("^" key ":[[:space:]]*", "", $0)
            print
            exit
        }
    ' "$file"
}
