#!/usr/bin/env bash
# Runs once when the codespace is created.
set -euo pipefail

WORKSHOP_DIR=$(cd "$(dirname "$0")/.." && pwd)
LOCULUS_DIR=/workspaces/loculus
# Loculus main as of 2026-12-09; every attendee sees the same tree.
LOCULUS_SHA=1636621278a965de2e1c5772cf5cd286eda11e4d

npm install -g @openai/codex
# Codex warns on every run without a system bubblewrap.
sudo apt-get update -qq && sudo apt-get install -y -qq bubblewrap || echo "bubblewrap install failed, skipping"

# Optional agents for people without a Claude/ChatGPT subscription; a failure here must not abort setup.
# opencode: built-in free models need no account; OpenRouter optional. agy (Antigravity CLI): Google login with a personal account.
npm install -g opencode-ai || echo "opencode install failed, skipping"
curl -fsSL --max-time 120 https://antigravity.google/cli/install.sh | bash || echo "agy install failed, skipping"

# uv (Python runner used by several tasks); installs to ~/.local/bin and adds it to PATH in new shells
curl -LsSf https://astral.sh/uv/install.sh | sh

if [ ! -d "$LOCULUS_DIR/.git" ]; then
  git clone --filter=blob:none https://github.com/loculus-project/loculus "$LOCULUS_DIR"
fi
git -C "$LOCULUS_DIR" reset --hard "$LOCULUS_SHA"

# Website deps, so website tests (sanity-check FULL=1, or a live demo) start without a long npm ci
( cd "$LOCULUS_DIR/website" && npm ci --no-audit --no-fund )

# With CLAUDE_CODE_OAUTH_TOKEN set, a fresh ~/.claude.json still shows the theme and login-method screens; skip them.
python3 - <<'PY'
import json, pathlib
p = pathlib.Path.home() / ".claude.json"
d = json.loads(p.read_text()) if p.exists() and p.read_text().strip() else {}
d["hasCompletedOnboarding"] = True
p.write_text(json.dumps(d, indent=2))
PY

cat <<EOF

Workshop environment ready. Open a new terminal, then:
  cd ~
  claude                      # needs CLAUDE_CODE_OAUTH_TOKEN: run 'claude setup-token' on your laptop, then
                              # add it as a Codespaces secret, or here: read -s CLAUDE_CODE_OAUTH_TOKEN && export CLAUDE_CODE_OAUTH_TOKEN
  codex login --device-auth   # or Codex with YOUR ChatGPT account
  opencode                    # no key needed: /models -> an OpenCode Zen '-free' model (e.g. big-pickle); or /connect -> OpenRouter
  agy                         # maximize this terminal panel first; Google login, paste the code back (personal Google account only)
Steps: $WORKSHOP_DIR/README.md
When done: /logout in claude, codex logout, then delete this codespace at https://github.com/codespaces
EOF
