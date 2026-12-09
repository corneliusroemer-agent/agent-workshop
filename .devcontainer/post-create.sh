#!/usr/bin/env bash
# Runs once when the codespace is created.
set -euo pipefail

WORKSHOP_DIR=$(cd "$(dirname "$0")/.." && pwd)
LOCULUS_DIR=/workspaces/loculus
# Loculus main as of 2026-12-09; every attendee sees the same tree.
LOCULUS_SHA=1636621278a965de2e1c5772cf5cd286eda11e4d

npm install -g @openai/codex

# uv (Python runner used by several tasks); installs to ~/.local/bin and adds it to PATH in new shells
curl -LsSf https://astral.sh/uv/install.sh | sh

if [ ! -d "$LOCULUS_DIR/.git" ]; then
  git clone --filter=blob:none https://github.com/loculus-project/loculus "$LOCULUS_DIR"
fi
git -C "$LOCULUS_DIR" reset --hard "$LOCULUS_SHA"

# Website deps, so website tests (sanity-check FULL=1, or a live demo) start without a long npm ci
( cd "$LOCULUS_DIR/website" && npm ci --no-audit --no-fund )

# No link from the Loculus checkout to tasks/: the race's round 1 must not find the skill.

cat <<EOF

Workshop environment ready. Open a new terminal, then:
  cd ~                        # the race runs in ~/race1 and ~/race2, see the tasks
  claude                      # log in with YOUR Claude account (open the URL, paste the code back)
  codex login --device-auth   # or Codex with YOUR ChatGPT account
Tasks: $WORKSHOP_DIR/tasks/README.md
When done: /logout in claude, codex logout, then delete this codespace at https://github.com/codespaces
EOF
