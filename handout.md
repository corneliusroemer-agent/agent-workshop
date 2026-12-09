# Coding agents: one-page takeaway

## First steps (this week)
1. **Pick one agent and use it for a real task daily** for a week: Claude Code (`claude`), Codex CLI (`codex`), or another. Small, reviewable tasks first: explain code, write a test, a LAPIS script.
2. **Write an `AGENTS.md`** in your repo or home dir (template below). Every time you correct the agent twice for the same thing, add a line.
3. **Let it verify its own work**: tell it the test/lint command. An agent that runs tests is worth far more than one that only writes code.
4. **Review its output like a colleague's PR.** It is confidently wrong sometimes; you own what you merge.
5. **Keep secrets out of reach**: don't run it with broad permissions in a directory that holds credentials; use a VM/container for "skip permissions" mode.

## Starter `AGENTS.md`
```markdown
# Agent instructions
- Before changing code, read the relevant README and existing tests.
- Run `<test command>` and `<lint command>` before saying you're done; report failures verbatim.
- Make the smallest change that solves the task; don't refactor unrelated code.
- Never commit, push, or open PRs unless I ask. PRs always as drafts.
- Don't write into /tmp; use ./tmp in the working dir.
- When unsure about intent, ask one short question instead of guessing.
- Reports: state the finding and the evidence (file:line, command output), not the investigation story.
```
(`CLAUDE.md` can be one line: `@AGENTS.md`, so Claude Code and Codex share it.)

## Things to try once the basics feel easy
- **Skills**: a folder with a `SKILL.md` describing a recurring task (e.g. "query LAPIS"); the agent loads it when relevant.
- **Subagents**: ask for "an adversarial reviewer subagent" on your diff or text before you show it to people.
- **Parallel work**: two agents on two `git worktree`s for independent tasks.
- **Plan first**: for anything >30 min, ask for a plan, edit it, then let it execute.
- **Cost awareness**: check `/usage` in Claude Code (`/cost` with an API key) or your plan's usage page; big parallel fan-outs are where money goes.

## Links
- Claude Code docs: https://code.claude.com/docs/en/overview
- Codex CLI: https://github.com/openai/codex
- AGENTS.md convention: https://agents.md
- Simon Willison on agents: https://simonwillison.net/tags/coding-agents/
- Loculus repo: https://github.com/loculus-project/loculus · Pathoplexus demo instance: https://demo.pathoplexus.org, its LAPIS (Zika, Swagger UI): https://lapis-demo.pathoplexus.org/zika/swagger-ui/index.html. Agents query only the demo instance (demo.pathoplexus.org / lapis-demo.pathoplexus.org), never pathoplexus.org.
- Workshop tasks (to redo at home): [README.md](README.md) in this repo
- Letting an agent run without prompts, safely: [howto.md](howto.md)
- Optional get-togethers: **Thu 10 and Fri 11 December, 10:30-11:30**; sign up and share what works for you: link in the Zoom chat

## What is taste, not rule
How many agents to run at once, how much to let them do unattended, voice vs typing, how much memory to externalise into files: try things and keep what suits *you*. Tell us what works for you: that is half the point of this workshop.
