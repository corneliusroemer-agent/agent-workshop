# Optional B - Publish a web page on GitHub Pages

You end with a public URL on your own GitHub account. Public data and your own content only. Two variants: a small dashboard on the Pathoplexus demo instance, or your session transcript. Agents query only the demo instance (demo.pathoplexus.org / lapis-demo.pathoplexus.org), never pathoplexus.org.

## A dashboard on the demo instance

The codespace's built-in token is scoped to the repository the codespace was created from, so it cannot create repositories on your account. Log in with your own credentials first:

```
unset GITHUB_TOKEN        # the env token overrides gh's stored login
gh auth login -h github.com -p https -w    # web/device flow; accept the default scopes (repo)
gh auth status
```

No codespace, or a locked-down org: do the same on your own machine.

Prompt (pick your own question):

```
Build a small dashboard about <something you find interesting, e.g. raw reads per
organism, or submissions over time> from the Pathoplexus demo instance. Organisms and
their LAPIS URLs: https://demo.pathoplexus.org/loculus-info; LAPIS base
https://lapis-demo.pathoplexus.org/<organism>. Never query pathoplexus.org. Make it a
static page in ./tmp/site/ (single index.html that queries lapis-demo from the browser,
the API sends CORS *, or pre-rendered data, no build step). Put it on GitHub Pages:
either a new PUBLIC repo <my-gh-user>/ppx-demo-dashboard (gh repo create, push, then
gh api -X POST repos/<my-gh-user>/ppx-demo-dashboard/pages -f 'source[branch]=main' -f 'source[path]=/'),
or a folder on my fork of agent-workshop. Print the URL and poll until it answers 200
(can take 1-2 minutes). Then take a screenshot of the live page with
npx playwright screenshot <url> shot.png and show it to me.
```

In a codespace, Playwright first needs `npx playwright install --with-deps chromium`. A short screencast works too: record a Playwright video and convert it to a GIF. Put the screenshot or GIF in the PR description (or the shared doc), so reviewers see the page without opening it, and share the link in the sharing round.

Pages on public repositories is free. Delete the repo afterwards if you do not want it (`gh repo delete` asks for confirmation).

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
