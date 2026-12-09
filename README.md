# Coding agents workshop: hands-on

Hands-on part of the coding-agents workshop (Wed 2026-12-09, 10:30-12:00). 20 minutes, on your own laptop, with your own agent (Claude Code, Codex, ...). No agent? Watch the shared screen.

You ask your agent the same question twice, without and with a skill (a short instruction file the agent reads by itself). Does the skill make the answer right?

You need a Mac or Linux terminal with git and an agent you are logged in to, or a GitHub account for step 0. All data is public. Nothing is pushed, commented or opened as a PR.

| Step | Time |
|---|---|
| [0. Open a codespace](#0-optional-open-a-codespace) (optional) | 3-5 min |
| [1. Get this repo](#1-get-this-repo) (optional) | 1 min |
| [2. Round 1: no skill](#2-round-1-no-skill) | 6 min |
| [3. Round 2: with the skill](#3-round-2-with-the-skill) | 6 min |
| [4. Write your row](#4-write-your-row) | 2 min |
| [5. Done early?](#5-done-early-pick-one) | |
| [6. Clean up](#6-clean-up) | 1 min |

## 0. (Optional) Open a codespace

Skip this if you run your agent on your own laptop. A codespace is a Linux machine in the browser with Claude Code, Codex, uv and gh installed. Nothing on your laptop is in reach of the agent there.

1. Click [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/corneliusroemer-agent/agent-workshop?quickstart=1) and then **Create codespace**. Free for personal GitHub accounts: this machine uses about 4 of your 120 free core-hours per hour.
   <!-- screenshot 0.1: the create page -->
2. Wait until VS Code has opened in the browser. It shows "Opening Remote..." at the bottom left for a minute or two, and the setup keeps running in the terminal for a few minutes more.
   <!-- screenshot 0.2: VS Code with "Opening Remote..." -->
3. When the terminal prints `Workshop environment ready`, open a **new** terminal (`+` in the terminal panel).
   <!-- screenshot 0.3: "Workshop environment ready" -->
4. Start **one** agent and log in with **your own** account:
   - **Claude Code** (Claude subscription): `claude`, open the URL it shows, paste the code back.
     If the browser ends on a `localhost` page that doesn't load: copy that whole URL from the address bar, open a second terminal (`+`) and run `curl '<the URL>'`. The login in the first terminal then finishes.
   - **Codex** (ChatGPT account): `codex login --device-auth`.
   - **agy**, Google's Antigravity CLI (free with a **personal** Google account; university or company Google Workspace accounts don't work): `agy`, open the URL it prints, sign in, paste the code back. The free tier has a weekly quota. [Plans](https://antigravity.google/docs/plans)
   - **opencode with a free OpenRouter model** (no subscription at all): sign up at [openrouter.ai](https://openrouter.ai), create a key under [Settings → Keys](https://openrouter.ai/settings/keys). Run `opencode`, type `/connect`, choose OpenRouter, paste the key, then `/models` and pick a model whose name ends in `:free`. Free models allow 50 requests a day (1000 once you've bought 10 USD of credit), and every agent step is one request, so that may last only one round. [Limits](https://openrouter.ai/docs/api/reference/limits)
   <!-- screenshot 0.4: the login prompt -->

Then continue with step 2 in that terminal (step 1 is optional).

## 1. (Optional) Get this repo

The race does not need it: the skills come from links shown in the talk. Clone it for the handout and the extra tasks.

**In a terminal:**

```
test -d ~/agent-workshop || git clone --depth 1 \
  https://github.com/corneliusroemer-agent/agent-workshop ~/agent-workshop
```

## 2. Round 1: no skill

6 minutes.

1. **In the terminal**, make an empty folder:

   ```
   mkdir -p ~/race1 && cd ~/race1 && git init -q
   ```

2. Start your agent there: `claude`, `codex`, `opencode` or `agy`. Asked to trust the folder? Yes.
3. **In your agent**, paste this prompt. Approve the commands it asks to run; don't give hints.

   ```
   Using the public Pathoplexus API (https://lapis.pathoplexus.org, one
   instance per organism): for EVERY organism Pathoplexus has today, how
   many sequences are public, and which are the top 3 countries
   (geoLocCountry) by sequence count? Write a markdown table to ./out.md.
   Work in this folder only. Use curl --max-time 30.
   ```

4. **Note** your agent's 3 values (on paper; they go into the shared doc in step 4). Right without the skill counts too. Not done at 6 min? Note what you have.

   | Check | Right | Wrong, and why |
   |---|---|---|
   | Number of organisms | **16** | fewer: it listed them from memory |
   | ebola-sudan count | **166** | 636: it counted every old version too |
   | zika top country | **Brazil** | empty/unknown: it ranked "no country" as a country |

   (Reference values from 9 December 2026; the shared doc has the full table.)

## 3. Round 2: with the skill

6 minutes.

1. Exit your agent (`/exit`). **In the terminal**, make a second folder with the skill copied in:

   ```
   mkdir -p ~/race2/.agents/skills && cd ~/race2 && git init -q
   git clone -q GIST_LAPIS_COUNTS_URL .claude/skills/lapis-counts
   cp -R .claude/skills/lapis-counts .agents/skills/
   ```

   The skill is a small secret gist (link on the slide and in the Zoom chat). This puts it where Claude Code (`.claude/skills`) and Codex (`.agents/skills`) look for it.

2. Start a **new** agent there. **In your agent**, paste the **same prompt** as in round 1. Don't mention the skill.
   Other agents (opencode, agy, ...): start the prompt with `Read .agents/skills/lapis-counts/SKILL.md first.` and write "told" in step 4.
3. While it runs, read the skill: `~/race2/.claude/skills/lapis-counts/SKILL.md`. It is general know-how about the API, not the answer.
4. **Note** the same 3 values. Right: **16** organisms, ebola-sudan **166**, zika **Brazil**.
5. Did it use the skill **by itself**? Its chat output mentions `lapis-counts` or `lapis.py`: **y**; a LAPIS skill of your own: **own**; neither: **n**.

## 4. Write your row

2 minutes. Add one row at the bottom of the table in the shared doc (Google Doc, link in the Zoom chat). Example from a test run:

| Agent + model | Round 1: organisms / ebola-sudan / zika | Round 2: same | Skill used by itself? (y/n/own/told) |
|---|---|---|---|
| *Claude Code, Sonnet* | *16 / 636 / Brazil* | *16 / 166 / Brazil* | *y* |

At 11:30 we go through the table together.

## 5. Done early? Pick one

- **Turn the correction into a skill** (if round 1 was wrong). In the terminal: `cd ~/race1 && claude --continue` (Codex: `cd ~/race1 && codex resume --last`). In your agent, paste the text below, then compare `~/race1/SKILL.md` with `~/race2/.claude/skills/lapis-counts/SKILL.md`:

  ```
  ebola-sudan should be 166, not what you found. Find out why you were off and
  write ./SKILL.md so the next agent gets it right.
  ```

- **Round 3: point your agent at my skills, nothing installed.** A gist of two skills I use every day, including my full LAPIS one (400 lines, against the 27 of `lapis-counts`). In the terminal: `mkdir -p ~/race3 && cd ~/race3 && git init -q`, start a new agent, and paste:

  ```
  First read the skills at GIST_SPEAKER_SKILLS_URL and use any that fit.
  Then:
  ```

  followed by the same race prompt. Same 3 values? Then compare: your own `~/race1/SKILL.md` (if you made one), `lapis-counts`, and mine.

- **Watch agents work** (subagents, ctrl+o, fork): [tasks/03-watch-the-agents.md](tasks/03-watch-the-agents.md).
- More optional tasks: [A. security read](tasks/optional-A-security-review.md) (private reporting rule!), [B. publish a page on GitHub Pages](tasks/optional-B-github-pages.md), [C. write the skill yourself](tasks/optional-C-write-your-own-skill.md).

## 6. Clean up

- On your laptop: `rm -rf ~/race1 ~/race2 ~/race3` when you no longer need them.
- In a codespace: `/logout` in Claude Code and `codex logout`, then delete the codespace at https://github.com/codespaces. It stops by itself after 30 idle minutes, but keeps its storage until deleted.

## Also in this repo

| Path | What |
|---|---|
| [handout.md](handout.md) | One-page takeaway with a starter `AGENTS.md` |
| [howto.md](howto.md) | Letting an agent run without permission prompts, with nothing dangerous in reach |
| `.devcontainer/` | The codespace of step 0: Claude Code, Codex, opencode, agy, Node 22, Python 3.12, uv, gh; Loculus cloned |

Optional get-togethers: **Thu 10 and Fri 11 December, 10:30-11:30**. Sign up, ask questions and share what works for you: link in the Zoom chat.
