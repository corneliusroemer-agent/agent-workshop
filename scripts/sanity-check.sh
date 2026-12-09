#!/usr/bin/env bash
# Run inside a fresh codespace (or any attendee environment) before the session.
# Prints one OK/FAIL line per check; exits 1 if any check fails. FULL=1 adds a website unit test run.
# shellcheck disable=SC2016  # single-quoted strings are expanded by the inner bash
set -u
fail=0
ok()   { printf 'OK    %s\n' "$1"; }
bad()  { printf 'FAIL  %s\n' "$1"; fail=1; }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi; }

LOCULUS=${LOCULUS_DIR:-/workspaces/loculus}
TASKS=${TASKS_DIR:-$(cd "$(dirname "$0")/.." && pwd)/tasks}

check "claude on PATH"         command -v claude
check "claude --version"       claude --version
check "codex on PATH"          command -v codex
check "git, node, npm, python3, uv, gh" bash -c 'export PATH="$HOME/.local/bin:$PATH"; command -v git && command -v node && command -v npm && command -v python3 && command -v uv && command -v gh'
check "Loculus checkout"       test -d "$LOCULUS/.git"
check "Loculus is clean"       bash -c "cd '$LOCULUS' && test -z \"\$(git status --porcelain)\""
check "tasks folder"           test -d "$TASKS"
check "website deps installed" test -d "$LOCULUS/website/node_modules"
check "egress api.anthropic.com" curl -sS --max-time 10 -o /dev/null https://api.anthropic.com
check "egress chatgpt.com"       curl -sS --max-time 10 -o /dev/null https://chatgpt.com
check "egress github.com"        curl -sS --max-time 10 -o /dev/null https://github.com
check "free disk >= 10 GB"     bash -c "test \$(df -Pk \"$LOCULUS\" | awk 'NR==2{print \$4}') -ge 10485760"
check "RAM >= 7 GB"            bash -c "test \$(awk '/MemTotal/{print \$2}' /proc/meminfo) -ge 7000000"
# No agent credentials should exist before the attendee logs in (template must be clean).
check "no Claude credentials baked in" bash -c '! test -s ~/.claude/.credentials.json && test -z "${ANTHROPIC_API_KEY:-}${CLAUDE_CODE_OAUTH_TOKEN:-}"'
check "no Codex credentials baked in"  bash -c '! test -s ~/.codex/auth.json && test -z "${OPENAI_API_KEY:-}"'
# Optional, slow (~1-3 min): the light exercise path works end to end.
if [ "${FULL:-0}" = 1 ]; then
  check "website unit test (one file)" bash -c "cd '$LOCULUS/website' && CI=1 npx vitest run src/components/SearchPage/DownloadDialog/DownloadUrlGenerator.spec.ts"
fi
exit $fail
