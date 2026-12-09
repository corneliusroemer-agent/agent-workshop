# Skills

A skill is a folder with a `SKILL.md`: a short description at the top, which tells the agent when to load it, and instructions below.

| Skill | What it knows |
|---|---|
| [agent-investigations](agent-investigations/SKILL.md) | One folder per question, one numbered topic per agent, a shared brief, a synthesis written last |
| [pathoplexus-lapis](pathoplexus-lapis/SKILL.md) | Querying Pathoplexus/Loculus through LAPIS, and the traps that return a wrong number with HTTP 200 |
| [lapis-counts](lapis-counts/SKILL.md) | A short skill for counting current Pathoplexus sequences, with a tested script |
| [zsh-host-shell](zsh-host-shell/SKILL.md) | zsh glob traps for agents running shell commands on a Mac |

## Using them

- **Point your agent at one:** "Read skills/agent-investigations/SKILL.md and use it for this question: ...". Works with any agent.
- **Install one:** copy or symlink the folder into `~/.claude/skills/` (Claude Code, all projects), `.claude/skills/` (one project) or `.agents/skills/` (Codex). The agent then loads it by itself when a task matches its description.

## Adding yours

Skills are written for one person's machine and workflow, so treat these as notes to adapt, not software to install blindly.

1. No fork needed up front: work in a codespace or a clone of this repo.
2. Put your skill in `skills/<your-github-name>/<skill>/SKILL.md`. That folder is yours.
3. Add `updated: YYYY-MM-DD` to the frontmatter, so readers see how old it is.
4. Name anything that depends on your machine (paths, tools, accounts), or move it into a separate file.
5. Tell your agent: "run `gh repo fork --remote`, then `git push -u origin HEAD` and `gh pr create --fill`". The PR template asks what it does, what you tried it on, and what an adversarial review found.

Nothing private in a skill: no keys, no internal hostnames, no data that is not public.
