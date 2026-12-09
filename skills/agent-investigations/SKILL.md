---
name: agent-investigations
description: >-
  Run a durable, multi-agent investigation: one dated directory per question, numbered topics, one
  report plus one workdir per topic, a shared brief with an "established, don't redo" ledger, and a
  synthesis written last. Use when asked to "investigate", "find out why", "look into", "compare",
  "audit", or "debug" something that splits into two or more independent threads, when the work is
  too big for one context window, or when the results should stay findable for later sessions.
  Skip it for a single well-bounded question that is faster to answer directly.
---

# Agent investigations

One question gets one directory. Subagents each own a numbered topic and write only into that
topic's files. The coordinator (you) writes the brief before and the synthesis after. Everything
stays on disk, so later sessions can grep it instead of redoing the work.

Written for Claude Code (Agent tool, parallel subagents). With Codex or another agent, follow the
same layout and steps by hand: run the topics as separate sessions, each given the brief and its
topic prompt.

## When to use

- The question has 2+ threads that can be worked independently (several suspects, several
  components, several data sources).
- You expect more than one context window of work.
- You want an answer and also a record: scripts, data samples, what was ruled out.

Not for: one file to change, one bug with an obvious cause, a task under about 15 minutes.

## Where it lives

`~/agent-investigations/YYYY-MM-DD-<topic>/`, or a gitignored `agent-investigations/` in the repo when the
work is about that repo. Use today's date. Reuse an existing directory only if it is the same
question continued; then take the next free numbers.

## Layout

```
YYYY-MM-DD-<topic>/
  00-synthesis.md            <- written last; links every report; the entry point
  SUBAGENT_BRIEF_common.md   <- shared context, written before dispatch
  01-<slug>.md               <- topic 01's report
  01-<slug>/                 <- topic 01's workdir: scripts, queries, data samples, notes
  02-<slug>.md
  02-<slug>/
```

- The top level holds numbered reports, the brief and the synthesis, nothing else. No loose
  scripts or output files.
- The number is the topic, not the agent. Several files may share a number
  (`03-report.md`, `03-issue-draft.md`, `03-drafts/`).
- Throwaway intermediates go in `tmp/`. Everything else stays.

## Steps

1. Make the directory first.
2. Measure the baseline yourself with a few cheap calls (run the failing command, grep the config,
   `ls` the repos, check versions). The ledger needs real numbers, exact `file:line` and versions.
   A brief built on guesses sends every agent after the wrong question.
3. Write `SUBAGENT_BRIEF_common.md` (contents below). 2-5 kB is typical.
4. Split into topics that do not overlap, and fix the numbers and slugs before spawning, so two
   agents cannot pick the same one.
5. Spawn all topic agents in one message, in the background, so they run in parallel.
6. While they run, do other work. Do not read their transcripts; check the files they write and
   how long they have been running. An agent that reports "in progress, all fine" for a long time
   may have drifted onto a tangent; ask for specifics (done, in progress, blocked, what it expects
   to learn) and replace an agent that left its lane.
7. Read every report. Spot-check the claims the conclusion rests on: re-run one command, open the
   cited `file:line`.
8. Write `00-synthesis.md`: a table of reports, the answer per topic, cross-cutting findings,
   recommended actions and who decides, open questions, anything not run.
9. Tell the user the synthesis path and the decisions they need to make.

## The common brief

- The question first, with candidate explanations to confirm or kill.
- Established so far (do not redo): a table of facts with the command or `file:line` that shows
  each. This is the most valuable part.
- Exact paths, commits, versions, environment.
- What to read first, in order, if prior work exists.
- Known traps.
- Output rules: where reports go, a first line in each report naming the script that produced it.
- Rules about what may leave the machine (default: nothing is pushed, posted or sent; drafts live
  in the report).
- Permission to fail: "say plainly if you cannot answer".
- "Fine" is not a status.
- Resource limits for compute-heavy work (cap parallelism, one heavy process at a time).

## Each subagent prompt

- "Read `SUBAGENT_BRIEF_common.md` first."
- The topic's specific questions.
- A scope fence: "you own X; topic 03 covers Y, do not investigate it". Never let two agents edit
  the same file.
- Exact output paths: report `NN-<slug>.md`, workdir `NN-<slug>/`.
- Write findings as it goes (a running `NN-<slug>/NOTES.md`), not only at the end: context
  compaction drops unwritten reasoning.
- Record what it worked out, including exact errors and fixes with versions, so a cold agent could
  continue.
- Hand back when the task turns out harder or different than briefed, with partial work and a
  clear account.
- Do not guess how long things take; time them.
- Return 5-10 lines plus the report path, not the full text.
- Optionally: may spawn up to 2 helpers for separable pieces, for example an adversarial check of
  its own conclusion before committing to it. Ask explicitly or it will not.

If a subagent cannot use the file-writing tool for its report, tell it to write via a shell
heredoc.

## Three levels, for large questions

Coordinator, leads, workers.

- The coordinator never writes code or runs analyses. It writes the brief, assigns one area per
  lead, reads the leads' reports, spot-checks, and writes the synthesis.
- Each lead owns an area (a block of topic numbers), splits it, and may spawn at most 2 workers
  for narrow pieces. The lead writes its area report and integrates the workers' notes.
- Workers do one narrow thing and write into the lead's topic workdir.

Keep the total number of live agents modest (roughly 20 at once at most). Prefer fewer, better
briefed agents over many thin ones. If a question is coloured by how you have been approaching it,
brief one fresh agent with the problem and artefacts only, without the ledger, and ask what looks
wrong.

## Durability

- Keep the scripts. They are how someone re-runs the investigation. Do not delete workdirs to tidy
  up.
- Keep it local unless the user asks otherwise; the directory can contain data you would not push.
  A local directory is a single copy, so back it up (a private repo, rsync, or a backup tool).
- Future agents find prior work by grepping the agent-investigations directory for the topic before
  starting. Put distinctive keywords (error strings, component names, issue numbers) in each
  report's first lines and in the synthesis.
- Never put secrets or personal data in the briefs or reports.

## Example

```
2026-12-09-flaky-ci/
  00-synthesis.md
  SUBAGENT_BRIEF_common.md
  01-failure-survey.md          01-failure-survey/ (fetch.py, runs.csv)
  02-timing-regression.md       02-timing-regression/ (bisect.sh, durations.csv)
  03-test-isolation.md          03-test-isolation/ (repro.sh, NOTES.md)
```

See `example-tree.txt` for a fuller one.
