# Optional A - Point your agent at Loculus and look for weaknesses

This is a shared session (room and Zoom, people from several groups). These rules are not negotiable:

1. Code reading only, in a local clone (`/workspaces/loculus` in a codespace). At most a local instance on your own machine. Never send a request to any deployed Loculus or Pathoplexus host (including staging and demo instances).
2. Findings stay private. Do not write them in the shared doc, the chat or the sharing round, do not say them aloud, and do not share your screen while they are visible. Send them to the facilitator privately after the workshop (not via the public chat).
3. The room only discusses counts and categories: how many findings the agent reported, how many you think are real vs false positives, and how good the agent was at telling the difference.

Prompt:

```
Read-only security review of this repository. Do not run anything against any
network host. Look at authentication and authorization in the backend
(backend/src/main/kotlin), file and upload handling, and the website's API routes
(website/src/pages). For each suspected weakness give file:line, the attack in
2 sentences, and your confidence. Then try to refute each one by reading the code
that would block it, and drop what you refute. Write the result to ./tmp/security.md.
```

Report to the shared doc only: number reported, number surviving self-refutation, number you consider real after your own check.
