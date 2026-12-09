# Optional B - Publish a web page on GitHub Pages

You end with a public URL on your own GitHub account. Public data and your own content only.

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
