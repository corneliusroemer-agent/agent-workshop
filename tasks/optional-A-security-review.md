# Optional A - Point your agent at Loculus and look for weaknesses

This is a shared session (room and Zoom, people from several groups). Rules:

1. Read the code in a local clone (`/workspaces/loculus` in a codespace). To try something out, use a local instance or the test deployment **https://prev-main.loculus.org**: that one is in scope. Keep it gentle: no load tests, no floods of requests, no automated scanners. Never send a request to any Pathoplexus host (pathoplexus.org and its staging) or to any other Loculus deployment.
2. Findings can be discussed in the session. Do not post them anywhere public: no GitHub issues, PRs, gists or published transcripts. Send real ones to the facilitator privately afterwards.
3. Worth comparing in the room: how many findings the agent reported, how many you think are real, and how good the agent was at telling the difference.

Prompt:

```
Security review of this repository. You may send requests to
https://prev-main.loculus.org only (a test deployment), at a low rate, no scanners;
never to pathoplexus.org or any other host. Look at authentication and authorization in the backend
(backend/src/main/kotlin), file and upload handling, and the website's API routes
(website/src/pages). For each suspected weakness give file:line, the attack in
2 sentences, and your confidence. Then try to refute each one by reading the code
that would block it, and drop what you refute. Write the result to ./tmp/security.md.
```

Then the part that matters: take the top 2-3 findings and make sure you understand each one. Read the code it points at, ask the agent until you could explain it to a colleague and defend it against "that's not exploitable". Write each down in your own words: what is wrong, why it matters, how sure you are and why.

In the shared doc: number reported, number surviving self-refutation, number you consider real after your own check.
