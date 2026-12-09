# 3 (optional) - Watch agents work (10 min)

Most of us use one agent at a time and only see its final answer. This task is about the machinery: subagents, what they say to each other, and keeping your main context clean. Claude Code; Codex equivalents where they exist.

1. **Subagents, and subagents of subagents.** In a clone of a repo you know (e.g. `git clone --depth 1 https://github.com/loculus-project/loculus ~/loculus`; in a codespace `/workspaces/loculus`), paste:

   ```
   Use subagents. Spawn one subagent per top-level folder of this repo (backend,
   website, preprocessing, ingest, kubernetes, ...). Each one should itself spawn
   subagents for its 2-3 most important subfolders, then summarise what its folder
   does in 5 lines. Collect everything into ./tmp/map.md.
   ```

2. **Click through.** While it runs, open the agent list at the bottom of the screen (left arrow in Claude Code; `/agents` in Codex) and step into a subagent. What brief did it get from its parent? Is it doing what you'd want?
3. **See the raw output.** Press `ctrl+o` to expand the transcript: the commands the agents ran and what came back, not just the summaries.
4. **How agents talk to each other.** Compare a subagent's brief with what it hands back, and with what the parent makes of it. Where does detail get lost?
5. **Side chat without polluting the context.** Fork the session for a side question (for example "what does the `ena-submission` folder do, in one line?"), then go back to the main thread. The main context never sees the side question.

In the shared doc: one thing you saw in a subagent that you wouldn't have noticed from the final answer.
