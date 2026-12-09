# Skills to try

Two skills from my own setup. A skill is a folder with a `SKILL.md`: a short description at the top, instructions below.

| Skill | What it knows |
|---|---|
| [pathoplexus-lapis](pathoplexus-lapis/SKILL.md) | Querying Pathoplexus/Loculus through LAPIS: one instance per organism, which rows count as current, exact vs substring filters, the traps that return a wrong number with HTTP 200 |
| [zsh-host-shell](zsh-host-shell/SKILL.md) | For agents running shell commands on a Mac: zsh glob traps (`--include=*.py`, unquoted URLs) and how to read `no matches found` |

## Two ways to use them

**Point your agent at them, nothing installed.** Start your prompt with:

```
First look in https://github.com/corneliusroemer-agent/agent-workshop/tree/main/skills
(or ~/agent-workshop/skills if you cloned it) for skills that might help with the task
below, and read the SKILL.md of any that fit. Then: ...
```

The agent reads them because you asked. That works with any agent.

**Install them.** Copy a folder to `~/.claude/skills/` (Claude Code, all projects), `.claude/skills/` (one project) or `.agents/skills/` (Codex). Then the agent reads the description at the start of every session and opens the skill by itself when a task matches, without being told. That difference is what the race measures.

Both skills were written for my machine and my work. Read one before you install it, and change what doesn't fit you.
