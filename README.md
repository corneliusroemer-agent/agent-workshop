# Coding agents workshop: hands-on

Material for the hands-on part of the coding-agents workshop (Wed 2026-12-09, 10:30-12:00).

## Start here
1. **On your laptop**, with your own agent (Claude Code, Codex, Gemini CLI, ...). Get this repo once, into your home folder (or "Download ZIP" on GitHub and unpack it to `~/agent-workshop`):
   `git clone --depth 1 https://github.com/corneliusroemer-agent/agent-workshop ~/agent-workshop`
2. **Do the race** in [tasks/README.md](tasks/README.md): the same question twice, without and with a skill, ~9 min each.

**Codespace (optional, at the get-togethers):** a cloud machine with Claude Code, Codex, uv and a Loculus checkout preinstalled, [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/corneliusroemer-agent/agent-workshop?quickstart=1) (free for personal GitHub accounts; about 4 of your 120 free core-hours per hour). Log in there with `cd ~`, then `claude` or `codex login --device-auth` (enable device-code login in ChatGPT Settings → Security first).

## Contents
| Path | What |
|---|---|
| [tasks/](tasks/README.md) | The skill race (2 rounds) plus optional tasks |
| [handout.md](handout.md) | One-page takeaway with a starter `AGENTS.md` |
| [howto.md](howto.md) | Letting an agent run without permission prompts, with nothing dangerous in reach |
| `.devcontainer/` | The optional codespace: Claude Code, Codex, Node 22, Python 3.12, uv, gh; Loculus cloned and website deps installed |
| `scripts/sanity-check.sh` | Checks a fresh codespace (`bash scripts/sanity-check.sh`) |

## Afterwards
- In the codespace: `/logout` in Claude Code, `codex logout`, then delete the codespace at https://github.com/codespaces (otherwise it is deleted after 30 days of inactivity and keeps using your storage quota until then).
- Optional get-togethers: **Thu 10 and Fri 11 December, 10:30-11:30**. Sign up, ask questions and share what works for you: link in the Zoom chat
