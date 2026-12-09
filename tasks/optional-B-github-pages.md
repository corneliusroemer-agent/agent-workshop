# Optional B - Publish a web page on GitHub Pages

You end with a public URL on your own GitHub account. Public data and your own content only. Two variants: host your session transcript from your fork of this repo, or build a small page in a new repo.

## Host your session transcript

A Pages site on a public fork is public: read the transcript first, it contains everything your agent saw. Then tell your agent:

```
Run uvx claude-code-transcripts local -o transcripts/<my-gh-user>/ and let me
pick the session. Run gh repo fork --remote if origin is not my fork yet, commit
transcripts/<my-gh-user>/, git push -u origin HEAD. Enable GitHub Pages on my fork
from that branch, root folder (gh api -X POST repos/<my-gh-user>/agent-workshop/pages
-f 'source[branch]=<branch>' -f 'source[path]=/'), print
https://<my-gh-user>.github.io/agent-workshop/transcripts/<my-gh-user>/ and poll
until it answers 200 (can take 1-2 minutes).
```

By hand: on your fork, Settings → Pages → Source: Deploy from a branch → pick the branch, folder `/ (root)` → Save.

## Build a page in a new repo

The codespace's built-in token is scoped to the repository the codespace was created from, so it cannot create repositories on your account. Log in with your own credentials first:

```
unset GITHUB_TOKEN        # the env token overrides gh's stored login
gh auth login -h github.com -p https -w    # web/device flow; accept the default scopes (repo)
gh auth status
```

No codespace, or a locked-down org: do the same on your own machine.

Prompt:

```
In ./tmp/site/ build a single-file index.html (no build step) that shows the
number of current public mpox sequences on Pathoplexus per country as a bar chart,
fetched live from the LAPIS API in the browser (the API sends CORS *). Then:
git init, create a PUBLIC repo <my-gh-user>/pathoplexus-mpox-demo with gh repo
create, push, enable GitHub Pages from the main branch root with
gh api -X POST repos/<my-gh-user>/pathoplexus-mpox-demo/pages -f 'source[branch]=main' -f 'source[path]=/'
and print the URL. Poll until it answers 200 (can take 1-2 minutes).
```

Pages on public repositories is free. Delete the repo afterwards if you do not want it (`gh repo delete` asks for confirmation).
