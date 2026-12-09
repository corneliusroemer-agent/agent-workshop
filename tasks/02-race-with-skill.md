# 2 - Race, round 2: same question, with a skill (9 min)

1. Exit the round-1 agent. Make a second new folder and copy the skill (`skill/lapis-counts/` next to this file) to where your agent looks for skills:

   ```
   mkdir -p ~/race2/.claude/skills ~/race2/.agents/skills && cd ~/race2 && git init -q
   cp -r ~/agent-workshop/tasks/skill/lapis-counts .claude/skills/
   cp -r ~/agent-workshop/tasks/skill/lapis-counts .agents/skills/
   ```

   (`.claude/skills` is where Claude Code looks, `.agents/skills` where Codex looks; copying to both is harmless.)

   Other agents (Gemini CLI, Antigravity, ...): `cp -r ~/agent-workshop/tasks/skill/lapis-counts .` and start the prompt below with "Read lapis-counts/SKILL.md first." (note that in the doc). A new folder and a new session mean the agent has no memory of round 1.
2. Open `~/agent-workshop/tasks/skill/lapis-counts/SKILL.md` and read it (2 min): it is general know-how about the API, not the answer.
3. Start your agent in `~/race2`. Check: `/skills` lists `lapis-counts`.
4. Note the clock time, paste the SAME prompt as round 1 (do not mention the skill):

```
Using the public Pathoplexus API (https://lapis.pathoplexus.org, one instance
per organism): for EVERY organism Pathoplexus has today, how many sequences are
public, and which are the top 3 countries (geoLocCountry) by sequence count?
Write the result as a markdown table to ./out.md and show it to me, and save a
bar chart of public sequences per organism to ./out.png (any tool you like, e.g.
uv run --with matplotlib). Work in this folder only. Use curl --max-time 30.
```

5. Record the same numbers as round 1. Did the agent use the skill by itself (look for `lapis-counts` or `lapis.py` in the tool calls)? If not, the skill's `description` did not match; note that, then say "use the lapis-counts skill" and record the time again separately.

What to look at: whether the answer is now right, the difference in minutes and cost, and what the skill let the agent skip (guessing endpoints, trial and error on sorting and filters).
