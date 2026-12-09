---
name: zsh-host-shell
description: >-
  The Mac host's Bash tool is zsh (oh-my-zsh aliases, nomatch on), not bash. Its traps and fixes, led by unquoted glob characters in flags, URLs and jq filters (`grep --include=*.py`, `find -name *.md`, `curl …?a=1`, `jq .[0]`). Use before writing a Mac host command containing `*`, `?` or `[`, a command stored in a variable, a shell function or `$var:`, and whenever output shows `no matches found`, `(eval):N:`, `zsh:`, `command not found: <whole command line>`, `defining function based on alias`, `parse error near`, `bad substitution`, `invalid subscript` or `read-only variable`. Not for the devcontainer (bash).
---

# The Bash tool on the Mac is zsh, not bash

**Quote every `*`, `?` and `[…]` meant for a program rather than the shell.** zsh treats them as file globs anywhere in a word. When nothing matches, it prints `no matches found`, and the command does not run.

Per 1000 Bash calls, Claude Code ≥ 2.1.330 (10.2k calls, 2026-11-22 to 12-04):

| rate | you write | write instead |
|---|---|---|
| **10.3** | `grep -rn foo src --include=*.py` | `--include='*.py'` |
| **3.8** | `ls dir/*.md`, `cat logs/*x*` that may match nothing | `setopt no_nomatch;` first, or `ls dir/` |
| 0.8 | `curl https://h/x?a=1`, `gh api repos/o/r/contents/f?ref=v1` | quote URLs and API paths |
| 0.3 | `jq .items[0]`, `-o jsonpath={.items[*].x}`, `echo done?` | quote it |

`setopt no_nomatch` only lets an *unmatched* glob through. When something matches, the word is silently expanded. With an `a.py` in the cwd, `find . -name *.py` runs as `-name a.py` and misses every other file, with no error. Quoting is the fix.

## Reading `no matches found`

- **It is never "no results"**: that command did not run. `2>/dev/null` does not hide it, because the shell fails before the redirect applies (161 of 446 failing globs had one).
- **What else was skipped depends on where the word is.**
  - In external programs (`ls`, `cat`, `curl`, `gh`), only that command is skipped.
  - In `grep` and `find`, `echo`, `cd`, a `for … in` list or an array assignment, everything after it is skipped as well. In this tool `grep` and `find` are shell functions (ugrep and bfs).
  - Inside a `$( )` or a non-final `|` stage, only that stage dies. In the last stage of a pipeline (`… | grep x --include=*.py`) it is the same as standalone.
- **Usually the string still exits 0**: 392 of 446 did. So check which outputs actually appeared.
- **Parse errors stop the whole string before anything runs**: `parse error`, `unmatched "`, `defining function based on alias`. `bad substitution` stops it where it occurs.
- **About 40% of agents never redid the failed step** in their next two calls. Fix the cause, then rerun what was skipped; rerun the whole string only if it has no side effects such as posts, moves or writes.

## Rarer traps

| you write | zsh does | write instead |
|---|---|---|
| a helper `p() {…}`, or `g s t c h k j l o v b kc mk` | the name is an alias, so a parse error and **nothing runs** | a descriptive name (`logs() {…}`); check with `whence -w name` |
| `R="uv run x.py"; $R args`, `for f in $list` | no word splitting: `command not found: uv run x.py` | `R=(uv run x.py); "${R[@]}" args`; `for f in ${=list}` |
| `"$c:approved/f"`, `"$S:sync.sh"` | `:a`/`:s` are history modifiers: a mangled path or `bad substitution` | `"${c}:approved/f"` |
| `grep "^$id[-_.]"` | a subscript, even inside double quotes | `"^${id}[-_.]"` |
| `echo ====` in `zsh -c` or a zsh script | `=word` is replaced by a command path (the tool itself runs with `noequals`) | `echo '===='` |

## Exit status of a pipeline

`tool | tail -2; echo rc=$?` reports the status of `tail`. It prints `rc=0` even when `tool` is `command not found`, and one agent reported a secret scan as passed this way. Read `${pipestatus[1]}` in the very next command, or use `set -o pipefail`.

## Scripts are a different environment

`bash file` runs Homebrew bash 5.3 without the aliases, which is the way to run anything longer than a few lines. Two caveats:
- **A `#!/bin/bash` script run as `./file` gets macOS bash 3.2**: no `declare -A`, no `mapfile`. Use `#!/usr/bin/env bash`.
- **In scripts, `zsh -c`, `xargs` and `find -exec`, `grep` and `find` are BSD `/usr/bin/grep` and `/usr/bin/find`**: no `grep -P`, no `find -printf`.

