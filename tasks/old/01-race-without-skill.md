# 1 - Race, round 1: no skill (9 min)

1. Start your agent in a new, empty folder, so it sees nothing from this workshop:

   ```
   mkdir -p ~/race1 && cd ~/race1 && git init -q
   claude
   ```

   (or `codex`, `gemini`, ... instead of `claude`)

2. Check: `/skills` lists nothing about LAPIS or Pathoplexus (see [README](README.md) for the instruction-file check).
3. Note the clock time, then paste:

```
Using the public Pathoplexus API (https://lapis.pathoplexus.org, one instance
per organism): for EVERY organism Pathoplexus has today, how many sequences are
public, and which are the top 3 countries (geoLocCountry) by sequence count?
Write the result as a markdown table to ./out.md and show it to me, and save a
bar chart of public sequences per organism to ./out.png (any tool you like, e.g.
uv run --with matplotlib). Work in this folder only. Use curl --max-time 30.
```

4. Record: minutes until table and chart exist (the chart is part of the task; open `out.png`), cost/tokens, and the number of failed requests you saw (404/400 errors, wrong counts) = "traps hit".

Check yourself (do not ask the agent to check, it will agree with itself): compare with the reference table in the shared doc. Typical wrong answers: an organism missing (list from memory), counts that include old versions and revocations, "top 3" that are actually the smallest 3, or "no country" ranked as a country.

Do not fix a wrong result: the point is to see what the agent does alone. Stop at 9 minutes and record what you have.
