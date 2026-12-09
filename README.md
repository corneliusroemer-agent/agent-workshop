# Coding agents workshop: hands-on

Hands-on part of the coding-agents workshop (Wed 2026-12-09, 10:30-12:00). 20 minutes, on your own laptop or in a codespace, with your own agent (Claude Code, Codex, ...). No agent? Watch the shared screen.

Pick something you heard in the talk and try it with your own prompts. The starters below are starting points to adapt, not fixed tasks.

You need a Mac or Linux terminal with git and an agent you are logged in to, or a GitHub account for step 0. All data is public. Do not push, comment or open PRs against upstream repos; the one exception is a PR with your skill to this repo (step 4).

| Step | Time |
|---|---|
| [0. Open a codespace](#0-optional-open-a-codespace) (optional) | 3-5 min |
| [1. Get this repo](#1-optional-get-this-repo) (optional) | 1 min |
| [2. Pick one thing to try](#2-pick-one-thing-to-try) | 8 min |
| [3. Turn what the agent learned into a skill](#3-turn-what-your-agent-learned-into-a-skill) | 5 min |
| [4. Share](#4-share) | 3 min |
| [5. Track B: a PR-description skill](#5-track-b-a-pr-description-skill) (instead of 2-4) | |
| [6. Clean up](#6-clean-up) | 1 min |

## 0. (Optional) Open a codespace

Skip this if you run your agent on your own laptop. A codespace is a Linux machine in the browser with Claude Code, Codex, uv and gh installed. Nothing on your laptop is in reach of the agent there.

1. Click [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/corneliusroemer-agent/agent-workshop?quickstart=1) and then **Create codespace**. Free for personal GitHub accounts: this machine uses about 4 of your 120 free core-hours per hour.
   <!-- screenshot 0.1: the create page -->
2. Wait until VS Code has opened in the browser; if it asks whether you trust the authors of the files, click **Trust Folder & Continue**. The first start takes **about 8–10 minutes** in total (VS Code shows "Opening Remote...", then the setup runs in the terminal), so start it during the talk.
   <!-- screenshot 0.2: VS Code with "Opening Remote..." -->
3. When the terminal prints `Workshop environment ready`, open a **new** terminal (`+` in the terminal panel).
   <!-- screenshot 0.3: "Workshop environment ready" -->
4. Start **one** agent and log in with **your own** account:
   - **Claude Code** (Claude subscription): `/login` inside a codespace is unreliable, so bring a token from your laptop instead. This needs Claude Code installed and logged in on your laptop; without that, pick one of the other agents below.
     1. On **your laptop**, in a terminal: `claude setup-token`. It opens the browser; approve there. The terminal then prints a token starting with `sk-ant-oat`, valid for a year. It is not saved anywhere, so copy it now.
     2. Get the token into the codespace, one of two ways:
        - **Codespace secret** (best, works for every codespace you open later): go to [github.com/settings/codespaces](https://github.com/settings/codespaces), **New secret**, name `CLAUDE_CODE_OAUTH_TOKEN`, paste the token as value, under **Repository access** click **Select repositories**, type the full name `corneliusroemer-agent/agent-workshop` and tick it, then **Add secret**. A running codespace only sees the secret after a restart: open the command palette (`Ctrl/Cmd+Shift+P`) and run **Codespaces: Stop Current Codespace**, then reopen it from [github.com/codespaces](https://github.com/codespaces).
        - **Quick, this terminal only**: in the codespace terminal type `read -s CLAUDE_CODE_OAUTH_TOKEN && export CLAUDE_CODE_OAUTH_TOKEN`, paste the token, press Enter (nothing is echoed). Avoid `export CLAUDE_CODE_OAUTH_TOKEN=sk-ant-...`: that puts the token in your shell history. Every new terminal needs this again.
     3. Run `claude`. It should go straight to the prompt (it only asks whether you trust the folder: press Down to pick **Yes, I trust this folder**, then Enter) without asking you to log in. Type `/status`: it shows `Auth token: CLAUDE_CODE_OAUTH_TOKEN`. A codespace created before 9 Dec 09:50 may first show a theme screen: press Enter. If it then asks for a login method, the token was not picked up: check `echo ${CLAUDE_CODE_OAUTH_TOKEN:0:10}` prints `sk-ant-oat`.
   - **Codex** (ChatGPT account with Codex access, e.g. Plus):
     1. `codex login --device-auth`
     2. Open https://auth.openai.com/codex/device and sign in to ChatGPT.
     3. Copy the code from the terminal (e.g. `ABCD-EFGH1`) and **paste** it into the first box (typing it box by box can fail), then **Continue**. The page says "Signed in to Codex".
     4. Check: `codex exec --skip-git-repo-check 'say hi'`. Then start `codex`.
   - **agy**, Google's Antigravity CLI (free with a **personal** Google account; university or company Google Workspace accounts don't work):
     1. **Maximize the terminal panel first** (maximize icon top right of the panel), otherwise the code field is cut off.
     2. `agy`, then Enter on **1. Google OAuth**.
     3. Cmd/Ctrl+click **Click here to authenticate** (or the long URL) and choose your Google account.
     4. The page shows a code: **Copy to clipboard**, paste it into agy's "authorization code" field, Enter. If the browser asks whether the page may read the clipboard, allow it.
     The free tier has a weekly quota. [Plans](https://antigravity.google/docs/plans)
   - **opencode, no account at all**: `opencode`, then `/models` and pick a model from the **OpenCode Zen** group ending in `-free` (e.g. `big-pickle`). Check: `opencode run -m opencode/big-pickle 'say hi'`.
   - **opencode with OpenRouter** (if the built-in free models are slow or used up): sign up at [openrouter.ai](https://openrouter.ai) and create a key under [Settings → Keys](https://openrouter.ai/settings/keys). In `opencode`: `/connect`, type `openrouter`, Enter, paste the key, Enter; then `/models` and pick a model ending in `:free`. Free models allow 50 requests a day, and every agent step is one request. [Limits](https://openrouter.ai/docs/api/reference/limits)
   <!-- screenshot 0.4: the login prompt -->

Then continue with step 2 in that terminal (step 1 is optional).

## 1. (Optional) Get this repo

Clone it for the skills in `skills/`, the handout and the extra tasks. In a codespace it is already there.

```
test -d ~/agent-workshop || git clone --depth 1 \
  https://github.com/corneliusroemer-agent/agent-workshop ~/agent-workshop
```

No need to fork up front, in a codespace or a clone. To contribute a skill in step 4, tell your agent: "run `gh repo fork --remote`, then `git push -u origin HEAD` and `gh pr create --fill`".

## 2. Pick one thing to try

Make an empty folder, start your agent there, and write your own prompt. Each option has a one-line starter to adapt.

**Agents query only the demo instance (demo.pathoplexus.org / lapis-demo.pathoplexus.org), never pathoplexus.org.**

> **An agent's output you can't explain isn't a result yet.** Every option ends the same way: pick the top results, read what the agent cites and question it until you could defend each result to a colleague, then write the main findings down in your own words. That is what goes into the shared doc and the sharing round.

**a. Subagents, and subagents of subagents, on a real question.** Starter:

```
Use subagents to find all Pathoplexus sequences that have raw reads. Split the
work by organism, and let each subagent split further if it helps. Use the Pathoplexus demo
instance only (https://lapis-demo.pathoplexus.org, one instance per organism).
```

<details><summary>Hint</summary>

Raw reads are linked two ways: SRA run accessions in the metadata (`insdcRawReadsAccession`) and files attached to the sequence (`rawReads`).

</details>

Try it in pairs: one of you asks for subagents, the other doesn't. Compare time, cost, the answer and what each of you had to correct. `skills/lapis-counts` and `skills/pathoplexus-lapis` are LAPIS skills you can point your agent at (`Read skills/lapis-counts/SKILL.md first`), or you can find out what it does without them. Last step: pick the top results, check what the agent cites, and write the main findings in your own words.

**b. The agent-investigations skill.** Point your agent at `skills/agent-investigations` and give it a question of your own that splits into two or three parts. Starter: `Read skills/agent-investigations first and use it for this question: ...`. Its [example tree](skills/agent-investigations/example-tree.txt) shows what you get. Last step: pick the top results, check what the agent cites, and write the main findings in your own words.

**c. Two tasks in parallel.** Start two tasks in separate sessions and switch between them with the agent view (Claude Code: `claude agents`, or the left arrow at the bottom of the screen). Starter: one session explores a repo you know, the other answers a question about public data. [More on watching agents work](tasks/03-watch-the-agents.md). Last step: pick the top results, check what the agent cites, and write the main findings in your own words.

**d. Skip permissions, inside the codespace.** Only in a codespace, not on your laptop. Start your agent without permission prompts (`claude --dangerously-skip-permissions`, `codex --dangerously-bypass-approvals-and-sandbox`) and give it a bigger task. Then ask it what it can reach: which token does it have, what can that token do? As far as we know, the codespace's `GITHUB_TOKEN` is scoped to this repo and pushes go to your fork. The codespace holds your agent login, so don't give it tasks that involve content you don't trust. [howto.md](howto.md) has the longer version.

**e. Make a dashboard on the demo instance and deploy it to GitHub Pages.** Something you find interesting, e.g. raw reads per organism or submissions over time; finish with a screenshot of the live page in the PR or the shared doc. Steps in [optional-B-github-pages.md](tasks/optional-B-github-pages.md#a-dashboard-on-the-demo-instance).

**f. Publish your session transcript on GitHub Pages from your fork.** Steps in [optional-B-github-pages.md](tasks/optional-B-github-pages.md#host-your-session-transcript).

## 3. Turn what your agent learned into a skill

In the same session, once it has found something:

```
Turn what you learned into a skill so future sessions benefit.
```

Then:

1. Start a second agent in a new session and ask it to review the skill adversarially: what is wrong, what is missing, what would mislead an agent that follows it, and which lines a new agent would know anyway.
2. Give that review to the first agent and let it revise the skill.
3. In a NEW session, ask a follow-up that should use the skill and see whether it gets used by itself. Example for the raw-reads question: `What is the most recent Zika sequence with raw reads, and how would you screen those reads for human reads? Planning is enough.`

## 4. Share

- **Session transcript** (Claude Code): `uvx claude-code-transcripts local -o ./transcript` lets you pick a session and writes an HTML page to `./transcript/index.html`. Share the folder, or the HTML file. Look through it first: a transcript contains everything your agent saw. (`uvx claude-code-transcripts local --help` also lists `--gist`, which uploads it to a GitHub gist of your own account.)
- **Host the transcript on GitHub Pages:** commit the transcript folder to your fork, e.g. as `transcripts/<your-github-name>/`, and enable Pages on the fork (Settings → Pages → Deploy from a branch). A Pages site on a public fork is public, so check the transcript first. Steps: [optional-B-github-pages.md](tasks/optional-B-github-pages.md#host-your-session-transcript).
- **Your skill, as a PR to this repo:** put it in `skills/<your-github-name>/<skill>/SKILL.md` (your folder, your namespace) and tell your agent: "run `gh repo fork --remote`, then `git push -u origin HEAD` and `gh pr create --fill`" (in a codespace, a plain push without write access also offers to create the fork). If `gh pr create` fails inside the codespace (its built-in token may not be allowed to act on other repos), push the branch to your fork and open the PR from your laptop: click **Compare & pull request** on your fork on github.com, or have your local agent run `gh pr create --repo corneliusroemer-agent/agent-workshop --head <your-github-name>:<branch> --fill` (no clone needed). The same goes for enabling Pages on your fork. The PR template asks what it does, what you tried it on and what an adversarial review found. See [skills/README.md](skills/README.md#adding-yours). We look at the skills together afterwards.

## 5. Track B: a PR-description skill

For those who prefer a task with a fixed shape. Ask your agent to read a sample of PR descriptions in [loculus-project/loculus](https://github.com/loculus-project/loculus), for example 3 per contributor, spread across time, and to extract what good and bad ones have in common into a skill. Then, on your own fork only, write a description for a small change twice, with and without the skill, and compare. Nothing is posted against the upstream repo. Last step: say in your own words what the skill changed in the description, and whether you would defend that version in a review.

## 6. Clean up

- On your laptop: delete the folders you made.
- In a codespace: `/logout` in Claude Code and `codex logout`, then delete the codespace at https://github.com/codespaces (agy has no logout command; deleting the codespace logs it out). It stops by itself after 30 idle minutes, but keeps its storage until deleted.

## Also in this repo

| Path | What |
|---|---|
| [skills/](skills/) | `lapis-counts`, `pathoplexus-lapis`, `zsh-host-shell`, `agent-investigations`; add yours under `skills/<your-github-name>/` |
| [handout.md](handout.md) | One-page takeaway with a starter `AGENTS.md` |
| [howto.md](howto.md) | Letting an agent run without permission prompts, with nothing dangerous in reach |
| [tasks/](tasks/) | Extra tasks |
| `.devcontainer/` | The codespace of step 0: Claude Code, Codex, opencode, agy, Node 22, Python 3.12, uv, gh; Loculus cloned |

Optional get-togethers: **Thu 10 and Fri 11 December, 10:30-11:30**. Sign up, ask questions and share what works for you: link in the Zoom chat.
