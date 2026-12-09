# C - Write the skill yourself (10 min)

If your agent hit traps (errors, wrong numbers) while querying the public Pathoplexus API, turn them into a skill in that session. Prompt:

```
In this session you hit some errors and wrong numbers while querying the public
Pathoplexus API. Write a skill at .claude/skills/my-lapis/SKILL.md (Codex:
.agents/skills/my-lapis/SKILL.md): frontmatter name + a description that says
WHEN to use it, a body under 30 lines with ONLY what you would not have known
beforehand (the traps, with the exact error text), no general API documentation.
If a script would be more reliable than prose, add scripts/<name>.py and test it.
```

Then compare against `skill/lapis-counts/SKILL.md` (ours): which traps does yours miss, which does it have that ours lacks? Write the count of each in the shared doc.

Rules of thumb to check your skill against: the description is what makes it trigger; the body holds only what the agent cannot find itself (it can read `llms.txt`); a bundled script is for things that must be exactly right.
