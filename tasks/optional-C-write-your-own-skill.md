# C - Write the skill yourself (10 min)

If your agent hit traps in a session (errors, wrong numbers, dead ends), turn them into a skill in that same session. Prompt:

```
Turn what you learned in this session into a skill at .claude/skills/<short-name>/SKILL.md
(Codex: .agents/skills/<short-name>/SKILL.md). Frontmatter: name, and a description that
says WHEN to use it. Body: only what a new agent would not have known, such as the traps you
hit, with the exact error text. No general documentation. If a script would be more
reliable than prose, add scripts/<name>.py and test it.
```

Then:

1. Start a second agent in a new session and ask it to review the skill adversarially: what is wrong, what is missing, what would mislead an agent that follows it, and which lines a new agent would know anyway. Rules of thumb it can check against: the description is what makes it trigger; the body holds only what the agent cannot find itself; a bundled script is for things that must be exactly right.
2. Give that review to the first agent and let it revise the skill.
3. In a NEW session, ask a follow-up that should use the skill and see whether it gets used by itself.
