# Hands-on: the skill race (20 min)

The same question, twice: round 1 without a skill, round 2 with one, about 9 minutes each, on your laptop with your own agent. Each round ends with numbers you write into the shared doc, so we can compare in the sharing round. All data is public; nothing is pushed, commented or opened as a PR.

## Before you start
- This repo is in `~/agent-workshop` (see the [README](../README.md)). The skills are not in the repo (they come from gists), so round 1 needs nothing from it. Each round runs in its own new, empty folder, `~/race1` and `~/race2`.
- Check that your own setup doesn't already know the answer: in your agent, `/skills` lists nothing about LAPIS or Pathoplexus, and
  `grep -il -e lapis -e pathoplexus ~/.claude/CLAUDE.md ~/.codex/AGENTS.md ~/.gemini/GEMINI.md 2>/dev/null` prints nothing. Your own skills are fine as long as they don't cover LAPIS; if they do, note that in the doc.

| # | Task | You measure |
|---|---|---|
| 1 | [Race, round 1: no skill](01-race-without-skill.md) | minutes to table + chart, cost/tokens, traps hit, correct or not |
| 2 | [Race, round 2: same question, with a skill](02-race-with-skill.md) | the same numbers; did the agent use the skill by itself? |

Shared doc: one row per person: agent, minutes R1 / R2, cost or tokens R1 / R2, R1 correct?, R2 correct?, traps hit in R1. Correctness is the main result: a quick agent can be done in a minute either way, but often wrong in round 1.

Where to read cost: Claude Code `/cost` (or `/usage`); Codex `/status`. A fresh session per round makes this a plain read-out.

Optional for fast finishers: [3. watch agents work: subagents, agent view, ctrl+o, fork](03-watch-the-agents.md), [A. security read](optional-A-security-review.md) (private reporting rule!), [B. publish a page on GitHub Pages](optional-B-github-pages.md), [C. write the skill yourself](optional-C-write-your-own-skill.md).

In a codespace (optional, at the get-togethers) the repo is at `/workspaces/agent-workshop` instead of `~/agent-workshop`; everything else is the same. When done there: `/logout`, `codex logout`, delete the codespace at https://github.com/codespaces.
