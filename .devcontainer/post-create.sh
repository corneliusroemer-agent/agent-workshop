#!/usr/bin/env bash
# Runs once when the codespace is created.
set -euo pipefail

WORKSHOP_DIR=$(cd "$(dirname "$0")/.." && pwd)
LOCULUS_DIR=/workspaces/loculus
# Loculus main as of 2026-12-09; every attendee sees the same tree.
LOCULUS_SHA=1636621278a965de2e1c5772cf5cd286eda11e4d

npm install -g @openai/codex

# Optional agents for people without a Claude/ChatGPT subscription; a failure here must not abort setup.
# opencode: works with OpenRouter free models. agy (Antigravity CLI): Google login with a personal account.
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


cat <<EOF

Workshop environment ready. Open a new terminal, then:
  cd ~                        # the race runs in ~/race1 and ~/race2, see the tasks
  claude                      # log in with YOUR Claude account (open the URL, paste the code back)
  # (if the browser ends on a localhost page that doesn't load: copy its whole URL, open a 2nd terminal, run: curl '<the URL>')
  codex login --device-auth   # or Codex with YOUR ChatGPT account
  opencode                    # then /connect -> OpenRouter -> paste key; /models -> pick a ':free' model
  agy                         # Google login: open the printed URL, paste the code back (personal Google account only)
Steps: $WORKSHOP_DIR/README.md
When done: /logout in claude, codex logout, then delete this codespace at https://github.com/codespaces
EOF
