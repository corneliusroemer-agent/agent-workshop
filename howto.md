# Let an agent run without prompts, but with nothing dangerous to hold

`--dangerously-skip-permissions` (Claude Code) and its equivalents in other agents remove the "may I run this?" prompts. That is safe only where everything the agent can reach is disposable or low-risk. The flag does not make you safe; the credentials do. Claude Code's own docs say a dev container does "not prevent a malicious project from exfiltrating anything accessible inside the container", so the job is to make sure nothing valuable is accessible there.

The test for every credential you put in reach of the agent: **if text in a GitHub issue or a web page hijacked the agent, what is the worst this credential could do?** If the answer worries you, keep it out.

## Minimum version (about 8 steps)

1. **Run the agent in a container, not on your laptop.** Use GitHub Codespaces (nothing to install; note that a codespace carries a `GITHUB_TOKEN` for its own repository) or a local dev container. Mount only the project directory. No Docker socket, no `~/.ssh`, `~/.aws`, `~/.kube`, no password manager or OS keychain.
   - Dev containers: https://containers.dev/
   - Claude Code reference container (incl. an optional egress firewall, `init-firewall.sh`): https://code.claude.com/docs/en/devcontainer and https://github.com/anthropics/claude-code/tree/main/.devcontainer
   - Codespaces: https://docs.github.com/en/codespaces/about-codespaces/what-are-codespaces
2. **Create a second GitHub account for the agent** (a "machine account"; GitHub's terms allow one free machine account per person, and you are responsible for what it does). Turn on 2FA. Give it a name that makes clear it is a bot of yours.
   - https://docs.github.com/en/site-policy/github-terms/github-terms-of-service
3. **Give the bot only the repos it needs.** Simplest: let the bot fork the repos you work on, and it pushes only to its forks. If it must push to a repo you own, invite it as a collaborator with **Write** (never Admin) and protect `main`: pull requests required, at least one approving review. The bot cannot approve its own PR, so nothing reaches `main` without a human.
   - Collaborators: https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/repository-access-and-collaboration/inviting-collaborators-to-a-personal-repository
   - Repository roles: https://docs.github.com/en/organizations/managing-user-access-to-your-organizations-repositories/managing-repository-roles/repository-roles-for-an-organization
   - Protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches ; rulesets: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
4. **Make a fine-grained personal access token on the bot account**: resource owner = the bot, "Only select repositories" = those forks, permissions **Contents: read and write** and **Pull requests: read and write** (Metadata read is added automatically), nothing else (no Workflows, no Administration), with an expiry date. Trade-off: such a token cannot open PRs on the upstream repo; the bot pushes a branch to its fork and you click "Compare & pull request" on GitHub, which is a useful review moment anyway.
   - https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens
   - Which permission each API call needs: https://docs.github.com/en/rest/authentication/permissions-required-for-fine-grained-personal-access-tokens
5. **Log the container in as the bot, and only the bot**: `gh auth login --with-token` (paste the token yourself; don't hand it to the agent), then `gh auth setup-git`. Check with `gh api user --jq .login`. Your personal GitHub token must not be in the container.
6. **Disable GitHub Actions on the bot's forks**, so its pushes don't start workflows: repo Settings → Actions → General → Disable actions.
   - https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository
7. **Put in only low-risk credentials**: your agent login, read-only tokens (dashboards, read-only API keys), free-tier keys with no payment method. Keep out: production database or cluster credentials, cloud admin keys, mail, anything that can spend money. For headless Claude Code, `claude setup-token` prints a one-year token (set it as `CLAUDE_CODE_OAUTH_TOKEN`) that runs sessions on your subscription but cannot start Remote Control sessions or fetch your claude.ai connectors, so a leaked copy reaches less than your full login.
   - https://code.claude.com/docs/en/authentication#generate-a-long-lived-token
   - Quick audit inside the container: `env | cut -d= -f1`, `ls -a ~ ~/.config`, `gh auth status`.
8. **Write the rules down and keep merging for yourself.** In `AGENTS.md`/`CLAUDE.md`: PRs are drafts, the agent never merges or approves, public text is drafted for you first. Then run `claude --dangerously-skip-permissions` inside the container only. You review and merge from your own account.
   - Permission modes and `disableBypassPermissionsMode` (to block the flag on your laptop): https://code.claude.com/docs/en/permissions

## What this buys you (blast radius)

| If the agent is hijacked or confused, it can | It cannot |
|---|---|
| break or wipe the container | touch your laptop, keychain or SSH keys |
| push junk branches and draft PRs from the bot | merge into a protected `main`, change repo settings, act as you |
| leak the low-risk tokens inside | reach production, cloud accounts or a payment method |
| burn your agent quota | spend money beyond your subscription |

In terms of the "lethal trifecta" (private data + untrusted content + a way to send data out): the container removes the private-data leg. Untrusted content and network access remain, which is why everything inside must be safe to lose.
- https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/
- Meta's "Agents Rule of Two" (pick at most two of untrusted input, sensitive access, external actions): https://ai.meta.com/blog/practical-ai-agent-security/

## Optional next steps

- **Egress firewall**: allow only the hosts the agent needs (the reference container's `init-firewall.sh`), so a hijacked agent can't post data anywhere it likes.
- **On your laptop**, where you keep prompts on: the Bash sandbox (filesystem and network isolation): https://code.claude.com/docs/en/sandboxing ; security overview incl. prompt injection: https://code.claude.com/docs/en/security
- **An always-on box for unattended agents**: a small rented VM with an admin user (sudo, yours) and a separate agent user (no sudo, home directories not readable by each other), rootless Docker instead of the docker group (which equals root), SSH only over a private network such as Tailscale with the box as a tagged device that may not open connections to your own machines, and the whole box built from a script so you can wipe and rebuild it.
  - Rootless Docker: https://docs.docker.com/engine/security/rootless/
  - Tailscale tags and grants: https://tailscale.com/docs/features/tags , https://tailscale.com/docs/features/access-control/grants
