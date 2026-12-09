---
name: lapis-counts
description: Counting, grouping and ranking public sequence metadata from Pathoplexus or any other Loculus site through its LAPIS API (sequences per organism, top countries/hosts/years, breakdowns). Use before writing any LAPIS query or script.
---

> **In this workshop use the demo instance:** replace `lapis.pathoplexus.org` with `lapis-demo.pathoplexus.org` and `pathoplexus.org` with `demo.pathoplexus.org`; for `lapis.py` pass `--site https://demo.pathoplexus.org`.

# Counting with LAPIS on a Loculus site

## Find the instances, don't guess them
- A Loculus site runs one LAPIS per organism; there is no cross-organism query.
- The site lists them: `GET <website>/loculus-info` → `hosts.lapis` maps organism → LAPIS URL. Use that list, not memory or docs (organisms get added).
- Fields and filters of one instance: `GET <lapis>/llms.txt` (short) or `<lapis>/sample/databaseConfig`.

## Count the right rows
- Every version of a sequence and every revocation is its own row. A plain count is too high, from about 1% to several-fold depending on the organism.
- "How many sequences" almost always means the current ones: filter `versionStatus=LATEST_VERSION` and `isRevocation=false`. Use the same filter for breakdowns.

## Ranking (top N)
- `orderBy=-count` is a 400. `orderBy=count` sorts ascending, so with `limit=N` you get the N smallest.
- Descending needs a POST body: `"orderBy":[{"field":"count","type":"descending"}]`.
- Empty values (`null`) form their own group and can be the biggest. Exclude them before taking the top N: simplest is to fetch all groups (no `limit`), drop null/empty, sort yourself.

## GET vs POST
- GET: everything in the query string (`?versionStatus=LATEST_VERSION&isRevocation=false&fields=...`).
- POST `/sample/aggregated` with a JSON body (`Content-Type: application/json`): `limit`, `fields`, `orderBy` in the query string are silently ignored (you get everything back), so put them in the body.

## Helper script
`python3 lapis.py --help` (`lapis.py` sits in this skill's own folder, next to this file; run it from there or by its full path; stdlib only). It applies all of the above: `instances` lists organisms and URLs from the site; `agg ORGANISM|all [-f FIELD] [-n N] [--json]` counts current sequences, grouped, empties dropped, sorted descending. Check its output against one hand-made `curl --max-time 30` request before relying on it.
